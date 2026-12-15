local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local scene = workspace:GetAttribute("JourneyScene")
while not scene do
	workspace:GetAttributeChangedSignal("JourneyScene"):Wait()
	scene = workspace:GetAttribute("JourneyScene")
end
if scene ~= "TheEyeChapter01" then
	return
end

local TAU = 2 * math.pi
local GROUND_PLANE = Vector3.new(1, 0, 1)
local rigs, original = {}, {}

local function smooth(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local function jointAt(part, name)
	local motor = part:FindFirstChild(name)
	if motor and motor:IsA("Motor6D") and motor.Part0 == part and motor.Part1 then
		return {
			motor = motor,
			anchor = CFrame.new(motor.C0.Position),
			basis = motor.C0.Rotation,
			endFrame = motor.C0.Rotation * motor.C1:Inverse(),
		}
	end
	return nil
end

local function lowestY(frame, halfSize)
	return frame.Position.Y
		- math.abs(frame.RightVector.Y) * halfSize.X
		- math.abs(frame.UpVector.Y) * halfSize.Y
		- math.abs(frame.LookVector.Y) * halfSize.Z
end

local function makeRig(character, isLocal)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local torso = character:FindFirstChild("Torso")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.RigType ~= Enum.HumanoidRigType.R6 or not torso or not root then
		return
	end

	local waist = jointAt(root, "RootJoint")
	local neck = jointAt(torso, "Neck")
	local leftArm, rightArm = jointAt(torso, "Left Shoulder"), jointAt(torso, "Right Shoulder")
	local leftLeg, rightLeg = jointAt(torso, "Left Hip"), jointAt(torso, "Right Hip")
	if not (waist and neck and leftArm and rightArm and leftLeg and rightLeg) then
		return
	end

	for _, leg in { leftLeg, rightLeg } do
		leg.halfSize = leg.motor.Part1.Size / 2
		local rest = waist.anchor * waist.endFrame * leg.anchor * leg.endFrame
		leg.restY = lowestY(rest, leg.halfSize)
		leg.restFootX = rest.Position.X - rest.UpVector.X * leg.halfSize.Y
	end
	return {
		character = character, humanoid = humanoid, root = root, isLocal = isLocal,
		waist = waist, neck = neck, leftArm = leftArm, rightArm = rightArm, leftLeg = leftLeg, rightLeg = rightLeg,
		phase = 0, weight = 0, speed = 0, direction = Vector3.new(0, 0, -1),
	}
end

local function pose(joint, offset, weight)
	local motor = joint.motor
	if motor.Parent and motor.Part1 then
		local base = motor.Transform
		original[motor] = base
		local target = joint.basis:ToObjectSpace(offset * joint.basis)
		motor.Transform = base:Lerp(target, weight)
	end
end

local function poseLeg(leg, phase, direction, torso, pace, weight)
	local stance = 0.65 - 0.10 * pace
	local reach, lift
	if phase < stance then
		local support = phase / stance
		-- Hold the load briefly at contact, then sweep the planted foot back.
		reach = 1 - 2 * (0.58 * support + 0.42 * smooth(support))
		lift = 0
	else
		local swing = (phase - stance) / (1 - stance)
		reach = -1 + 2 * smooth(swing ^ 1.16)
		-- The foot drags at release, clears the ground, then settles before impact.
		lift = (0.19 + 0.27 * pace) * smooth((swing - 0.08) / 0.37)
			* (1 - smooth((swing - 0.45) / 0.55))
	end

	local pitch = -direction.Z * reach * (0.33 + 0.47 * pace)
	local sideStep = direction.X * reach
	local forward = direction.Z * reach * (0.08 + 0.24 * pace)
	local swingPose = CFrame.new(0, 0, forward) * CFrame.Angles(pitch, 0, sideStep * 0.08)
	local foot = torso * leg.anchor * swingPose * leg.endFrame
	local footX = foot.Position.X - foot.UpVector.X * leg.halfSize.Y
	-- Keep each foot near its neutral track even as the torso twists.
	local targetX = leg.restFootX + sideStep * (0.08 + 0.07 * pace)
	local side = math.clamp((targetX - footX) / torso.RightVector.X, -0.26, 0.26)
	local groundY = lowestY(foot, leg.halfSize) + side * torso.RightVector.Y
	local height = math.clamp((leg.restY + lift - groundY) / torso.UpVector.Y, -0.39, 0.37)
	pose(leg, CFrame.new(side, height, 0) * swingPose, weight)
end

local function updateWalk(rig, dt)
	local humanoid, root = rig.humanoid, rig.root
	if not rig.character:IsDescendantOf(workspace) or not root:IsDescendantOf(rig.character) then
		return
	end
	local state = humanoid:GetState()
	local player = Players:GetPlayerFromCharacter(rig.character)
	local struggle = player and player:GetAttribute("Struggle")
	if struggle then
		local twist = math.sin(workspace:GetServerTimeNow() * 9 + struggle) * 0.21
		pose(rig.waist, CFrame.Angles(-0.12, twist, 0), 1)
		pose(rig.neck, CFrame.Angles(0.3, -twist, 0), 1)
		pose(rig.leftArm, CFrame.Angles(1.4 + twist, 0, -0.48), 1)
		pose(rig.rightArm, CFrame.Angles(1.4 - twist, 0, 0.48), 1)
		pose(rig.leftLeg, CFrame.Angles(-0.4 + twist, 0, 0), 1)
		pose(rig.rightLeg, CFrame.Angles(-0.4 - twist, 0, 0), 1)
		return
	end
	if humanoid.Health <= 0 or humanoid.Sit or humanoid.SeatPart or humanoid.PlatformStand
		or (state ~= Enum.HumanoidStateType.Running and state ~= Enum.HumanoidStateType.Landed)
		or (rig.isLocal and humanoid.FloorMaterial == Enum.Material.Air) then
		rig.weight, rig.speed, rig.phase = 0, 0, 0
		return
	end

	local velocity = if rig.isLocal then humanoid:GetRelativeVelocityAtFloor() else root.AssemblyLinearVelocity
	local planar = velocity * GROUND_PLANE
	local speed = planar.Magnitude
	local target = 0
	if speed > 0.5 and (not rig.isLocal or humanoid.MoveDirection:Dot(planar) > 0.2) then
		target = math.min(speed / 3.5, 1)
		local localDirection = root.CFrame:VectorToObjectSpace(planar / speed)
		rig.direction = rig.direction:Lerp(localDirection, 1 - math.exp(-dt / 0.11))
	end
	local ease = 1 - math.exp(-dt / 0.13)
	rig.weight += (target - rig.weight) * ease
	rig.speed += ((if target > 0 then speed else 0) - rig.speed) * ease
	if rig.weight < 0.01 then
		rig.phase = 0
		return
	end

	local pace = smooth((rig.speed - 2) / 14)
	local stepDistance = 1.9 + 3.75 * pace
	local cyclesPerSecond = math.min(rig.speed / (2 * stepDistance), 1.75)
	local phase = (rig.phase + dt * cyclesPerSecond) % 1
	rig.phase = phase
	local contact = (phase * 2) % 1
	local weightTransfer = smooth(contact / 0.11) * (1 - smooth((contact - 0.11) / 0.46))
	local rise = math.sin(math.pi * smooth((contact - 0.43) / 0.57)) * (0.025 + 0.045 * pace)
	local sway = math.sin(TAU * (phase + 0.11))
	local twist = math.cos(TAU * (phase - 0.06))
	local direction = rig.direction
	local lean = direction.Z * (0.085 + 0.060 * pace + weightTransfer * 0.040)
	local bank = -sway * (0.012 + 0.010 * pace) - direction.X * 0.037
	local yaw = twist * (0.033 + 0.042 * pace)
	local body = CFrame.new(-sway * (0.015 + 0.018 * pace),
		rise - 0.035 - weightTransfer * (0.095 + 0.075 * pace), -direction.Z * 0.052 * pace)
		* CFrame.Angles(lean, yaw, bank)
	local torso = rig.waist.anchor * body * rig.waist.endFrame
	local weight = rig.weight
	pose(rig.waist, body, weight)
	pose(rig.neck, CFrame.Angles(-lean * 0.74 + weightTransfer * 0.024, -yaw * 0.74, -bank * 0.75), weight)

	poseLeg(rig.leftLeg, phase, direction, torso, pace, weight)
	poseLeg(rig.rightLeg, (phase + 0.5) % 1, direction, torso, pace, weight)
	local armSwing = -direction.Z * math.cos(TAU * (phase - 0.085)) * (0.16 + 0.25 * pace)
	local armSpread = 0.067 + 0.05 * math.abs(direction.X)
	pose(rig.leftArm, CFrame.Angles(0.065 - armSwing, -yaw * 0.27, -armSpread - sway * 0.006), weight)
	pose(rig.rightArm, CFrame.Angles(0.065 + armSwing, -yaw * 0.27, armSpread - sway * 0.006), weight)
end

RunService.PreAnimation:Connect(function()
	-- Restore the underlying pose before Animator evaluates the next frame.
	for motor, transform in original do
		if motor.Parent then
			motor.Transform = transform
		end
	end
	table.clear(original)
end)

local chapter = workspace:WaitForChild("TheEyeChapter01")
local vehicle = chapter:WaitForChild("Vehicle")
local points = require(game.ReplicatedStorage.TheEyeShared.FuelPoints)

-- Um segmento rígido por braço no R6. A alça acompanha a mão após a pose.
local function handleFuel(player, rig, dt)
	local id = player:GetAttribute("FuelAction")
	local network = vehicle:FindFirstChild("FuelNetwork")
	local node = id and network and network:FindFirstChild(id)
	local holding = player:GetAttribute("CarryingFuel")
	local active = node or holding
	local weight = rig.load or 0
	if holding ~= rig.carrying then
		if holding or rig.carrying then rig.lift = 0.36 end
		rig.carrying = holding
		rig.reach = nil
	end
	if not active and weight < 0.01 and not rig.lift then return end
	if player:GetAttribute("Struggle") or player:GetAttribute("DownCause") or rig.humanoid.Sit then
		rig.load, rig.use, rig.lift, rig.reach = 0, 0, nil, nil
		return
	end
	weight += ((if active then 1 else 0)-weight)*(1-math.exp(-dt*14))
	rig.load = weight
	local time = workspace:GetServerTimeNow()
	local swing = math.cos(rig.phase*TAU)*rig.weight
	local right = CFrame.Angles(0.29+0.105*swing,0,0.16)
	local left = CFrame.identity
	local use = rig.use or 0
	use += ((if node then 1 else 0)-use)*(1-math.exp(-dt*10))
	rig.use = use
	if node then
		local point = points.frame(node, vehicle)
		local delta = rig.root.CFrame:PointToObjectSpace(point.Position)
		local yaw = math.clamp(math.atan2(-delta.X, math.max(0.2,-delta.Z)), -0.85, 0.85)
		local kind = node:GetAttribute("Kind")
		local height = math.atan2(delta.Y, math.max(1,delta.Magnitude))
		local lift = if kind == "Tank" then 1.99 elseif kind == "Switch" then 1.41 else 0.94
		local reach = CFrame.Angles(0,yaw,0)*CFrame.Angles(lift+height+0.036*math.sin(time*7),0,-0.24)
		if kind == "Switch" and holding then
			rig.reach = nil
			left = reach
		else
			rig.reach = reach
			left = CFrame.Angles(0,yaw*0.55,0)*CFrame.Angles(lift-0.25+height,0,0.49)
		end
	end
	if rig.reach then right = right:Lerp(rig.reach,use) end
	local function layer(joint, rotation, strength)
		local base = original[joint.motor]
		pose(joint, rotation, strength)
		if base then original[joint.motor] = base end
	end
	layer(rig.rightArm, right, weight)
	if rig.lift then
		rig.lift = math.max(0,rig.lift-dt)
		local bend = math.sin(math.pi*rig.lift/0.36)
		layer(rig.waist,CFrame.Angles(-0.38,0.1,-0.08),bend)
		layer(rig.rightArm,CFrame.Angles(0.87,0,-0.08),bend)
		if rig.lift == 0 then rig.lift = nil end
	elseif node then
		layer(rig.leftArm, left, use)
		layer(rig.waist, CFrame.Angles(-0.15,0.09,0),use)
	end
end

local ride = require(game.ReplicatedStorage.TheEyeShared.CycleConfig).Chapter.Ride
local beginCabin, cabinPose, finishCabin = require(script.Parent.CabinMotion)(vehicle, original, ride)
local nextScan = 0
RunService.PreSimulation:Connect(function(simulationDelta)
	local dt = math.min(simulationDelta, 0.10)
	beginCabin(dt)
	nextScan -= dt
	if nextScan <= 0 then
		nextScan = 0.30
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local rig = rigs[player]
			if not character then
				rigs[player] = nil
			elseif not rig or rig.character ~= character or not rig.root:IsDescendantOf(character) then
				rigs[player] = makeRig(character, player == Players.LocalPlayer)
			end
		end
	end
	for player, rig in rigs do
		if player.Parent ~= Players or player.Character ~= rig.character then
			rigs[player] = nil
		elseif not cabinPose(player, rig) then
			updateWalk(rig, dt)
			handleFuel(player, rig, dt)
		end
	end
end)

-- A interpolação dura somente durante a renderização. A simulação local
-- volta ao pivô replicado antes de avaliar os motores e as colisões.
local playback = require(script.Parent.RidePlayback)(ride.RenderDelay)
local restore
RunService:BindToRenderStep("EyeRide", Enum.RenderPriority.Camera.Value-2, function(dt)
	local pose = vehicle:GetPivot()
	local path = vehicle:GetAttribute("WheelPath") or Vector3.zero
	local camera = workspace.CurrentCamera
	local near = camera and (camera.CFrame.Position-pose.Position).Magnitude < 160
	local active = near and vehicle:GetAttribute("MatchState") == "Active"
	local renderPose, renderPath = playback(dt, pose, path, vehicle:GetAttribute("Round"), active)
	if renderPose ~= pose then
		restore = pose
		vehicle:PivotTo(renderPose)
	end
	finishCabin(renderPose, renderPath)
end)
RunService.PreAnimation:Connect(function()
	if restore then
		vehicle:PivotTo(restore)
		restore = nil
	end
end)
