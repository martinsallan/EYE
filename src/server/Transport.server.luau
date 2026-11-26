local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local configs = require(ReplicatedStorage.TheEyeShared.CycleConfig)
local BOARD_DISTANCE = 9
local INTERACTION_DISTANCE = 7

local chapterScene = workspace:FindFirstChild("TheEyeChapter01")
local chapter = workspace:GetAttribute("UseTransportTest") ~= true and chapterScene
local scene = chapter or workspace:FindFirstChild("TheEyeTransportTest")
if not scene then
	warn("[THE EYE] Importe TheEyeChapter01 ou TheEyeTransportTest.")
	return
end

local config = if chapter then configs.Chapter else configs.Reference
local identity = if chapter then require(script.Parent.ChapterIdentity) else nil
if chapterScene and not chapter then
	chapterScene.WorkshopSpawn.Enabled = false
end
local vehicle = scene.Vehicle
vehicle.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local driverSeat = vehicle.DriverSeat
local passengerSeat = vehicle.PassengerSeat
local origin = vehicle:GetPivot()
local length, poseAt
if chapter then
	length, poseAt = require(script.Parent.RoadRoute)(scene.Route, origin)
	vehicle:SetAttribute("EyeMarkerPosition", scene.Route.EyeMarker.Position)
	vehicle:SetAttribute("Destination", scene.Route.Arrival:GetAttribute("Label"))
else
	local route = scene.Route.Finish.Position - scene.Route.Start.Position
	length = route.Magnitude
	poseAt = function(distance)
		return origin + route.Unit * distance
	end
	vehicle:SetAttribute("EyeMarkerPosition", scene.Route.Finish.Position + Vector3.new(0, 17, 0))
end
assert(length > 0, "A rota de teste precisa ter comprimento positivo.")
vehicle:SetAttribute("RouteLength", length)
workspace:SetAttribute("JourneyScene", scene.Name)
local pickups, upgrade, shelter = require(script.Parent.RouteProps)(scene.Route, config, identity)
if identity then
	identity.dressVehicle(vehicle)
end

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
local fuel = config.StartingFuel
local state = "Adormecido"
local phaseEnd = 0
local lastUpdate = 0
local fieldActive = false
local matchState = "Ready"
local round = 1
local efficient = false
local vehicleStone = 0
local carrying = {}

local restart = Instance.new("RemoteEvent")
restart.Name = "RestartJourney"
restart.Parent = vehicle

local function publishField()
	fieldActive = matchState == "Active" and state == "Acordado" and fuel > 0
	outline.Visible = fieldActive and not chapter
	vehicle:SetAttribute("FieldActive", fieldActive)
end

local function publishPhase()
	vehicle:SetAttribute("EyeState", state)
	vehicle:SetAttribute("PhaseEnd", phaseEnd)
end

local function publishFuel()
	-- Arredonda para cima para que a reserva só mostre zero ao esgotar.
	vehicle:SetAttribute("Fuel", math.ceil(fuel * 10) / 10)
end

local function fieldRate()
	return if efficient then config.EfficientFieldFuelPerSecond else config.FieldFuelPerSecond
end

local function insideVolume(volume, position)
	local offset = volume.CFrame:PointToObjectSpace(position)
	local half = volume.Size / 2
	return math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z
end

local function paintStone(target, amount)
	local stone = target:FindFirstChild("EyePetrification")
	if amount == 0 then
		if stone then
			stone:Destroy()
		end
		return
	end
	if not stone then
		stone = Instance.new("Highlight")
		stone.Name = "EyePetrification"
		stone.DepthMode = Enum.HighlightDepthMode.Occluded
		stone.FillColor = Color3.fromRGB(137, 143, 152)
		stone.OutlineTransparency = 1
		stone.Parent = target
	end
	stone.FillTransparency = 1 - 0.9 * amount
end

