local CollectionService = game:GetService("CollectionService")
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
if identity and vehicle:GetAttribute("PickupScale") ~= require(ReplicatedStorage.TheEyeShared.PickupGeometry).ratio then
	identity.mountPickup(vehicle)
end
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
	identity.mountPanels(vehicle)
	freeStep, stopFreeDrive = require(script.Parent.FreeDrive)(vehicle, config)
	vehicle:SetAttribute("ViaductZ", scene.Route.Arrival.Position.Z)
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
local pickups = if chapter then {} else require(script.Parent.RouteProps)(scene.Route, config)
local body = vehicle:FindFirstChild("Bodywork")
local filler = body and body:FindFirstChild("FuelFiller", true)
local refuelPoint = filler or vehicle.Chassis

-- Volumes estáticos do mapa. Cada estabelecimento pode combinar vários vãos.
local shelters = {}
for _, volume in CollectionService:GetTagged("EyeShelter") do
	if volume:IsA("BasePart") and volume:IsDescendantOf(scene) then
		table.insert(shelters, volume)
	end
end

local distance = 0
local moving = false
local fuel = config.StartingFuel
local state = "Adormecido"
local phaseEnd = 0
local lastUpdate = 0
local matchState = "Ready"
local petrificationRandom = Random.new()
local normalWalkSpeeds = {}
local carrying = {}
local throttle, steer = 0, 0
local inputAt = -math.huge
local survival, logistics, access

local function canAct(player)
	return not survival or survival.canAct(player)
end

local function publishPhase()
	vehicle:SetAttribute("EyeState", state)
	vehicle:SetAttribute("PhaseEnd", phaseEnd)
end

local function publishFuel()
	-- Arredonda para cima para que a reserva só mostre zero ao esgotar.
	local display = math.ceil(fuel * 10) / 10
	vehicle:SetAttribute("Fuel", if fuel < config.TankCapacity then math.min(display, config.TankCapacity-0.1) else display)
end

local function insideShelter(position)
	for _, volume in shelters do
		local offset = volume.CFrame:PointToObjectSpace(position)
		local half = volume.Size / 2
		if math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z then
			return true
		end
	end
	return false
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
	stone.FillTransparency = 1 - 0.48 * amount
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
	paintStone(character, amount)
end

local function updateExposure(seconds)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root or player:GetAttribute("DownCause") then
			continue
		end

		local sheltered = not character:GetAttribute("CabinStart") and not humanoid.SeatPart and insideShelter(root.Position)
		local protected = (player:GetAttribute("GraceEnd") or 0) > lastUpdate
		local exposed = not sheltered and state == "Acordado" and not protected
		local rate = if exposed then config.PetrificationPerSecond
			elseif sheltered or state == "Adormecido" then -config.RecoveryPerSecond else 0
		local previous = character:GetAttribute("Petrification") or 0
		local amount = math.clamp(previous + rate * seconds, 0, 1)
		if survival and amount >= 1 then
			survival.incapacitate(player, "Stone")
			continue
		elseif amount ~= previous then
			setPlayerStone(character, humanoid, amount)
		end
		character:SetAttribute("Exposure", if sheltered then "Shelter" elseif exposed then "Open" else "Safe")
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
	end
	prompt.Parent = parent
	return prompt
end

local drive = if chapter then nil
	else createPrompt(driverSeat, "Drive", "Piloto · Espaço para sair", Enum.KeyCode.F, BOARD_DISTANCE)
local deposit = if chapter then nil else createPrompt(refuelPoint, "Refuel", "Tanque compartilhado", Enum.KeyCode.R, INTERACTION_DISTANCE)
if deposit then deposit.ActionText = "Abastecer" end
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

