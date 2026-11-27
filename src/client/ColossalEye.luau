local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local skyEyeModel = require(script.Parent.SkyEyeModel)
local makeStorm = require(script.Parent.SkyEyeStorm)
local DRAW_DEPTH = 1020
local RENDER_STEP = "TheEyeSky"
local APERTURE_STEPS = 200
local DRAW_INTERVAL = 1 / 30
local WATCH_SECONDS = 0.12

local function applyDusk()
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

return function(scene, vehicle, config)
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
	local model, pose = skyEyeModel.create(drawFrame)
	local updateStorm = makeStorm(model, drawFrame)
	model.Parent = workspace

	local route = scene:FindFirstChild("Route")
	local legacy = route and route:FindFirstChild("ColossalEye")
	if legacy then
		for _, part in legacy:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 1
			end
		end
	end

	local opening, gaze = 0, Vector3.zero
	local nextFrame = 0
	local round = vehicle:GetAttribute("Round")
	RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not vehicle:IsDescendantOf(workspace) then
			RunService:UnbindFromRenderStep(RENDER_STEP)
			model:Destroy()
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
		local progress = math.clamp(1 - remaining / config.WarningSeconds, 0, 1)
		local goal = if phase == "Acordado" then 1 elseif phase == "Despertando" then 0.06 + 0.64 * progress ^ 1.35 else 0
		local blend = 1 - math.exp(-dt / WATCH_SECONDS)
		local newRound = vehicle:GetAttribute("Round")
		local resetting = round ~= newRound or vehicle:GetAttribute("MatchState") == "Resetting"
		if resetting then
			opening, gaze = 0, Vector3.zero
			round = newRound
		else
			opening += (goal - opening) * blend
			local character = Players.LocalPlayer.Character
			local head = character and character:FindFirstChild("Head")
			if head then
				local offset = frame:PointToObjectSpace(head.Position)
				local target = Vector3.new(math.clamp(offset.X * 0.07, -27, 27),
					math.clamp(offset.Y * 0.07, -13, 13), 0)
				gaze = gaze:Lerp(target, blend)
			end
		end

		if now >= nextFrame or resetting then
			local aperture = math.round(opening * APERTURE_STEPS) / APERTURE_STEPS
			local offset = if aperture > 0 then Vector3.new(math.round(gaze.X), math.round(gaze.Y), 0) else Vector3.zero
			pose(drawFrame, aperture, offset)
			updateStorm(now, phase, resetting, aperture)
			nextFrame = now + DRAW_INTERVAL
		end
	end)
end
