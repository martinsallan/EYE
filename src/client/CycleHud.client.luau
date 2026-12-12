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
local ui = require(script.Parent.Enamel)
local mint, light = ui.mint, ui.ivory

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

local hud = require(script.Parent.Instruments)(gui, restart, vehicle)
local panel, cue = hud.panel, hud.cue
local records = gui.Parent:WaitForChild("CityRecords")
if chapter then
	task.spawn(require(script.Parent.RoadAudio), gui, vehicle, config)
end

local alert = Instance.new("Sound")
alert.Name = "EyeAlert"
alert.SoundId = "rbxasset://sounds/electronicpingshort.wav"
alert.Volume = 0.65
alert.Parent = SoundService

local previousMatch
local previousState
local previousFieldActive
local previousUrgent
local alertVersion = 0
local signals = {
	Won = { 0.84, 1.06, 1.26, 1.68 },
	Lost = { 0.68, 0.51, 0.34 },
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
	gui:SetAttribute("AlertUntil", os.clock() + 1.1)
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

local function roadHint()
	local z = vehicle:GetPivot().Position.Z
	local exit = vehicle:GetAttribute("ExitFuelZ")
	local village = vehicle:GetAttribute("VillageFuelZ")
	local cache = vehicle:GetAttribute("CacheFuelZ")
	local cut = vehicle:GetAttribute("AscentFuelZ")
	if not (exit and village and cache and cut) then
		return "Siga até o Posto do Viaduto."
	end
	if z > exit + 95 then
		return "Siga a avenida. Solte o acelerador para frear."
	elseif z > exit - 30 then
		return "Posto da saída. Desça para buscar combustível."
	elseif z > village + 100 then
		return "Procure a caixa d’água do povoado."
	elseif z > cache - 35 then
		return "Povoado · Armazém, abrigo e Casa Seca."
	elseif z > cut + 100 then
		return "Siga até o corte de rocha."
	elseif z > cut - 35 then
		return "Última parada antes do viaduto."
	else
		return "Chegue de carro ao Posto do Viaduto."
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
	local refuel = if seat then "Desça e leve o galão à tampa dourada."
		elseif touch or gamepad then "Abasteça na tampa dourada atrás do carro."
		else "Use R na tampa dourada atrás do carro."
	local nearby = root and (root.Position - vehicle:GetPivot().Position).Magnitude <= 15
	hud.layout(match, touch, active or nearby or not chapter, records.Enabled, carrying)
	hud.eye.Text = if warning then "ABRE EM" elseif awake then "FECHA EM" else "AVISO EM"
	hud.time.Text = ("%02d s"):format(seconds)
	local duration = if warning then config.WarningSeconds elseif awake then config.AwakeSeconds else config.SleepSeconds
	local color = if awake then ui.danger elseif warning then ui.amber else light
	hud.eye.TextColor3 = color
	hud.time.TextColor3 = if urgent and math.sin(now * 12) > 0 then ui.danger else color
	hud.phase(remaining / duration, color)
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
	cue.TextColor3 = if awake and exposureState == "Open" then ui.danger elseif warning then ui.amber else light
	if awake and not fieldActive then
		cue.Text = if carrying then refuel elseif exposureState == "Shelter" then "Campo sem energia. O abrigo só reduz o risco."
			else "Sem energia! Procure um galão ou abrigo."
	elseif awake and exposureState ~= "Field" then
		cue.Text = if exposureState == "Shelter" then "Proteção parcial. O campo bloqueia a petrificação."
			else "Exposição! Entre no contorno iluminado."
	elseif fieldShort then
		cue.Text = if carrying then refuel else "O campo vai cair antes do fechamento."
	elseif awake then
		cue.Text = "Fique no campo até o Olho fechar."
	elseif active and fuel == 0 then
		cue.Text = if carrying then refuel else "Tanque vazio. Procure um galão."
	elseif warning then
		cue.Text = if shortAtOpening then "Reserva insuficiente para toda a abertura."
			elseif seat then "O carro vai parar quando o Olho abrir."
			else "Volte ao contorno amarelo antes da abertura."
	elseif carrying and not moving then
		cue.Text = if fuel >= config.TankCapacity then "Tanque cheio. Guarde o galão." else refuel
	elseif piloting then
		cue.Text = if moving then roadHint() else driveHint
	elseif passenger then
		cue.Text = if active then roadHint() else "Aguarde o piloto partir."
	elseif active then
		cue.Text = if moving then "Pare perto de um galão para coletar."
			else "Colete combustível a pé ou volte a pilotar."
	elseif chapter then
		cue.Text = if not nearby then "Vá até a oficina e pegue o carro."
			elseif touch then "Pegue o carro da oficina. Toque em Embarcar."
			elseif gamepad then "Pegue o carro da oficina. Use o botão indicado para embarcar."
			else "Pegue o carro da oficina. Embarque com E."
	else
		cue.Text = if touch then "Toque em Embarcar e depois em Avançar." else "Embarque com E e avance com F."
	end

	local ratio = fuel / config.TankCapacity
	local tint = if fuel == 0 or emptySoon then ui.danger elseif fieldShort or shortAtOpening or fuel <= 20 then ui.amber else light
	hud.tank.Text = if fuel == 0 then "TANQUE VAZIO"
		elseif fuel <= 20 then ("RESERVA     %.1f%%"):format(100*ratio)
		else ("TANQUE     %.1f%%"):format(100*ratio)
	hud.tank.TextColor3 = tint
	hud.reserve(ratio, if fuel <= 20 then ui.danger else ui.amber)
	local recovering = awake and fieldActive and vehicleStone > 0
	local fieldName = if fieldShort then "CAI EM" elseif fieldActive then "CAMPO ATIVO"
		elseif warning then "EM ESPERA" else "CAMPO"
	hud.field.Text = if fuel == 0 then "SEM ENERGIA" else ("%s   %.1f s"):format(fieldName, autonomy)
	hud.field.TextColor3 = if fieldShort or fuel == 0 or shortAtOpening then tint elseif fieldActive then mint else light
	hud.condition.Text = if vehicleStone > 0 then ("%s   %d%%"):format(if recovering then "PEDRA NO CARRO ↓" else "CARRO EM PEDRA", math.floor(vehicleStone*100))
		elseif rate < config.FieldFuelPerSecond then "GERADOR EFICIENTE" else "GERADOR PADRÃO"
	hud.condition.TextColor3 = if recovering then mint elseif vehicleStone > 0 then ui.danger else light
	hud.exposure.Text = if exposureState == "Field" then "PROTEÇÃO TOTAL"
		elseif exposureState == "Shelter" then "ABRIGO PARCIAL"
		elseif exposureState == "Open" then "EXPOSIÇÃO!" else "VOCÊ"
	hud.exposure.TextColor3 = if exposureState == "Open" then ui.danger elseif exposureState == "Shelter" then ui.amber
		elseif exposureState == "Field" then mint else light
	hud.stone.Text = ("PETRIFICAÇÃO   %d%%"):format(math.floor(petrification*100))
	hud.crust(petrification, if exposureState == "Open" then ui.danger else light)
	hud.cargo.Text = if carrying then "GALÃO EM MÃOS   /   TAMPA TRASEIRA"
		elseif not chapter then "TORRE DO ECLIPSE" elseif not active then "01   /   OFICINA DA NINA"
		elseif piloting then "PILOTO   /   POSTO DO VIADUTO"
		elseif passenger then "PASSAGEIRO   /   POSTO DO VIADUTO" else "01   /   POSTO DO VIADUTO"

	if active and previousState then
		if previousState ~= state then
			playAlert(if warning then "warning" elseif awake then "open" else "close",
				if warning then 0.85 elseif awake then 0.55 else 1.2)
		elseif awake and previousFieldActive ~= fieldActive then
			playAlert(if fieldActive then "restored" else "lost", if fieldActive then 1.35 else 0.65)
		elseif urgent and not previousUrgent then
			playAlert("urgent", 1.05)
		end
	elseif not active and match ~= previousMatch then
		alert:Stop()
		alertVersion += 1
		if ended then
			playAlert(match, if match == "Won" then 1.4 else 0.5)
		else
			gui:SetAttribute("AlertUntil", nil)
		end
	end
	previousMatch = match
	previousState = state
	previousFieldActive = fieldActive
	previousUrgent = urgent
end

if chapter then
	local previewButton
	if RunService:IsStudio() then
		previewButton = ui.button(panel, "EyePreview", "Teste visual · Iniciar abertura")
		previewButton.AnchorPoint = Vector2.new(1, 0)
		previewButton.Position = UDim2.new(1, -12, 0, 9)
		previewButton.Size = UDim2.fromOffset(244, 34)
		previewButton.TextSize = 13
		local function updatePreview()
			local state = vehicle:GetAttribute("MatchState")
			previewButton.Visible = (state == "Ready" or state == "Active") and gui.AbsoluteSize.X >= 900
				and gui.AbsoluteSize.Y >= 480 and UserInputService.PreferredInput ~= Enum.PreferredInput.Touch
		end
		UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updatePreview)
		vehicle:GetAttributeChangedSignal("MatchState"):Connect(updatePreview)
		gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updatePreview)
		updatePreview()
	end
	task.spawn(require(script.Parent.ColossalEye), scene, vehicle, config, previewButton)
	task.spawn(require(script.Parent.CityOpening), player, scene, vehicle, gui, panel)
end

while gui.Parent do
	render()
	task.wait(0.1)
end
