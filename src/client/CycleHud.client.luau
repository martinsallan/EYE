local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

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
local restart = vehicle:WaitForChild("RestartJourney")
local fieldVolume = vehicle:WaitForChild("ProtectionVolume")
local palette = {
	Adormecido = Color3.fromRGB(133, 194, 255),
	Despertando = Color3.fromRGB(255, 207, 110),
	Acordado = Color3.fromRGB(255, 136, 121),
}
local mint = Color3.fromRGB(92, 245, 212)
local light = Color3.fromRGB(229, 235, 245)

local returnBoundary = Instance.new("SelectionBox")
returnBoundary.Name = "ReturnBoundary"
returnBoundary.Adornee = fieldVolume
returnBoundary.SurfaceTransparency = 1
returnBoundary.LineThickness = 0.035
returnBoundary.Visible = false
returnBoundary.Parent = fieldVolume

local eyeAnchor = Instance.new("Attachment")
eyeAnchor.Name = "EyeMarkerAnchor"
eyeAnchor.Parent = workspace.Terrain

local eyeMarker = Instance.new("BillboardGui")
eyeMarker.Name = "EyeMarker"
eyeMarker.Adornee = eyeAnchor
eyeMarker.Size = UDim2.fromOffset(124, 64)
eyeMarker.MaxDistance = if chapter then 2500 else 200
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

local gui = Instance.new("ScreenGui")
gui.Name = "EyeCycle"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "CyclePanel"
panel.AnchorPoint = Vector2.new(1, 0)
panel.Position = UDim2.new(1, -12, 0, 12)
panel.Size = UDim2.new(1, -24, 0, 205)
panel.BackgroundColor3 = Color3.fromRGB(17, 23, 33)
panel.Parent = gui
local widthLimit = Instance.new("UISizeConstraint")
widthLimit.MaxSize = Vector2.new(380, math.huge)
widthLimit.Parent = panel
local corners = Instance.new("UICorner")
corners.CornerRadius = UDim.new(0, 12)
corners.Parent = panel
local border = Instance.new("UIStroke")
border.Thickness = 2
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

local eye = label("EyeState", 8, 24, 19, Enum.Font.GothamBold)
local cue = label("Cue", 35, 35, 14, Enum.Font.GothamMedium)
cue.TextWrapped = true
cue.TextYAlignment = Enum.TextYAlignment.Top
local tank = label("Fuel", 77, 19, 14, Enum.Font.GothamMedium)
local field = label("Field", 108, 19, 14, Enum.Font.GothamBold)
local exposure = label("Exposure", 133, 19, 14, Enum.Font.GothamMedium)
local condition = label("VehicleCondition", 155, 19, 14, Enum.Font.GothamMedium)
local cargo = label("Cargo", 177, 19, 14, Enum.Font.GothamMedium)

local retry = Instance.new("TextButton")
retry.Name = "Restart"
retry.Position = UDim2.fromOffset(14, 206)
retry.Size = UDim2.new(1, -28, 0, 34)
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
track.Position = UDim2.fromOffset(14, 98)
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

local function playAlert(speed)
	alert:Stop()
	alert.PlaybackSpeed = speed
	alert:Play()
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

	eye.Text = if warning then ("Olho abre em %d s"):format(seconds)
		elseif awake then ("Olho fecha em %d s"):format(seconds)
		elseif active then ("Olho dorme · Aviso em %d s"):format(seconds)
		else "Olho · " .. state
	eye.TextColor3 = palette[state]
	border.Color = palette[state]
	local markerPosition = vehicle:GetAttribute("EyeMarkerPosition")
	eyeMarker.Enabled = markerPosition ~= nil
	if markerPosition then
		eyeAnchor.WorldPosition = markerPosition
	end
	lid.BackgroundColor3 = palette[state]
	local warningProgress = math.clamp(1 - remaining / config.WarningSeconds, 0, 1)
	lid.Size = UDim2.fromOffset(116, if state == "Acordado" then 54
		elseif warning then 10 + 32 * warningProgress else 5)
	lid.BackgroundTransparency = if urgent then 0.18 + 0.18 * math.sin(now * 12) else 0
	pupil.Visible = state ~= "Adormecido"
	returnBoundary.Visible = warning or (awake and not fieldActive)
	returnBoundary.Color3 = if fuel == 0 then palette.Acordado else palette.Despertando

	local ended = match == "Won" or match == "Lost"
	retry.Visible = ended
	panel.Size = UDim2.new(1, -24, 0, if ended then 250 else 205)
	if match == "Won" then
		local destination = vehicle:GetAttribute("Destination")
		cue.Text = if destination then "Capítulo concluído! Você chegou " .. destination .. "."
			else "Vitória! Você chegou à Torre do Eclipse."
	elseif match == "Lost" then
		cue.Text = "Derrota. O veículo petrificou por completo."
	elseif match == "Resetting" then
		cue.Text = "Reiniciando a partida…"
	elseif awake and not fieldActive then
		cue.Text = "Leve um galão ao tanque e abasteça com R para religar o campo."
	elseif fieldShort then
		cue.Text = "A reserva acaba antes de o Olho fechar. Abasteça com R."
	elseif awake then
		cue.Text = "Proteção dentro do contorno verde. Avance quando o Olho fechar."
	elseif active and fuel == 0 then
		cue.Text = "Leve um galão ao tanque e abasteça com R."
	elseif warning then
		cue.Text = "Volte ao perímetro amarelo. O campo liga quando o Olho abrir."
	elseif active then
		cue.Text = if moving then "Avistou um galão? Pare com F para coletar."
			else "Colete combustível a pé ou retome com F."
	else
		cue.Text = "Embarque com E e avance com F."
	end

	tank.Text = ("Reserva %.1f%%  ·  Campo por até %.1f s"):format(100 * fuel / config.TankCapacity, autonomy)
	reserve.Size = UDim2.fromScale(fuel / config.TankCapacity, 1)
	reserve.BackgroundColor3 = if fuel == 0 or emptySoon then palette.Acordado
		elseif fieldShort or shortAtOpening or fuel <= 20 then palette.Despertando else mint
	local recovering = awake and fieldActive and vehicleStone > 0
	field.Text = if fieldShort then ("Campo cai em %.1f s"):format(autonomy)
		elseif recovering then "Campo restaurado · Veículo parado"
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
	condition.TextColor3 = if recovering then mint elseif vehicleStone > 0 then palette.Despertando else light
	cargo.Text = if active and carrying then "Galão em mãos · R junto ao tanque"
		elseif chapter then ("Estrada · %d / %d studs"):format(vehicle:GetAttribute("Distance") or 0,
			math.floor((vehicle:GetAttribute("RouteLength") or 0) + 0.5))
		else ""

	if active then
		if previousState ~= state then
			playAlert(if warning then 0.85 elseif awake then 0.55 else 1.2)
		elseif awake and previousFieldActive ~= fieldActive then
			playAlert(if fieldActive then 1.35 else 0.65)
		elseif urgent and not previousUrgent then
			playAlert(1.05)
		end
	end
	previousState = state
	previousFieldActive = fieldActive
	previousUrgent = urgent
end

while gui.Parent do
	render()
	task.wait(0.1)
end
