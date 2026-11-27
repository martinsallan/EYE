local RunService = game:GetService("RunService")

local scene = workspace:GetAttribute("JourneyScene")
while not scene do
	workspace:GetAttributeChangedSignal("JourneyScene"):Wait()
	scene = workspace:GetAttribute("JourneyScene")
end
if scene ~= "TheEyeChapter01" then
	return
end

local baseWind = workspace.GlobalWind
local XZ = Vector3.new(1, 0, 1)
local horizontal = baseWind * XZ
if horizontal.Magnitude < 0.1 then
	return
end

local rng = Random.new()
local direction = horizontal.Unit
local side = direction:Cross(Vector3.yAxis)
local ray = RaycastParams.new()
ray.RespectCanCollide = true
ray.IgnoreWater = true
local RAY_UP = Vector3.yAxis * 14
local RAY_DOWN = -Vector3.yAxis * 52

local MAX_STRANDS = 10
local SPANS = 4
local DISSOLVE_STEPS = 12
local WIDTH_PROFILE = { 0, 0.64, 1, 0.72, 0 }
local TRANSPARENCY_PROFILE = { 1, 0.52, 0.31, 0.42, 1 }
local DISSOLVE_PROFILE = { 1, 0.73, 1, 0.67, 1 }
local tint = ColorSequence.new(Color3.fromRGB(202, 211, 225))
local beamAxis = CFrame.Angles(0, math.pi / 2, 0)

-- Vãos vizinhos usam a mesma transparência no encaixe. O centro se desfaz primeiro.
local transparency = table.create(DISSOLVE_STEPS + 1)
for step = 0, DISSOLVE_STEPS do
	local blend = step / DISSOLVE_STEPS
	local values = table.create(SPANS + 1)
	for i = 1, SPANS + 1 do
		values[i] = math.lerp(TRANSPARENCY_PROFILE[i], DISSOLVE_PROFILE[i], blend)
	end
	local spans = table.create(SPANS)
	for i = 1, SPANS do
		spans[i] = NumberSequence.new(values[i], values[i + 1])
	end
	transparency[step + 1] = spans
end

local anchor = Instance.new("Attachment")
anchor.Name = "Fios de vento locais"
anchor.Parent = workspace.Terrain

local function createStrand()
	local joints = table.create(SPANS + 1)
	for i = 1, SPANS + 1 do
		local joint = Instance.new("Attachment")
		joint.Parent = anchor
		joints[i] = joint
	end
	local beams = table.create(SPANS)
	for i = 1, SPANS do
		local beam = Instance.new("Beam")
		beam.Name = "Fio de vento"
		beam.Attachment0 = joints[i]
		beam.Attachment1 = joints[i + 1]
		beam.FaceCamera = true
		beam.Segments = 5
		beam.Color = tint
		beam.LightInfluence = 0.15
		beam.Enabled = false
		beam.Parent = anchor
		beams[i] = beam
	end
	return { joints = joints, beams = beams, points = table.create(SPANS + 1), endsAt = 0 }
end

local strands = table.create(MAX_STRANDS)
for i = 1, MAX_STRANDS do
	strands[i] = createStrand()
end

local function findOrigin(view, heading)
	local forward = view.LookVector * XZ
	forward = if forward.Magnitude > 0.1 then forward.Unit else heading
	local right = forward:Cross(Vector3.yAxis)
	for _ = 1, 2 do
		local depth = rng:NextNumber(15, 64)
		local candidate = view.Position + forward * depth + right * (depth * rng:NextNumber(-0.7, 0.7))
			- heading * rng:NextNumber(3, 10)
		local ground = workspace:Raycast(candidate + Vector3.yAxis * 4, RAY_DOWN, ray)
		if ground and ground.Normal.Y >= 0.65 then
			local center = ground.Position + Vector3.yAxis * rng:NextNumber(2.7, 7.2)
			if not workspace:Raycast(center, RAY_UP, ray) and not workspace:Raycast(center, heading * 15, ray) then
				return center
			end
		end
	end
	return nil
end

local function startStrand(strand, now, center, heading)
	local lateral = heading:Cross(Vector3.yAxis)
	strand.heading = (heading + lateral * rng:NextNumber(-0.22, 0.22)).Unit
	strand.side = strand.heading:Cross(Vector3.yAxis)
	strand.center = center
	strand.startedAt = now
	strand.lifetime = rng:NextNumber(1.35, 2.3)
	strand.endsAt = now + strand.lifetime
	strand.speed = rng:NextNumber(0.77, 1.22)
	strand.drift = rng:NextNumber(-2.4, 2.4)
	strand.lift = rng:NextNumber(0.25, 1.6)
	strand.length = rng:NextNumber(11, 26)
	strand.width = rng:NextNumber(0.09, 0.18)
	strand.bend = rng:NextNumber(0.58, 1.75)
	strand.phase = rng:NextNumber(0, math.pi * 2)
	strand.frequency = rng:NextNumber(3.8, 6.2)
	strand.dissolveStep = 0