local function refreshControls()
	vehicle:SetAttribute("Motion", if moving then "Moving" else "Stopped")
	if drive then
		drive.ActionText = if moving then "Parar" else "Avançar"
		drive.Enabled = distance < length and fuel > 0 and driverSeat.Occupant ~= nil
	end
	for seat, prompt in boardPrompts do
		prompt.Enabled = matchState ~= "Defeat" and not moving and seat.Occupant == nil and not seat:GetAttribute("Reserved")
	end
	if deposit then deposit.Enabled = matchState == "Active" and not moving and next(carrying) ~= nil end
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
	local door = Instance.new("Attachment")
	door.Name = "Entry"
	door.Position = if chapter then Vector3.new(if seat == driverSeat then -2.1 else 2.1, -0.6, 0) else Vector3.zero
	door.Parent = seat
	local range = if chapter then 5.5 else BOARD_DISTANCE
	local board = createPrompt(door, "Board", label, Enum.KeyCode.E, range)
	board.ActionText = "Embarcar"
	boardPrompts[seat] = board

	board.Triggered:Connect(function(player)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not canAct(player) or (chapter and player:GetAttribute("CarryingFuel")) or moving or seat.Occupant or not humanoid or humanoid.Health <= 0 or humanoid.SeatPart
			or not root or (root.Position - door.WorldPosition).Magnitude > range then
			return
		end
		if access then
			if access.begin(seat, humanoid, false) then logistics.interrupt(player) end
		else
			seat:Sit(humanoid)
		end
	end)

	local previous = seat.Occupant
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local leaving = previous
		previous = seat.Occupant
		if chapter then
			if leaving and leaving.Parent then leaving.Parent:SetAttribute("CabinSeat", nil) end
			if previous and previous.Parent then
				previous.Parent:SetAttribute("CabinSeat", if seat == driverSeat then -1 else 1)
			end
		end
		if survival and leaving and not previous then
			local emergency = moving or (vehicle:GetAttribute("GripCount") or 0) > 0
			local round = vehicle:GetAttribute("Round")
			task.defer(function()
				-- Occupant pode limpar um quadro antes de SeatPart e da solda.
				-- Aguarde a liberação do avatar antes de tentar ancorá-lo na saída.
				local deadline = os.clock() + 0.25
				while (leaving.SeatPart == seat or seat:FindFirstChild("SeatWeld")) and not seat.Occupant
					and os.clock() < deadline do
					RunService.Heartbeat:Wait()
				end
				if round ~= vehicle:GetAttribute("Round") or not leaving.RootPart or leaving.SeatPart
					or (leaving.RootPart.Position-seat.Position).Magnitude >= 6 then return end
				local character = leaving.Parent
				local player = character and Players:GetPlayerFromCharacter(character)
				if player then access.cancel(player) end
				if emergency or moving or not access.begin(seat, leaving, true) then
					survival.disembark(seat, leaving)
				end
			end)
		end
		if seat == driverSeat then
			throttle, steer = 0, 0
			inputAt = -math.huge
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
	return matchState == "Active" and canAct(player) and humanoid and humanoid.Health > 0 and not humanoid.SeatPart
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
	if logistics then
		logistics.release(player)
		return
	end
	local pickup = carrying[player]
	if pickup then
		pickup.carrier = nil
		carrying[player] = nil
		player:SetAttribute("CarryingFuel", false)
	end
end

if deposit then
	deposit.Triggered:Connect(function(player)
		local pickup = carrying[player]
		if not pickup or moving or fuel + pickup.amount > config.TankCapacity
			or not canInteract(player, refuelPoint) then return end
		pickup.used = true
		releaseFuel(player)
		fuel += pickup.amount
		publishFuel()
		refreshControls()
	end)
end

if chapter then
	local function release(player, seat)
		access.cancel(player)
		if seat == driverSeat then
			throttle, steer, inputAt = 0, 0, -math.huge
			stopVehicle()
		end
		releaseFuel(player)
		refreshControls()
	end

	local function defeat()
		matchState = "Defeat"
		access.reset()
		logistics.cancel()
		stopVehicle()
		vehicle:SetAttribute("MatchState", matchState)
		refreshControls()
	end

	local function restart()
		matchState = "Resetting"
		vehicle:SetAttribute("MatchState", matchState)
		access.reset()
		survival.reset()
		moving, distance, fuel = false, 0, config.StartingFuel
		throttle, steer, inputAt = 0, 0, -math.huge
		vehicle:PivotTo(origin)
		stopFreeDrive(true)
		logistics.reset()
		vehicle:SetAttribute("Distance", 0)
		state, phaseEnd, lastUpdate = "Adormecido", 0, 0
		publishPhase()
		publishFuel()
		matchState = "Ready"
		refreshControls()
		vehicle:SetAttribute("MatchState", matchState)
	end
	logistics = require(script.Parent.FuelService)(scene, vehicle, filler, config, canAct,
		function() return fuel end, function(delta)
			fuel += delta
			publishFuel()
		end)
	survival = require(script.Parent.Survival)(vehicle, config, setPlayerStone, release, defeat, restart, insideShelter, logistics.interrupt)
	access = require(script.Parent.CabinAccess)(vehicle, survival, refreshControls)
	task.spawn(function()
		local ok, err = pcall(require(script.Parent.CabinBody), vehicle)
		if not ok then warn("[THE EYE] Cabine v01 indisponível", err) end
	end)
