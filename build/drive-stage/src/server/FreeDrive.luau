local pickup = require(game.ReplicatedStorage.TheEyeShared.PickupGeometry)
local GROUND_CLEARANCE = 0.55
local dynamics = require(script.Parent.DriveDynamics)
local surfaces = {
	[Enum.Material.Ground] = 0.55, [Enum.Material.Mud] = 0.8,
	[Enum.Material.Sand] = 0.7, [Enum.Material.Pebble] = 0.45,
	[Enum.Material.Grass] = 1, [Enum.Material.LeafyGrass] = 1,
}
-- Alturas medidas a partir do chão na v01. As extremidades sobem até
-- os para-choques, enquanto os diferenciais ficam perto dos eixos.
local WIDTH = 11.1 * pickup.ratio
local BUMPER = 3 * pickup.ratio
local ROOF = (5.08 + 9.56/2 + GROUND_CLEARANCE) * pickup.ratio
local UNDERBODY = 1.35 * pickup.ratio

return function(vehicle, config)
	local cast = RaycastParams.new()
	cast.RespectCanCollide = true
	local overlap = OverlapParams.new()
	overlap.RespectCanCollide = true
	local function filterOccupants()
		local excluded = { vehicle }
		for _, seat in { vehicle.DriverSeat, vehicle.PassengerSeat } do
			if seat.Occupant then
				table.insert(excluded, seat.Occupant.Parent)
			end
		end
		cast.FilterDescendantsInstances = excluded
		overlap.FilterDescendantsInstances = excluded
	end
	vehicle.DriverSeat:GetPropertyChangedSignal("Occupant"):Connect(filterOccupants)
	vehicle.PassengerSeat:GetPropertyChangedSignal("Occupant"):Connect(filterOccupants)
	filterOccupants()

	local function clearance(name, length, centerZ, bottom, top)
		local offset = CFrame.new(0, (top+bottom)/2 - GROUND_CLEARANCE, centerZ)
		local hull = Instance.new("Part")
		hull.Name = name
		hull.Size = Vector3.new(WIDTH, top-bottom, length)
		hull.CFrame = vehicle:GetPivot() * offset
		hull.Transparency = 1
		hull.Anchored = true
		hull.CanCollide = false
		hull.CanTouch = false
		hull.CanQuery = false
		hull.Parent = vehicle
		return function(from, to, delta)
			if delta.Magnitude > 0 and workspace:Blockcast(from * offset, hull.Size, delta, cast) then
				return false
			end
			local previous = hull.CFrame
			hull.CFrame = to * offset
			local clear = #workspace:GetPartsInPart(hull, overlap) == 0
			hull.CFrame = previous
			return clear
		end
	end

	local contactsAtRest = {}
	local body = vehicle:FindFirstChild("Bodywork")
	if body then
		for _, wheel in body:GetChildren() do
			if wheel:IsA("BasePart") and wheel.Anchored and not wheel.CanCollide then
				wheel:SetAttribute("RideMount", vehicle:GetPivot():ToObjectSpace(wheel.CFrame))
			elseif wheel:IsA("Model") and wheel:GetAttribute("Wheel") then
				local rest = vehicle:GetPivot():ToObjectSpace(wheel:GetPivot())
				local mesh = wheel:FindFirstChildWhichIsA("MeshPart")
				mesh:SetAttribute("HubOffset", wheel:GetPivot():ToObjectSpace(mesh.CFrame))
				local index = (if rest.Z < 0 then 0 else 2) + (if rest.X < 0 then 1 else 2)
				contactsAtRest[index] = rest.Position
			end
		end
	end
	assert(#contactsAtRest == 4, "Confira os quatro eixos da caminhonete")
	local tune = config.Ride
	local halfTrack, halfBase = contactsAtRest[4].X, contactsAtRest[4].Z
	local hub = contactsAtRest[4].Y
	local bodyClear = clearance("DriveClearance", 26.3 * pickup.ratio, 0.72 * pickup.ratio, BUMPER, ROOF)
	local axleClear = clearance("AxleClearance", 2*halfBase + 1.7, 0, UNDERBODY, BUMPER)
	local track = vehicle:GetPivot()
	local state = dynamics.new()
	local ground = table.create(4, 0)
	local loose, mileage, arc, sampleTime = 0, 0, 0, 0
	local settled, lastHands = true, 0

	local function resetGround()
		for i, rest in contactsAtRest do
			ground[i] = track:PointToWorldSpace(Vector3.new(rest.X, -GROUND_CLEARANCE, rest.Z)).Y
			state.heights[i] = ground[i]
		end
		dynamics.track[vehicle] = track
	end
	resetGround()

	local function supportedPose(heading, position)
		local contacts = {}
		local surface = 0
		for index, rest in contactsAtRest do
			local contact = Vector3.new(rest.X, 0, rest.Z)
			local point = position + heading:VectorToWorldSpace(contact)
			local start = Vector3.new(point.X, ground[index] + 1.2, point.Z)
			local result = workspace:Raycast(start, -Vector3.yAxis * 2.65, cast)
			if not result or result.Normal.Y < 0.65 then return nil end
			contacts[index] = result.Position
			surface += (surfaces[result.Material] or 0)*0.25
		end
		local front = (contacts[1] + contacts[2]) / 2
		local rear = (contacts[3] + contacts[4]) / 2
		local crossfall = (contacts[2].Y + contacts[4].Y - contacts[1].Y - contacts[3].Y) / 2
		local right = heading.RightVector * (2*halfTrack) + Vector3.yAxis * crossfall
		local forward = heading.LookVector * (2*halfBase) + Vector3.yAxis * (front.Y-rear.Y)
		local up = right:Cross(forward).Unit
		if up.Y < 0.83 then return nil end
		local center = Vector3.new(position.X,(front.Y+rear.Y)/2+GROUND_CLEARANCE/up.Y,position.Z)
		return CFrame.lookAlong(center, forward, up), contacts, surface
	end

	local function move(travel, turn, maxDistance)
		local flat = Vector3.new(track.LookVector.X, 0, track.LookVector.Z).Unit
		local start = CFrame.lookAlong(track.Position, flat)
		local heading = start * CFrame.Angles(0, -turn, 0)
		local position = track.Position + (start * CFrame.Angles(0, -turn/2, 0)).LookVector * travel
		local pose, contacts, surface = supportedPose(heading, position)
		if not pose then return nil end
		local delta = pose.Position - track.Position
		local fraction = 1
		if delta.Magnitude > maxDistance then
			fraction = maxDistance / delta.Magnitude
			pose = track:Lerp(pose, fraction)
			delta = pose.Position - track.Position
		end
		if not bodyClear(track, pose, delta) or not axleClear(track, pose, delta) then
			return nil
		end

		local distance = if fraction < 1 or math.abs(travel) >= maxDistance then maxDistance
			else math.min(delta.Magnitude, maxDistance)
		-- Em rampa contínua o curso não deve se esgotar por acompanhar o aclive.
		local climb = -(delta.X*track.UpVector.X + delta.Z*track.UpVector.Z)/track.UpVector.Y
		local bump = 0
		for i, contact in contacts do
			local change = (contact.Y-ground[i])*fraction
			ground[i] += change
			state.heights[i] += climb
			bump = math.max(bump, math.abs(change-climb))
		end
		track, loose = pose, surface
		dynamics.track[vehicle] = track
		mileage += math.sign(travel)*distance
		arc += turn*fraction*halfTrack
		return distance, bump
	end

	local function publish(name, value)
		if vehicle:GetAttribute(name) ~= value then vehicle:SetAttribute(name, value) end
	end

	local function step(seconds, throttle, steering, maxDistance)
		seconds = math.min(seconds, 0.1)
		local hands = if vehicle:GetAttribute("EyeState") == "Acordado" then vehicle:GetAttribute("GripCount") or 0 else 0
		if settled and hands == lastHands and throttle == 0 and steering == 0 and state.steer == 0
			and state.speed == 0 and state.rack == 0 and state.shift == 0 then return 0, 0 end
		local before = state.speed
		local travel, turn, accel = dynamics.drive(state, config, seconds, throttle, steering, loose, hands*config.Chase.GripDrag)
		local distance, impact = 0, 0
		if math.abs(travel) > 1e-6 then
			local requested = math.sign(travel)*math.min(math.abs(travel),maxDistance)
			local accepted, bump = move(requested, turn*requested/travel, maxDistance)
			if accepted then
				distance, impact = accepted, bump
			else
				state.speed, state.power, turn = 0, 0, 0
				accel, impact = -before/seconds, math.abs(before)/config.VehicleSpeed
			end
		end
		local load = math.clamp(accel/config.DriveBraking,-1,1)
		local lateral = turn * state.speed / seconds
		if distance > 0 or not settled or lastHands ~= hands or load ~= 0 or before ~= 0 then
			local lift, pitch, bank, rest = dynamics.suspend(state, tune, seconds, ground,
				track.UpVector.Y, halfTrack, halfBase, load, lateral, hands)
			settled, lastHands = rest and load == 0 and lateral == 0, hands
			local bodyPose = track * CFrame.new(0,hub+lift,0) * CFrame.Angles(pitch,0,bank) * CFrame.new(0,-hub,0)
			vehicle:PivotTo(bodyPose)
			local t = state.travel
			publish("FrontTravel", Vector3.new(t[1],t[2],loose))
			publish("RearTravel", Vector3.new(t[3],t[4],impact))
			-- Tempo da pose aceita, inclusive durante a acomodação parada.
			sampleTime += seconds
			publish("WheelPath", Vector3.new(mileage,arc,sampleTime))
		end
		publish("Steer", state.steer)
		publish("DriveLoad", Vector3.new(state.speed,load,math.clamp(lateral/tune.LateralLoad,-1,1)))
		return distance, state.speed
	end

	local function stop(reset)
		state.speed, state.power, state.shift = 0, 0, 0
		state.steer, state.rack, state.rate = 0, 0, 0
		publish("Steer", 0)
		publish("DriveLoad", Vector3.zero)
		if reset then
			track, state = vehicle:GetPivot(), dynamics.new()
			sampleTime = 0
			mileage, arc, loose, lastHands, settled = 0, 0, 0, 0, true
			resetGround()
			publish("WheelPath", Vector3.zero)
			publish("FrontTravel", Vector3.zero)
			publish("RearTravel", Vector3.zero)
		else
			settled = false
		end
	end
	return step, stop
end
