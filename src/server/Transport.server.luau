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
local freeStep, stopFreeDrive
if chapter then
	for _, item in scene.Workshop:GetDescendants() do
		if item:IsA("ProximityPrompt") and item:GetAttribute("CityRecord") then
			item.Style = Enum.ProximityPromptStyle.Custom
		end
	end
	freeStep, stopFreeDrive = require(script.Parent.FreeDrive)(vehicle, config)
	vehicle:SetAttribute("Destination", scene.Route.Arrival:GetAttribute("Label"))
	-- As âncoras distantes podem estar fora do streaming do piloto.
	for _, anchor in scene.Route.Resources.Fuel:GetChildren() do
		vehicle:SetAttribute(anchor.Name .. "Z", anchor.Position.Z)
	end
else
	local route = scene.Route.Finish.Position - scene.Route.Start.Position
	length = route.Magnitude
	poseAt = function(distance)
		return origin + route.Unit * distance
	end
	vehicle:SetAttribute("EyeMarkerPosition", scene.Route.Finish.Position + Vector3.new(0, 17, 0))
	assert(length > 0, "A rota de teste precisa ter comprimento positivo.")
	vehicle:SetAttribute("RouteLength", length)
end
workspace:SetAttribute("JourneyScene", scene.Name)
local pickups, upgrade, shelter = require(script.Parent.RouteProps)(scene.Route, config, identity)
local body = vehicle:FindFirstChild("Bodywork")
if identity and not body then
	identity.dressVehicle(vehicle)
end
local filler = body and body:FindFirstChild("FuelFiller", true)
local refuelPoint = filler or vehicle.Chassis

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
local petrificationRandom = Random.new()
local normalWalkSpeeds = {}
local carrying = {}
local throttle, steer = 0, 0
local inputAt = -math.huge
local releaseThrottle = false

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

local function paintStone(target, amount, opacity)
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
	stone.FillTransparency = 1 - opacity * amount
end

local function setPlayerStone(character, humanoid, amount)
	local normalSpeed = normalWalkSpeeds[character]
	if amount > 0 then
		normalSpeed = normalSpeed or humanoid.WalkSpeed
		normalWalkSpeeds[character] = normalSpeed
		humanoid.WalkSpeed = normalSpeed * (1 - amount * (1 - config.PetrifiedWalkSpeedRatio))
	elseif normalSpeed then
		if humanoid then
			humanoid.WalkSpeed = normalSpeed
		end
		normalWalkSpeeds[character] = nil
	end
	character:SetAttribute("Petrification", amount)
	paintStone(character, amount, 0.48)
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
		local previousStone = character:GetAttribute("Petrification") or 0
		local petrification = math.min(1, previousStone + exposedSeconds * multiplier * config.PetrificationPerSecond)
		if petrification ~= previousStone then
			setPlayerStone(character, humanoid, petrification)
		end
		local exposure = if matchState ~= "Active" or state ~= "Acordado" then "Safe"
			elseif insideField and fieldActive then "Field"
			elseif insideShelter then "Shelter" else "Open"
		character:SetAttribute("Exposure", exposure)
	end
end

local function createPrompt(parent, name, objectText, key, distanceLimit)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = name
	prompt.ObjectText = objectText
	prompt.KeyboardKeyCode = key
	prompt.MaxActivationDistance = distanceLimit
	prompt.RequiresLineOfSight = false
	if chapter then
		prompt.Style = Enum.ProximityPromptStyle.Custom
		if name == "Refuel" then
			prompt.GamepadKeyCode = Enum.KeyCode.ButtonY
		end
	end
	prompt.Parent = parent
	return prompt
end

local drive = if chapter then nil
	else createPrompt(driverSeat, "Drive", "Piloto · Espaço para sair", Enum.KeyCode.F, BOARD_DISTANCE)
local deposit = createPrompt(refuelPoint, "Refuel", "Tanque compartilhado", Enum.KeyCode.R, INTERACTION_DISTANCE)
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
	if drive then
		drive.ActionText = if moving then "Parar" else "Avançar"
		drive.Enabled = canBoardOrDrive() and fuel > 0 and state ~= "Acordado" and driverSeat.Occupant ~= nil
	end
	for seat, prompt in boardPrompts do
		prompt.Enabled = canBoardOrDrive() and not moving and seat.Occupant == nil
	end
	deposit.Enabled = matchState == "Active" and not moving and next(carrying) ~= nil
	showResource(upgrade, not efficient)
	for _, pickup in pickups do
		showResource(pickup, not pickup.used and not pickup.carrier)
	end
end

local function stopVehicle()
	moving = false
	if stopFreeDrive then
		stopFreeDrive()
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
		if seat == driverSeat then
			throttle, steer = 0, 0
			inputAt = -math.huge
			releaseThrottle = false
			if not seat.Occupant then
				stopVehicle()
			end
		end
		refreshControls()
	end)
end

