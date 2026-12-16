-- A HUD antecipa a mesma obstrução que o servidor confere durante todo o resgate.
return function(a, b, limit)
	local delta = b.Position - a.Position
	if delta.Magnitude > limit then
		return false
	end
	local cast = RaycastParams.new()
	cast.RespectCanCollide = true
	cast.FilterDescendantsInstances = {a.Parent, b.Parent}
	return not workspace:Raycast(a.Position, delta, cast)
end
