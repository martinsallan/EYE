local RGB = Color3.fromRGB
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local BILLOW = "rbxasset://textures/particles/explosion01_smoke_main.dds"
local CLOUD_LIGHT = 0.04

local function anchor(parent, name, frame, size)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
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

local function makeCloud(parent, frame, side, bank)
	local layer = anchor(parent, bank.name, frame * CFrame.new(bank.x * side, bank.y, bank.z)
		* CFrame.Angles(0, -side * math.pi / 2, 0), Vector3.new(18, bank.height, bank.span))
	local cloud = Instance.new("ParticleEmitter")
	cloud.Texture = if bank.billowing then BILLOW else SMOKE
	cloud.Shape = Enum.ParticleEmitterShape.Box
	cloud.EmissionDirection = Enum.NormalId.Front
	cloud.SpreadAngle = Vector2.new(12, 9)
	cloud.Speed = NumberRange.new(0.9, 2.6)
	cloud.Lifetime = NumberRange.new(13, 19)
	cloud.Rate = 0.30
	cloud.LockedToPart = true
	cloud.LightInfluence = 0.15
	cloud.LightEmission = CLOUD_LIGHT
	cloud.Rotation = NumberRange.new(-16, 16)
	cloud.RotSpeed = NumberRange.new(-0.9, 0.9)
	cloud.Squash = NumberSequence.new(bank.squash)
	cloud.Color = if bank.billowing then ColorSequence.new(RGB(97, 72, 105), RGB(76, 58, 90))
		else ColorSequence.new(RGB(86, 62, 94), RGB(112, 80, 108))
	cloud.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, bank.size * 0.84, bank.size * 0.12),
		NumberSequenceKeypoint.new(0.55, bank.size, bank.size * 0.13),
		NumberSequenceKeypoint.new(1, bank.size * 1.23),
	})
	cloud.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.09, 1 - bank.opacity * 0.65),
		NumberSequenceKeypoint.new(0.27, 1 - bank.opacity),
		NumberSequenceKeypoint.new(0.64, 1 - bank.opacity * 0.72),
		NumberSequenceKeypoint.new(1, 1),
	})
	cloud.Parent = layer
	return cloud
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
			beam.LightEmission = 0.28
			beam.LightInfluence = 0
			beam.Color = ColorSequence.new(RGB(203, 160, 209), RGB(135, 108, 177))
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
	append(path, path[1], 7, 3.2, 0.88)
	local outer, inner = {}, {}
	append(outer, path[3], 4, 1.5, 0.61)
	append(inner, path[5], 3, 0.95, 0.47)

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
		local start = Vector3.new(side * random:NextNumber(265, 373), random:NextNumber(112, 169),
			random:NextNumber(-61, -26))
		path[1].Position = start
		trace(path, start, Vector3.new(side * random:NextNumber(-39, 83), -random:NextNumber(95, 164), 14), 22, 2)
		trace(outer, path[3].Position, Vector3.new(side * random:NextNumber(47, 94), -51, 11), 16, 1)
		trace(inner, path[5].Position, Vector3.new(-side * random:NextNumber(29, 61), -41, 6), 13, 1)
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

return function(model, frame)
	local storm = Instance.new("Folder")
	storm.Name = "Storm"
	storm.Parent = model
	local banks = {
		{ name = "OuterCloud", x = 351, y = 84, z = -51, span = 90, height = 25,
			size = 189, squash = -0.6, opacity = 0.40, billowing = true },
		{ name = "UpperCloud", x = 234, y = 100, z = -34, span = 121, height = 28,
			size = 160, squash = -0.55, opacity = 0.33, billowing = true },
		{ name = "CornerVeil", x = 275, y = 6, z = 61, span = 85, height = 22,
			size = 138, squash = -0.71, opacity = 0.57 },
		{ name = "UpperVeil", x = 153, y = 60, z = 48, span = 111, height = 18,
			size = 121, squash = -0.85, opacity = 0.38 },
		{ name = "LowerVeil", x = 174, y = -43, z = 78, span = 132, height = 23,
			size = 139, squash = -0.74, opacity = 0.42 },
	}
	local clouds = {}
	for _, side in { -1, 1 } do
		local bankFrame = frame * CFrame.new(0, if side < 0 then -11 else 4, 0)
		clouds[side] = {}
		for _, bank in banks do
			table.insert(clouds[side], makeCloud(storm, bankFrame, side, bank))
		end
	end
	local strike, drawBolt = makeBolt(anchor(storm, "LightningOrigin", frame, Vector3.one))
	local random = Random.new()
	local seeded = false
	local previousPhase, nextStrike
	local strikeStarted, duration, strikeSide

	local function draw(intensity)
		drawBolt(intensity)
		for _, cloud in clouds[strikeSide] do
			cloud.LightEmission = CLOUD_LIGHT + 0.23 * intensity
		end
	end

	return function(now, phase, resetting)
		if not seeded then
			for _, side in { -1, 1 } do
				for _, cloud in clouds[side] do
					cloud:Emit(3)
				end
			end
			seeded = true
		end
		if resetting then
			if strikeStarted then
				draw(0)
				strikeStarted = nil
			end
			previousPhase = nil
			return
		end

		local agitated = phase == "Despertando" or phase == "Acordado"
		if phase ~= previousPhase or not nextStrike then
			nextStrike = now + (if agitated then random:NextNumber(1.7, 4.4) else random:NextNumber(14, 26))
			previousPhase = phase
		end
		if now >= nextStrike then
			strikeSide = if random:NextNumber() < 0.5 then -1 else 1
			strike(strikeSide)
			strikeStarted, duration = now, random:NextNumber(0.24, 0.42)
			nextStrike = now + (if agitated then random:NextNumber(3.8, 8.5) else random:NextNumber(18, 32))
		end
		if strikeStarted then
			local elapsed = now - strikeStarted
			local attack = math.min(elapsed / 0.05, 1)
			local decay = math.clamp((duration - elapsed) / (duration - 0.05), 0, 1)
			draw(attack * decay ^ 1.6)
			if elapsed >= duration then
				strikeStarted = nil
			end
		end
	end
end
