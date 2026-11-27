local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local art = require(script.Parent.SkyEyeArt)
local makeEffects = require(script.Parent.SkyEyeEffects)
local COLUMNS = 320
local SKY_DEPTH = 320
local SKY_WIDTH = 890
local HALF_HEIGHT = 0.643
local VERTICAL_SCALE = 0.68
local DRAW_INTERVAL = 1 / 18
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

local function makeStrip(surface, column, layer)
	local panel = Instance.new("Frame")
	panel.BorderSizePixel = 0
	panel.Position = UDim2.fromScale(column / COLUMNS, 0)
	panel.Size = UDim2.fromScale(1 / COLUMNS, 1)
	panel.ZIndex = layer
	panel.Parent = surface

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Parent = panel
	return panel, gradient
end

local function addStop(colors, transparency, time, color, opacity)
	colors[#colors + 1] = ColorSequenceKeypoint.new(time, color)
	transparency[#transparency + 1] = NumberSequenceKeypoint.new(time, 1 - opacity)
end

local function makeSky(surface)
	local slices = {}
	for column = 0, COLUMNS - 1 do
		local x = (column + 0.5) * 2 / COLUMNS - 1
		local seam, span, fray = art.silhouette(x)
		local _, cloudGradient = makeStrip(surface, column, 1)
		local colors, transparency = {}, {}
		for step = 0, 19 do
			local t = step / 19
			local y = (2 * t - 1) * HALF_HEIGHT
			local color, opacity = art.sky(x, y, seam, span)
			addStop(colors, transparency, t, color, opacity * horizonFade(y))
		end
		cloudGradient.Color = ColorSequence.new(colors)
		cloudGradient.Transparency = NumberSequence.new(transparency)

		if span > 0 then
			local upper, upperGradient = makeStrip(surface, column, 3)
			local lower, lowerGradient = makeStrip(surface, column, 3)
			slices[#slices + 1] = {
				upper = upper, upperGradient = upperGradient, lower = lower, lowerGradient = lowerGradient,
				x = x, seam = seam, span = span, fray = fray,
			}
		end
		if column % 64 == 63 then
			task.wait()
		end
	end
	return slices
end

local function setStrip(panel, gradient, low, high, colors, transparency)
	panel.Position = UDim2.fromScale(panel.Position.X.Scale, (low + HALF_HEIGHT) / (2 * HALF_HEIGHT))
	panel.Size = UDim2.fromScale(1 / COLUMNS, (high - low) / (2 * HALF_HEIGHT))
	gradient.Color = ColorSequence.new(colors)
	gradient.Transparency = NumberSequence.new(transparency)
end

local function paintHalf(panel, gradient, slice, low, high, top, bottom, gazeX, gazeY, pulse)
	local colors, transparency = {}, {}
	for _, y in art.eyeRows(slice.x, gazeX, gazeY, low, high, top, bottom) do
		local color = art.eye(slice.x, y, gazeX, gazeY, pulse)
		local opacity = art.apertureOpacity(slice.x, y, top, bottom, slice.fray)
		addStop(colors, transparency, (y - low) / (high - low), color, opacity * horizonFade(y))
	end
	setStrip(panel, gradient, low, high, colors, transparency)
end

local function paintEye(slices, opening, gazeX, gazeY, pulse)
	for _, slice in slices do
		local top, bottom = art.aperture(slice.seam, slice.span, slice.fray, opening)
		local closed = opening < 0.045
		slice.lower.Visible = not closed
		if closed then
			local color, gap = art.crack(slice.x, slice.fray, pulse)
			local opacity = math.min(1, slice.span * 1.7) * (0.10 + gap * 0.82)
			local colors, transparency = {}, {}
			addStop(colors, transparency, 0, color, 0)
			addStop(colors, transparency, 0.32, color, opacity * 0.25)
			addStop(colors, transparency, 0.49, color, opacity)
			addStop(colors, transparency, 0.68, color, opacity * 0.32)
			addStop(colors, transparency, 1, color, 0)
			setStrip(slice.upper, slice.upperGradient, top, bottom, colors, transparency)
		else
			-- Two gradients give the iris enough detail while keeping the eyelid fade continuous.
			local middle = math.clamp(gazeY, top + (bottom - top) * 0.32, bottom - (bottom - top) * 0.32)
			paintHalf(slice.upper, slice.upperGradient, slice, top, middle, top, bottom, gazeX, gazeY, pulse)
			paintHalf(slice.lower, slice.lowerGradient, slice, middle, bottom, top, bottom, gazeX, gazeY, pulse)
		end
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
	local canvasWidth = COLUMNS * 12
	surface.CanvasSize = Vector2.new(canvasWidth, math.round(canvasWidth * HALF_HEIGHT))
	surface.Face = Enum.NormalId.Front
	surface.LightInfluence = 0
	surface.Brightness = 1.55
	surface.MaxDistance = SKY_DEPTH * 2
	surface.Parent = canvas

	local slices = makeSky(surface)
	local showEffects = makeEffects(surface, HALF_HEIGHT, horizonFade)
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

	paintEye(slices, 0, 0, 0, 0)
	showEffects(workspace:GetServerTimeNow(), 0, 0, 0, 0)
	local orientation = CFrame.lookAlong(Vector3.zero, -art.Direction)
	local camera = workspace.CurrentCamera
	if camera then
		canvas.CFrame = orientation + camera.CFrame.Position + art.Direction * SKY_DEPTH
	end
	canvas.Parent = workspace
	local opening, gazeX, gazeY = 0, 0, 0
	local lastOpening, lastGazeX, lastGazeY, lastPulse = 0, 0, 0, 0
	local nextDraw = 0
	local nextEffects = 0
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
		local blend = 1 - math.exp(-dt / WATCH_SECONDS)
		local newRound = vehicle:GetAttribute("Round")
		local resetting = round ~= newRound or vehicle:GetAttribute("MatchState") == "Resetting"
		if resetting then
			opening, gazeX, gazeY = 0, 0, 0
			round = newRound
		else
			opening += (goal - opening) * blend
			local character = Players.LocalPlayer.Character
			local head = character and character:FindFirstChild("Head")
			if head then
				local offset = orientation:VectorToObjectSpace(head.Position - cameraPosition)
				gazeX += (math.clamp(-offset.X * 0.006, -0.065, 0.065) - gazeX) * blend
				gazeY += (math.clamp(-offset.Y * 0.006, -0.045, 0.045) - gazeY) * blend
			end
		end

		local aperture = math.round(opening * 160)
		local pixelX = if aperture > 0 then math.round(gazeX * COLUMNS) else 0
		local pixelY = if aperture > 0 then math.round(gazeY * COLUMNS) else 0
		local alert = if warning and remaining <= 2 then 0.5 + 0.5 * math.sin(now * 9) else 0
		if now >= nextEffects or resetting then
			showEffects(now, aperture / 160, alert, pixelX / COLUMNS, pixelY / COLUMNS)
			nextEffects = now + DRAW_INTERVAL
		end
		if now < nextDraw and not resetting then
			return
		end
		local pulse = math.round(alert * 12)
		if lastOpening ~= aperture or lastGazeX ~= pixelX or lastGazeY ~= pixelY or lastPulse ~= pulse then
			paintEye(slices, aperture / 160, pixelX / COLUMNS, pixelY / COLUMNS, pulse / 12)
			lastOpening, lastGazeX, lastGazeY, lastPulse = aperture, pixelX, pixelY, pulse
			nextDraw = now + DRAW_INTERVAL
		end
	end)
end
