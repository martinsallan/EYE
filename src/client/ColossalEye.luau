local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local art = require(script.Parent.SkyEyeArt)
local COLUMNS = 320
local SKY_DEPTH = 320
local SKY_WIDTH = 890
local HALF_HEIGHT = 0.643
local VERTICAL_SCALE = 0.72
local DRAW_INTERVAL = 1 / 18
local WATCH_SECONDS = 0.12
local RENDER_STEP = "TheEyeSky"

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
		local seam, span = art.silhouette(x)
		local _, cloudGradient = makeStrip(surface, column, 1)
		local colors, transparency = {}, {}
		for step = 0, 19 do
			local t = step / 19
			local color, opacity = art.sky(x, (2 * t - 1) * HALF_HEIGHT, seam, span)
			addStop(colors, transparency, t, color, opacity)
		end
		cloudGradient.Color = ColorSequence.new(colors)
		cloudGradient.Transparency = NumberSequence.new(transparency)

		if span > 0 then
			local panel, gradient = makeStrip(surface, column, 2)
			slices[#slices + 1] = { panel = panel, gradient = gradient, x = x, seam = seam, span = span }
		end
		if column % 64 == 63 then
			task.wait()
		end
	end
	return slices
end

local function paintEye(slices, opening, gazeX, gazeY, pulse)
	for _, slice in slices do
		local span, seam = slice.span, slice.seam
		local ember = (1 + math.sin(slice.x * 33 + math.sin(slice.x * 16))) * 0.06
		local rim = art.RimLight:Lerp(art.RimBright, math.max(ember, pulse))
		local top = seam - span * (0.003 + 0.36 * opening)
		local bottom = seam + span * (0.003 + 0.217 * opening)
		local rimWidth = (0.004 + 0.017 * span) * (0.8 + opening * 0.2)
		local height = bottom - top + 2 * rimWidth
		local edge = rimWidth / height
		local opacity = math.min(1, span * 7)
		local colors, transparency = {}, {}

		addStop(colors, transparency, 0, art.RimShadow, 0)
		addStop(colors, transparency, edge * 0.4, art.RimShadow, opacity * 0.85)
		addStop(colors, transparency, edge * 0.82, rim, opacity)
		if opening < 0.025 then
			addStop(colors, transparency, edge, rim, opacity)
			addStop(colors, transparency, 1 - edge, rim, opacity)
		else
			for _, y in art.eyeRows(slice.x, gazeX, gazeY, top, bottom) do
				local t = (y - top) / (bottom - top)
				addStop(colors, transparency, edge + t * (1 - 2 * edge), art.eye(slice.x, y, gazeX, gazeY), opacity)
			end
		end
		addStop(colors, transparency, 1 - edge * 0.67, rim, opacity * 0.85)
		addStop(colors, transparency, 1 - edge * 0.32, art.RimShadow, opacity * 0.65)
		addStop(colors, transparency, 1, art.RimShadow, 0)

		slice.panel.Position = UDim2.fromScale((slice.x + 1) / 2 - 0.5 / COLUMNS,
			(top - rimWidth + HALF_HEIGHT) / (2 * HALF_HEIGHT))
		slice.panel.Size = UDim2.fromScale(1 / COLUMNS, height / (2 * HALF_HEIGHT))
		slice.gradient.Color = ColorSequence.new(colors)
		slice.gradient.Transparency = NumberSequence.new(transparency)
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
	local orientation = CFrame.lookAlong(Vector3.zero, -art.Direction)
	local camera = workspace.CurrentCamera
	if camera then
		canvas.CFrame = orientation + camera.CFrame.Position + art.Direction * SKY_DEPTH
	end
	canvas.Parent = workspace
	local opening, gazeX, gazeY = 0, 0, 0
	local lastOpening, lastGazeX, lastGazeY, lastPulse = 0, 0, 0, 0
	local nextDraw = 0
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

		if now < nextDraw and not resetting then
			return
		end
		local aperture = math.round(opening * 160)
		local pixelX = if aperture > 0 then math.round(gazeX * COLUMNS) else 0
		local pixelY = if aperture > 0 then math.round(gazeY * COLUMNS) else 0
		local pulse = if warning and remaining <= 2 then math.round((0.5 + 0.5 * math.sin(now * 9)) * 12) else 0
		if lastOpening ~= aperture or lastGazeX ~= pixelX or lastGazeY ~= pixelY or lastPulse ~= pulse then
			paintEye(slices, aperture / 160, pixelX / COLUMNS, pixelY / COLUMNS, pulse / 12)
			lastOpening, lastGazeX, lastGazeY, lastPulse = aperture, pixelX, pixelY, pulse
			nextDraw = now + DRAW_INTERVAL
		end
	end)
end
