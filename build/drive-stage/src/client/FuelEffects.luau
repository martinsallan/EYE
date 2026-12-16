local playback = require(script.Parent.RidePlayback)
local Players = game:GetService("Players")
local shared = game.ReplicatedStorage.TheEyeShared
local parts = require(shared.WorkshopParts)
local points = require(shared.FuelPoints)
local function visibleFrame(node, vehicle)
	local mount = node:GetAttribute("Mount")
	return if mount then playback.frame(vehicle)*mount else points.frame(node, vehicle)
end
local hardware = require(script.Parent.FuelHardware)
local F, R, V = CFrame.new, CFrame.Angles, Vector3.new
local switch, liquid = "switch.wav", "impact_water.mp3"

local function sound(parent, file, volume, speed, loop)
	local track = Instance.new("Sound")
	track.SoundId = "rbxasset://sounds/" .. file
	track.Volume, track.PlaybackSpeed = volume, speed
	track.RollOffMinDistance, track.RollOffMaxDistance = 4, 36
	track.Looped = loop == true
	track.Parent = parent
	track:Play()
	if not loop then
		game.Debris:AddItem(track, 4)
	end
	return track
end

local function container(frame, cfg)
	local model = parts.can(frame)
	model:ScaleTo(cfg.Scale)
	local cap = model.Cap
	local hinge = frame:ToObjectSpace(cap.CFrame)
	local key = cap.CFrame:ToObjectSpace(model.Key.CFrame)
	local levels = {}
	for _, part in model:GetChildren() do
		if part.Name:match("^Level") then
			levels[part] = tonumber(part.Name:sub(6))
		end
	end
	local line, build = parts.assembly("Mangueira", frame)
	local hose = build("Tubo", F(), V(1, 0.115, 0.115), Color3.fromHex("343238"), Enum.PartType.Cylinder)
	local pulse =
		build("Fluxo", F(), V(0.16, 0.13, 0.13), Color3.fromHex("F4B455"), Enum.PartType.Cylinder, Enum.Material.Neon)
	line.Parent, model.Parent = model, workspace
	hose.Transparency, pulse.Transparency = 1, 1
	return model,
		function(node, pose, state, t)
			local amount = node:GetAttribute("Amount")
			if state.amount ~= amount then
				for part, index in levels do
					part.Color = if index <= math.ceil(amount * 4 / cfg.Capacity)
						then Color3.fromHex("FFCA65")
						else Color3.fromHex("63332D")
				end
				if state.amount and (amount == cfg.Capacity or amount == 0) then
					sound(cap, "electronicpingshort.wav", 0.075, if amount == 0 then 0.75 else 1.45)
				end
				state.amount = amount
			end
			local open = state.tilt or 0
			cap.CFrame = pose * hinge * F(0, 0.16, 0) * R(0, 0, -open * 2.3) * F(0, -0.16, 0)
			model.Key.CFrame = cap.CFrame * key
			local endPoint = state.outlet
			local show = endPoint and open > 0.85
			hose.Transparency, pulse.Transparency = if show then 0 else 1, if show then 0 else 1
			if show then
				local neck = (pose * hinge).Position
				local distance = (neck - endPoint).Magnitude
				if distance < 0.02 then
					return
				end
				local axis = CFrame.lookAt(neck, endPoint) * R(0, math.pi / 2, 0)
				hose.Size = V(distance, 0.115, 0.115)
				hose.CFrame = axis * F(distance / 2, 0, 0)
				local fraction = (t * 1.45) % 1
				pulse.CFrame = axis * F(distance * (if state.pour then fraction else 1 - fraction), 0, 0)
			end
		end
end

local function handPose(state, node, vehicle, network, cfg, dt)
	local player = Players:GetPlayerByUserId(node:GetAttribute("Owner"))
	local arm = player and player.Character and player.Character:FindFirstChild("Right Arm")
	if not arm then
		return
	end
	local id = player:GetAttribute("FuelAction")
	local action = id and network:FindFirstChild(id)
	if action and action:GetAttribute("Kind") == "Switch" then
		action = nil
	end
	state.tilt = (state.tilt or 0) + ((if action then 1 else 0) - (state.tilt or 0)) * (1 - math.exp(-dt * 10))
	state.outlet = nil
	local hand = (arm.CFrame * F(0, -arm.Size.Y * 0.46, 0)).Position
	local forward = player.Character:GetPivot().LookVector
	if action then
		state.pour = action:GetAttribute("Kind") == "Tank"
		local target = visibleFrame(action, vehicle).Position
		state.outlet = target + Vector3.yAxis * (if state.pour then 0.06 else -0.36)
		forward = target - hand
	end
	local flat = forward * V(1, 0, 1)
	if flat.Magnitude < 0.01 then
		flat = -Vector3.zAxis
	end
	local angle = (if state.pour then -1.94 else -0.13) * state.tilt
	local swing = math.clamp(arm.AssemblyLinearVelocity:Dot(flat.Unit) * 0.005, -0.11, 0.11)
	state.stride = (state.stride or 0) + arm.AssemblyLinearVelocity.Magnitude * dt
	if state.stride > 32 then
		state.stride = 0
		if not action and node:GetAttribute("Amount") > 0 then
			sound(arm, liquid, 0.062, 1.68)
		end
	end
	return CFrame.lookAlong(hand, flat)
		* R(0, math.pi / 2, 0)
		* R(0, 0, angle + swing)
		* F(0.19 * cfg.Scale, -1.03 * cfg.Scale, 0)
