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
			wave = random:NextNumber(0, 2 * math.pi),
			reach = random:NextNumber(0.89, 1.32),
			speed = random:NextNumber(0.60, 1.32),
			resting = index % 3 == 1,
		}
	end

	local lastTime
	return function(activity, growth, time, tension)
		local dt = math.max(0, time - (lastTime or time))
		lastTime = time
		for _, fragment in fragments do
			local strength = if fragment.resting then math.lerp(0.53, 1, activity) else activity
			local visible = strength > 0.04
			local wave = fragment.wave + dt * fragment.speed * math.lerp(0.36, 1, activity)
			fragment.wave = wave
			fragment.part.Transparency = if visible then 1 - strength * 0.91 else 1
			fragment.edge.Enabled = visible
			if visible then
				local angle = fragment.angle + (0.12 + 0.20 * tension) * math.sin(wave)
				local reach = fragment.reach + 0.17 * growth + 0.08 * math.sin(wave * 1.47)
				local position = Vector3.new(391 * math.cos(angle) * reach,
					152 * math.sin(angle) * reach, -41 + 16 * math.cos(wave * 1.13))
				fragment.part.CFrame = origin.CFrame * CFrame.new(position)
					* CFrame.Angles(wave * 1.15, wave * 0.77, angle + 0.42 * math.sin(wave))
				local glint = strength * (0.32 + 0.53 * math.cos(wave) ^ 4)
				fragment.edge.Transparency = NumberSequence.new(1 - glint, 1 - 0.36 * glint)
			end
		end
	end
end

return makeFragments
