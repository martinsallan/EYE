local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local configs = require(ReplicatedStorage.TheEyeShared.CycleConfig)
local player = Players.LocalPlayer
local sceneName = workspace:GetAttribute("JourneyScene")
while not sceneName do
	workspace:GetAttributeChangedSignal("JourneyScene"):Wait()
	sceneName = workspace:GetAttribute("JourneyScene")
end
local chapter = sceneName == "TheEyeChapter01"
local chapterSignals = if chapter then require(script.Parent.ChapterSignals) else nil
local config = if chapter then configs.Chapter else configs.Reference
local scene = workspace:WaitForChild(sceneName)
local vehicle = scene:WaitForChild("Vehicle")
local restart = vehicle:WaitForChild("RestartJourney")
local fieldVolume = vehicle:WaitForChild("ProtectionVolume")
local palette = {
	Adormecido = Color3.fromRGB(133, 194, 255),
	Despertando = Color3.fromRGB(255, 207, 110),
	Acordado = Color3.fromRGB(255, 136, 121),
}
local mint = Color3.fromRGB(92, 245, 212)
local light = Color3.fromRGB(229, 235, 245)
local muted = Color3.fromRGB(183, 195, 208)

local returnBoundary = Instance.new("SelectionBox")
returnBoundary.Name = "ReturnBoundary"
returnBoundary.Adornee = fieldVolume
returnBoundary.SurfaceTransparency = 1
returnBoundary.LineThickness = 0.035
returnBoundary.Visible = false
returnBoundary.Parent = fieldVolume

local drawField, drawReferenceEye
if chapterSignals then
	drawField = chapterSignals.fieldAppearance(fieldVolume)
	task.spawn(require(script.Parent.VehicleEffects), vehicle, config)
else
	local eyeAnchor = Instance.new("Attachment")
	eyeAnchor.Name = "EyeMarkerAnchor"
	eyeAnchor.Parent = workspace.Terrain

	local eyeMarker = Instance.new("BillboardGui")
	eyeMarker.Name = "EyeMarker"
	eyeMarker.Adornee = eyeAnchor
	eyeMarker.Size = UDim2.fromOffset(124, 64)
	eyeMarker.MaxDistance = 200
	eyeMarker.LightInfluence = 0
	eyeMarker.Parent = eyeAnchor

	local lid = Instance.new("Frame")
	lid.AnchorPoint = Vector2.new(0.5, 0.5)
	lid.Position = UDim2.fromScale(0.5, 0.5)
	lid.ClipsDescendants = true
	lid.Parent = eyeMarker
	local lidCorners = Instance.new("UICorner")
	lidCorners.CornerRadius = UDim.new(0.5, 0)
	lidCorners.Parent = lid

	local pupil = Instance.new("Frame")
	pupil.AnchorPoint = Vector2.new(0.5, 0.5)
	pupil.Position = UDim2.fromScale(0.5, 0.5)
	pupil.Size = UDim2.fromOffset(26, 40)
	pupil.BackgroundColor3 = Color3.fromRGB(17, 23, 33)
	pupil.Parent = lid
	local pupilCorners = Instance.new("UICorner")
	pupilCorners.CornerRadius = UDim.new(0.5, 0)
	pupilCorners.Parent = pupil

	drawReferenceEye = function(state, warning, progress, pulse)
		local position = vehicle:GetAttribute("EyeMarkerPosition")
		eyeMarker.Enabled = position ~= nil
		if position then
			eyeAnchor.WorldPosition = position
		end
		lid.BackgroundColor3 = palette[state]
		lid.Size = UDim2.fromOffset(116, if state == "Acordado" then 54
			elseif warning then 10 + 32 * progress else 5)
		lid.BackgroundTransparency = 0.36 * pulse
		pupil.Visible = state ~= "Adormecido"
	end
end

local gui = Instance.new("ScreenGui")
gui.Name = "EyeCycle"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "CyclePanel"
panel.Position = UDim2.fromOffset(12, 12)
panel.Size = UDim2.new(1, -24, 0, 184)
panel.BackgroundColor3 = Color3.fromRGB(21, 27, 32)
panel.Parent = gui
local widthLimit = Instance.new("UISizeConstraint")
widthLimit.MaxSize = Vector2.new(344, math.huge)
widthLimit.Parent = panel
local corners = Instance.new("UICorner")
corners.CornerRadius = UDim.new(0, 7)
corners.Parent = panel
local border = Instance.new("UIStroke")
border.Thickness = 1
border.Transparency = 0.25
border.Parent = panel

