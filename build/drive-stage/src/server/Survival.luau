-- O registro sobrevive à troca de avatar e à reconexão na mesma viagem.
local reachable = require(game.ReplicatedStorage.TheEyeShared.RescueReach)

local function body(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 and character:IsDescendantOf(workspace) then
		return humanoid.RootPart, humanoid
	end
	return nil, nil
end

local function place(root, pose)
	root.CFrame = pose
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

return function(vehicle, config, setStone, release, defeat, restart, insideShelter, interruptFuel)
	local origin = vehicle:GetPivot()
	local records, online, holds, watching = {}, {}, {}, {}
	local solo, active, round = nil, false, 1
	local api = {}
	local remote = Instance.new("RemoteEvent")
	remote.Name = "SurvivalAction"
	vehicle:SetAttribute("Round", round)

	local function cancel(helper)
		local hold = holds[helper]
		if hold then
			holds[helper] = nil
			helper:SetAttribute("RescueEnd", nil)
			hold.target:SetAttribute("HelpEnd", nil)
		end
	end

	local function interrupt(player)
		cancel(player)
		for helper, hold in holds do
			if hold.target == player then
				cancel(helper)
			end
		end
	end

	local defense = require(script.Parent.Petrified)(vehicle, config, body, interrupt, release, insideShelter)

	local function watch(player, target)
		local root = target and body(target)
		if watching[player] == root then
			return
		end
		if watching[player] then
			player:RemoveReplicationFocus(watching[player])
		end
		watching[player] = root
		if root then
			player:AddReplicationFocus(root)
		end
		player:SetAttribute("Watching", if root then target.UserId else nil)
	end

	-- Procura chão livre ao lado da porta, inclusive em curvas e rampas.
	local function exitPose(seat, character)
		local side = if seat == vehicle.DriverSeat then -1 else 1
		local cast = RaycastParams.new()
		cast.RespectCanCollide = true
		local box = OverlapParams.new()
		box.RespectCanCollide = true
		if character then
			cast.FilterDescendantsInstances = {character}
			box.FilterDescendantsInstances = {character}
		end
		local frame = vehicle:GetPivot()
		for index, offset in {Vector3.new(side*6.05,0,1.52), Vector3.new(side*7,0,-0.7), Vector3.new(side*7,0,4),
			Vector3.new(-side*7,0,0), Vector3.new(0,0,14), Vector3.new(0,0,-14)} do
			local hit = workspace:Raycast(frame * offset + Vector3.yAxis*3, -Vector3.yAxis*9, cast)
			if hit and hit.Normal.Y > 0.65 and not hit.Instance.Parent:FindFirstChildOfClass("Humanoid") then
				local pos = hit.Position + Vector3.yAxis*3
				local inward = -side*frame.RightVector
				local pose = CFrame.lookAlong(pos, Vector3.new(inward.X, 0, inward.Z))
				if #workspace:GetPartBoundsInBox(pose, Vector3.new(3,4.6,2), box) == 0 then
					return pose, index == 1
				end
			end
		end
		return frame * CFrame.new(0, 11.4, 0), false
	end
	api.exitPose = exitPose

	function api.disembark(seat, humanoid)
		local character = humanoid.Parent
		local player = character and game.Players:GetPlayerFromCharacter(character)
		local root = humanoid.RootPart
		if player and player.Character == character and not player:GetAttribute("DownCause")
			and root and not root.Anchored and humanoid.Health > 0 and not humanoid.SeatPart
			and (root.Position - seat.Position).Magnitude < 6 then
			place(root, exitPose(seat, character))
		end
	end

	local function detach(character)
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			return
		end
		for _, seat in {vehicle.DriverSeat, vehicle.PassengerSeat} do
			local weld = seat:FindFirstChild("SeatWeld")
			if seat.Occupant == humanoid or (weld and weld.Part1 and weld.Part1:IsDescendantOf(character)) then
				humanoid.Sit = false
				if weld and weld.Parent then
					weld:Destroy()
				end
				return seat
			end
		end
		return nil
	end

	local function freeze(player, data)
		local root, humanoid = body(player)
		if root then
			root.Anchored = true
			place(root, data.pose)
			setStone(player.Character, humanoid, 1)
			humanoid.WalkSpeed = 0
			player.Character:SetAttribute("Exposure", "Down")
		end
	end

	local function recover(player, data, now)
		local root, humanoid = body(player)
		if not root then
			return
		end
		interrupt(player)
		watch(player, nil)
		data.cause, data.auto, data.pose, data.locked = nil, nil, nil, nil
		data.grace = now + config.GraceSeconds
		player:SetAttribute("DownCause", nil)
		player:SetAttribute("DownPosition", nil)
		player:SetAttribute("RescueLocked", nil)
		player:SetAttribute("AutoEnd", nil)
		player:SetAttribute("GraceEnd", data.grace)
		root.Anchored = false
		setStone(player.Character, humanoid, 0)
		player.Character:SetAttribute("Exposure", "Safe")
	end

	function api.incapacitate(player, cause)
		local data = online[player]
		if not active or not data or data.cause then
			return
		end
		defense.release(player)
		local character = player.Character or data.avatar
		local root = character and character:FindFirstChild("HumanoidRootPart")
		interrupt(player)
		local seat = detach(character) or (cause == "Reset" and data.lastSeat or nil)
		local side = character and character:GetAttribute("CabinStart") and character:GetAttribute("CabinSide")
		local door = seat or (side and (if side == -1 then vehicle.DriverSeat else vehicle.PassengerSeat))
		data.pose = if door then exitPose(door, character) elseif root and root.Position.Y > workspace.FallenPartsDestroyHeight + 5
			then root.CFrame else data.lastPose or origin * CFrame.new(8,3,0)
		data.cause = cause
		data.locked = cause == "Sculpture" and vehicle:GetAttribute("EyeState") == "Acordado"
		player:SetAttribute("DownCause", cause)
		player:SetAttribute("DownPosition", data.pose.Position)
		player:SetAttribute("RescueLocked", data.locked)
		player:SetAttribute("GraceEnd", nil)
		if solo == player.UserId then
			solo = nil
			data.auto = workspace:GetServerTimeNow() + config.SoloSeconds
			player:SetAttribute("AutoEnd", data.auto)
		end
		release(player, seat)
		freeze(player, data)
	end

	local sculpture = require(script.Parent.Sculpture)(vehicle, config, api.incapacitate)
	function api.defend(now, dt, open)
		defense.step(now, dt, open)
		sculpture.step(now, dt, open)
	end

	function api.canAct(player)
		local data = online[player]
		return data and not data.cause and not holds[player] and not player:GetAttribute("Struggle") and data.avatar == player.Character
			and body(player) ~= nil and not player.Character:GetAttribute("CabinStart") and vehicle:GetAttribute("MatchState") ~= "Defeat"
	end

	local function valid(helper, target)
		local data = online[target]
		local a, humanoid = body(helper)
		local b = body(target)
		if not active or not data or not data.cause or data.locked or data.auto or not online[helper]
			or online[helper].cause or not a or not b or humanoid.SeatPart or humanoid.Sit then
			return false
		end
		return reachable(a, b, config.RescueDistance)
	end

	remote.OnServerEvent:Connect(function(player, action, target)
		local data = online[player]
		if not data then
			return
		end
		if action == "Restart" and vehicle:GetAttribute("MatchState") == "Defeat" then
			restart()
		elseif action == "LeaveSeat" and not data.cause and player.Character then
			local h = player.Character:FindFirstChildOfClass("Humanoid")
			if h and (vehicle.DriverSeat.Occupant == h or vehicle.PassengerSeat.Occupant == h) then
				h.Jump = false
				detach(player.Character)
			end
		elseif action == "Pry" and active and api.canAct(player) then
			sculpture.pry(player, target)
		elseif action == "Defend" and active and not data.cause then
			interruptFuel(player)
			defense.action(player, api.canAct(player))
		elseif action == "Cancel" then
			cancel(player)
		elseif action == "Begin" and typeof(target) == "Instance" and online[target]
			and api.canAct(player) and not target:GetAttribute("HelpEnd") and valid(player, target) then
			interruptFuel(player)
			local deadline = workspace:GetServerTimeNow() + config.RescueSeconds
			holds[player] = {target = target, deadline = deadline}
			player:SetAttribute("RescueEnd", deadline)
			target:SetAttribute("HelpEnd", deadline)
		elseif action == "Finish" then
			local hold = holds[player]
			if hold and target == hold.target and workspace:GetServerTimeNow() >= hold.deadline - 0.15 then
				hold.finished = true
			end
		end
	end)
	remote.Parent = vehicle

	local function attach(player, data)
		local root, humanoid = body(player)
		if not root or data.avatar == player.Character then
			return
		end
		local character = player.Character
		data.avatar = character
		if data.cause then
			freeze(player, data)
		else
			if data.pose then
				place(root, data.pose)
				data.pose = nil
			end
			setStone(character, humanoid, data.stone or 0)
		end
		data.died = humanoid.Died:Once(function()
			if online[player] == data and data.avatar == character then
				api.incapacitate(player, "Reset")
			end
		end)
	end

	function api.join(player)
		if solo ~= player.UserId then
			solo = nil
		end
		local data = records[player.UserId] or {}
		if not records[player.UserId] and (round > 1 or active) then
			data.pose = origin * CFrame.new(8,3,4)
		end
		records[player.UserId], online[player] = data, data
		player:SetAttribute("DownCause", data.cause)
		player:SetAttribute("DownPosition", if data.cause then data.pose.Position else nil)
		player:SetAttribute("RescueLocked", data.locked)
		player:SetAttribute("AutoEnd", data.auto)
		player:SetAttribute("GraceEnd", data.grace)
		player.CharacterRemoving:Connect(function(character)
			if online[player] == data and data.avatar == character then
				api.incapacitate(player, "Reset")
				interrupt(player)
				data.avatar = nil
			end
		end)
	end

	function api.leave(player)
		local data = online[player]
		if not data then
			return
		end
		defense.release(player)
		interrupt(player)
		watch(player, nil)
		local seat = detach(player.Character)
		local root = body(player)
		if not data.cause and root then
			data.pose = if seat then exitPose(seat) else root.CFrame
			data.stone = player.Character:GetAttribute("Petrification")
		end
		if data.died then
			data.died:Disconnect()
		end
		online[player], data.avatar, data.died = nil, nil, nil
		release(player, seat)
		if active and not next(online) then
			restart()
		end
	end

	function api.start()
		active = true
		local first = next(online)
		solo = if first and not next(online, first) then first.UserId else nil
	end

	function api.reset()
		defense.reset()
		sculpture.reset()
		active, solo = false, nil
		round += 1
		vehicle:SetAttribute("Round", round)
		table.clear(records)
		local index = 0
		for player, data in online do
			interrupt(player)
			watch(player, nil)
			detach(player.Character)
			if data.died then
				data.died:Disconnect()
			end
			table.clear(data)
			records[player.UserId] = data
			for _, key in {"DownCause", "DownPosition", "RescueLocked", "GraceEnd", "AutoEnd", "PushEnd", "GrabGrace"} do
				player:SetAttribute(key, nil)
			end
			data.pose = origin * CFrame.new(if index % 2 == 0 then -8 else 8, 3, 4 * (math.floor(index/2)%3))
			index += 1
			local root = body(player)
			if root then
				root.Anchored = false
				player.Character:SetAttribute("Exposure", "Safe")
				attach(player, data)
			end
		end
	end

	local wasOpen = false
	function api.step(now)
		local survivor, pending
		-- O fechamento também libera quem desconectou durante a captura.
		local open = vehicle:GetAttribute("EyeState") == "Acordado"
		if wasOpen and not open then
			for _, data in records do
				if data.locked then
					data.locked = false
				end
			end
		end
		wasOpen = open
		for player, data in online do
			attach(player, data)
			local root, humanoid = body(player)
			if data.cause then
				if not data.locked and player:GetAttribute("RescueLocked") then
					player:SetAttribute("RescueLocked", false)
				end
				if data.auto and not data.locked and now >= data.auto then
					recover(player, data, now)
				end
				pending = pending or data.auto
			elseif root then
				data.lastPose = root.CFrame
				data.lastSeat = humanoid.SeatPart
			end
			if not data.cause and (root or not survivor) then
				survivor = player
			end
		end
		if not active then
			return
		end
		for player, data in online do
			if data.cause then
				watch(player, survivor)
			end
		end
		if not survivor and not pending then
			active = false
			defeat()
			return
		end
		for helper, hold in holds do
			if not valid(helper, hold.target) or now > hold.deadline + 2 then
				cancel(helper)
			elseif hold.finished and now >= hold.deadline then
				recover(hold.target, online[hold.target], now)
			end
		end
	end

	return api
end
