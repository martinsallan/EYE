local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local parts = require(game:GetService("ReplicatedStorage").TheEyeShared.WorkshopParts)
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local iron = Color3.fromHex("343238")
local brass = Color3.fromHex("CD9952")
local ivory = Color3.fromHex("F4DCAA")
local mint = Color3.fromHex("67E5BF")
local cylinder = Enum.PartType.Cylinder

local function audio()
	local output = Instance.new("AudioDeviceOutput")
	output.Name = "Workshop"
	output.Parent = SoundService
	local tracks = {}
	for key, file in {
		lift = "switch.wav", pour = "impact_water.mp3", latch = "snap.wav",
		stone = "bass.wav", shield = "button.wav", slosh = "impact_water.mp3",
	} do
		local track = Instance.new("AudioPlayer")
		track.Name = key
		track.Asset = "rbxasset://sounds/" .. file
		track.Parent = output
		local wire = Instance.new("Wire")
		wire.SourceInstance = track
		wire.TargetInstance = output
		wire.Parent = track
		tracks[key] = track
	end
	return function(key, speed, volume)
		if not key then
			for _, track in tracks do
				track:Stop()
			end
			return
		end
		local track = tracks[key]
		track:Stop()
		if not speed then
			return
		end
		track.TimePosition = 0
		track.PlaybackSpeed = speed
		track.Volume = volume
		track:Play()
	end
end

local function fittings()
	local group, part = parts.assembly("WorkshopTrim", F())
	for _, s in {-1, 1} do
		local x = s*1.65
		part("Headrest", F(x, 2.55, 1.19), V(1.21, 0.49, 0.42), iron)
		part("Webbing", F(x+s*0.47, 2.32, 1.39), V(0.21, 0.84, 0.09), Color3.fromHex("88503D"))
		part("Buckle", F(x+s*0.47, 2.34, 1.45), V(0.26, 0.16, 0.05), brass)
		for _, mount in {V(2.61, 0.11, -4.58), V(1.82, 0.44, 4.57)} do
			local at = F(mount*V(s, 1, 1))
			part("Patch", at, V(0.54, 0.41, 0.1), Color3.fromHex("924936"))
			part("Stud", at*F(0, 0, math.sign(mount.Z)*0.07), V(0.13, 0.13, 0.08), brass)
		end
		part("Clamp", F(1.275+s*0.855, 1.46, 4.055), V(0.28, 0.32, 0.09), brass)
		part("Guard", F(-1.63+s*0.91, 1.62, 4), V(0.15, 1.66, 0.19), iron)
		part("Rail", F(-1.63+s*0.56, 2.48, 3.4), V(0.18, 0.18, 0.89), brass)
	end
	part("Socket", F(-1.63, 2.49, 3.61), V(1.66, 0.16, 0.39), iron)
	local lamp = part("Relay", F(-1.63, 2.28, 4.02), V(1.33, 0.15, 0.1), iron)
	for i = -2, 2 do
		part("Fin", F(i*0.22, 1.98, -2.2), V(0.09, 0.19, 0.78), Color3.fromHex("808083"))
	end
	for _, x in {-0.42, 0.42} do
		part("Pulley", F(x, 2, -2.69)*R(0, math.pi/2, 0), V(0.16, 0.46, 0.46), iron, cylinder)
	end
	for _, y in {1.79, 2.21} do
		part("Belt", F(0, y, -2.69), V(0.87, 0.06, 0.14), iron)
	end
	part("Bearing", F(0, 1.92, -2.55), V(1.13, 0.19, 0.21), iron)
	local crank = part("Crank", F(), V(0.31, 0.07, 0.06), brass)
	local dial = F(-0.67, 1.92, -1.24)
	part("Rim", dial*R(0, math.pi/2, 0), V(0.22, 0.65, 0.65), brass, cylinder)
	part("Dial", dial*F(0, 0, 0.12)*R(0, math.pi/2, 0), V(0.05, 0.54, 0.54), iron, cylinder)
	for i = -2, 2 do
		part("Tick", dial*R(0, 0, i*0.65)*F(0, 0.22, 0.16), V(0.03, 0.07, 0.03), ivory)
	end
	local needle = part("Needle", F(), V(0.04, 0.23, 0.04), ivory)
	local fuel = part("FuelLatch", F(), V(0.53, 0.09, 0.14), brass)
	part("Pin", F(1.08, 2.39, 3.28), V(0.13, 0.13, 0.18), iron)
	local coil = parts.coil(F())
	coil:ScaleTo(0.74)
	group.Parent = workspace
	return function(pose, phase, turn, power, efficient, transfer, insertion)
		if group:GetPivot() ~= pose then
			group:PivotTo(pose)
		end
		crank.CFrame = pose*F(-0.42, 2, -2.8)*R(0, 0, phase)
		needle.CFrame = pose*dial*R(0, 0, turn)*F(0, 0.09, 0.19)
		lamp.Color = power or iron
		lamp.Material = if power then Enum.Material.Neon else Enum.Material.Metal
		fuel.CFrame = pose*F(1.08, 2.4, 3.28)*R(0, transfer*1.3, transfer*0.75)*F(0.24, 0, 0)
		fuel.Material = if transfer > 0 then Enum.Material.Neon else Enum.Material.Metal
		if efficient then
			coil:PivotTo(pose*F(-1.63, 3.07+0.6*insertion^2, 3.61))
			coil.Parent = group
		else
			coil.Parent = nil
		end
	end
