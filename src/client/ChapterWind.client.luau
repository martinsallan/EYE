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
local horizontal = baseWind * Vector3.new(1, 0, 1)
if horizontal.Magnitude < 0.1 then
	return
end

local rng = Random.new()
local direction = horizontal.Unit
local side = direction:Cross(Vector3.yAxis)
local RAY_UP = Vector3.yAxis * 14
local RAY_DOWN = -Vector3.yAxis * 52
local STEP = 0.1
local ray = RaycastParams.new()
ray.RespectCanCollide = true
ray.IgnoreWater = true

local origin = Instance.new("Attachment")
origin.Name = "Vento do capítulo"
origin.Parent = workspace.Terrain

local function newEmitter(name, tint)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = name
	emitter.Enabled = false
	emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	emitter.Color = tint
	emitter.EmissionDirection = Enum.NormalId.Front
	emitter.LockedToPart = false
	emitter.WindAffectsDrag = true
	emitter.Drag = 1.35
	emitter.LightInfluence = 0.25
	emitter.Parent = origin
	return emitter
end

local dust = newEmitter("Nuvens de poeira", ColorSequence.new(
	Color3.fromRGB(176, 158, 145), Color3.fromRGB(173, 176, 187)
))
dust.Lifetime = NumberRange.new(1.5, 2.5)
dust.Speed = NumberRange.new(5, 12)
dust.SpreadAngle = Vector2.new(23, 15)
dust.Rotation = NumberRange.new(-180, 180)
dust.RotSpeed = NumberRange.new(-80, 80)
dust.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 2.2, 0.9),
	NumberSequenceKeypoint.new(0.36, 4.9, 1.5),
	NumberSequenceKeypoint.new(1, 7.8, 2.2),
})
dust.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.19, 0.64, 0.14),
	NumberSequenceKeypoint.new(0.56, 0.83, 0.08),
	NumberSequenceKeypoint.new(1, 1),
})

local wisps = newEmitter("Fiapos de poeira", ColorSequence.new(
	Color3.fromRGB(191, 181, 169), Color3.fromRGB(192, 199, 214)
))
wisps.Orientation = Enum.ParticleOrientation.VelocityParallel
wisps.Lifetime = NumberRange.new(0.85, 1.55)
wisps.Speed = NumberRange.new(15, 29)
wisps.SpreadAngle = Vector2.new(12, 7)
wisps.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.7, 0.25),
	NumberSequenceKeypoint.new(0.42, 1.5, 0.45),
	NumberSequenceKeypoint.new(1, 2.4, 0.65),
})
wisps.Squash = NumberSequence.new({
	NumberSequenceKeypoint.new(0, -0.5),
	NumberSequenceKeypoint.new(0.32, -2.6, 0.45),
	NumberSequenceKeypoint.new(1, -0.4),
})
wisps.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.24, 0.46, 0.13),
	NumberSequenceKeypoint.new(0.62, 0.72, 0.12),
	NumberSequenceKeypoint.new(1, 1),
})

local function emit(view, center, progress, strength, flow)
	local across = (progress - 0.5) * 18 + rng:NextNumber(-6, 6)
	local position = center + side * across + direction * (progress * 10 + rng:NextNumber(-5, 5))
	local ground = workspace:Raycast(Vector3.new(position.X, view.Y + 4, position.Z), RAY_DOWN, ray)
	if not ground or ground.Normal.Y < 0.65 then
		return
	end
	position = ground.Position + Vector3.yAxis * rng:NextNumber(0.7, 2.2)
	if workspace:Raycast(position, RAY_UP, ray) or workspace:Raycast(position, flow * 12, ray) then
		return
	end

	origin.WorldCFrame = CFrame.lookAlong(position, flow)
	local eddy = math.sin(progress * math.pi * 2) * strength
	dust.Acceleration = Vector3.yAxis * (1.2 + strength) - side * (eddy * 2)
	wisps.Acceleration = Vector3.yAxis * (2.5 + strength * 2) + side * (eddy * 4)
	dust:Emit(if strength > 0.72 then 2 else 1)
	wisps:Emit(if strength > 0.6 then 2 else 1)
end

local startAt = os.clock() + 0.4
local duration = rng:NextNumber(1.9, 2.9)
local nextUpdate = 0
local center
local veer = rng:NextNumber(-0.24, 0.24)

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	if now < nextUpdate then
		return
	end
	nextUpdate = now + STEP

	local progress = (now - startAt) / duration
	if progress >= 1 then
		startAt = now + rng:NextNumber(0.9, 2.3)
		duration = rng:NextNumber(1.9, 2.9)
		veer = rng:NextNumber(-0.24, 0.24)
		center = nil
	end
	local strength = if progress > 0 and progress < 1 then math.sin(progress * math.pi) ^ 1.4 else 0
	local flow = (direction + side * (veer * strength)).Unit
	workspace.GlobalWind = flow * (horizontal.Magnitude * (0.72 + 0.95 * strength)) + Vector3.yAxis * baseWind.Y

	local camera = workspace.CurrentCamera
	if not camera or strength < 0.18 then
		return
	end
	local view = camera.CFrame
	if workspace:Raycast(view.Position, RAY_UP, ray) then
		return
	end
	if not center then
		local ahead = view.LookVector * Vector3.new(1, 0, 1)
		ahead = if ahead.Magnitude > 0.1 then ahead.Unit else flow
		center = view.Position + ahead * rng:NextNumber(27, 47) - flow * rng:NextNumber(16, 25)
	end
	if (center - view.Position).Magnitude <= 78 then
		emit(view.Position, center, progress, strength, flow)
	end
end)