end

local function trackPlayer(player)
	if chapter then
		player.RespawnLocation = scene.WorkshopSpawn
		survival.join(player)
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
		if access then access.cancel(player) end
		releaseFuel(player)
		refreshControls()
	end)
end
Players.PlayerAdded:Connect(trackPlayer)
Players.PlayerRemoving:Connect(function(player)
	if survival then
		access.cancel(player)
		survival.leave(player)
		logistics.leave(player)
	end
	releaseFuel(player)
	refreshControls()
end)
for _, player in Players:GetPlayers() do
	trackPlayer(player)
end

local function isDriver(player)
	local occupant = driverSeat.Occupant
	return canAct(player) and occupant and occupant.Health > 0 and Players:GetPlayerFromCharacter(occupant.Parent) == player
end

local function startMatch()
	if matchState == "Ready" then
		matchState = "Active"
		if survival then
			survival.start()
		end
		lastUpdate = workspace:GetServerTimeNow()
		phaseEnd = lastUpdate + config.SleepSeconds
		publishPhase()
		vehicle:SetAttribute("MatchState", matchState)
	end
end

if drive then
	drive.Triggered:Connect(function(player)
		if not isDriver(player) or fuel <= 0 or distance >= length then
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
		if not isDriver(player)
			or (requestedThrottle ~= -1 and requestedThrottle ~= 0 and requestedThrottle ~= 1)
			or type(requestedSteer) ~= "number" or not (math.abs(requestedSteer) <= 1) then
			return
		end
		local now = workspace:GetServerTimeNow()
		-- Não perder a troca de marcha quando dois pacotes chegam no mesmo quadro.
		if requestedThrottle == throttle and now - inputAt < 0.025 then
			return
		end
		inputAt = now
		throttle, steer = requestedThrottle, requestedSteer
		if throttle ~= 0 and fuel > 0 then
			startMatch()
		end
	end)
	input.Parent = vehicle
end

vehicle:SetAttribute("Distance", 0)
publishPhase()
publishFuel()
refreshControls()
vehicle:SetAttribute("MatchState", matchState)

local function simulate(seconds)
	updateExposure(seconds)
	if freeStep and seconds > 0 and fuel > 0 then
		local occupant = driverSeat.Occupant
		local freshInput = occupant and occupant.Health > 0 and lastUpdate + seconds - inputAt < 0.45
		local step, speed = freeStep(seconds, if freshInput then throttle else 0,
			if freshInput then steer else 0, fuel / config.FuelPerStud)
		if step > 0 then
			if not moving then logistics.moved() end
			distance += step
			fuel = if step >= fuel/config.FuelPerStud then 0 else fuel - step * config.FuelPerStud
			vehicle:SetAttribute("Distance", math.floor(distance * 10) / 10)
			publishFuel()
		end
		if fuel <= 0 then
			fuel = 0
			publishFuel()
			stopVehicle()
			refreshControls()
		elseif moving ~= (speed ~= 0) then
			moving = speed ~= 0
			refreshControls()
		end
	elseif freeStep and seconds > 0 then
		-- A carroceria ainda pode estar acomodando quando a reserva acaba.
		freeStep(seconds, 0, 0, 0)
	elseif moving and not freeStep then
		local step = math.min(config.VehicleSpeed * seconds, length - distance, fuel / config.FuelPerStud)
		distance += step
		fuel = math.max(0, fuel - step * config.FuelPerStud)
		vehicle:PivotTo(poseAt(distance))
		vehicle:SetAttribute("Distance", math.floor(distance * 10) / 10)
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
	else
		state = "Adormecido"
		phaseEnd += config.SleepSeconds
	end
	publishPhase()
end

RunService.Heartbeat:Connect(function(dt)
	local now = workspace:GetServerTimeNow()
	if survival then
		access.step(now, moving)
		survival.step(now)
	end
	if matchState ~= "Active" then
		if survival then
			survival.defend(now, dt, false)
		end
		return
	end
	while now >= phaseEnd do
		simulate(phaseEnd - lastUpdate)
		lastUpdate = phaseEnd
		advancePhase()
	end
	simulate(now - lastUpdate)
	if survival then
		survival.defend(now, dt, state == "Acordado")
		logistics.step(now)
	end
	lastUpdate = now
end)
