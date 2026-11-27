local RGB = Color3.fromRGB

local function point(parent, position)
	local attachment = Instance.new("Attachment")
	attachment.Position = position
	attachment.Parent = parent
	return attachment
end

local function makeBeam(name, first, last, color, width0, width1)
	local beam = Instance.new("Beam")
	beam.Name = name
	beam.Attachment0, beam.Attachment1 = first, last
	beam.FaceCamera = true
	beam.Width0, beam.Width1 = width0, width1
	beam.Color = color
	beam.LightEmission = 0.57
	beam.LightInfluence = 0
	beam.Enabled = false
	beam.Parent = first.Parent
	return beam
end

local function makeRipples(origin)
	local color = ColorSequence.new(RGB(209, 209, 242), RGB(159, 119, 190))
	-- Gaps and unequal lengths keep these wave fronts from forming rings.
	local arcs = {
		{ 0.22, 0.56, 0.04 }, { 0.64, 0.91, 0.07 }, { 1.65, 2.12, 0.21 },
		{ 2.19, 2.42, 0.25 }, { 3.25, 3.49, 0.16 }, { 3.98, 4.45, 0.40 },
		{ 4.55, 4.72, 0.43 }, { 5.20, 5.55, 0.20 },
	}
	for _, arc in arcs do
		arc.first = point(origin, Vector3.zero)
		arc.last = point(origin, Vector3.zero)
		arc.beam = makeBeam("SkyRipple", arc.first, arc.last, color, 4.1, 1.15)
		arc.beam.Segments = 9
	end

	local function arcPoint(attachment, angle, spread, depth)
		local x, y = math.cos(angle), math.sin(angle)
		local position = Vector3.new(x * spread.X, y * spread.Y, depth)
		local tangent = Vector3.new(-y * spread.X, x * spread.Y, 0)
		attachment.CFrame = CFrame.lookAlong(position, tangent) * CFrame.Angles(0, math.pi / 2, 0)
	end

	return function(time, activity, growth)
		for _, arc in arcs do
			local cycle = (time * 0.41 - arc[3]) % 1
			local travel = cycle / 0.65
			local active = activity > 0.04 and travel < 1
			arc.beam.Enabled = active
			if active then
				local expansion = 1 + 0.46 * travel + 0.10 * growth
				local spread = Vector2.new(350, 134) * expansion
				local startAngle, endAngle = arc[1] + 0.09 * travel, arc[2] + 0.09 * travel
				local depth = -68 - travel * 42
				arcPoint(arc.first, startAngle, spread, depth)
				arcPoint(arc.last, endAngle, spread, depth)
				local curve = (arc.last.Position - arc.first.Position).Magnitude / 3
				arc.beam.CurveSize0, arc.beam.CurveSize1 = curve, curve
				local strength = activity * math.sin(math.pi * travel) ^ 1.45
				arc.beam.Transparency = NumberSequence.new(1 - 0.69 * strength, 1 - 0.32 * strength)
			end
		end
	end
end

local function makeFragments(origin)
	local random = Random.new(1946)
	local fragments = {}
	local edgeColor = ColorSequence.new(RGB(226, 168, 178), RGB(129, 119, 179))
	for index = 1, 12 do
		local part = Instance.new("WedgePart")
		part.Name = "SkyFragment"
		part.Size = Vector3.new(random:NextNumber(5, 11), random:NextNumber(9, 22), random:NextNumber(3, 7))
		part.Color = RGB(42, 23, 50)
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Transparency = 1
		part.CFrame = origin.CFrame
		part.Parent = origin

		local a = point(part, part.Size * Vector3.new(-0.47, -0.46, 0.50))
		local b = point(part, part.Size * Vector3.new(-0.47, 0.48, 0.50))
		local edge = makeBeam("FragmentEdge", a, b, edgeColor, 1.8, 0.55)
		fragments[index] = {
			part = part, edge = edge,
			angle = index * math.pi / 6 + random:NextNumber(-0.18, 0.18),
			phase = random:NextNumber(0, 2 * math.pi),
			reach = random:NextNumber(0.89, 1.32),
			speed = random:NextNumber(0.60, 1.32),
		}
	end

	return function(time, activity, growth, tension)
		local visible = activity > 0.04
		for _, fragment in fragments do
			fragment.part.Transparency = 1 - activity * 0.91
			fragment.edge.Enabled = visible
			if visible then
				local wave = time * fragment.speed + fragment.phase
				local angle = fragment.angle + (0.12 + 0.20 * tension) * math.sin(wave)
				local reach = fragment.reach + 0.17 * growth + 0.08 * math.sin(wave * 1.47)
				local position = Vector3.new(391 * math.cos(angle) * reach,
					152 * math.sin(angle) * reach, -41 + 16 * math.cos(wave * 1.13))
				fragment.part.CFrame = origin.CFrame * CFrame.new(position)
					* CFrame.Angles(wave * 1.15, wave * 0.77, angle + 0.42 * math.sin(wave))
				local glint = activity * (0.32 + 0.53 * math.cos(wave) ^ 4)
				fragment.edge.Transparency = NumberSequence.new(1 - glint, 1 - 0.36 * glint)
			end
		end
	end
end

return function(origin)
	local ripples = makeRipples(origin)
	local fragments = makeFragments(origin)
	return function(activity, growth, time, tension)
		ripples(time, activity, growth)
		fragments(time, activity, growth, tension)
	end
end
