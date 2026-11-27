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
local STANCE = 0.64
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
		leg.restY = lowestY(waist.anchor * waist.endFrame * leg.anchor * leg.endFrame, leg.halfSize)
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

local function poseLeg(leg, phase, direction, torso, stride, weight)
	local reach, lift
	if phase < STANCE then
		-- The leg bears weight through most of the cycle.
		reach, lift = 1 - 2 * phase / STANCE, 0
	else
		local swing = (phase - STANCE) / (1 - STANCE)
		local drag = smooth(swing ^ 1.4)
		reach = -1 + 2 * drag
		lift = 0.19 * math.sin(math.pi * drag) ^ 2
	end

	local pitch = -direction.Z * reach * math.rad(32) * stride
	local roll = direction.X * reach * math.rad(21) * stride
	local rotation = CFrame.Angles(pitch, 0, roll)
	local foot = torso * leg.anchor * rotation * leg.endFrame
	local correction = math.clamp((leg.restY + lift * stride - lowestY(foot, leg.halfSize)) / torso.UpVector.Y,
		-0.30, 0.30)
	pose(leg, CFrame.new(0, correction, 0) * rotation, weight)
	return pitch
end

local function updateWalk(rig, dt)
	local humanoid, root = rig.humanoid, rig.root
	if not rig.character:IsDescendantOf(workspace) or not root:IsDescendantOf(rig.character) then
		return
	end
	local state = humanoid:GetState()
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

	local phase = (rig.phase + dt * math.min(rig.speed / 17.5, 1.18)) % 1
	rig.phase = phase
	local contact = (phase * 2) % 1
	local weightTransfer = smooth(contact / 0.13) * (1 - smooth((contact - 0.13) / 0.51))
	local sway = math.sin(TAU * (phase + 0.11))
	local direction = rig.direction
	local lean = direction.Z * (0.115 + weightTransfer * 0.04)
	local bank = -sway * 0.045 - direction.X * 0.065
	local stride = 0.52 + 0.48 * math.clamp(rig.speed / 14, 0, 1)
	local body = CFrame.new(-sway * 0.105, -0.055 - weightTransfer * 0.125, 0)
		* CFrame.Angles(lean, sway * 0.046, bank)
	local torso = rig.waist.anchor * body * rig.waist.endFrame
	local weight = rig.weight
	pose(rig.waist, body, weight)
	pose(rig.neck, CFrame.Angles(-lean * 0.67 + weightTransfer * 0.022, -sway * 0.028, -bank * 0.72), weight)

	local left = poseLeg(rig.leftLeg, phase, direction, torso, stride, weight)
	local right = poseLeg(rig.rightLeg, (phase + 0.5) % 1, direction, torso, stride, weight)
	pose(rig.leftArm, CFrame.Angles(0.08 - left * 0.28, 0, -0.065), weight)
	pose(rig.rightArm, CFrame.Angles(0.08 - right * 0.28, 0, 0.065), weight)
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

local nextScan = 0
RunService.PreSimulation:Connect(function(simulationDelta)
	local dt = math.min(simulationDelta, 0.10)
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
		else
			updateWalk(rig, dt)
		end
	end
end)