local function updateExposure(seconds, protectedSeconds)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root then
			continue
		end

		local insideField = insideVolume(field, root.Position)
		local insideShelter = insideVolume(shelter, root.Position)
		local multiplier = if insideShelter then config.ShelterExposureMultiplier else 1
		local exposedSeconds = seconds - (if insideField then protectedSeconds else 0)
		local petrification = math.min(1, (character:GetAttribute("Petrification") or 0)
			+ exposedSeconds * multiplier * config.PetrificationPerSecond)
		character:SetAttribute("Petrification", petrification)
		local exposure = if matchState ~= "Active" or state ~= "Acordado" then "Safe"
			elseif insideField and fieldActive then "Field"
			elseif insideShelter then "Shelter" else "Open"
		character:SetAttribute("Exposure", exposure)
		paintStone(character, petrification)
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
local deposit = createPrompt(vehicle.Chassis, "Refuel", "Tanque compartilhado", Enum.KeyCode.R, INTERACTION_DISTANCE)
deposit.ActionText = "Abastecer"
upgrade.prompt = createPrompt(upgrade.part, "Upgrade", "Gerador do veículo", Enum.KeyCode.T, INTERACTION_DISTANCE)
upgrade.prompt.ActionText = "Instalar eficiência"
for _, pickup in pickups do
	pickup.prompt = createPrompt(pickup.part, "Collect", "Galão de combustível", Enum.KeyCode.Q, INTERACTION_DISTANCE)
	pickup.prompt.ActionText = "Coletar"
end
local boardPrompts = {}

local function showResource(resource, visible)
	if resource.visual then
		resource.visual.Parent = if visible then resource.part else nil
	else
		resource.part.Transparency = if visible then 0 else 1
	end
	resource.sign.Enabled = visible
	resource.prompt.Enabled = visible and matchState == "Active"
end

local function finished()
	return matchState == "Won" or matchState == "Lost"
end

local function canBoardOrDrive()
	return matchState == "Ready" or matchState == "Active"
end

local function refreshControls()
	vehicle:SetAttribute("Motion", if matchState == "Won" then "Arrived" elseif moving then "Moving" else "Stopped")
	drive.ActionText = if moving then "Parar" else "Avançar"
	drive.Enabled = canBoardOrDrive() and fuel > 0 and state ~= "Acordado" and driverSeat.Occupant ~= nil
	for seat, prompt in boardPrompts do
		prompt.Enabled = canBoardOrDrive() and not moving and seat.Occupant == nil
	end
	deposit.Enabled = matchState == "Active" and not moving and next(carrying) ~= nil
	showResource(upgrade, not efficient)
	for _, pickup in pickups do
		showResource(pickup, not pickup.used and not pickup.carrier)
	end
end

