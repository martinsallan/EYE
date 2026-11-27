local makeVeins = require(script.Parent.SkyEyeVeins)
local makeAnomalies = require(script.Parent.SkyEyeAnomalies)

local RGB = Color3.fromRGB

local function anchor(parent, name, frame)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.one
	part.CFrame = frame
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = parent
	return part
end

local function makeBolt(part)
	local segments = {}
	local function point()
		local attachment = Instance.new("Attachment")
		attachment.Parent = part
		return attachment
	end
	local path = { point() }
	local function append(points, first, count, width, strength)
		for index = 1, count do
			local last = point()
			points[#points + 1] = last
			local beam = Instance.new("Beam")
			beam.Name = "DistantLightning"
			beam.Attachment0 = first
			beam.Attachment1 = last
			beam.FaceCamera = true
			beam.Segments = 1
			beam.Width0 = width * (1 - (index - 1) / count * 0.84)
			beam.Width1 = width * (1 - index / count * 0.84)
			beam.LightEmission = 0.62
			beam.LightInfluence = 0
			beam.Color = ColorSequence.new(RGB(251, 214, 241), RGB(179, 134, 211))
			beam.Enabled = false
			beam.Parent = part
			segments[#segments + 1] = {
				beam = beam,
				first = strength * (1 - (index - 1) / count * 0.66),
				last = strength * (1 - index / count * 0.66),
			}
			first = last
		end
	end
	append(path, path[1], 9, 6.2, 0.96)
	local outer, inner, tip = {}, {}, {}
	append(outer, path[3], 5, 3.3, 0.79)
	append(inner, path[5], 4, 2.15, 0.64)
	append(tip, path[7], 3, 1.6, 0.55)

	local random = Random.new()
	local function trace(points, start, delta, scatter, firstIndex)
		local divisions = #points - firstIndex + 1
		for index = firstIndex, #points do
			local t = (index - firstIndex + 1) / divisions
			local turn = random:NextNumber(-scatter, scatter)
			points[index].Position = start + delta * t + Vector3.new(turn,
				random:NextNumber(-scatter * 0.26, scatter * 0.26), turn * 0.2)
		end
	end
	local function strike(side)
		local start = Vector3.new(side * random:NextNumber(302, 444), random:NextNumber(170, 237),
			random:NextNumber(-61, -26))
		path[1].Position = start
		trace(path, start, Vector3.new(side * random:NextNumber(-50, 116), -random:NextNumber(155, 240), 14), 25, 2)
		trace(outer, path[3].Position, Vector3.new(side * random:NextNumber(61, 121), -71, 11), 19, 1)
		trace(inner, path[5].Position, Vector3.new(-side * random:NextNumber(39, 87), -62, 6), 16, 1)
		trace(tip, path[7].Position, Vector3.new(side * random:NextNumber(27, 57), -49, 8), 15, 1)
	end
	local function draw(intensity)
		for _, segment in segments do
			local beam = segment.beam
			if intensity > 0 then
				beam.Transparency = NumberSequence.new(1 - intensity * segment.first, 1 - intensity * segment.last)
				beam.Enabled = true
			else
				beam.Enabled = false
			end
		end
	end
	return strike, draw
end

local function makeVeinMotion(origin, lidBounds)
	local divisions = 12
	local nodes, veins = {}, {}
	for _, child in origin:GetChildren() do
		if child:IsA("Attachment") then
			local rest = child.Position
			nodes[child] = {
				rest = rest,
				phase = rest.X * 0.014 + rest.Y * 0.008,
				reach = math.clamp((math.abs(rest.X) + math.abs(rest.Y) - 95) / 520, 0.16, 1),
			}
		elseif child:IsA("Beam") then
			local fade = child.Transparency
			local keys = fade.Keypoints
			local samples = {}
			local keyIndex = 1
			for index = 0, divisions do
				local t = index / divisions
				while t > keys[keyIndex + 1].Time do
					keyIndex += 1
				end
				local first, last = keys[keyIndex], keys[keyIndex + 1]
				local progress = (t - first.Time) / (last.Time - first.Time)
				samples[index + 1] = {
					time = t,
					opacity = 1 - math.lerp(first.Value, last.Value, progress),
				}
			end
			veins[#veins + 1] = { beam = child, fade = fade, segments = child.Segments, samples = samples,
				width0 = child.Width0, width1 = child.Width1 }
		end
	end

	return function(camera, visible, time, tension)
		-- The same spatial wave drives coincident nodes on both sides of each fork.
		for attachment, node in nodes do
			local wave = time * 1.92 - node.phase
			local ripple = time * 3.37 + node.phase * 1.56
			local amplitude = (15 + 17 * tension) * node.reach
			attachment.Position = node.rest + amplitude * Vector3.new(0.31 * math.sin(ripple),
				0.76 * math.sin(wave) + 0.24 * math.sin(ripple), 0.48 * math.cos(wave + 0.8))
			node.swell = 1 + 0.14 * node.reach * math.sin(wave - 0.52)
		end

		for _, vein in veins do
			local beam = vein.beam
			local first, last = beam.Attachment0, beam.Attachment1
			beam.Width0 = vein.width0 * nodes[first].swell
			beam.Width1 = vein.width1 * nodes[last].swell
			-- Re-evaluate the painted aperture against the deformed curve.
			local covered = false
			if visible then
				local a, d = first.Position, last.Position
				local b, c = a + first.Axis * beam.CurveSize0, d - last.Axis * beam.CurveSize1
				for _, sample in vein.samples do
					local t = sample.time
					local left, middle, right = a:Lerp(b, t), b:Lerp(c, t), c:Lerp(d, t)
					local p = left:Lerp(middle, t):Lerp(middle:Lerp(right, t), t)
					local top, bottom = lidBounds(camera, p.X, p.Z)
					local gap = math.max(p.Y - top, bottom - p.Y) - math.lerp(beam.Width0, beam.Width1, t) * 0.5
					sample.reveal = if top > bottom then math.clamp((gap - 1.5) / 5, 0, 1) else 1
					covered = covered or sample.reveal < 1
				end
			end
			if covered then
				local keys = table.create(#vein.samples)
				for index, sample in vein.samples do
					keys[index] = NumberSequenceKeypoint.new(sample.time, 1 - sample.opacity * sample.reveal)
				end
				beam.Segments = divisions
				beam.Transparency = NumberSequence.new(keys)
			elseif vein.covered then
				beam.Segments = vein.segments
				beam.Transparency = vein.fade
			end
			vein.covered = covered
		end
	end
end

return function(model, frame, lidBounds)
	local storm = Instance.new("Folder")
	storm.Name = "Storm"
	storm.Parent = model

	local veinsOrigin = anchor(storm, "VeinsOrigin", frame)
	local updateVeins = makeVeins(veinsOrigin)
	local moveVeins = makeVeinMotion(veinsOrigin, lidBounds)
	local strike, drawBolt = makeBolt(anchor(storm, "LightningOrigin", frame))
	local updateAnomalies = makeAnomalies(anchor(storm, "AnomalyOrigin", frame))
	local random = Random.new()
	local previousPhase, nextStrike
	local strikeStarted, duration

	return function(now, phase, resetting, pulse, growth, opening, time, tension, camera)
		local agitated = phase == "Despertando" or phase == "Acordado"
		updateVeins(now, agitated and not resetting)
		moveVeins(camera, opening > 0.025, time, tension)
		updateAnomalies(pulse, growth, time, tension)
		if resetting then
			if strikeStarted then
				drawBolt(0)
				strikeStarted = nil
			end
			previousPhase = nil
			return
		end

		if phase ~= previousPhase or not nextStrike then
			nextStrike = now + (if agitated then random:NextNumber(0.35, 1.1) else random:NextNumber(9, 16))
			previousPhase = phase
		end
		if now >= nextStrike then
			strike(if random:NextNumber() < 0.5 then -1 else 1)
			strikeStarted, duration = now, random:NextNumber(0.27, 0.44)
			nextStrike = now + (if agitated then random:NextNumber(2.4, 4.6) else random:NextNumber(11, 19))
		end
		if strikeStarted then
			local elapsed = now - strikeStarted
			local attack = math.min(elapsed / 0.05, 1)
			local decay = math.clamp((duration - elapsed) / (duration - 0.05), 0, 1)
			drawBolt(attack * decay ^ 1.6)
			if elapsed >= duration then
				strikeStarted = nil
			end
		end
	end
end