local function label(name, y, height, size, font)
	local text = Instance.new("TextLabel")
	text.Name = name
	text.Position = UDim2.fromOffset(14, y)
	text.Size = UDim2.new(1, -28, 0, height)
	text.BackgroundTransparency = 1
	text.TextColor3 = light
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Font = font
	text.TextSize = size
	text.Parent = panel
	return text
end

local eye = label("EyeState", 7, 23, 18, Enum.Font.GothamBold)
local cue = label("Cue", 32, 42, 14, Enum.Font.GothamMedium)
cue.TextWrapped = true
cue.TextYAlignment = Enum.TextYAlignment.Top
local tank = label("Fuel", 75, 18, 14, Enum.Font.GothamBold)
local field = label("Field", 102, 18, 14, Enum.Font.GothamBold)
local exposure = label("Exposure", 122, 18, 14, Enum.Font.GothamMedium)
local condition = label("VehicleCondition", 141, 18, 14, Enum.Font.GothamMedium)
local cargo = label("Cargo", 160, 18, 14, Enum.Font.GothamMedium)
cargo.TextColor3 = muted
cargo.TextWrapped = true
cargo.TextYAlignment = Enum.TextYAlignment.Top

local retry = Instance.new("TextButton")
retry.Name = "Restart"
retry.Position = UDim2.fromOffset(14, 184)
retry.Size = UDim2.new(1, -28, 0, 44)
retry.BackgroundColor3 = mint
retry.TextColor3 = panel.BackgroundColor3
retry.Text = "Reiniciar partida"
retry.Font = Enum.Font.GothamBold
retry.TextSize = 15
retry.Visible = false
retry.Parent = panel
retry.Activated:Connect(function()
	restart:FireServer(vehicle:GetAttribute("Round"))
end)

local track = Instance.new("Frame")
track.Name = "FuelTrack"
track.Position = UDim2.fromOffset(14, 95)
track.Size = UDim2.new(1, -28, 0, 5)
track.BorderSizePixel = 0
track.BackgroundColor3 = Color3.fromRGB(54, 65, 81)
track.Parent = panel
local reserve = Instance.new("Frame")
reserve.Name = "Reserve"
reserve.BorderSizePixel = 0
reserve.Parent = track

local alert = Instance.new("Sound")
alert.Name = "EyeAlert"
alert.SoundId = "rbxasset://sounds/electronicpingshort.wav"
alert.Volume = 0.65
alert.Parent = SoundService

local previousState
local previousFieldActive
local previousUrgent
local alertVersion = 0
local signals = {
	warning = { 0.78, 1.05 },
	urgent = { 1.32, 1.32, 1.47 },
	open = { 0.61, 0.48 },
	close = { 0.95, 0.79 },
	lost = { 0.82, 0.56, 0.49 },
	restored = { 0.95, 1.22, 1.55 },
}

local function beat(speed)
	alert:Stop()
	alert.PlaybackSpeed = speed
	alert:Play()
end

local function playAlert(signal, referenceSpeed)
	if not chapter then
		beat(referenceSpeed)
		return
	end
	alertVersion += 1
	local version = alertVersion
	for index, speed in signals[signal] do
		if index == 1 then
			beat(speed)
		else
			task.delay((index - 1) * 0.24, function()
				if alertVersion == version then
					beat(speed)
				end
			end)
		end
	end
end

