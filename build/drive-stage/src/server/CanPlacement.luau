local pickup = require(game.ReplicatedStorage.TheEyeShared.PickupGeometry)
-- Mesmo volume da lata em WorkshopParts, com folga para a costura e a tampa.
local V, up = Vector3.new, Vector3.yAxis
local function static(hit)
	return hit and hit.Normal.Y > 0.84 and (hit.Instance == workspace.Terrain or hit.Instance.Anchored)
end

return function(vehicle, scale, cans)
	local size = V(2.26, 2.5, 1.34) * scale
	local probe = Instance.new("Part")
	probe.Name = "CanClearance"
	probe.Anchored, probe.CanCollide, probe.CanTouch, probe.CanQuery = true, false, false, false
	probe.Size, probe.Transparency = size, 1
	probe.Parent = workspace
	local cast = RaycastParams.new()
	cast.RespectCanCollide = true
	local overlap = OverlapParams.new()
	overlap.RespectCanCollide = true

	local function supported(at, forward, origin)
		local hit = workspace:Raycast(at, -up * 6, cast)
		if not static(hit) or hit.Instance:IsDescendantOf(vehicle) or hit.Instance:GetAttribute("FuelWreck") then
			return
		end
		if origin and math.abs(origin.Y - hit.Position.Y - 3) > 1.6 then
			return
		end
		local n, pos = hit.Normal, hit.Position
		local base = CFrame.lookAlong(pos, forward - n * forward:Dot(n), n)
		local center = pos + n * (size.Y / 2 + 0.035)
		local offset = vehicle:GetPivot():PointToObjectSpace(center)
		if math.abs(offset.X) < 5.55 * pickup.ratio + 0.7 and math.abs(offset.Z - 0.6) < 13 * pickup.ratio + 0.85 and math.abs(offset.Y - 1.5) < 3.2 then
			return
		end
		for _, can in cans do
			local other = can:GetAttribute("Ground")
			if other and (other.Position - center).Magnitude < size.X + 0.2 then
				return
			end
		end
		if origin and workspace:Raycast(origin, center - origin, cast) then
			return
		end
		probe.CFrame = base.Rotation + center
		if #workspace:GetPartsInPart(probe, overlap) > 0 then
			return
		end
		for _, player in game.Players:GetPlayers() do
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root then
				local d = root.CFrame:PointToObjectSpace(center)
				if math.abs(d.Y) < 3.7 and math.abs(d.X) < 2.12 and math.abs(d.Z) < 1.12 then
					return
				end
			end
		end
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				local corner = base * V(x * scale * 0.92, 0, z * scale * 0.46)
				local support = workspace:Raycast(corner + n * 0.18, -n * 0.36, cast)
				if not static(support) or math.abs(support.Distance - 0.18) > 0.045 then
					return
				end
			end
		end
		return base * CFrame.new(0, 1.35 * scale + 0.018, 0)
	end

	return function(frame, avatar, authored, wide)
		cast.FilterDescendantsInstances = if avatar then { avatar } else {}
		local forward = frame.LookVector * V(1, 0, 1)
		if forward.Magnitude < 0.1 then
			forward = Vector3.zAxis
		end
		local start = frame.Position
		if authored then
			local pose = supported(start, forward, nil)
			if pose then
				return pose
			end
		end
		for _, radius in (if wide then { 2.45, 3.7, 5, 6.5 } else { 2.45, 3.7 }) do
			for _, angle in { 0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6 } do
				local direction = CFrame.Angles(0, angle * math.pi / 6, 0):VectorToWorldSpace(forward.Unit)
				local pose = supported(start + direction * radius, direction, start)
				if pose then
					return pose
				end
			end
		end
		return nil
	end
end
