local ratio = require(script.Parent.PickupGeometry).ratio
local F, V, R = CFrame.new, Vector3.new, CFrame.Angles
local unit = 4.4 * ratio
local function point(side, width, height, forward)
	return V(side*width*unit, height*unit-0.55, (0.08-forward)*unit)
end

local function ease(t, a, b)
	local u = math.clamp((t-a)/(b-a), 0, 1)
	return u*u*(3-2*u)
end

local function door(side, t)
	local hinge = point(side, 1.1, 0.79, 0.87)
	local opening = ease(t, 0.24, 0.46) * (1-ease(t, 0.76, 0.96))
	return F(hinge)*R(0, side*math.rad(76)*opening, 0)*F(-hinge)
end

return table.freeze({
	outside = function(frame, position, side)
		return frame:PointToObjectSpace(position).X*side >= 3.8
	end,
	unit = unit, point = point, ease = ease, door = door,
	wheel = F(point(-1, 0.46, 1.582, 0.598)),
	radius = 0.19*unit,
	enter = 1.78, leave = 1.48,
})
