local cabin = require(game.ReplicatedStorage.TheEyeShared.Cabin)
local V, F = Vector3.new, CFrame.new

return function(vehicle, survival, refresh)
	local bySeat, byPlayer = {}, {}
	local api = {}

	local function finish(job, aborted)
		local player, root = job.player, job.root
		bySeat[job.seat], byPlayer[player] = nil, nil
		for _, key in {"CabinStart", "CabinGround", "CabinExit", "CabinFrom", "CabinSide"} do
			job.character:SetAttribute(key, nil)
		end
		job.seat:SetAttribute("Reserved", nil)
		if root.Parent and job.locked then
			if not player:GetAttribute("DownCause") and not player:GetAttribute("Struggle") then
				if aborted then root.CFrame = survival.exitPose(job.seat, job.character) end
				root.Anchored = false
			end
		end
		refresh()
	end

	function api.cancel(player)
		local job = byPlayer[player]
		if job then finish(job, true) end
	end

	function api.reset()
		for _, job in bySeat do finish(job, true) end
	end

	local function clear(frame, side, character)
		local box = OverlapParams.new()
		box.RespectCanCollide = true
		box.FilterDescendantsInstances = {vehicle, character}
		for i = 0, 8 do
			local door = cabin.door(side, 0.24+i*0.0275)
			local pose = frame*door*F(cabin.point(side,1.02,1.49,0.35))
			if #workspace:GetPartBoundsInBox(pose,V(0.93,5.28,3.92),box) > 0 then return false end
		end
		return true
	end

	function api.begin(seat, humanoid, leaving)
		local character, root = humanoid.Parent, humanoid.RootPart
		local player = character and game.Players:GetPlayerFromCharacter(character)
		if not root or not player or player.Character ~= character or root.Anchored
			or (root.Position-seat.Position).Magnitude > 9 or humanoid.Health <= 0 or humanoid.SeatPart or seat.Occupant or byPlayer[player]
			or bySeat[seat] or not survival.canAct(player) then return false end
		local side = if seat == vehicle.DriverSeat then -1 else 1
		local frame = vehicle:GetPivot()
		local ground, nearby = survival.exitPose(seat, character)
		if not nearby or not clear(frame, side, character) then return false end
		if leaving and seat:FindFirstChild("SeatWeld") then return false end
		if not leaving then
			local delta = ground.Position-root.Position
			local cast = RaycastParams.new()
			cast.RespectCanCollide = true
			cast.FilterDescendantsInstances = {character,vehicle}
			if frame:PointToObjectSpace(root.Position).X*side < 3.8 or math.abs(delta.Y) > 2
				or (delta.Magnitude > 0.1 and workspace:Blockcast(root.CFrame, V(1.6,3.6,1.4),delta,cast)) then
				return false
			end
		end
		local start = workspace:GetServerTimeNow()
		local job = {player=player, character=character, seat=seat, root=root, humanoid=humanoid,
			start=start, leaving=leaving, ground=ground, locked=true}
		byPlayer[player], bySeat[seat] = job, job
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = V(), V()
		root.Anchored = true
		seat:SetAttribute("Reserved", true)
		character:SetAttribute("CabinSide", side)
		character:SetAttribute("CabinFrom", frame:ToObjectSpace(root.CFrame))
		character:SetAttribute("CabinGround", frame:ToObjectSpace(ground))
		character:SetAttribute("CabinExit", leaving)
		character:SetAttribute("CabinStart", start)
		refresh()
		return true
	end

	function api.step(now, moving)
		for seat, job in bySeat do
			local h, root = job.humanoid, job.root
			local t = (now-job.start)/(if job.leaving then cabin.leave else cabin.enter)
			if moving or not root.Parent or job.player.Character ~= job.character or h.Health <= 0
				or job.player:GetAttribute("Struggle") or job.player:GetAttribute("DownCause")
				or (seat.Occupant and seat.Occupant ~= h) then
				finish(job, true)
			elseif job.locked and not job.leaving and t >= 0.74 then
				job.locked = false
				root.Anchored = false
				h.Jump = false
				seat:Sit(h)
			elseif not job.locked and t >= 0.82 and seat.Occupant ~= h then
				if not h.SeatPart then root.CFrame = survival.exitPose(seat, job.character) end
				finish(job, true)
			elseif t >= 1 then
				if job.leaving then root.CFrame = survival.exitPose(seat, job.character) end
				finish(job, false)
			elseif job.locked and not job.placed and t >= (if job.leaving then 0.49 else 0.22) then
				root.CFrame = job.ground
				job.placed = true
			end
		end
	end
	return api
end
