local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local scene = workspace:GetAttribute("JourneyScene")
while not scene do
	workspace:GetAttributeChangedSignal("JourneyScene"):Wait()
	scene = workspace:GetAttribute("JourneyScene")
end
if scene ~= "TheEyeChapter01" then
	return
end

local ZONE_TAG = "ChapterWindZone"
local MAX_STREAKS = 12
local VIEW_DISTANCE = 145
local rng = Random.new()
local opacity = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.14, 0.85),
	NumberSequenceKeypoint.new(0.44, 0.41),
	NumberSequenceKeypoint.new(0.76, 0.58),
	NumberSequenceKeypoint.new(1, 1),
})
local tint = ColorSequence.new(Color3.fromRGB(158, 157, 155), Color3.fromRGB(201, 209, 222))
local axisShift = CFrame.Angles(0, math.pi / 2, 0)

local holder = Instance.new("Part")
holder.Name = "Fios de vento locais"
holder.Anchored = true
holder.Transparency = 1
holder.CanCollide = false
holder.CanQuery = false
holder.CanTouch = false
holder.CastShadow = false
holder.Parent = workspace

local function createStreak()
	local tail = Instance.new("Attachment")
	tail.Parent = holder
	local head = Instance.new("Attachment")
	head.Parent = holder
	local beam = Instance.new("Beam")
	beam.Name = "Fio de vento"
	beam.Attachment0 = tail
	beam.Attachment1 = head
	beam.FaceCamera = true
	beam.Enabled = false
	beam.Segments = 8
	beam.Color = tint
	beam.Transparency = opacity
	beam.LightInfluence = 0.14
	beam.Parent = holder
	return { tail = tail, head = head, beam = beam, endsAt = 0 }
end

local streaks = table.create(MAX_STREAKS)
for i = 1, MAX_STREAKS do
	streaks[i] = createStreak()
end

local function pickZone(camera)
	local best, bestScore = nil, math.huge
	local view = camera.CFrame
	for _, zone in CollectionService:GetTagged(ZONE_TAG) do
		if zone:IsA("BasePart") and zone:IsDescendantOf(workspace) then
			local offset = zone.Position - view.Position
			local distance = offset.Magnitude
			if distance < VIEW_DISTANCE and (distance < 35 or offset:Dot(view.LookVector) > -5) then
				local intensity = zone:GetAttribute("WindIntensity") or 1
				if intensity > 0 then
					local score = (distance + 22) * rng:NextNumber(0.4, 1.65) / intensity
					if score < bestScore then
						best, bestScore = zone, score
					end
				end
			end
		end
	end
	return best
end

local function startStreak(streak, zone, now)
	local wind = workspace.GlobalWind
	local horizontal = Vector3.new(wind.X, 0, wind.Z)
	local direction = if horizontal.Magnitude > 0.1 then horizontal.Unit else zone.CFrame.LookVector
	streak.direction = direction
	streak.side = direction:Cross(Vector3.yAxis)
	streak.origin = zone.CFrame:PointToWorldSpace(Vector3.new(
		rng:NextNumber(-0.42, 0.42) * zone.Size.X,
		rng:NextNumber(-0.25, 3.1),
		rng:NextNumber(-0.46, 0.46) * zone.Size.Z
	))
	streak.speed = math.clamp(horizontal.Magnitude, 12, 36) * rng:NextNumber(0.85, 1.36)
	streak.length = rng:NextNumber(10, 22)
	streak.phase = rng:NextNumber(0, math.pi * 2)
	streak.startedAt = now
	streak.endsAt = now + rng:NextNumber(1.15, 1.9)
	streak.beam.Width0 = rng:NextNumber(0.065, 0.11)
	streak.beam.Width1 = rng:NextNumber(0.115, 0.185)
	streak.beam.CurveSize0 = streak.length * 0.31
	streak.beam.CurveSize1 = streak.length * 0.27
end

local function draw(streak, now)
	local age = now - streak.startedAt
	local angle = age * 3.1 + streak.phase
	local center = streak.origin + streak.direction * (streak.speed * age)
		+ streak.side * ((math.sin(angle) - math.sin(streak.phase)) * 0.88)
		+ Vector3.yAxis * (age * 0.57)
	local tangent = (streak.direction + streak.side * (math.cos(angle) * 0.09)).Unit
	local tail = center - tangent * (streak.length * 0.54)
	local head = center + tangent * (streak.length * 0.46) + Vector3.yAxis * 0.35
	streak.tail.WorldCFrame = CFrame.lookAlong(tail, tangent + Vector3.yAxis * 0.22) * axisShift
	streak.head.WorldCFrame = CFrame.lookAlong(head, tangent - Vector3.yAxis * 0.14) * axisShift
	streak.beam.LocalTransparencyModifier = 1 - math.clamp(math.min(age / 0.24, (streak.endsAt - now) / 0.48), 0, 1)
	streak.beam.Enabled = true
end

local nextBirth = 0
RunService.RenderStepped:Connect(function()
	local now = os.clock()
	local camera = workspace.CurrentCamera
	if camera and (holder.Position - camera.CFrame.Position).Magnitude > 80 then
		holder.Position = camera.CFrame.Position
	end
	if camera and now >= nextBirth then
		nextBirth = now + rng:NextNumber(0.16, 0.34)
		local zone = pickZone(camera)
		if zone then
			for _, streak in streaks do
				if streak.endsAt <= now then
					startStreak(streak, zone, now)
					break
				end
			end
		end
	end
	for _, streak in streaks do
		if streak.endsAt > now then
			draw(streak, now)
		elseif streak.beam.Enabled then
			streak.beam.Enabled = false
		end
	end
end)
