local palette = require(script.Parent.SkyEyePalette)
local Point = Vector3.new
local VEIN_COLOR = ColorSequence.new(palette.Scarlet, palette.LowerShade)
local SPROUT_COLOR = ColorSequence.new(palette.Fire, palette.Crimson)
local SLEEP_ROOT = palette.LowerCopper:Lerp(palette.Ember, 0.42)
local REST_LENGTH = 0.60
local WIDTH_SCALE = 1.30
local REST_WIDTH = 0.44
local CLIP_STEPS = 12

local function taperedOpacity(opacity, progress)
	if progress == 1 then
		return 0
	end
	return math.min(1, opacity * 1.52) * (1 - progress) ^ 0.60
end

local function opacityAt(keys, t)
	for index = 2, #keys do
		local last = keys[index]
		if t <= last.Time then
			local first = keys[index - 1]
			return 1 - math.lerp(first.Value, last.Value, (t - first.Time) / (last.Time - first.Time))
		end
	end
	return 1 - keys[#keys].Value
end

local function tangentAt(position, direction)
	return CFrame.lookAlong(position, direction) * CFrame.Angles(0, math.pi / 2, 0)
end

local function addVessel(origin, network, root, points, width, opacity, flowStart, flowEnd, growth)
	width *= WIDTH_SCALE
	local nodes = {}
	local tip
	if growth then
		tip = Instance.new("Attachment")
		tip.Parent = origin
	end
	for index, point in points do
		local before = points[math.max(1, index - 1)]
		local after = points[math.min(#points, index + 1)]
		local attachment = Instance.new("Attachment")
		attachment.CFrame = tangentAt(point, after - before)
		attachment.Parent = origin
		local node = {
			attachment = attachment,
			root = root,
			offset = point - root.path[1],
			axis = attachment.Axis,
			flow = math.lerp(flowStart, flowEnd, (index - 1) / (#points - 1)),
		}
		nodes[index] = node
		table.insert(network.nodes, node)
	end

	for index = 1, #nodes - 1 do
		local t0 = (index - 1) / (#nodes - 1)
		local t1 = index / (#nodes - 1)
		local first, last = nodes[index], nodes[index + 1]
		local beam = Instance.new("Beam")
		beam.Name = if growth then "GrowingVein" else "StormVein"
		beam.Attachment0, beam.Attachment1 = first.attachment, last.attachment
		beam.Enabled = growth == nil
		beam.FaceCamera = true
		beam.Segments = 5
		local curve = (points[index + 1] - points[index]).Magnitude * 0.14
		beam.CurveSize0 = curve
		beam.CurveSize1 = curve
		beam.Width0 = width * (1 - 0.96 * t0 ^ 1.2)
		beam.Width1 = width * (1 - 0.96 * t1 ^ 1.2)
		beam.Color = if growth then SPROUT_COLOR else VEIN_COLOR
		beam.LightEmission = 0.14
		beam.LightInfluence = 0
		local opacity0 = taperedOpacity(opacity, t0)
		local opacity1 = taperedOpacity(opacity, t1)
		beam.Transparency = NumberSequence.new(1 - opacity0, 1 - opacity1)
		beam.Parent = origin
		local fade, baseSegments = beam.Transparency, beam.Segments
		local keys = fade.Keypoints
		local samples = table.create(CLIP_STEPS + 1)
		for sample = 0, CLIP_STEPS do
			samples[sample + 1] = opacityAt(keys, sample / CLIP_STEPS)
		end
		local vessel = {
			beam = beam, first = first, last = last, tip = tip, curve = curve,
			width0 = beam.Width0, width1 = beam.Width1,
			fade = fade, keys = keys, samples = samples, baseSegments = baseSegments,
		}
		if growth then
			vessel.begins = math.lerp(growth.first, growth.last, t0)
			vessel.ends = math.lerp(growth.first, growth.last, t1)
		end
		table.insert(network.vessels, vessel)
	end
end

local function makeNetwork(origin, makeRipple)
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
	local base = { nodes = {}, vessels = {} }
	local sprouts = { nodes = {}, vessels = {} }
	local random = Random.new(517)
	for _, root in roots do
		root.ripple = makeRipple(root.path[1])
		root.direction = Point(0.19 * math.sign(root.path[1].X), 1, 0.32)
		addVessel(origin, base, root, root.path, root.width, root.opacity, 0, 1)
		for _, fork in root.forks do
			local joint, delta = fork[1], fork[2]
			local start = root.path[joint]
			local bend = Vector3.new(-delta.Y, delta.X, 0).Unit * random:NextNumber(-25, 25)
			local points = { start, start + delta * 0.35 + bend, start + delta * 0.69 - bend * 0.55, start + delta }
			local flowStart = (joint - 1) / (#root.path - 1)
			addVessel(origin, base, root, points, root.width * 0.42, root.opacity * 0.72,
				flowStart, flowStart + (1 - flowStart) * 0.79)
		end
	end

	-- The shoots branch from the established network during the final opening.
	local shoots = {
		{ 1, 2, 0.15, Point(-66, -18, 1), Point(-119, -80, -17), Point(-221, -102, -50), Point(-277, -158, -63) },
		{ 2, 1, 0.06, Point(46, 42, 6), Point(121, 52, -3), Point(164, 103, -27), Point(286, 130, -48) },
		{ 3, 1, 0.02, Point(-18, 48, 9), Point(22, 87, -3), Point(3, 145, -29), Point(33, 201, -59) },
		{ 4, 2, 0.22, Point(-23, 48, 10), Point(12, 111, -8), Point(0, 167, -36), Point(47, 211, -65) },
		{ 5, 1, 0.13, Point(-4, -48, 11), Point(39, -80, 0), Point(18, -143, -28), Point(62, -206, -63) },
		{ 6, 1, 0.04, Point(-45, -36, 8), Point(-28, -78, 3), Point(-78, -132, -19), Point(-62, -208, -53) },
		{ 2, 2, 0.22, Point(58, -13, 4), Point(92, -65, -9), Point(186, -80, -28), Point(229, -137, -47) },
	}
	for _, shoot in shoots do
		local rootIndex, rootJoint, begin = shoot[1], shoot[2], shoot[3]
		local root = roots[rootIndex]
		local parentPath = root.path
		local start = parentPath[rootJoint]
		local flowStart = (rootJoint - 1) / (#parentPath - 1)
		local finish = begin + random:NextNumber(0.63, 0.76)
		local path = { start, start + shoot[4], start + shoot[5], start + shoot[6], start + shoot[7] }
		local width = random:NextNumber(5.1, 8.8)
		addVessel(origin, sprouts, root, path, width, 0.78, flowStart, 1, {first = begin, last = finish})
		for joint = 2, 3 do
			local forward = path[joint + 1] - path[joint]
			local side = Vector3.new(-forward.Y, forward.X, 0).Unit * (if joint == 2 then 1 else -1)
			local fork = forward.Unit * random:NextNumber(49, 85) + side * random:NextNumber(34, 75)
			local splitPoint = path[joint]
			local forkPath = { splitPoint, splitPoint + fork * 0.32 + side * 9,
				splitPoint + fork * 0.66 - side * 5, splitPoint + fork }
			local progress = (joint - 1) / (#path - 1)
			local split = math.lerp(begin, finish, progress)
			addVessel(origin, sprouts, root, forkPath, width * 0.46, 0.63, math.lerp(flowStart, 1, progress), 1,
				{first = split, last = split + 0.34})
		end
	end
	return roots, base, sprouts
end

local function moveRoots(roots, camera, lids, opening)
	for _, root in roots do
		root.bend = root.ripple(0)
		local p = root.path[1] + root.direction * root.bend
		local seam, glow = lids.seam(camera, p)
		root.position = Point(p.X, math.lerp(seam, p.Y, opening), p.Z)
		root.glow = glow
	end
end

local function moveNodes(nodes, scale)
	for _, node in nodes do
		-- Every fork scales around its parent lid contact, including the late shoots.
		local root = node.root
		local bend = root.ripple(node.flow * 0.85) * (1 - 0.45 * node.flow)
		node.position = root.position + node.offset * scale + root.direction * (bend - root.bend)
		node.attachment.Position = node.position
		node.glow = root.glow * (1 - node.flow) ^ 2
		node.swell = 1 + math.clamp(0.012 * bend, -0.14, 0.14) + 0.68 * node.glow
	end
end

local function drawFade(vessel, length, reveals, covered)
	local beam = vessel.beam
	if covered or length < 1 then
		local keys = table.create(CLIP_STEPS + 1)
		for sample = 0, CLIP_STEPS do
			local t = sample / CLIP_STEPS
			local opacity = if length == 1 then vessel.samples[sample + 1] else opacityAt(vessel.keys, t * length)
			local reveal = if covered then reveals[sample + 1] else 1
			keys[sample + 1] = NumberSequenceKeypoint.new(t, 1 - opacity * reveal)
		end
		if not vessel.remapped then
			beam.Segments = CLIP_STEPS
		end
		beam.Transparency = NumberSequence.new(keys)
	elseif vessel.remapped then
		beam.Segments = vessel.baseSegments
		beam.Transparency = vessel.fade
	end
	vessel.remapped = covered or length < 1
end

local function drawVessel(vessel, length, camera, strength, scale, lids, reveals)
	local beam, first, last = vessel.beam, vessel.first, vessel.last
	local curve = vessel.curve * scale
	local a, d = first.position, last.position
	local b, c = a + first.axis * curve, d - last.axis * curve
	local width0, width1 = vessel.width0 * first.swell * strength, vessel.width1 * last.swell * strength
	if length < 1 then
		-- Subdivide the moving cubic so the growing tip stays on the drawn curve.
		local ab, bc, cd = a:Lerp(b, length), b:Lerp(c, length), c:Lerp(d, length)
		local abc, bcd = ab:Lerp(bc, length), bc:Lerp(cd, length)
		b, c, d = ab, abc, abc:Lerp(bcd, length)
		local tangent = d - c
		vessel.tip.CFrame = tangentAt(d, if tangent.Magnitude > 0.00001 then tangent else first.axis)
		beam.Attachment1 = vessel.tip
		beam.CurveSize0, beam.CurveSize1 = (b - a).Magnitude, tangent.Magnitude
		width1 = math.lerp(width0, width1, length) * (0.23 + 0.77 * length ^ 3)
	elseif vessel.partial or vessel.scale ~= scale then
		beam.Attachment1 = last.attachment
		beam.CurveSize0, beam.CurveSize1 = curve, curve
	end
	vessel.scale = scale
	vessel.partial = length < 1
	beam.Width0, beam.Width1 = width0, width1
	local glow = (first.glow + last.glow) * 0.5
	if vessel.glow ~= glow then
		beam.Brightness = 1 + 3.5 * glow
		beam.LightEmission = 0.14 + 0.32 * glow
		vessel.glow = glow
	end

	local covered = false
	if strength > REST_WIDTH and lids.overlaps(camera, a, b, c, d) then
		for sample = 0, CLIP_STEPS do
			local t = sample / CLIP_STEPS
			local left, middle, right = a:Lerp(b, t), b:Lerp(c, t), c:Lerp(d, t)
			local p = left:Lerp(middle, t):Lerp(middle:Lerp(right, t), t)
			local top, bottom = lids.bounds(camera, p.X, p.Z)
			local gap = math.max(p.Y - top, bottom - p.Y)
			local reveal = if top > bottom then math.clamp((gap + 1) / 3, 0, 1) else 1
			reveals[sample + 1] = reveal
			covered = covered or reveal < 1
		end
	end
	drawFade(vessel, length, reveals, covered)
end

return function(origin, lids)
	local roots, base, sprouts = makeNetwork(origin, lids.ripple)
	local reveals = table.create(CLIP_STEPS + 1)
	local hadGrowth, lastTint = false, nil
	return function(growth, camera, opening)
		local strength = math.lerp(REST_WIDTH, 1, opening ^ 0.65)
		local scale = math.lerp(REST_LENGTH, 1, opening)
		local tint = math.round(math.min(1, opening / 0.7) * 16)
		if tint ~= lastTint then
			local t = tint / 16
			local color = ColorSequence.new(SLEEP_ROOT:Lerp(palette.Scarlet, t),
				palette.Copper:Lerp(palette.LowerShade, t))
			for _, vessel in base.vessels do
				vessel.beam.Color = color
			end
			lastTint = tint
		end
		moveRoots(roots, camera, lids, opening)
		moveNodes(base.nodes, scale)
		for _, vessel in base.vessels do
			drawVessel(vessel, 1, camera, strength, scale, lids, reveals)
		end
		if growth > 0 and opening > 0 then
			moveNodes(sprouts.nodes, scale)
			for _, vessel in sprouts.vessels do
				local drawn = growth > vessel.begins
				if drawn then
					local length = math.min(1, (growth - vessel.begins) / (vessel.ends - vessel.begins))
					drawVessel(vessel, length, camera, strength, scale, lids, reveals)
				end
				if vessel.beam.Enabled ~= drawn then
					vessel.beam.Enabled = drawn
				end
			end
		elseif hadGrowth then
			for _, vessel in sprouts.vessels do
				vessel.beam.Enabled = false
			end
		end
		hadGrowth = growth > 0
	end
end
