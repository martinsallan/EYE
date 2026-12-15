-- O servidor replica só o centro e a fase. Juntas e crostas ficam locais.
local collection = game:GetService("CollectionService")
local run = game:GetService("RunService")
local C, R, V = CFrame.new, CFrame.Angles, Vector3.new
local slate = { Color3.fromHex("76788C"), Color3.fromHex("9091A1"), Color3.fromHex("66697F") }
local dark = Color3.fromHex("414151")
local ember = Color3.fromHex("ED3024")
local residents = {}
local function sound(parent, file, speed, volume)
	local s = Instance.new("Sound")
	s.SoundId = "rbxasset://sounds/" .. file
	s.PlaybackSpeed = speed
	s.Volume = volume
	s.RollOffMinDistance = 7
	s.RollOffMaxDistance = 48
	s.Parent = parent
	return s
end

local function create(marker)
	if residents[marker] then
		return
	end
	local model = Instance.new("Model")
	model.Name = "Habitante"
	local pose = marker:GetAttribute("Pose")
	local function block(name, size, color)
		local part = Instance.new("Part")
		part.Name = name
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.Size = size
		part.Color = color
		part.Material = Enum.Material.Slate
		part.Parent = model
		return part
	end
	local function limb(name, size, color, side)
		local base = block(name, size, color)
		local chip = block("Crosta", size * V(0.54, 0.46, 0.65), slate[2])
		local edge = block("Lasca", size * V(0.45, 0.32, 0.43), slate[3])
		return function(frame)
			base.CFrame = frame
			chip.CFrame = frame * C(side * size.X * 0.31, -size.Y * 0.17, -size.Z * 0.29)
			edge.CFrame = frame * C(side * size.X * 0.22, size.Y * 0.26, -size.Z * 0.42) * R(0, 0.09 * side, 0)
		end
	end
	local torso = limb("Tronco", V(1.86, 1.9, 1), slate[3], 1)
	local head = block("Rosto", V(1.21, 1.14, 1.1), slate[1])
	local hair = block("Coroa", V(1.32, 0.36, 1.2), dark)
	local jaw = block("Maxilar", V(0.86, 0.45, 0.48), slate[2])
	local cap = block("Aba", V(1.36, 0.12, 0.68), dark)
	cap.Transparency = if pose == "Standing" or pose == "Kneeling" then 0 else 1
	local limbs = {}
	for _, side in { -1, 1 } do
		limbs[side] = {
			thigh = limb("Coxa", V(0.86, 1.08, 0.9), slate[1], side),
			shin = limb("Canela", V(0.83, 1, 0.84), slate[3], side),
			boot = block("Sapato", V(0.92, 0.35, 1.17), dark),
			arm = limb("Braço", V(0.79, 1.06, 0.88), slate[1], side),
			hand = limb("Antebraço", V(0.72, 1.04, 0.76), slate[3], side),
			eye = block("Fenda", V(0.32, 0.105, 0.09), dark),
		}
	end
	local step = sound(marker, "action_jump_land.mp3", 0.56, 0.63)
	local crack = sound(marker, "impact_explosion_03.mp3", 0.69, 0.56)
	local grind = sound(marker, "action_get_up.mp3", 0.47, 0.8)
	local previous, base, phase, bend, reach, tilt, stride = nil, marker.CFrame, 0, 0, 0, 0, 0
	local previousRest, charge = nil, 0
	local function draw(dt, now)
		local mode = marker:GetAttribute("Mode")
		local frozen = mode == "Frozen"
		local resting = marker:GetAttribute("Resting")
		local change = previous ~= mode
		if change then
			previous = mode
			if frozen then
				step:Stop()
				crack:Stop()
				grind:Stop()
			elseif mode == "Windup" then
				grind:Play()
				crack:Play()
			elseif mode == "Rise" or mode == "Drag" then
				grind:Play()
			elseif mode == "Stunned" or mode == "Rush" then
				crack:Play()
			end
			for _, l in limbs do
				l.eye.Material = if frozen then Enum.Material.Slate else Enum.Material.Neon
				l.eye.Color = if frozen then dark else ember
			end
		elseif frozen and base == marker.CFrame and previousRest == resting then
			return
		end
		previousRest = resting
		local age = math.max(0, now - (marker:GetAttribute("Started") or now))
		local alpha = if frozen then 0 else 1 - math.exp(-dt * 16)
		local travel = (marker.Position - base.Position).Magnitude
		if frozen or travel > 5 then
			base = marker.CFrame
		else
			base = base:Lerp(marker.CFrame, alpha)
		end
		local rise = if mode == "Rise" then math.clamp((age - 0.22) / 0.98, 0, 1) else 1
		local rest = if resting then 1 - rise * rise * (3 - 2 * rise) else 0
		if frozen and resting then
			rest = 1
			phase = 0
			bend = 0
			reach = 0
			tilt = 0
			stride = 0
		end
		local sitting = if pose == "Seated" then rest else 0
		local kneel = if pose == "Kneeling" then rest else 0
		local squat = if pose == "Crouching" then rest else 0
		if not frozen or resting then
			charge = if mode == "Windup" then math.clamp(age * 1.7, 0, 1) else 0
		end
		local rush = mode == "Rush"
		local drag = mode == "Drag"
		local stunned = mode == "Stunned"
		local walking = mode == "Hunt" or drag or rush
		local before = math.floor(phase / math.pi)
		if walking then
			phase += math.min(travel * alpha, dt * 32) * math.pi / (if rush then 3.2 else 2.15)
		end
		if before ~= math.floor(phase / math.pi) then
			step:Play()
		end
		stride += ((if walking then math.min(1, travel * 5) else 0) - stride) * alpha
		bend += ((if stunned then 0.46 elseif mode == "Miss" then 0.28 else 0.34 * charge) - bend) * alpha
		reach += ((if drag or rush then 1.48 elseif stunned then -0.4 else 0.38 + charge * 0.42) - reach) * alpha
		tilt += ((if stunned then 0.49 elseif rush then -0.65 elseif mode == "Miss" then -0.78 else -0.15 - 0.43 * charge) - tilt) * alpha
		local swing = math.cos(phase) * stride
		local lift = math.abs(math.sin(phase)) * stride
		local hip = base
			* C(0.105 * swing, -1 + 0.13 * lift - bend - 0.08 * sitting - 0.57 * kneel - 0.88 * squat, -2.05 * sitting)
		local spine = hip * R(tilt - 0.27 * squat, 0.13 * swing + 0.32 * charge, 0.07 * swing - 0.18 * charge)
		torso(spine * C(0, 0.96, 0))
		local neck = spine * C(0, 2.44, -0.04) * R(-tilt * 0.72 - 0.22 * rest, 0.18 * rest, 0.09 + 0.2 * charge)
		head.CFrame = neck
		hair.CFrame = neck * C(0, 0.5, 0.04)
		cap.CFrame = neck * C(0, 0.38, -0.66)
		jaw.CFrame = neck * C(0, -0.33, -0.4)
		for side, l in limbs do
			local forward = math.max(0, side * math.sin(phase)) * stride
			local thighAngle = 0.55 * swing * side + forward * 0.31 + bend * 1.55 + 1.45 * sitting + 1.08 * squat
			local shinAngle = -forward * 0.64 - bend * 1.45 - 1.55 * kneel - 1.12 * squat
			local thigh = hip * C(0.48 * side, 0, 0) * R(thighAngle, 0, 0.045 * side)
			l.thigh(thigh * C(0, -0.5, 0))
			local knee = thigh * C(0, -1, 0) * R(shinAngle - thighAngle, 0, 0)
			l.shin(knee * C(0, -0.49, 0))
			l.boot.CFrame = knee * C(0, -0.83, -0.11)
			local arm = spine
				* C(1.26 * side, 1.76, 0)
				* R(
					reach - 0.36 * swing * side + rest * (0.48 + 0.31 * side) + 0.75 * charge * side,
					0,
					side * (0.12 + 0.46 * charge)
				)
			l.arm(arm * C(0, -0.43, 0))
			l.hand(arm * C(0, -0.91, 0) * R(0.29 + 0.65 * rest + 0.39 * charge, -side * 0.19, 0) * C(0, -0.5, 0))
			l.eye.CFrame = neck * C(side * 0.29, 0.03, -0.56) * R(0, 0, side * 0.18)
			l.eye.Size = V(0.32 + 0.14 * charge, 0.105 + 0.13 * charge, 0.09)
			l.eye.Color = if frozen then dark else ember:Lerp(Color3.fromHex("FFDB91"), charge)
		end
	end
	residents[marker] = { draw = draw, model = model, sounds = { step, grind, crack } }
	draw(0, workspace:GetServerTimeNow())
	model.Parent = workspace
end

collection:GetInstanceAddedSignal("StoneResident"):Connect(create)
collection:GetInstanceRemovedSignal("StoneResident"):Connect(function(marker)
	local item = residents[marker]
	if item then
		item.model:Destroy()
		for _, s in item.sounds do
			s:Destroy()
		end
		residents[marker] = nil
	end
end)
for _, marker in collection:GetTagged("StoneResident") do
	create(marker)
end
run.PreRender:Connect(function(dt)
	local now = workspace:GetServerTimeNow()
	for _, item in residents do
		item.draw(dt, now)
	end
end)
