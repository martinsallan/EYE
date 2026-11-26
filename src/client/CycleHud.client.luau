local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local config = require(ReplicatedStorage.TheEyeShared.CycleConfig)
local player = Players.LocalPlayer
local scene = workspace:WaitForChild("TheEyeTransportTest", 10)
if not scene then
	return
end
local vehicle = scene:WaitForChild("Vehicle")
local restart = vehicle:WaitForChild("RestartJourney")
local palette = {
	Adormecido = Color3.fromRGB(133, 194, 255),
	Despertando = Color3.fromRGB(255, 207, 110),
	Acordado = Color3.fromRGB(255, 136, 121),
}
local mint = Color3.fromRGB(92, 245, 212)
local light = Color3.fromRGB(229, 235, 245)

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

local gui = Instance.new("ScreenGui")
gui.Name = "EyeCycle"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "CyclePanel"
panel.AnchorPoint = Vector2.new(1, 0)
panel.Position = UDim2.new(1, -12, 0, 12)
panel.Size = UDim2.new(1, -24, 0, 188)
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
local cue = label("Cue", 34, 19, 14, Enum.Font.GothamMedium)
local tank = label("Fuel", 60, 19, 14, Enum.Font.GothamMedium)
local field = label("Field", 91, 19, 14, Enum.Font.GothamMedium)
local exposure = label("Exposure", 116, 19, 14, Enum.Font.GothamBold)
local condition = label("VehicleCondition", 138, 19, 14, Enum.Font.GothamMedium)
local cargo = label("Cargo", 160, 19, 14, Enum.Font.GothamMedium)

local retry = Instance.new("TextButton")
retry.Name = "Restart"
retry.Position = UDim2.fromOffset(14, 189)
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
track.Position = UDim2.fromOffset(14, 81)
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
local function render()
	local state = vehicle:GetAttribute("EyeState") or "Adormecido"
	local deadline = vehicle:GetAttribute("PhaseEnd") or 0
	local match = vehicle:GetAttribute("MatchState")
	local seconds = math.max(0, math.ceil(deadline - workspace:GetServerTimeNow()))
	local fuel = vehicle:GetAttribute("Fuel") or config.StartingFuel
	local rate = vehicle:GetAttribute("FieldFuelRate") or config.FieldFuelPerSecond
	local fieldActive = vehicle:GetAttribute("FieldActive")
	local character = player.Character
	local exposureState = character and character:GetAttribute("Exposure")
	local vehicleStone = vehicle:GetAttribute("VehiclePetrification") or 0
	local petrification = character and character:GetAttribute("Petrification") or 0

	eye.Text = "Olho · " .. state
	eye.TextColor3 = palette[state]
	border.Color = palette[state]
	local markerPosition = vehicle:GetAttribute("EyeMarkerPosition")
	eyeMarker.Enabled = markerPosition ~= nil
	if markerPosition then
		eyeAnchor.WorldPosition = markerPosition
	end
	lid.BackgroundColor3 = palette[state]
	lid.Size = UDim2.fromOffset(116, if state == "Acordado" then 54 elseif state == "Despertando" then 24 else 5)
	pupil.Visible = state ~= "Adormecido"
	local ended = match == "Won" or match == "Lost"
	retry.Visible = ended
	panel.Size = UDim2.new(1, -24, 0, if ended then 233 else 188)
	if match == "Won" then
		cue.Text = "Vitória! Você chegou à Torre do Eclipse."
	elseif match == "Lost" then
		cue.Text = "Derrota. O veículo petrificou por completo."
	elseif match == "Resetting" then
		cue.Text = "Reiniciando a partida…"
	elseif state == "Despertando" then
		cue.Text = ("O Olho abre em %ds. Volte ao veículo."):format(seconds)
	elseif state == "Acordado" then
		cue.Text = ("O Olho está aberto por mais %ds."):format(seconds)
	elseif deadline > 0 then
		cue.Text = ("O Olho desperta em %ds."):format(seconds)
	else
		cue.Text = "Embarque com E e avance com F."
	end

	tank.Text = ("Reserva %.1f%%  ·  Campo por até %.1fs"):format(100 * fuel / config.TankCapacity, fuel / rate)
	reserve.Size = UDim2.fromScale(fuel / config.TankCapacity, 1)
	reserve.BackgroundColor3 = if fuel <= 20 then palette.Acordado else mint
	field.Text = if fieldActive then "Campo ativo · Veículo parado"
		elseif fuel == 0 then "Campo indisponível · Tanque vazio" else "Campo desligado"
	field.TextColor3 = if fieldActive then mint else light
	local protection = if exposureState == "Field" then "Campo"
		elseif exposureState == "Shelter" then "Abrigo parcial"
		elseif exposureState == "Open" then "Exposição!" else "Avatar"
	exposure.Text = ("%s  ·  Petrificação %d%%"):format(protection, math.floor(petrification * 100))
	exposure.TextColor3 = if exposureState == "Open" then palette.Acordado
		elseif exposureState == "Shelter" then palette.Despertando else light
	condition.Text = ("Veículo %d%% petrificado  ·  Gerador %s"):format(
		math.floor(vehicleStone * 100), if rate < config.FieldFuelPerSecond then "eficiente" else "padrão")
	condition.TextColor3 = if vehicleStone > 0 then palette.Despertando else light
	cargo.Text = if player:GetAttribute("CarryingFuel") then "Galão em mãos · R para abastecer"
		elseif match == "Active" then "Q coletar  ·  T instalar melhoria" else ""

	if previousState ~= state and state ~= "Adormecido" then
		alert.PlaybackSpeed = if state == "Despertando" then 0.85 else 0.55
		alert:Play()
	end
	previousState = state
end

while gui.Parent do
	render()
	task.wait(0.1)
end
