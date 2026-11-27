local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local art = require(script.Parent.SkyEyeArt)
local makeEffects = require(script.Parent.SkyEyeEffects)
local makeRenderer = require(script.Parent.SkyEyeRenderer)
local GAZE_STEPS = 500
local APERTURE_STEPS = 240
local SKY_DEPTH = 320
local SKY_WIDTH = 890
local HALF_HEIGHT = 0.643
local VERTICAL_SCALE = 0.68
local DRAW_INTERVAL = 1 / 24
local WATCH_SECONDS = 0.12
local RENDER_STEP = "TheEyeSky"
local HORIZON_ROW = math.tan(math.asin(art.Direction.Y)) * 2 * SKY_DEPTH / (SKY_WIDTH * VERTICAL_SCALE)

local function horizonFade(y)
	local t = math.clamp((HORIZON_ROW - y) / 0.10, 0, 1)
	return t * t * (3 - 2 * t)
end

local function applyDusk()
	local RGB = Color3.fromRGB
	Lighting.ClockTime = 18.94
	Lighting.Ambient = RGB(96, 80, 92)
	Lighting.OutdoorAmbient = RGB(139, 117, 134)

	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		sky.MoonAngularSize = 2
	end

	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = 0.392
	atmosphere.Offset = 0.065
	atmosphere.Haze = 2.55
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
	local canvas = Instance.new("Part")
	canvas.Name = "ChapterSkyEye"
	canvas.Size = Vector3.new(SKY_WIDTH, SKY_WIDTH * HALF_HEIGHT * VERTICAL_SCALE, 0.05)
	canvas.Anchored = true
	canvas.CanCollide = false
	canvas.CanQuery = false
	canvas.CanTouch = false
	canvas.CastShadow = false
	canvas.Transparency = 1

	local surface = Instance.new("SurfaceGui")
	surface.Name = "SkyArt"
	surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	local canvasWidth = 4096
	surface.CanvasSize = Vector2.new(canvasWidth, math.round(canvasWidth * HALF_HEIGHT))
	surface.Face = Enum.NormalId.Front
	surface.LightInfluence = 0
	surface.Brightness = 1.55
	surface.MaxDistance = SKY_DEPTH * 2
	surface.Parent = canvas

	local drawEye = makeRenderer(surface, HALF_HEIGHT, HORIZON_ROW, horizonFade)
	local showEffects = makeEffects(surface, HALF_HEIGHT, HORIZON_ROW, horizonFade)
	if not vehicle:IsDescendantOf(workspace) then
		canvas:Destroy()
		return
	end

	local route = scene:FindFirstChild("Route")
	local legacy = route and route:FindFirstChild("ColossalEye")
	if legacy then
		for _, part in legacy:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 1
			end
		end
	end

	drawEye(0, 0, 0)
	showEffects(workspace:GetServerTimeNow(), 0, 0, 0, 0)
	local orientation = CFrame.lookAlong(Vector3.zero, -art.Direction)
	local camera = workspace.CurrentCamera
	if camera then
		canvas.CFrame = orientation + camera.CFrame.Position + art.Direction * SKY_DEPTH
	end
	canvas.Parent = workspace
	local opening, gazeX, gazeY, heat = 0, 0, 0, 0
	local lastOpening, lastGazeX, lastGazeY = 0, 0, 0
	local nextFrame = 0
	local round = vehicle:GetAttribute("Round")

	-- Follow translation only. A different view reveals a different part of the same sky.
	RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not vehicle:IsDescendantOf(workspace) then
			RunService:UnbindFromRenderStep(RENDER_STEP)
			canvas:Destroy()
			return
		end
		local currentCamera = workspace.CurrentCamera
		if not currentCamera then
			return
		end
		local cameraPosition = currentCamera.CFrame.Position
		canvas.CFrame = orientation + cameraPosition + art.Direction * SKY_DEPTH

		local now = workspace:GetServerTimeNow()
		local phase = vehicle:GetAttribute("EyeState")
		local remaining = (vehicle:GetAttribute("PhaseEnd") or now) - now
		local warning = phase == "Despertando"
		local progress = math.clamp(1 - remaining / config.WarningSeconds, 0, 1)
		local goal = if phase == "Acordado" then 1 elseif warning then 0.06 + 0.64 * progress ^ 1.35 else 0
		local targetHeat = if phase == "Acordado" then 1 elseif warning then 0.85 * progress else 0
		local blend = 1 - math.exp(-dt / WATCH_SECONDS)
		local newRound = vehicle:GetAttribute("Round")
		local resetting = round ~= newRound or vehicle:GetAttribute("MatchState") == "Resetting"
		if resetting then
			opening, gazeX, gazeY, heat = 0, 0, 0, 0
			round = newRound
		else
			opening += (goal - opening) * blend
			heat += (targetHeat - heat) * (1 - math.exp(-dt / 0.32))
			local character = Players.LocalPlayer.Character
			local head = character and character:FindFirstChild("Head")
			if head then
				local offset = orientation:VectorToObjectSpace(head.Position - cameraPosition)
				gazeX += (math.clamp(-offset.X * 0.006, -0.065, 0.065) - gazeX) * blend
				gazeY += (math.clamp(-offset.Y * 0.006, -0.045, 0.045) - gazeY) * blend
			end
		end

		if now < nextFrame and not resetting then
			return
		end
		local aperture = math.round(opening * APERTURE_STEPS)
		local pixelX = if aperture > 0 then math.round(gazeX * GAZE_STEPS) else 0
		local pixelY = if aperture > 0 then math.round(gazeY * GAZE_STEPS) else 0
		if lastOpening ~= aperture or lastGazeX ~= pixelX or lastGazeY ~= pixelY then
			drawEye(aperture / APERTURE_STEPS, pixelX / GAZE_STEPS, pixelY / GAZE_STEPS)
			lastOpening, lastGazeX, lastGazeY = aperture, pixelX, pixelY
		end
		showEffects(now, aperture / APERTURE_STEPS, heat, pixelX / GAZE_STEPS, pixelY / GAZE_STEPS)
		nextFrame = now + DRAW_INTERVAL
	end)
end