for _, seat in { driverSeat, passengerSeat } do
	-- O embarque pelo prompt evita que um avatar a pé sente ao cruzar o chassi.
	seat.CanTouch = false
	local label = if seat == driverSeat then "Piloto" else "Passageiro"
	local board = createPrompt(seat, "Board", label, Enum.KeyCode.E, BOARD_DISTANCE)
	board.ActionText = "Embarcar"
	boardPrompts[seat] = board

	board.Triggered:Connect(function(player)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not canBoardOrDrive() or moving or seat.Occupant or not humanoid or humanoid.Health <= 0 or humanoid.SeatPart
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

local function canInteract(player, part)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return matchState == "Active" and humanoid and humanoid.Health > 0 and not humanoid.SeatPart
		and root and (root.Position - part.Position).Magnitude <= INTERACTION_DISTANCE
end

for _, pickup in pickups do
	pickup.prompt.Triggered:Connect(function(player)
		if pickup.used or pickup.carrier or carrying[player] or not canInteract(player, pickup.part) then
			return
		end
		-- A reserva do galão e o abastecimento são transições sem yield.
		pickup.carrier = player
		carrying[player] = pickup
		player:SetAttribute("CarryingFuel", true)
		refreshControls()
	end)
end

local function releaseFuel(player)
	local pickup = carrying[player]
	if pickup then
		pickup.carrier = nil
		carrying[player] = nil
		player:SetAttribute("CarryingFuel", false)
	end
end

deposit.Triggered:Connect(function(player)
	local pickup = carrying[player]
	if not pickup or moving or fuel >= config.TankCapacity
		or (not chapter and fuel + pickup.amount > config.TankCapacity)
		or not canInteract(player, vehicle.Chassis) then
		return
	end
	pickup.used = true
	releaseFuel(player)
	fuel = math.min(config.TankCapacity, fuel + pickup.amount)
	publishFuel()
	publishField()
	refreshControls()
end)

upgrade.prompt.Triggered:Connect(function(player)
	if efficient or not canInteract(player, upgrade.part) then
		return
	end
	efficient = true
	vehicle:SetAttribute("FieldFuelRate", fieldRate())
	refreshControls()
end)

local function trackPlayer(player)
	if chapter then
		player.RespawnLocation = scene.WorkshopSpawn
	end
	local function initializeExposure(character)
		character:SetAttribute("Petrification", 0)
		character:SetAttribute("Exposure", "Safe")
	end
	player.CharacterAdded:Connect(initializeExposure)
	if player.Character then
		initializeExposure(player.Character)
	end
	player.CharacterRemoving:Connect(function()
		releaseFuel(player)
		refreshControls()
	end)
end
Players.PlayerAdded:Connect(trackPlayer)
Players.PlayerRemoving:Connect(function(player)
	releaseFuel(player)
	refreshControls()
end)
for _, player in Players:GetPlayers() do
	trackPlayer(player)
end

drive.Triggered:Connect(function(player)
	local occupant = driverSeat.Occupant
	if not occupant or occupant.Health <= 0 or Players:GetPlayerFromCharacter(occupant.Parent) ~= player
		or not canBoardOrDrive() or fuel <= 0 or state == "Acordado" then
		return
	end
	moving = not moving
	if matchState == "Ready" then
		matchState = "Active"
		lastUpdate = workspace:GetServerTimeNow()
		phaseEnd = lastUpdate + config.SleepSeconds
		publishPhase()
		vehicle:SetAttribute("MatchState", matchState)
	end
	refreshControls()
end)

local function publishVehicleStone()
	vehicle:SetAttribute("VehiclePetrification", vehicleStone)
	paintStone(vehicle, vehicleStone)
end

local function finishMatch(result)
	matchState = result
	moving = false
	phaseEnd = 0
	publishPhase()
	publishField()
	refreshControls()
	updateExposure(0, 0)
	vehicle:SetAttribute("MatchState", matchState)
end

local function resetMatch()
	matchState = "Ready"
	moving = false
	distance = 0
	fuel = config.StartingFuel
	efficient = false
	vehicleStone = 0
	state = "Adormecido"
	phaseEnd = 0
	lastUpdate = workspace:GetServerTimeNow()

	for _, player in Players:GetPlayers() do
		releaseFuel(player)
	end
	for _, pickup in pickups do
		pickup.used = false
	end
	vehicle:PivotTo(origin)
	vehicle:SetAttribute("Distance", 0)
	publishPhase()
	publishFuel()
	publishField()
	publishVehicleStone()
	vehicle:SetAttribute("FieldFuelRate", fieldRate())
	vehicle:SetAttribute("Round", round)
	refreshControls()
	vehicle:SetAttribute("MatchState", matchState)
end

resetMatch()
restart.OnServerEvent:Connect(function(_, requestedRound)
	if finished() and requestedRound == round then
		matchState = "Resetting"
		vehicle:SetAttribute("MatchState", matchState)
		local players = Players:GetPlayers()
		local pending = #players
		for _, player in players do
			task.spawn(function()
				-- Reaparece no spawn do Studio, inclusive se estiver preso a um assento.
				local ok, problem = pcall(player.LoadCharacterAsync, player)
				if not ok and player.Parent == Players then
					warn("[THE EYE] Falha ao reaparecer: " .. tostring(problem))
				end
				pending -= 1
			end)
		end
		while pending > 0 do
			task.wait()
		end
		round += 1
		resetMatch()
	end
end)

local function simulate(seconds)
	if state == "Acordado" then
		local rate = fieldRate()
		local protectedSeconds = math.min(seconds, fuel / rate)
		fuel = math.max(0, fuel - rate * seconds)
		publishFuel()
		if fieldActive and fuel == 0 then
			publishField()
		end
		updateExposure(seconds, protectedSeconds)
		local recovered = math.max(0, vehicleStone - protectedSeconds * config.VehicleRecoveryPerSecond)
		vehicleStone = math.min(1, recovered + (seconds - protectedSeconds) * config.VehiclePetrificationPerSecond)
		publishVehicleStone()
		if vehicleStone >= 1 then
			finishMatch("Lost")
		end
	elseif moving then
		local step = math.min(config.VehicleSpeed * seconds, length - distance, fuel / config.FuelPerStud)
		distance += step
		fuel = math.max(0, fuel - step * config.FuelPerStud)
		vehicle:PivotTo(poseAt(distance))
		vehicle:SetAttribute("Distance", math.floor(distance * 10) / 10)
		publishFuel()
		if distance >= length then
			finishMatch("Won")
		elseif fuel == 0 then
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
		phaseEnd += config.SleepSeconds
	end
	publishPhase()
	publishField()
	refreshControls()
	updateExposure(0, 0)
end

RunService.Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()
	while matchState == "Active" and now >= phaseEnd do
		local boundary = phaseEnd
		simulate(phaseEnd - lastUpdate)
		lastUpdate = boundary
		if matchState == "Active" then
			advancePhase()
		end
	end
	if matchState == "Active" then
		simulate(now - lastUpdate)
	end
	lastUpdate = now
end)
