local RGB = Color3.fromRGB
local Point = Vector3.new
local PULSE_STEPS = 12
local HELD_LIGHT = 9
local RESTING_EMISSION = 0.30
local palettes = {}

for step = 0, PULSE_STEPS do
	local strength = math.min(1, step / HELD_LIGHT)
	local crest = math.max(0, (step - HELD_LIGHT) / (PULSE_STEPS - HELD_LIGHT))
	palettes[step] = ColorSequence.new(
		RGB(212, 132, 98):Lerp(RGB(255, 123, 96), strength):Lerp(RGB(255, 190, 123), crest),
		RGB(163, 88, 109):Lerp(RGB(232, 68, 138), strength):Lerp(RGB(255, 147, 141), crest)
	)
end

local function tangentAt(point, direction)
	return CFrame.lookAlong(point, direction) * CFrame.Angles(0, math.pi / 2, 0)
end

local function rootExposure(progress)
	local t = math.clamp(progress / 0.30, 0, 1)
	return t * t * (3 - 2 * t)
end

local function addVessel(origin, points, width, opacity, flowStart, flowEnd, network, growing, rootStart)
	local nodes = {}
	local bodyOpacity = opacity * 1.18
	for index, point in points do
		local before = points[math.max(1, index - 1)]
		local after = points[math.min(#points, index + 1)]
		local node = Instance.new("Attachment")
		node.CFrame = tangentAt(point, after - before)
		node.Parent = origin
		nodes[index] = node
		network.nodes[#network.nodes + 1] = {
			attachment = node, rest = point,
			ripple = point.X * 0.011 + point.Y * 0.017,
			flex = math.clamp((math.abs(point.X) + math.abs(point.Y) - 95) / 540 + 0.2, 0, 1),
		}
	end

	for index = 1, #nodes - 1 do
		local t0 = (index - 1) / (#nodes - 1)
		local t1 = index / (#nodes - 1)
		local beam = Instance.new("Beam")
		beam.Name = if growing then "GrowingVein" else "StormVein"
		beam.Attachment0 = nodes[index]
		beam.Attachment1 = nodes[index + 1]
		beam.FaceCamera = true
		beam.Segments = 6
		local curve = (points[index + 1] - points[index]).Magnitude * 0.30
		beam.CurveSize0 = curve
		beam.CurveSize1 = curve
		local exposure0, exposure1 = rootExposure(rootStart + t0), rootExposure(rootStart + t1)
		beam.Width0 = width * (1 - 0.96 * t0 ^ 1.2) * math.lerp(0.38, 1, exposure0)
		beam.Width1 = width * (1 - 0.96 * t1 ^ 1.2) * math.lerp(0.38, 1, exposure1)
		beam.Color = palettes[0]
		beam.LightInfluence = 0.04
		beam.LightEmission = RESTING_EMISSION
		local fade0 = 1 - bodyOpacity * exposure0 * (1 - t0) ^ 0.64
		local fade1 = 1 - bodyOpacity * exposure1 * (1 - t1) ^ 0.64
		beam.Transparency = NumberSequence.new(fade0, fade1)
		local vessel = {
			beam = beam,
			flow = flowStart + (flowEnd - flowStart) * (t0 + t1) * 0.5,
			pulse = 0,
		}
		if growing then
			local tip = Instance.new("Attachment")
			tip.Parent = origin
			beam.Enabled = false
			vessel.first = math.lerp(flowStart, flowEnd, t0)
			vessel.last = math.lerp(flowStart, flowEnd, t1)
			vessel.startControl = nodes[index].Axis * curve
			vessel.endControl = nodes[index + 1].Axis * curve
			vessel.tip, vessel.endNode = tip, nodes[index + 1]
			vessel.curve, vessel.width1 = curve, beam.Width1
			vessel.fade0, vessel.fade1 = fade0, fade1
			vessel.length = 0
		end
		network.segments[#network.segments + 1] = vessel
		beam.Parent = origin
	end
end

local function makeNetwork(origin)
	-- The roots meet the eye's silhouette. The outer tips taper into the rear bank and the horizon.
	local roots = {
		{
			width = 11.5, opacity = 0.64,
			path = { Point(-213, 15, -47), Point(-297, 49, -63), Point(-382, 29, -89),
				Point(-465, 57, -108), Point(-563, 25, -134), Point(-663, 45, -156) },
			forks = { { 3, Point(-160, -81, -39) }, { 4, Point(-126, 76, -30) } },
		},
		{
			width = 12, opacity = 0.66,
			path = { Point(219, 9, -45), Point(298, -23, -60), Point(389, -6, -81),
				Point(470, -69, -104), Point(571, -60, -132), Point(680, -94, -154) },
			forks = { { 2, Point(153, -109, -39) }, { 4, Point(126, 73, -29) } },
		},
		{
			width = 9.5, opacity = 0.57,
			path = { Point(-130, 41, -55), Point(-175, 103, -73), Point(-270, 132, -91),
				Point(-303, 191, -118), Point(-405, 214, -141), Point(-459, 242, -161) },
			forks = { { 2, Point(-18, 105, -27) }, { 3, Point(-133, 32, -31) } },
		},
		{
			width = 10.5, opacity = 0.60,
			path = { Point(110, 42, -51), Point(151, 101, -70), Point(233, 122, -92),
				Point(272, 175, -114), Point(385, 154, -138), Point(485, 171, -165) },
			forks = { { 2, Point(16, 94, -32) }, { 4, Point(112, 73, -30) } },
		},
		{
			width = 9, opacity = 0.59,
			path = { Point(-134, -34, -51), Point(-172, -93, -69), Point(-245, -124, -90),
				Point(-284, -181, -111), Point(-370, -205, -138), Point(-448, -244, -158) },
			forks = { { 2, Point(-144, 4, -35) }, { 3, Point(-30, -103, -33) } },
		},
		{
			width = 9, opacity = 0.57,
			path = { Point(143, -31, -56), Point(192, -84, -71), Point(203, -138, -89),
				Point(297, -169, -117), Point(332, -228, -143), Point(409, -257, -158) },
			forks = { { 2, Point(113, 6, -31) }, { 4, Point(136, -44, -32) } },
		},
	}
	local vessels = { nodes = {}, segments = {} }
	local growth = { nodes = {}, segments = {} }
	local random = Random.new(517)
	for _, root in roots do
		addVessel(origin, root.path, root.width, root.opacity, 0, 1, vessels, false, 0)
		for _, fork in root.forks do
			local joint, delta = fork[1], fork[2]
			local start = root.path[joint]
			local ripple = Vector3.new(-delta.Y, delta.X, 0).Unit * random:NextNumber(-25, 25)
			local points = { start, start + delta * 0.35 + ripple, start + delta * 0.69 - ripple * 0.55, start + delta }
			local flowStart = (joint - 1) / (#root.path - 1)
			addVessel(origin, points, root.width * 0.42, root.opacity * 0.72,
				flowStart, flowStart + (1 - flowStart) * 0.79, vessels, false, flowStart)
		end
	end

	-- New veins split from the established roots at different heights.
	local sprouts = {
		{ 1, 2, 0.15, Point(-66, -18, 1), Point(-119, -80, -17), Point(-221, -102, -50), Point(-277, -158, -63) },
		{ 2, 1, 0.06, Point(46, 42, 6), Point(121, 52, -3), Point(164, 103, -27), Point(286, 130, -48) },
		{ 3, 1, 0.02, Point(-18, 48, 9), Point(22, 87, -3), Point(3, 145, -29), Point(33, 201, -59) },
		{ 4, 2, 0.22, Point(-23, 48, 10), Point(12, 111, -8), Point(0, 167, -36), Point(47, 211, -65) },
		{ 5, 1, 0.13, Point(-4, -48, 11), Point(39, -80, 0), Point(18, -143, -28), Point(62, -206, -63) },
		{ 6, 1, 0.04, Point(-45, -36, 8), Point(-28, -78, 3), Point(-78, -132, -19), Point(-62, -208, -53) },
		{ 2, 2, 0.22, Point(58, -13, 4), Point(92, -65, -9), Point(186, -80, -28), Point(229, -137, -47) },
	}
	for _, sprout in sprouts do
		local parentPath = roots[sprout[1]].path
		local start = parentPath[sprout[2]]
		local rootStart = (sprout[2] - 1) / (#parentPath - 1)
		local begin = sprout[3]
		local finish = begin + random:NextNumber(0.63, 0.76)
		local path = { start, start + sprout[4], start + sprout[5], start + sprout[6], start + sprout[7] }
		local width = random:NextNumber(5.1, 8.8)
		addVessel(origin, path, width, 0.78, begin, finish, growth, true, rootStart)
		for joint = 2, 3 do
			local forward = path[joint + 1] - path[joint]
			local side = Vector3.new(-forward.Y, forward.X, 0).Unit * (if joint == 2 then 1 else -1)
			local fork = forward.Unit * random:NextNumber(49, 85) + side * random:NextNumber(34, 75)
			local root = path[joint]
			local forkPath = { root, root + fork * 0.32 + side * 9, root + fork * 0.66 - side * 5, root + fork }
			local progress = (joint - 1) / (#path - 1)
			local split = math.lerp(begin, finish, progress)
			addVessel(origin, forkPath, width * 0.46, 0.63, split, split + 0.34, growth, true, rootStart + progress)
		end
	end
	return vessels, growth
end

local function setLight(vessel, step)
	if vessel.pulse ~= step then
		vessel.beam.Color = palettes[step]
		vessel.beam.LightEmission = math.lerp(RESTING_EMISSION, 0.86, step / PULSE_STEPS)
		vessel.pulse = step
	end
end

local function grow(vessel, length)
	local beam = vessel.beam
	beam.Enabled = length > 0
	if length == 1 then
		beam.Attachment1 = vessel.endNode
		beam.CurveSize0, beam.CurveSize1 = vessel.curve, vessel.curve
		beam.Width1 = vessel.width1
		beam.Transparency = NumberSequence.new(vessel.fade0, vessel.fade1)
	elseif length > 0 then
		-- Split the deformed cubic so the tip advances along the same curve as the rest of the vein.
		local first, last = beam.Attachment0.Position, vessel.endNode.Position
		local startControl, endControl = first + vessel.startControl, last - vessel.endControl
		local a = first:Lerp(startControl, length)
		local b = startControl:Lerp(endControl, length)
		local c = endControl:Lerp(last, length)
		local d, e = a:Lerp(b, length), b:Lerp(c, length)
		local tip = d:Lerp(e, length)
		vessel.tip.CFrame = tangentAt(tip, e - d)
		beam.Attachment1 = vessel.tip
		beam.CurveSize0, beam.CurveSize1 = (a - first).Magnitude, (tip - d).Magnitude
		beam.Width1 = math.lerp(beam.Width0, vessel.width1, length) * (0.23 + 0.77 * length ^ 3)
		beam.Transparency = NumberSequence.new(vessel.fade0, math.lerp(vessel.fade0, vessel.fade1, length))
	end
	vessel.length = length
end

local function flex(nodes, time, tension)
	-- A shared field keeps both sides of every fork together as the network flexes.
	for _, node in nodes do
		local wave = time * 1.95 - node.ripple
		local reach = node.flex * (9 + 17 * tension)
		local offset = Vector3.new(0.28 * math.sin(wave * 0.85),
			0.75 * math.sin(wave) + 0.25 * math.sin(time * 3.1 + node.ripple * 1.7),
			0.52 * math.cos(wave + 1.1))
		node.attachment.Position = node.rest + reach * offset
	end
end

return function(origin)
	local vessels, sprouts = makeNetwork(origin)
	local lastPulse, lastGrowth, wasClosing
	return function(pulse, growth, closing, time, tension)
		flex(vessels.nodes, time, tension)
		if growth > 0 then
			flex(sprouts.nodes, time, tension)
		end
		if pulse ~= lastPulse or closing ~= wasClosing then
			for _, vessel in vessels.segments do
				local strength = pulse * HELD_LIGHT
				if not closing then
					local arrival = 0.06 + 0.66 * vessel.flow
					local pass = (pulse - arrival) / 0.08
					strength = math.clamp(pass, 0, 1) * HELD_LIGHT
						+ math.max(0, 1 - math.abs(pass - 1)) * (PULSE_STEPS - HELD_LIGHT)
				end
				setLight(vessel, math.round(strength))
			end
			lastPulse, wasClosing = pulse, closing
		end
		if growth ~= lastGrowth then
			for _, vessel in sprouts.segments do
				local length = math.clamp((growth - vessel.first) / (vessel.last - vessel.first), 0, 1)
				if length ~= vessel.length then
					grow(vessel, length)
					local light = if closing then pulse * HELD_LIGHT else math.lerp(PULSE_STEPS, HELD_LIGHT, length)
					setLight(vessel, math.round(light))
				end
			end
			lastGrowth = growth
		end
	end
end
