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
local config = if chapter then configs.Chapter else configs.Reference
local scene = workspace:WaitForChild(sceneName)
local vehicle = scene:WaitForChild("Vehicle")
local fuelNetwork = if chapter then vehicle:WaitForChild("FuelNetwork") else nil
local stationPump = fuelNetwork and fuelNetwork:FindFirstChild("Viaduct")
local palette = {
	Adormecido = Color3.fromRGB(133, 194, 255),
	Despertando = Color3.fromRGB(255, 207, 110),
	Acordado = Color3.fromRGB(255, 136, 121),
}
local ui = require(script.Parent.Enamel)
local light = ui.ivory

local drawReferenceEye
if chapter then
	task.spawn(require(script.Parent.VehicleEffects), vehicle)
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

local hud = require(script.Parent.Instruments)(gui)
local panel, cue = hud.panel, hud.cue
local records = gui.Parent:WaitForChild("CityRecords")
local survival = if chapter then require(script.Parent.SurvivalHud)(gui, hud, vehicle, config, records) else nil
if chapter then
	task.spawn(require(script.Parent.RoadAudio), gui, vehicle, config)
end

local alert = Instance.new("Sound")
alert.Name = "EyeAlert"
alert.SoundId = "rbxasset://sounds/electronicpingshort.wav"
alert.Volume = 0.65
alert.Parent = SoundService

local previousState
local previousUrgent
local alertVersion = 0
local signals = {
	warning = { 0.78, 1.05 },
	urgent = { 1.32, 1.32, 1.47 },
	open = { 0.61, 0.48 },
	close = { 0.95, 0.79 },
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
	local viaduct = vehicle:GetAttribute("ViaductZ")
	if not (exit and village and cache and cut and viaduct) then
		return "Siga pela estrada."
	end
	if z > exit + 95 then
		return "Siga a avenida. Solte o acelerador para frear."
	elseif z > exit - 30 then
		return "Galão na saída, à direita."
	elseif z > village + 100 then
		return "Procure a caixa d’água do povoado."
	elseif z > cache - 35 then
		return "Povoado · Armazém e Casa Seca."
	elseif z > cut + 100 then
		return "Siga até o corte de rocha."
	elseif z > cut - 35 then
		return "Galão no acostamento."
	elseif z > viaduct + 85 then
		return "Primeiro abrigo no posto sob o viaduto."
	elseif z > viaduct - 22 then
		return "Estacione e entre na loja do posto."
	else
		return "A estrada segue sob o viaduto."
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
	local character = player.Character
	local exposureState = character and character:GetAttribute("Exposure")
	local petrification = character and character:GetAttribute("Petrification") or 0
	local moving = vehicle:GetAttribute("Motion") == "Moving"
	local warning = active and state == "Despertando"
	local awake = active and state == "Acordado"
	local urgent = warning and remaining <= 2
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
	local canAmount = player:GetAttribute("CanAmount") or 0
	local refuel = if chapter and canAmount == 0 then "Encha na bomba ou extraia da sucata."
		elseif seat then "Desça e leve o galão à tampa dourada."
		elseif touch or gamepad then "Abasteça na tampa dourada atrás do carro."
		elseif chapter then "Segure R na tampa dourada atrás do carro."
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
	if drawReferenceEye then
		local progress = math.clamp(1 - remaining / config.WarningSeconds, 0, 1)
		local pulse = if urgent then 0.5 + 0.5 * math.sin(now * 12) else 0
		drawReferenceEye(state, warning, progress, pulse)
	end

	local sheltered = exposureState == "Shelter"
	local viaduct = vehicle:GetAttribute("ViaductZ")
	local atStation = root and viaduct and math.abs(root.Position.Z - viaduct) < 55
	cue.TextColor3 = if exposureState == "Open" then ui.danger elseif warning then ui.amber else light
	if sheltered then
		cue.Text = if awake or warning then "Fique na loja até o Olho fechar."
			elseif petrification > 0 then "A pedra está recuando."
			elseif stationPump and not stationPump:GetAttribute("Online") then "Religue a bomba atrás do balcão."
			elseif stationPump and stationPump:GetAttribute("Amount") > 0 then "Leve um galão até a bomba no pátio."
			else "Volte ao carro para seguir viagem."
	elseif awake then
		cue.Text = if seat then "O carro não protege. Entre na loja!"
			elseif atStation then "Entre na loja do posto!"
			else "Exposição ao Olho! Procure abrigo."
	elseif active and fuel == 0 then
		cue.Text = if carrying then refuel else "Tanque vazio. Procure um galão."
	elseif warning then
		cue.Text = if atStation then "Entre na loja do posto!" else "Procure abrigo no Posto do Viaduto."
	elseif carrying and not moving then
		cue.Text = if fuel >= config.TankCapacity then "Tanque cheio. Abasteça mais tarde." else refuel
	elseif active and atStation and not seat then
		cue.Text = "A loja do posto protege contra o Olho."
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
	local tint = if fuel == 0 then ui.danger elseif fuel <= 20 then ui.amber else light
	hud.tank.Text = if fuel == 0 then "TANQUE VAZIO"
		elseif fuel <= 20 then ("RESERVA     %.1f%%"):format(100*ratio)
		else ("TANQUE     %.1f%%"):format(100*ratio)
	hud.tank.TextColor3 = tint
	hud.reserve(ratio, if fuel <= 20 then ui.danger else ui.amber)
	hud.exposure.Text = if sheltered then "EM ABRIGO"
		elseif exposureState == "Open" then "EXPOSIÇÃO!"
		elseif warning then "ALERTA" elseif petrification > 0 then "RECUPERANDO" else "VOCÊ"
	hud.exposure.TextColor3 = if exposureState == "Open" then ui.danger
		elseif warning and not sheltered then ui.amber else light
	hud.stone.Text = ("PETRIFICAÇÃO   %d%%"):format(math.floor(petrification*100))
	hud.crust(petrification, if exposureState == "Open" then ui.danger else light)
	hud.cargo.Text = if chapter and carrying then ("GALÃO  %.1f / %d   ·   LIVRE  %.1f"):format(canAmount,config.FuelSystem.Capacity,config.FuelSystem.Capacity-canAmount)
		elseif carrying then "GALÃO EM MÃOS   /   TAMPA TRASEIRA"
		elseif not active then "OFICINA DA NINA"
		elseif piloting then "PILOTO   /   TORRE DO ECLIPSE"
		elseif passenger then "PASSAGEIRO   /   TORRE DO ECLIPSE" else "TORRE DO ECLIPSE"

	if survival then
		survival(match, now, seat)
	end
	if not active and previousState then
		alertVersion += 1
		alert:Stop()
	elseif active and previousState then
		if previousState ~= state then
			playAlert(if warning then "warning" elseif awake then "open" else "close",
				if warning then 0.85 elseif awake then 0.55 else 1.2)
		elseif urgent and not previousUrgent then
			playAlert("urgent", 1.05)
		end
	end
	previousState = if active then state else nil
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
