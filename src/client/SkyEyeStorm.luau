local makeVeins = require(script.Parent.SkyEyeVeins)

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
	local x = bank.x * side
	local outflow = if x < 0 then -1 else 1
	local layer = anchor(parent, bank.name, frame * CFrame.new(x, bank.y, bank.z)
		* CFrame.Angles(0, -outflow * math.pi / 2, 0), Vector3.new(18, bank.height, bank.span))
	local cloud = Instance.new("ParticleEmitter")
	cloud.Texture = if bank.billowing then BILLOW else SMOKE
	cloud.Shape = Enum.ParticleEmitterShape.Box
	cloud.EmissionDirection = Enum.NormalId.Front
	cloud.SpreadAngle = Vector2.new(12, 9)
	cloud.Speed = NumberRange.new(0.9, 2.6)
	cloud.Lifetime = NumberRange.new(13, 19)
	cloud.Rate = bank.rate or 0.30
	cloud.LockedToPart = true
	cloud.LightInfluence = 0.15
	cloud.LightEmission = CLOUD_LIGHT
	cloud.Rotation = NumberRange.new(-16, 16)
	cloud.RotSpeed = NumberRange.new(-0.9, 0.9)
	cloud.Squash = NumberSequence.new(bank.squash)
	cloud.Color = bank.color or (if bank.billowing then ColorSequence.new(RGB(97, 72, 105), RGB(76, 58, 90))
		else ColorSequence.new(RGB(86, 62, 94), RGB(112, 80, 108)))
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

local function makeCanopy(parent, frame)
	local canopy = Instance.new("Folder")
	canopy.Name = "StormCanopy"
	canopy.Parent = parent

	local shadow = ColorSequence.new(RGB(54, 35, 68), RGB(76, 49, 91))
	local haze = ColorSequence.new(RGB(84, 60, 104), RGB(114, 76, 112))
	local banks = {
		{ name = "StormHeart", x = 12, y = 31, z = -142, span = 135, height = 44,
			size = 384, squash = -0.51, opacity = 0.67, rate = 0.43, color = shadow, billowing = true },
		{ name = "StormHeart", x = -238, y = 41, z = -149, span = 177, height = 52,
			size = 409, squash = -0.67, opacity = 0.64, rate = 0.40, color = shadow, billowing = true },
		{ name = "StormHeart", x = 272, y = -31, z = -154, span = 198, height = 53,
			size = 421, squash = -0.69, opacity = 0.63, rate = 0.38, color = shadow, billowing = true },
		{ name = "StormCrest", x = -292, y = 153, z = -166, span = 168, height = 65,
			size = 380, squash = -0.66, opacity = 0.53, color = haze, billowing = true },
		{ name = "StormCrest", x = 173, y = 128, z = -173, span = 175, height = 54,
			size = 397, squash = -0.61, opacity = 0.49, color = haze, billowing = true },
		{ name = "StormWing", x = -504, y = 91, z = -160, span = 191, height = 47,
			size = 435, squash = -0.98, opacity = 0.41, rate = 0.23, color = haze },
		{ name = "StormWing", x = 528, y = -47, z = -157, span = 198, height = 56,
			size = 450, squash = -1.03, opacity = 0.46, rate = 0.23, color = haze },
		{ name = "LowCloud", x = -245, y = -116, z = -126, span = 211, height = 41,
			size = 392, squash = -0.92, opacity = 0.48, color = shadow },
		{ name = "LowCloud", x = 217, y = -144, z = -137, span = 216, height = 44,
			size = 400, squash = -0.87, opacity = 0.48, color = shadow },
		{ name = "HorizonCloud", x = -309, y = -216, z = -149, span = 244, height = 26,
			size = 426, squash = -1.18, opacity = 0.34, rate = 0.24, color = haze },
		{ name = "HorizonCloud", x = 334, y = -228, z = -151, span = 235, height = 28,
			size = 421, squash = -1.23, opacity = 0.34, rate = 0.24, color = haze },
	}
	local clouds = {}
	for _, bank in banks do
		clouds[#clouds + 1] = makeCloud(canopy, frame, 1, bank)
	end
	return clouds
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
	local canopy = makeCanopy(storm, frame)
	local updateVeins = makeVeins(anchor(storm, "VeinsOrigin", frame, Vector3.one))
	local crossing = {
		makeCloud(storm, frame, 1, { name = "MistAcrossIris", x = -58, y = 28, z = 43,
			span = 164, height = 9, size = 107, squash = -1.24, opacity = 0.44, rate = 0.33 }),
		makeCloud(storm, frame, 1, { name = "MistAcrossIris", x = 39, y = -31, z = 58,
			span = 112, height = 7, size = 89, squash = -1.02, opacity = 0.36, rate = 0.26 }),
	}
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
	local banksInMotion = {}
	for _, layer in { canopy, clouds[-1], clouds[1], crossing } do
		for _, cloud in layer do
			local part = cloud.Parent
			local rest = frame:ToObjectSpace(part.CFrame)
			banksInMotion[#banksInMotion + 1] = { part = part, rest = rest,
				phase = rest.X * 0.014 + rest.Y * 0.021, front = layer == crossing }
		end
	end
	local strike, drawBolt = makeBolt(anchor(storm, "LightningOrigin", frame, Vector3.one))
	local random = Random.new()
	local seeded = false
	local lastLight
	local previousPhase, nextStrike
	local strikeStarted, duration, strikeSide

	local function draw(intensity)
		drawBolt(intensity)
		for _, cloud in clouds[strikeSide] do
			cloud.LightEmission = CLOUD_LIGHT + 0.23 * intensity
		end
	end

	return function(now, phase, resetting, opening, pulse, growth, closing, drawFrame, time, tension)
		if not seeded then
			for _, cloud in crossing do
				cloud:Emit(4)
			end
			for _, cloud in canopy do
				cloud:Emit(4)
			end
			for _, side in { -1, 1 } do
				for _, cloud in clouds[side] do
					cloud:Emit(3)
				end
			end
			seeded = true
		end
		local light = math.round(opening * 16)
		if light ~= lastLight then
			local spill = light / 16
			local tint = ColorSequence.new(RGB(83, 66, 87):Lerp(RGB(164, 103, 79), spill),
				RGB(104, 83, 105):Lerp(RGB(125, 90, 100), spill))
			for _, cloud in crossing do
				cloud.Color = tint
				cloud.LightEmission = CLOUD_LIGHT + 0.09 * spill
			end
			lastLight = light
		end
		local agitated = phase == "Despertando" or phase == "Acordado"
		updateVeins(pulse, growth, closing, time, tension)
		for _, bank in banksInMotion do
			local wave = time * (if bank.front then 1.31 else 0.72) + bank.phase
			local force = 0.65 + 0.65 * tension
			local x = (if bank.front then 23 else 15) * math.sin(wave)
			local y = 8 * math.sin(wave * 1.37 + 1.3)
			local z = 5 * math.sin(wave + bank.phase)
			bank.part.CFrame = drawFrame * CFrame.new(force * Vector3.new(x, y, z))
				* CFrame.Angles(0, 0, force * 0.045 * math.sin(wave)) * bank.rest
		end
		if resetting then
			if strikeStarted then
				draw(0)
				strikeStarted = nil
			end
			previousPhase = nil
			return
		end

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