end

local function draw(strand, now, wind, dt)
	local age = now - strand.startedAt
	local progress = age / strand.lifetime
	local growth = math.min(progress / 0.48, 1)
	local length = strand.length * (0.28 + 0.72 * growth + 0.32 * progress ^ 2)
	local dissolve = math.clamp((progress - 0.5) / 0.37, 0, 1)
	local step = math.floor(dissolve * DISSOLVE_STEPS) + 1
	local width = strand.width * (0.55 + 0.45 * growth) * (1 - 0.64 * dissolve)
	local opacity = math.min(progress / 0.16, 1, (1 - progress) / 0.31)
	local bend = strand.bend * (0.5 + 0.5 * growth + 0.36 * dissolve)
	local velocity = wind * strand.speed + strand.side * strand.drift + Vector3.yAxis * strand.lift
	strand.center += velocity * dt

	-- A onda percorre o fio enquanto seus pontos avançam e se afastam.
	local points = strand.points
	for i = 1, SPANS + 1 do
		local u = (i - 1) / SPANS
		local wave = strand.phase + u * 6.1 - age * strand.frequency
		local sway = math.sin(wave) + 0.28 * math.sin(wave * 1.85 + strand.phase)
		local height = 0.46 * math.cos(wave * 0.81) + 0.28 * math.sin(wave * 1.6)
		points[i] = strand.center + strand.heading * ((u - 0.5) * length)
			+ strand.side * (sway * bend + (u - 0.5) * dissolve * strand.drift)
			+ Vector3.yAxis * (height * bend)
	end

	for i, joint in strand.joints do
		local tangent = points[math.min(i + 1, SPANS + 1)] - points[math.max(i - 1, 1)]
		joint.WorldCFrame = CFrame.lookAlong(points[i], tangent.Unit) * beamAxis
	end
	for i, beam in strand.beams do
		local handle = (points[i + 1] - points[i]).Magnitude / 3
		beam.CurveSize0 = handle
		beam.CurveSize1 = handle
		beam.Width0 = width * WIDTH_PROFILE[i]
		beam.Width1 = width * WIDTH_PROFILE[i + 1]
		beam.LocalTransparencyModifier = 1 - opacity
		if strand.dissolveStep ~= step then
			beam.Transparency = transparency[step][i]
		end
		beam.Enabled = true
	end
	strand.dissolveStep = step
end

local pulseStart = os.clock()
local pulseDuration = rng:NextNumber(1.9, 2.9)
local veer = rng:NextNumber(-0.2, 0.2)
local nextWindUpdate = 0
local nextBirth = pulseStart + 0.4
local wind = horizontal
local strength = 0

RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	if now >= nextWindUpdate then
		nextWindUpdate = now + 0.1
		local progress = (now - pulseStart) / pulseDuration
		if progress >= 1 then
			pulseStart = now + rng:NextNumber(0.9, 2.3)
			pulseDuration = rng:NextNumber(1.9, 2.9)
			veer = rng:NextNumber(-0.2, 0.2)
		end
		strength = if progress > 0 and progress < 1 then math.sin(progress * math.pi) ^ 1.4 else 0
		local flow = (direction + side * (veer * strength)).Unit
		wind = flow * (horizontal.Magnitude * (0.72 + 0.95 * strength))
		workspace.GlobalWind = wind + Vector3.yAxis * baseWind.Y
	end

	local free
	for _, strand in strands do
		if strand.endsAt > now then
			draw(strand, now, wind, dt)
		else
			if strand.endsAt > 0 then
				strand.endsAt = 0
				for _, beam in strand.beams do
					beam.Enabled = false
				end
			end
			free = free or strand
		end
	end

	local camera = workspace.CurrentCamera
	if now < nextBirth or not free or not camera then
		return
	end
	nextBirth = now + rng:NextNumber(0.17, 0.43) / (1 + 0.55 * strength)
	local view = camera.CFrame
	if workspace:Raycast(view.Position, RAY_UP, ray) then
		return
	end
	local heading = wind.Unit
	local center = findOrigin(view, heading)
	if center then
		startStrand(free, now, center, heading)
	end
end)
