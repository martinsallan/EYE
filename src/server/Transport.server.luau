local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local config = require(ReplicatedStorage.TheEyeShared.CycleConfig)
local BOARD_DISTANCE = 9

local scene = workspace:FindFirstChild("TheEyeTransportTest")
if not scene then
	warn("[THE EYE] Importe a cena TheEyeTransportTest para testar o transporte.")
	return
end

local vehicle = scene.Vehicle
vehicle.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local driverSeat = vehicle.DriverSeat
local passengerSeat = vehicle.PassengerSeat
local origin = vehicle:GetPivot()
local route = scene.Route.Finish.Position - scene.Route.Start.Position
local length = route.Magnitude
assert(length > 0, "A rota de teste precisa ter comprimento positivo.")
vehicle:SetAttribute("EyeMarkerPosition", scene.Route.Finish.Position + Vector3.new(0, 17, 0))

local field = Instance.new("Part")
field.Name = "ProtectionVolume"
field.Size = config.FieldSize
field.CFrame = origin * config.FieldOffset
field.Anchored = true
field.CanCollide = false
field.CanTouch = false
field.CanQuery = false
field.Transparency = 1
field.Parent = vehicle

local outline = Instance.new("SelectionBox")
outline.Name = "FieldBoundary"
outline.Adornee = field
outline.Color3 = Color3.fromRGB(92, 245, 212)
outline.SurfaceColor3 = outline.Color3
outline.SurfaceTransparency = 0.93
outline.LineThickness = 0.045
outline.Visible = false
outline.Parent = field

local distance = 0
local moving = false
local fuel = config.TankCapacity
local state = "Adormecido"
local phaseEnd = 0
local lastUpdate = 0
local cycleComplete = false
local fieldActive = false

local function publishField()
	fieldActive = state == "Acordado" and fuel > 0
	outline.Visible = fieldActive
	vehicle:SetAttribute("FieldActive", fieldActive)
end

local function publishPhase()
	vehicle:SetAttribute("EyeState", state)
	vehicle:SetAttribute("PhaseEnd", phaseEnd)
	vehicle:SetAttribute("CycleComplete", cycleComplete)
end

local function publishFuel()
	-- Arredonda para cima para que a reserva só mostre zero ao esgotar.
	vehicle:SetAttribute("Fuel", math.ceil(fuel * 10) / 10)
end

local function updateExposure(seconds, protectedSeconds)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root then
			continue
		end

		local offset = field.CFrame:PointToObjectSpace(root.Position)
		local half = field.Size / 2
		local inside = math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y
			and math.abs(offset.Z) <= half.Z
		local exposedSeconds = seconds - (if inside then protectedSeconds else 0)
		local petrification = math.min(1, (character:GetAttribute("Petrification") or 0)
			+ exposedSeconds * config.PetrificationPerSecond)
		character:SetAttribute("Petrification", petrification)
		character:SetAttribute("Exposed", state == "Acordado" and not (inside and fieldActive))
		if petrification > 0 then
			local stone = character:FindFirstChild("EyePetrification")
			if not stone then
				stone = Instance.new("Highlight")
				stone.Name = "EyePetrification"
				stone.DepthMode = Enum.HighlightDepthMode.Occluded
				stone.FillColor = Color3.fromRGB(137, 143, 152)
				stone.OutlineTransparency = 1
				stone.Parent = character
			end
			stone.FillTransparency = 1 - 0.9 * petrification
		end
	end
end

local function createPrompt(parent, name, objectText, key, distanceLimit)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = name
	prompt.ObjectText = objectText
	prompt.KeyboardKeyCode = key
	prompt.MaxActivationDistance = distanceLimit
	prompt.RequiresLineOfSight = false
	prompt.Parent = parent
	return prompt
end

local drive = createPrompt(driverSeat, "Drive", "Piloto · Espaço para sair", Enum.KeyCode.F, BOARD_DISTANCE)
local boardPrompts = {}

local function refreshControls()
	local arrived = distance >= length
	vehicle:SetAttribute("Motion", if arrived then "Arrived" elseif moving then "Moving" else "Stopped")
	drive.ActionText = if moving then "Parar" else "Avançar"
	drive.Enabled = not arrived and fuel > 0 and state ~= "Acordado" and driverSeat.Occupant ~= nil
	for seat, prompt in boardPrompts do
		prompt.Enabled = not moving and seat.Occupant == nil
	end
end

for _, seat in { driverSeat, passengerSeat } do
	local label = if seat == driverSeat then "Piloto" else "Passageiro"
	local board = createPrompt(seat, "Board", label, Enum.KeyCode.E, BOARD_DISTANCE)
	board.ActionText = "Embarcar"
	boardPrompts[seat] = board

	board.Triggered:Connect(function(player)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if moving or seat.Occupant or not humanoid or humanoid.Health <= 0 or humanoid.SeatPart
			or not root or (root.Position - seat.Position).Magnitude > BOARD_DISTANCE then
			return
		end
		seat:Sit(humanoid)
	end)

	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		if seat == driverSeat and not driverSeat.Occupant then
			moving = false
		end
		refreshControls()
	end)
end

drive.Triggered:Connect(function(player)
	local occupant = driverSeat.Occupant
	if not occupant or occupant.Health <= 0 or Players:GetPlayerFromCharacter(occupant.Parent) ~= player
		or distance >= length or fuel <= 0 or state == "Acordado" then
		return
	end
	moving = not moving
	if moving and phaseEnd == 0 and not cycleComplete then
		lastUpdate = workspace:GetServerTimeNow()
		phaseEnd = lastUpdate + config.SleepSeconds
		publishPhase()
	end
	refreshControls()
end)

publishPhase()
publishFuel()
publishField()
refreshControls()

local function simulate(seconds)
	if state == "Acordado" then
		local protectedSeconds = math.min(seconds, fuel / config.FieldFuelPerSecond)
		fuel = math.max(0, fuel - config.FieldFuelPerSecond * seconds)
		publishFuel()
		if fieldActive and fuel == 0 then
			publishField()
		end
		updateExposure(seconds, protectedSeconds)
	elseif moving then
		local step = math.min(config.VehicleSpeed * seconds, length - distance, fuel / config.FuelPerStud)
		distance += step
		fuel = math.max(0, fuel - step * config.FuelPerStud)
		vehicle:PivotTo(origin + route.Unit * distance)
		publishFuel()
		if distance >= length or fuel == 0 then
			moving = false
			refreshControls()
		end
	end
end

local function advancePhase()
	if state == "Adormecido" then
		state = "Despertando"
		phaseEnd += config.WarningSeconds
	elseif state == "Despertando" then
		state = "Acordado"
		phaseEnd += config.AwakeSeconds
		moving = false
	else
		state = "Adormecido"
		phaseEnd = 0
		cycleComplete = true
	end
	publishPhase()
	publishField()
	refreshControls()
	updateExposure(0, 0)
end

RunService.Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()
	if lastUpdate == 0 then
		lastUpdate = now
	end
	while phaseEnd > 0 and now >= phaseEnd do
		simulate(phaseEnd - lastUpdate)
		lastUpdate = phaseEnd
		advancePhase()
	end
	simulate(now - lastUpdate)
	lastUpdate = now
end)