local function canInteract(player, part)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local position = if part:IsA("Attachment") then part.WorldPosition else part.Position
	return matchState == "Active" and humanoid and humanoid.Health > 0 and not humanoid.SeatPart
		and root and (root.Position - position).Magnitude <= INTERACTION_DISTANCE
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
		or not canInteract(player, refuelPoint) then
		return
	end
	pickup.used = true
	if chapter then
		vehicle:SetAttribute("Transfers", (vehicle:GetAttribute("Transfers") or 0) + 1)
	end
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
		character:SetAttribute("PetrificationSeed", petrificationRandom:NextInteger(1, 2 ^ 31 - 1))
		setPlayerStone(character, character:FindFirstChildOfClass("Humanoid"), 0)
		character:SetAttribute("Exposure", "Safe")
	end
	player.CharacterAdded:Connect(initializeExposure)
	if player.Character then
		initializeExposure(player.Character)
	end
	player.CharacterRemoving:Connect(function(character)
		normalWalkSpeeds[character] = nil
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

local function isDriver(player)
	local occupant = driverSeat.Occupant
	return occupant and occupant.Health > 0 and Players:GetPlayerFromCharacter(occupant.Parent) == player
end

local function startMatch()
	if matchState == "Ready" then
		matchState = "Active"
		lastUpdate = workspace:GetServerTimeNow()
		phaseEnd = lastUpdate + config.SleepSeconds
		publishPhase()
		vehicle:SetAttribute("MatchState", matchState)
	end
end

if drive then
	drive.Triggered:Connect(function(player)
		if not isDriver(player) or not canBoardOrDrive() or fuel <= 0 or state == "Acordado" then
			return
		end
		moving = not moving
		startMatch()
		refreshControls()
	end)
else
	local input = Instance.new("RemoteEvent")
	input.Name = "DriveInput"
	input.OnServerEvent:Connect(function(player, requestedThrottle, requestedSteer)
		if not isDriver(player) or not canBoardOrDrive()
			or (requestedThrottle ~= -1 and requestedThrottle ~= 0 and requestedThrottle ~= 1)
			or (requestedSteer ~= -1 and requestedSteer ~= 0 and requestedSteer ~= 1) then
			return
		end
		local now = workspace:GetServerTimeNow()
		if now - inputAt < 0.025 then
			return
		end
		inputAt = now
		if state == "Acordado" then
			return
		end
		if releaseThrottle and requestedThrottle == 0 then
			releaseThrottle = false
		end
		throttle = if releaseThrottle then 0 else requestedThrottle
		steer = requestedSteer
		if throttle ~= 0 and fuel > 0 then
			startMatch()
		end
	end)
	input.Parent = vehicle
end

local function publishVehicleStone()
	vehicle:SetAttribute("VehiclePetrification", vehicleStone)
	paintStone(vehicle, vehicleStone, if chapter then 0.66 else 0.9)
end

local function finishMatch(result)
	matchState = result
	stopVehicle()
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
	throttle, steer = 0, 0
	inputAt = -math.huge
	releaseThrottle = false
	distance = 0
	fuel = config.StartingFuel
	efficient = false
	vehicleStone = 0
	state = "Adormecido"
	phaseEnd = 0
	lastUpdate = workspace:GetServerTimeNow()

	for _, player in Players:GetPlayers() do
		releaseFuel(player)
		local character = player.Character
		if character and (character:GetAttribute("Petrification") or 0) > 0 then
			setPlayerStone(character, character:FindFirstChildOfClass("Humanoid"), 0)
			character:SetAttribute("Exposure", "Safe")
		end
	end
	for _, pickup in pickups do
		pickup.used = false
	end
	vehicle:PivotTo(origin)
	if stopFreeDrive then
		stopFreeDrive(true)
	end
	if chapter then
		vehicle:SetAttribute("Transfers", 0)
	end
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
	elseif freeStep and seconds > 0 and fuel > 0 then
		local occupant = driverSeat.Occupant
		local freshInput = occupant and occupant.Health > 0 and lastUpdate + seconds - inputAt < 0.45
		local step, speed = freeStep(seconds, if freshInput then throttle else 0,
			if freshInput then steer else 0, fuel / config.FuelPerStud)
		if step > 0 then
			distance += step
			fuel = math.max(0, fuel - step * config.FuelPerStud)
			vehicle:SetAttribute("Distance", math.floor(distance * 10) / 10)
			publishFuel()
			local arrival = scene.Route.Arrival
			local offset = arrival.CFrame:PointToObjectSpace(vehicle:GetPivot().Position)
			if math.abs(offset.X) <= arrival.Size.X / 2 and math.abs(offset.Y) <= 4 and math.abs(offset.Z) <= 7 then
				finishMatch("Won")
				return
			end
		end
		if fuel <= 1e-5 then
			fuel = 0
			publishFuel()
			stopVehicle()
			refreshControls()
		elseif moving ~= (speed ~= 0) then
			moving = speed ~= 0
			refreshControls()
		end
	elseif moving and not freeStep then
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
		stopVehicle()
		throttle, steer = 0, 0
		releaseThrottle = true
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