local function render()
	local state = vehicle:GetAttribute("EyeState") or "Adormecido"
	local deadline = vehicle:GetAttribute("PhaseEnd") or 0
	local match = vehicle:GetAttribute("MatchState")
	local active = match == "Active"
	local now = workspace:GetServerTimeNow()
	local remaining = math.max(0, deadline - now)
	local seconds = math.ceil(remaining)
	local fuel = vehicle:GetAttribute("Fuel") or config.StartingFuel
	local rate = vehicle:GetAttribute("FieldFuelRate") or config.FieldFuelPerSecond
	local autonomy = fuel / rate
	local fieldActive = vehicle:GetAttribute("FieldActive")
	local character = player.Character
	local exposureState = character and character:GetAttribute("Exposure")
	local vehicleStone = vehicle:GetAttribute("VehiclePetrification") or 0
	local petrification = character and character:GetAttribute("Petrification") or 0
	local moving = vehicle:GetAttribute("Motion") == "Moving"
	local warning = active and state == "Despertando"
	local awake = active and state == "Acordado"
	local shortAtOpening = warning and fuel > 0 and autonomy < config.AwakeSeconds
	local fieldShort = awake and fieldActive and autonomy < remaining
	local urgent = warning and remaining <= 2
	local emptySoon = fieldShort and autonomy <= 2
	local carrying = player:GetAttribute("CarryingFuel")
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local gamepad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	local seat = humanoid and humanoid.SeatPart
	local piloting = chapter and seat and seat == vehicle:FindFirstChild("DriverSeat")
	local passenger = chapter and seat and seat == vehicle:FindFirstChild("PassengerSeat")
	local driveHint = if touch then "Use as setas na tela para dirigir."
		elseif gamepad then "Dirija com o direcional." else "Dirija com WASD ou setas. Espaço para sair."
	local refuel = if touch then "Toque em Abastecer junto ao tanque." else "Abasteça com R junto ao tanque."

	eye.Text = if warning then ("Olho abre em %d s"):format(seconds)
		elseif awake then ("Olho fecha em %d s"):format(seconds)
		elseif active then ("Olho dorme · Aviso em %d s"):format(seconds)
		else "Olho · " .. state
	eye.TextColor3 = palette[state]
	border.Color = palette[state]
	if drawField then
		drawField(warning or awake, awake and fieldActive, fuel == 0)
	else
		local progress = math.clamp(1 - remaining / config.WarningSeconds, 0, 1)
		local pulse = if urgent then 0.5 + 0.5 * math.sin(now * 12) else 0
		drawReferenceEye(state, warning, progress, pulse)
		returnBoundary.Visible = warning or (awake and not fieldActive)
		returnBoundary.Color3 = if fuel == 0 then palette.Acordado else palette.Despertando
	end

	local ended = match == "Won" or match == "Lost"
	local foundRecords = chapter and match == "Won"
	retry.Visible = ended
	cargo.Size = UDim2.new(1, -28, 0, if foundRecords then 36 else 18)
	retry.Position = UDim2.fromOffset(14, if foundRecords then 200 else 184)
	panel.Size = UDim2.new(1, -24, 0, if foundRecords then 253 elseif ended then 237 else 184)
	if match == "Won" then
		local destination = vehicle:GetAttribute("Destination")
		cue.Text = if destination then "Capítulo concluído! Você chegou " .. destination .. "."
			else "Vitória! Você chegou à Torre do Eclipse."
	elseif match == "Lost" then
		cue.Text = "Derrota. O veículo petrificou por completo."
	elseif match == "Resetting" then
		cue.Text = "Reiniciando a partida…"
	elseif awake and not fieldActive then
		cue.Text = if carrying then refuel else "Campo sem energia. Busque um galão."
	elseif fieldShort then
		cue.Text = "A reserva acaba antes de o Olho fechar."
	elseif awake then
		cue.Text = if exposureState == "Shelter" then "O abrigo reduz a petrificação. O campo protege por completo."
			elseif exposureState == "Field" then "Fique no contorno verde até o Olho fechar."
			else "Entre no contorno verde para se proteger."
	elseif active and fuel == 0 then
		cue.Text = if carrying then refuel else "Tanque vazio. Busque um galão."
	elseif warning then
		cue.Text = if chapter then "Volte ao contorno amarelo. O campo liga na abertura."
			else "Volte ao perímetro amarelo. O campo liga quando o Olho abrir."
	elseif piloting then
		cue.Text = if moving then "Solte o acelerador para parar." else driveHint
	elseif passenger then
		cue.Text = if active then "O piloto está no controle da viagem." else "Aguarde o piloto partir."
	elseif active then
		cue.Text = if moving then "Pare perto de um galão para coletar."
			else "Colete combustível a pé ou volte a pilotar."
	elseif chapter then
		cue.Text = if root and (root.Position - vehicle:GetPivot().Position).Magnitude > 15 then "Vá até a oficina e pegue o carro."
			elseif touch then "Pegue o carro da oficina. Toque em Embarcar."
			elseif gamepad then "Pegue o carro da oficina. Use o botão indicado para embarcar."
			else "Pegue o carro da oficina. Embarque com E."
	else
		cue.Text = if touch then "Toque em Embarcar e depois em Avançar." else "Embarque com E e avance com F."
	end

	tank.Text = ("Tanque %.1f%%  ·  Autonomia %.1f s"):format(100 * fuel / config.TankCapacity, autonomy)
	reserve.Size = UDim2.fromScale(fuel / config.TankCapacity, 1)
	reserve.BackgroundColor3 = if fuel == 0 or emptySoon then palette.Acordado
		elseif fieldShort or shortAtOpening or fuel <= 20 then palette.Despertando else mint
	local recovering = awake and fieldActive and vehicleStone > 0
	field.Text = if fieldShort then ("Campo cai em %.1f s"):format(autonomy)
		elseif recovering then "Campo restaurado"
		elseif fieldActive then "Campo ativo · Veículo parado"
		elseif fuel == 0 then "Campo sem energia · Tanque vazio"
		elseif shortAtOpening then ("Campo cobre %.1f de %g s"):format(autonomy, config.AwakeSeconds)
		elseif warning then "Campo em espera" else "Campo desligado"
	field.TextColor3 = if fuel == 0 or emptySoon then palette.Acordado
		elseif fieldShort or shortAtOpening then palette.Despertando elseif fieldActive then mint else light
	local protection = if exposureState == "Field" then "Campo"
		elseif exposureState == "Shelter" then "Abrigo parcial"
		elseif exposureState == "Open" then "Exposição!" else "Avatar"
	exposure.Text = ("%s  ·  Petrificação %d%%"):format(protection, math.floor(petrification * 100))
	exposure.TextColor3 = if exposureState == "Open" then palette.Acordado
		elseif exposureState == "Shelter" then palette.Despertando else light
	local conditionText = if recovering then "recuperando"
		elseif awake and not fieldActive then "petrificando"
		elseif rate < config.FieldFuelPerSecond then "gerador eficiente" else "gerador padrão"
	condition.Text = ("Veículo %d%% petrificado  ·  %s"):format(math.floor(vehicleStone * 100), conditionText)
	condition.TextColor3 = if recovering then mint elseif vehicleStone > 0 then palette.Despertando else muted
	cargo.Text = if foundRecords then "Os registros apontam para a Torre do Eclipse."
		elseif active and carrying then (if touch then "Galão em mãos · Abastecer no tanque" else "Galão em mãos · R junto ao tanque")
		elseif chapter and not ended and match ~= "Resetting" then "Destino · Posto do Viaduto"
		else ""

	if active and previousState then
		if previousState ~= state then
			playAlert(if warning then "warning" elseif awake then "open" else "close",
				if warning then 0.85 elseif awake then 0.55 else 1.2)
		elseif awake and previousFieldActive ~= fieldActive then
			playAlert(if fieldActive then "restored" else "lost", if fieldActive then 1.35 else 0.65)
		elseif urgent and not previousUrgent then
			playAlert("urgent", 1.05)
		end
	elseif not active and previousState then
		if alert.IsPlaying then
			alert:Stop()
		end
		alertVersion += 1
	end
	previousState = state
	previousFieldActive = fieldActive
	previousUrgent = urgent
end

if chapter then
	local previewButton
	if RunService:IsStudio() then
		previewButton = Instance.new("TextButton")
		previewButton.Name = "EyePreview"
		previewButton.Position = UDim2.new(0, 0, 1, 8)
		previewButton.Size = UDim2.new(1, 0, 0, 44)
		previewButton.BackgroundColor3 = panel.BackgroundColor3
		previewButton.TextColor3 = light
		previewButton.Font = Enum.Font.GothamBold
		previewButton.TextSize = 14
		previewButton.Text = "Teste visual · Iniciar abertura"
		local buttonCorners = Instance.new("UICorner")
		buttonCorners.CornerRadius = corners.CornerRadius
		buttonCorners.Parent = previewButton
		previewButton.Parent = panel
	end
	task.spawn(require(script.Parent.ColossalEye), scene, vehicle, config, previewButton)
	task.spawn(require(script.Parent.CityOpening), player, scene, vehicle, gui, panel)
end

while gui.Parent do
	render()
	task.wait(0.1)
end
