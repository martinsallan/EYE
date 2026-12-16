local pickup = require(game.ReplicatedStorage.TheEyeShared.PickupGeometry)
local GROUND_CLEARANCE = 0.55
local WHEEL_RADIUS = 2.205 * pickup.ratio
local HULL_SIZE = Vector3.new(11.1, 9.56, 26.3) * pickup.ratio
local HULL_OFFSET = pickup.pose(CFrame.new(0, 5.08, 0.72))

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

	local hull = Instance.new("Part")
	hull.Name = "DriveClearance"
	hull.Size = HULL_SIZE
	hull.CFrame = vehicle:GetPivot() * HULL_OFFSET
	hull.Transparency = 1
	hull.Anchored = true
	hull.CanCollide = false
	hull.CanTouch = false
	hull.CanQuery = false
	hull.Parent = vehicle

	local wheels, contactsAtRest = {}, {}
	local body = vehicle:FindFirstChild("Bodywork")
	if body then
		for _, wheel in body:GetChildren() do
			if wheel:IsA("Model") and wheel:GetAttribute("Wheel") then
				local rest = vehicle:GetPivot():ToObjectSpace(wheel:GetPivot())
				wheels[wheel] = rest
				local index = (if rest.Z < 0 then 0 else 2) + (if rest.X < 0 then 1 else 2)
				contactsAtRest[index] = Vector3.new(rest.X, 0, rest.Z)
			end
		end
	end
	assert(#contactsAtRest == 4, "Confira os quatro eixos da caminhonete")
	local speed = 0
	local roll = 0

	local shown = 0
	local function poseWheels(steering, dt)
		if vehicle:GetAttribute("Steer") ~= steering then vehicle:SetAttribute("Steer", steering) end
		shown = if dt then shown + (steering-shown)*(1-math.exp(-dt*13)) else 0
		local frame = vehicle:GetPivot()
		for wheel, rest in wheels do
			local yaw = if rest.Z < 0 then -shown * math.rad(28) else 0
			wheel:PivotTo(frame * rest * CFrame.Angles(0, yaw, 0) * CFrame.Angles(roll, 0, 0))
		end
	end

	local function supportedPose(current, heading, position)
		local contacts = {}
		for index, contact in contactsAtRest do
			local point = position + heading:VectorToWorldSpace(contact)
			local expectedGround = current:PointToWorldSpace(contact - Vector3.yAxis * GROUND_CLEARANCE).Y
			local start = Vector3.new(point.X, expectedGround + 1.2, point.Z)
			local result = workspace:Raycast(start, -Vector3.yAxis * 2.65, cast)
			if not result or result.Normal.Y < 0.65 then
				return nil
			end
			contacts[index] = result.Position
		end
		local front = (contacts[1] + contacts[2]) / 2
		local rear = (contacts[3] + contacts[4]) / 2
		local right = (contacts[2] + contacts[4] - contacts[1] - contacts[3]) / 2
		local forward = front - rear
		local up = right:Cross(forward).Unit
		if up.Y < 0.83 then
			return nil
		end
		-- Keep the proposed X/Z. Adding the surface normal would shift the car
		-- downhill on every tick, even with the throttle held uphill.
		local center = (front + rear) / 2 + Vector3.yAxis * (GROUND_CLEARANCE / up.Y)
		return CFrame.lookAlong(center, forward, up)
	end

	local function step(seconds, throttle, steering, maxDistance)
		seconds = math.min(seconds, 0.1)
		local target = throttle * config.VehicleSpeed * (if throttle < 0 then config.ReverseSpeedRatio else 1)
		if target > 0 and vehicle:GetAttribute("EyeState") == "Acordado" then
			target *= 1 - (vehicle:GetAttribute("GripCount") or 0) * config.Chase.GripDrag
		end
		local accelerating = math.abs(target) > math.abs(speed) and target * speed >= 0
		local rate = if accelerating then config.DriveAcceleration else config.DriveBraking
		speed += math.clamp(target - speed, -rate * seconds, rate * seconds)
		local travel = math.min(math.abs(speed) * seconds, maxDistance)
		if travel <= 1e-5 and travel < maxDistance then
			if math.abs(shown) > 0.001 or vehicle:GetAttribute("Steer") ~= 0 then poseWheels(0, seconds) end
			return 0, speed
		end

		local current = vehicle:GetPivot()
		local flat = Vector3.new(current.LookVector.X, 0, current.LookVector.Z).Unit
		local turn = -steering * math.sign(speed) * travel * config.DriveTurnPerStud
		local heading = CFrame.lookAlong(current.Position, flat) * CFrame.Angles(0, turn, 0)
		local position = current.Position + heading.LookVector * (math.sign(speed) * travel)
		local targetPose = supportedPose(current, heading, position)
		if targetPose then
			local delta = targetPose.Position - current.Position
			if delta.Magnitude > maxDistance then
				targetPose = current:Lerp(targetPose, maxDistance / delta.Magnitude)
				delta = targetPose.Position - current.Position
			end
			hull.CFrame = targetPose * HULL_OFFSET
			local hit = delta.Magnitude > 0 and workspace:Blockcast(current * HULL_OFFSET, HULL_SIZE, delta, cast)
			local clear = not hit and #workspace:GetPartsInPart(hull, overlap) == 0
			hull.CFrame = current * HULL_OFFSET
			if clear then
				vehicle:PivotTo(targetPose)
				roll = (roll - math.sign(speed) * delta.Magnitude / WHEEL_RADIUS) % (2 * math.pi)
				poseWheels(steering, seconds)
				-- O último passo pode arredondar para a posição atual na precisão do mundo.
				if travel == maxDistance then return maxDistance, speed end
				return math.min(delta.Magnitude, maxDistance), speed
			end
		end

		speed = 0
		poseWheels(0)
		return 0, speed
	end

	local function stop(reset)
		speed = 0
		if reset then
			roll = 0
		end
		poseWheels(0)
	end

	return step, stop
end
