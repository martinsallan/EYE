local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local skyEyeModel = require(script.Parent.SkyEyeModel)
local makeStorm = require(script.Parent.SkyEyeStorm)
local DRAW_DEPTH = 1020
local RENDER_STEP = "TheEyeSky"
local APERTURE_STEPS = 200
local DRAW_RATE = 30
local OPENING_SECONDS = 0.72
local FOCUS_SECONDS = 0.38
local WARNING_APERTURE = 0.70
local WARNING_CURVE = 1.18
local GAZE_HORIZONTAL_REACH = 214

local function ease(value)
	local t = math.clamp(value, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Irregular fixations keep their timing even if a client misses a rendered frame.
local random = Random.new(803)
local fixations = {}
for index = 1, 64 do
	local angle = index * 2.4 + random:NextNumber(-0.65, 0.65)
	local reach = random:NextNumber(0.42, 1)
	fixations[index] = Vector3.new(GAZE_HORIZONTAL_REACH * math.cos(angle) * reach, 39 * math.sin(angle) * reach, 0)
end

local function restlessGaze(elapsed)
	local clock = math.max(0, elapsed) * 3.35 + 0.33 * math.sin(elapsed * 3.1)
	local step = math.floor(clock)
	local index = step % #fixations + 1
	local target = fixations[index % #fixations + 1]
	local travel = ease((clock - step) / 0.29)
	local tremor = Vector3.new(7 * math.noise(elapsed * 10, 0.8, 1.6), 6 * math.noise(1.3, elapsed * 12, 0.2), 0)
	return fixations[index]:Lerp(target, travel) + tremor
end

local function applyDusk()
	-- Cópias anteriores à oficina remasterizada ainda dependem da luz do cliente.
	if Lighting:GetAttribute("ChapterDuskAuthored") then
		return
	end

	local RGB = Color3.fromRGB
	Lighting.ClockTime = 18.70
	Lighting.Ambient = RGB(96, 80, 92)
	Lighting.OutdoorAmbient = RGB(139, 117, 134)

	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		sky.MoonAngularSize = 2
	end

	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = 0.34
	atmosphere.Offset = 0.065
	atmosphere.Haze = 2.10
	atmosphere.Glare = 0.06
	atmosphere.Color = RGB(235, 151, 166)
	atmosphere.Decay = RGB(181, 99, 121)
	atmosphere.Parent = Lighting

	local grade = Lighting:FindFirstChild("Chapter01_ColdDusk")
	if grade and grade:IsA("ColorCorrectionEffect") then
		grade.TintColor = RGB(255, 225, 226)
		grade.Saturation = -0.16
	end

	local terrain = workspace.Terrain
	if not terrain:FindFirstChildOfClass("Clouds") then
		local clouds = Instance.new("Clouds")
		clouds.Name = "ChapterStormClouds"
		clouds.Cover = 0.44
		clouds.Density = 0.34
		clouds.Color = RGB(159, 116, 137)
		clouds.Parent = terrain
	end
end

return function(scene, vehicle, config, previewButton)
	applyDusk()
	local position = skyEyeModel.Position
	local frame = CFrame.lookAlong(position, position - Vector3.new(-350, 22, -100))
	local rotation = frame.Rotation
	local function placeFor(cameraPosition)
		-- Keep the distant bearing while drawing the geometry within the scene's render range.
		local offset = position - cameraPosition
		if offset.Magnitude <= DRAW_DEPTH then
			return frame
		end
		return rotation + cameraPosition + offset.Unit * DRAW_DEPTH
	end
	local camera = workspace.CurrentCamera
	local drawFrame = if camera then placeFor(camera.CFrame.Position) else frame
	local model, pose, lids = skyEyeModel.create(drawFrame)
	local updateStorm = makeStorm(model, drawFrame, lids)
	model.Parent = workspace

	local route = scene:FindFirstChild("Route")
	local legacy = route and route:FindFirstChild("ColossalEye")
	if legacy then
		-- The original mesh still lives in the chapter scene and older place snapshots.
		for _, part in legacy:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 1
			end
		end
	end

	local opening, gaze, focus = 0, Vector3.zero, 0
	local activity, growth = 0, 0
	local motionStart = workspace:GetServerTimeNow()
	local lastFrame
	local round = vehicle:GetAttribute("Round")

	local previewOpen, previewWarningEnd
	local function canClose(phase)
		return if previewOpen ~= nil then previewOpen else phase == "Despertando" or phase == "Acordado"
	end
	if previewButton then
		previewButton.Activated:Connect(function()
			if vehicle:GetAttribute("MatchState") == "Resetting" then
				return
			end
			previewOpen = not canClose(vehicle:GetAttribute("EyeState"))
			if previewOpen then
				-- Resume from the current aperture when a closing preview is interrupted.
				local progress = math.min(opening / WARNING_APERTURE, 1) ^ (1 / WARNING_CURVE)
				previewWarningEnd = workspace:GetServerTimeNow() + config.WarningSeconds * (1 - progress)
			end
		end)
	end

	RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not vehicle:IsDescendantOf(workspace) then
			RunService:UnbindFromRenderStep(RENDER_STEP)
			model:Destroy()
			if previewButton then
				previewButton:Destroy()
			end
			return
		end
		local currentCamera = workspace.CurrentCamera
		if currentCamera then
			local targetFrame = placeFor(currentCamera.CFrame.Position)
			if (targetFrame.Position - drawFrame.Position).Magnitude > 0.04 then
				model:PivotTo(targetFrame)
				drawFrame = targetFrame
			end
		end

		local now = workspace:GetServerTimeNow()
		local phase = vehicle:GetAttribute("EyeState")
		local remaining = (vehicle:GetAttribute("PhaseEnd") or now) - now
		local newRound = vehicle:GetAttribute("Round")
		local resetting = round ~= newRound or vehicle:GetAttribute("MatchState") == "Resetting"
		if previewButton then
			if resetting then
				previewOpen = nil
			elseif previewOpen then
				local warningLeft = previewWarningEnd - now
				if warningLeft > 0 then
					phase, remaining = "Despertando", warningLeft
				else
					phase, remaining = "Acordado", config.AwakeSeconds + warningLeft
				end
			elseif previewOpen == false then
				phase = "Adormecido"
			end
			local caption = if canClose(phase) then "Teste visual · Iniciar fechamento" else "Teste visual · Iniciar abertura"
			if previewButton.Text ~= caption then
				previewButton.Text = caption
			end
		end
		local tension = 0
		if resetting then
			opening, gaze, focus = 0, Vector3.zero, 0
			activity, growth = 0, 0
			motionStart = now
			round = newRound
		elseif phase == "Despertando" then
			local warningElapsed = math.clamp(config.WarningSeconds - remaining, 0, config.WarningSeconds)
			local progress = warningElapsed / config.WarningSeconds
			opening = WARNING_APERTURE * progress ^ WARNING_CURVE
			gaze, focus = restlessGaze(warningElapsed), 0
			activity = math.clamp((warningElapsed - 0.15) / 1.65, 0, 1)
			growth = 0
			tension = 0.25 + 0.65 * progress
		elseif phase == "Acordado" then
			local awakeElapsed = math.max(0, config.AwakeSeconds - remaining)
			local arrival = ease(awakeElapsed / OPENING_SECONDS)
			opening = math.lerp(WARNING_APERTURE, 1, arrival)
			gaze = restlessGaze(config.WarningSeconds + awakeElapsed) * (1 - arrival)
			focus = ease((awakeElapsed - OPENING_SECONDS) / FOCUS_SECONDS)
			activity = 1
			growth = math.clamp(awakeElapsed / 1.65, 0, 1)
			tension = math.lerp(1, 0.24, ease(awakeElapsed / 1.45))
		else
			opening *= math.exp(-dt / 0.12)
			activity *= math.exp(-dt / 0.20)
			growth = math.min(growth, opening)
			tension = 0.5 * opening
			if opening <= 0.025 then
				gaze, focus = Vector3.zero, 0
			end
		end

		local motionTime = now - motionStart
		local frameIndex = math.floor(motionTime * DRAW_RATE)
		if frameIndex ~= lastFrame or resetting then
			local aperture = math.round(opening * APERTURE_STEPS) / APERTURE_STEPS
			local offset = if aperture > 0 then gaze else Vector3.zero
			local intensity = math.round(activity * 64) / 64
			local view = if currentCamera then drawFrame:PointToObjectSpace(currentCamera.CFrame.Position)
				else Vector3.new(0, 0, DRAW_DEPTH)
			pose(aperture, offset, focus, motionTime, tension)
			updateStorm(now, phase, resetting, intensity, growth, aperture, motionTime, tension, view)
			lastFrame = frameIndex
		end
	end)
end
