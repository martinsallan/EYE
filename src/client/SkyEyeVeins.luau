local RGB = Color3.fromRGB
local Point = Vector3.new
local PULSE_DURATION = 1.55
local PULSE_STEPS = 8
local ROOT_FADE_END = 0.30
local TRANSPARENCY_SCALE = 0.80
local palettes = {}

for step = 0, PULSE_STEPS do
	local strength = step / PULSE_STEPS
	palettes[step] = ColorSequence.new(
		RGB(96, 46, 79):Lerp(RGB(227, 110, 123), strength),
		RGB(105, 56, 94):Lerp(RGB(184, 69, 112), strength)
	)
end

local function taperedOpacity(opacity, progress)
	if progress == 1 then
		return 0
	end
	local tapered = opacity * (1 - progress) ^ 0.64
	return 1 - (1 - tapered) * TRANSPARENCY_SCALE
end

local function addVessel(origin, points, width, opacity, flowStart, flowEnd, group)
	local nodes = {}
	for index, point in points do
		local before = points[math.max(1, index - 1)]
		local after = points[math.min(#points, index + 1)]
		local node = Instance.new("Attachment")
		node.CFrame = CFrame.lookAlong(point, after - before) * CFrame.Angles(0, math.pi / 2, 0)
		node.Parent = origin
		nodes[index] = node
		group.flows[node] = math.lerp(flowStart, flowEnd, (index - 1) / (#points - 1))
	end

	for index = 1, #nodes - 1 do
		local t0 = (index - 1) / (#nodes - 1)
		local t1 = index / (#nodes - 1)
		local flow0, flow1 = group.flows[nodes[index]], group.flows[nodes[index + 1]]
		local beam = Instance.new("Beam")
		beam.Name = "StormVein"
		beam.Attachment0 = nodes[index]
		beam.Attachment1 = nodes[index + 1]
		beam.FaceCamera = true
		beam.Segments = 5
		local curve = (points[index + 1] - points[index]).Magnitude * 0.30
		beam.CurveSize0 = curve
		beam.CurveSize1 = curve
		beam.Width0 = width * (1 - 0.96 * t0 ^ 1.2)
		beam.Width1 = width * (1 - 0.96 * t1 ^ 1.2)
		beam.Color = palettes[0]
		beam.LightInfluence = 0.12
		local opacity0 = taperedOpacity(opacity, t0)
		local opacity1 = taperedOpacity(opacity, t1)
		if flow0 < ROOT_FADE_END then
			local keys = {}
			for sample = 0, 4 do
				local t = sample / 4
				local root = math.min(math.lerp(flow0, flow1, t) / ROOT_FADE_END, 1)
				local reveal = root * root * (3 - 2 * root)
				keys[sample + 1] = NumberSequenceKeypoint.new(t, 1 - math.lerp(opacity0, opacity1, t) * reveal)
			end
			beam.Segments = 8
			beam.Transparency = NumberSequence.new(keys)
		else
			beam.Transparency = NumberSequence.new(1 - opacity0, 1 - opacity1)
		end
		beam.Parent = origin
		group.vessels[#group.vessels + 1] = {
			beam = beam,
			flow = (flow0 + flow1) * 0.5,
			pulse = 0,
		}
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
	local groups = {}
	local random = Random.new(517)
	for index, root in roots do
		local group = { root = root.path[1], flows = {}, vessels = {} }
		groups[index] = group
		addVessel(origin, root.path, root.width, root.opacity, 0, 1, group)
		for _, fork in root.forks do
			local joint, delta = fork[1], fork[2]
			local start = root.path[joint]
			local ripple = Vector3.new(-delta.Y, delta.X, 0).Unit * random:NextNumber(-25, 25)
			local points = { start, start + delta * 0.35 + ripple, start + delta * 0.69 - ripple * 0.55, start + delta }
			local flowStart = (joint - 1) / (#root.path - 1)
			addVessel(origin, points, root.width * 0.42, root.opacity * 0.72,
				flowStart, flowStart + (1 - flowStart) * 0.79, group)
		end
	end
	return groups
end

local function drawPulse(group, front)
	for _, vessel in group.vessels do
		local strength = math.max(0, 1 - math.abs(front - vessel.flow) / 0.28)
		local step = math.round(strength * strength * PULSE_STEPS)
		if vessel.pulse ~= step then
			vessel.beam.Color = palettes[step]
			vessel.beam.LightEmission = 0.45 * step / PULSE_STEPS
			vessel.pulse = step
		end
	end
end

return function(origin)
	local groups = makeNetwork(origin)
	local random = Random.new()
	local active, startedAt, nextPulse
	local function updatePulse(now, agitated)
		if not agitated then
			if active then
				drawPulse(active, -1)
				active = nil
			end
			nextPulse = nil
			return
		end
		if not nextPulse then
			nextPulse = now + random:NextNumber(0.55, 1.45)
		end
		if active then
			local progress = (now - startedAt) / PULSE_DURATION
			drawPulse(active, -0.26 + progress * 1.55)
			if progress >= 1 then
				active = nil
			end
		end
		if now >= nextPulse then
			active = groups[random:NextInteger(1, #groups)]
			startedAt = now
			nextPulse = now + random:NextNumber(2.1, 4.2)
		end
	end
	return updatePulse, groups
end
