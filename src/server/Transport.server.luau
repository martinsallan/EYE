local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local SPEED = 8 -- studs por segundo
local BOARD_DISTANCE = 9

local scene = workspace:FindFirstChild("TheEyeTransportTest")
if not scene then
	warn("[THE EYE] Importe a cena TheEyeTransportTest para testar o transporte.")
	return
end

local vehicle = scene.Vehicle
local driverSeat = vehicle.DriverSeat
local passengerSeat = vehicle.PassengerSeat
local origin = vehicle:GetPivot()
local route = scene.Route.Finish.Position - scene.Route.Start.Position
local length = route.Magnitude
assert(length > 0, "A rota de teste precisa ter comprimento positivo.")

local distance = 0
local moving = false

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
	drive.Enabled = not arrived and driverSeat.Occupant ~= nil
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
		or distance >= length then
		return
	end
	moving = not moving
	refreshControls()
end)

refreshControls()

RunService.Heartbeat:Connect(function(dt)
	if not moving then
		return
	end
	distance = math.min(distance + SPEED * dt, length)
	vehicle:PivotTo(origin + route.Unit * distance)
	if distance >= length then
		moving = false
		refreshControls()
	end
end)