end

local function crust()
	local group, part = parts.assembly("VehicleSlate", F())
	local rocks = {}
	for _, s in {-1, 1} do
		for i, point in {
			V(2.18, 0.44, 4.5), V(3.82, 0.26, 3.84), V(2.73, 0.15, -4.27),
			V(3.44, 1.82, 3.62), V(3.34, 2.07, -2.78), V(2.38, 1.63, 3.61),
			V(1.18, 1.81, -3.53), V(1.62, 2.38, 1.26), V(2.28, 3.5, 2),
		} do
			local shape = part("Slate", F(point*V(s, 1, 1))*R(i*0.24, s*i, 0.27*s), V(1, 1, 1),
				if i%2 == 0 then Color3.fromHex("76788C") else Color3.fromHex("9091A1"), nil, Enum.Material.Slate)
			table.insert(rocks, {shape = shape, onset = (i-1)*0.1 + (s+1)*0.018})
		end
	end
	local last
	return function(pose, amount)
		if amount ~= last then
			last = amount
			for _, rock in rocks do
				local t = math.clamp((amount-rock.onset)/0.16, 0, 1)
				rock.shape.Transparency = if t > 0 then 0 else 1
				rock.shape.Size = Vector3.one*(0.07 + t*(0.84 + rock.onset*0.34))
			end
			group.Parent = if amount > 0 then workspace else nil
		end
		if amount > 0 then
			group:PivotTo(pose)
		end
	end
end

return function(vehicle, config)
	local sound = audio()
	local trim = if vehicle:FindFirstChild("Bodywork") then fittings() else nil
	local stone = crust()
	local previous = vehicle:GetPivot()
	local phase, turn, transfer, stride = 0, 0, 0, 0
	local cans = {}
	local player = Players.LocalPlayer
	local exposure, installed, active
	local insertion = 0
	local transfers = vehicle:GetAttribute("Transfers") or 0
	RunService.PreRender:Connect(function(dt)
		local pose = vehicle:GetPivot()
		local playing = vehicle:GetAttribute("MatchState") == "Active"
		local efficient = vehicle:GetAttribute("FieldFuelRate") == config.EfficientFieldFuelPerSecond
		local count = vehicle:GetAttribute("Transfers") or 0
		local powered = vehicle:GetAttribute("FieldActive")
		local empty = vehicle:GetAttribute("Fuel") == 0
		local warning = vehicle:GetAttribute("EyeState") == "Despertando"
		local character = player.Character
		local state = character and character:GetAttribute("Exposure")
		local delta = pose.Position - previous.Position
		if playing then
			local yaw = previous.LookVector:Cross(pose.LookVector).Y
			turn += (math.clamp(yaw*24, -1.3, 1.3)-turn)*(1-math.exp(-dt*10))
			phase = (phase + delta.Magnitude*0.63) % (2*math.pi)
			transfer = math.max(0, transfer-dt)
			if count ~= transfers then
				transfer = 1
				if workspace.CurrentCamera and (workspace.CurrentCamera.CFrame.Position-pose.Position).Magnitude < 55 then
					sound("pour", 1.35, 0.28)
				end
			end
			insertion = math.max(0, insertion - dt*2)
			if efficient and installed == false then
				insertion = 1
				sound("latch", 0.78, 0.45)
			end
			if state ~= exposure then
				if state == "Open" then
					sound("stone", 0.65, 0.33)
				elseif state == "Shelter" then
					sound("stone", 1.27, 0.14)
				elseif state == "Field" then
					sound("shield", 1.15, 0.18)
				end
			end
		elseif active then
			sound()
			phase, turn, transfer, stride, insertion = 0, 0, 0, 0, 0
		end
		previous, exposure, installed, transfers, active = pose, state, efficient, count, playing
		if trim then
			local power = if not playing then nil elseif powered then mint elseif empty then Color3.fromHex("ED3024")
				elseif warning then brass else nil
			trim(pose, phase, turn, power, efficient, math.sin(transfer*math.pi), insertion)
		end
		stone(pose, vehicle:GetAttribute("VehiclePetrification") or 0)

		for _, carrier in Players:GetPlayers() do
			local avatar = carrier.Character
			local arm = avatar and avatar:FindFirstChild("Right Arm")
			if playing and arm and carrier:GetAttribute("CarryingFuel") then
				local can = cans[carrier]
				if not can then
					can = parts.can(F())
					can:ScaleTo(0.68)
					can.Parent = workspace
					cans[carrier] = can
					if carrier == player then
						stride = 0
						sound("lift", 0.84, 0.4)
					end
				end
				local humanoid = avatar:FindFirstChildOfClass("Humanoid")
				if humanoid and humanoid.SeatPart and avatar:FindFirstChild("Torso") then
					can:PivotTo(avatar.Torso.CFrame*F(0, 0, 0.94))
				else
					can:PivotTo(arm.CFrame*F(0.17, -1.52, -0.13)*R(0, math.pi/2, 0))
					if carrier == player then
						stride += arm.AssemblyLinearVelocity.Magnitude*dt
						if stride > 28 then
							stride = 0
							sound("slosh", 1.8, 0.07)
						end
					end
				end
			elseif cans[carrier] then
				if carrier == player then
					sound("slosh")
				end
				cans[carrier]:Destroy()
				cans[carrier] = nil
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(carrier)
		if cans[carrier] then
			cans[carrier]:Destroy()
			cans[carrier] = nil
		end
	end)
end
