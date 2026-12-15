local Points = {}

function Points.frame(node, vehicle)
	local localFrame = node:GetAttribute("Mount")
	if localFrame then
		return vehicle:GetPivot() * localFrame
	end
	return node:GetAttribute("Ground") or node:GetAttribute("At")
end

function Points.reachable(root, node, vehicle, range)
	local frame = Points.frame(node, vehicle)
	if not frame then
		return false
	end
	local delta = frame.Position - root.Position
	if delta.Magnitude > range then
		return false
	end
	if node:GetAttribute("Mount") and vehicle:GetPivot():PointToObjectSpace(root.Position).Z < 4.35 then
		return false
	end
	if node:GetAttribute("Kind") == "Wreck" and frame:PointToObjectSpace(root.Position).Z < 0 then
		return false
	end
	local ray = RaycastParams.new()
	ray.RespectCanCollide = true
	ray.FilterDescendantsInstances = { root.Parent }
	return not workspace:Raycast(root.Position, delta, ray)
end

return Points