end

local function signals(state, node, kind, network, t)
	local part = state.emitter
	local busy = node:GetAttribute("Busy")
	local online = node:GetAttribute("Online")
	local stored = node:GetAttribute("Stored")
	if state.ready then
		if busy ~= state.busy or stored ~= state.stored then
			sound(part, switch, 0.26, if busy or stored then 0.84 else 1.3)
		end
		if stored and stored ~= state.stored then
			sound(part, "bass.wav", 0.14, 1.5)
		end
		if online and not state.online then
			sound(part, "bass.wav", 0.25, 0.78)
		end
		if state.busy and not busy and kind ~= "Switch" then
			local empty = node:GetAttribute("Amount") == 0
			sound(part, if empty then "bass.wav" else liquid, 0.13, if empty then 0.6 else 1.57)
		end
	end
	state.ready, state.busy, state.online, state.stored = true, busy, online, stored
	if busy and not state.flow and kind ~= "Switch" then
		state.flow = sound(part, liquid, 0.105, 0.88, true)
	elseif not busy and state.flow then
		state.flow:Destroy()
		state.flow = nil
	end
	if kind == "Pump" then
		if online and node:GetAttribute("Amount") > 0 then
			if not state.hum then
				state.hum = sound(part, "action_falling.ogg", 0.075, 0.54, true)
			end
			state.hum.PlaybackSpeed = if busy then 0.82 else 0.54
		elseif state.hum then
			state.hum:Destroy()
			state.hum = nil
		end
	elseif kind == "Switch" then
		local linked = network:FindFirstChild(node:GetAttribute("Link"))
		if linked and linked:GetAttribute("Online") then
			return 1
		end
		if not busy then
			return 0
		end
	end
	return t
end

return function(vehicle, network, cfg)
	local visible, clock, due = {}, 0, 0
	local function scan()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		for _, node in network:GetChildren() do
			local kind = node:GetAttribute("Kind")
			if not kind then
				continue
			end
			local state = visible[node]
			local frame = visibleFrame(node, vehicle)
			local slot = node:GetAttribute("Slot")
			local mount = slot and network:FindFirstChild(slot)
			if mount then
				frame = visibleFrame(mount, vehicle)
			end
			local owner = node:GetAttribute("Owner")
			if owner then
				local player = Players:GetPlayerByUserId(owner)
				frame = player and player.Character and player.Character:GetPivot()
			end
			if not frame or (camera.CFrame.Position - frame.Position).Magnitude > 155 then
				if state then
					state.model:Destroy()
					visible[node] = nil
				end
			elseif not state then
				local model, update
				if kind == "Can" then
					model, update = container(frame, cfg)
				else
					model, update = hardware(node, frame)
				end
				visible[node] = {
					model = model,
					update = update,
					emitter = model:FindFirstChildWhichIsA("BasePart"),
					key = owner or slot or frame,
					kind = kind,
				}
			end
		end
	end
	game:GetService("RunService"):BindToRenderStep("EyeRideFuel", Enum.RenderPriority.Camera.Value+2, function(dt)
		clock += dt
		local tickNow = clock >= due
		if tickNow then
			due = clock + 0.12
			scan()
		end
		local t = workspace:GetServerTimeNow()
		for node, state in visible do
			local kind, model = state.kind, state.model
			local frame = visibleFrame(node, vehicle)
			if kind == "Can" then
				local owner, slot = node:GetAttribute("Owner"), node:GetAttribute("Slot")
				if owner then
					frame = handPose(state, node, vehicle, network, cfg, dt)
				else
					state.tilt, state.outlet = 0, nil
					local mount = slot and network:FindFirstChild(slot)
					if mount then
						frame = visibleFrame(mount, vehicle)
					end
				end
				if not frame then
					continue
				end
				local key = owner or slot or frame
				if state.key ~= key then
					state.key, state.from, state.start = key, model:GetPivot(), clock
					sound(state.emitter, switch, 0.2, if owner then 1.23 else 0.73)
				end
				if state.from then
					local a = math.min(1, (clock - state.start) / 0.29)
					if a == 1 or (frame.Position - state.from.Position).Magnitude > 6 then
						state.from = nil
					else
						frame = state.from:Lerp(frame, a * a * (3 - 2 * a))
							+ Vector3.yAxis * (0.34 * math.sin(math.pi * a))
					end
				elseif not owner and not slot and not tickNow then
					continue
				end
				if model:GetPivot() ~= frame then
					model:PivotTo(frame)
				end
				if owner or state.amount ~= node:GetAttribute("Amount") or state.from or state.wasHeld then
					state.update(node, frame, state, t)
				end
				state.wasHeld = owner
			else
				if not tickNow and not node:GetAttribute("Mount") and not node:GetAttribute("Busy") then
					continue
				end
				if node:GetAttribute("Mount") and model:GetPivot() ~= frame then
					model:PivotTo(frame)
				end
				local value = signals(state, node, kind, network, t)
				if kind == "Switch" and node:GetAttribute("Busy") then
					value = math.clamp((t - (node:GetAttribute("Started") or t)) / cfg.PrimeSeconds, 0, 1)
				end
				state.update(node, frame, value)
			end
		end
	end)
end
