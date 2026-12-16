local playback = require(script.Parent.RidePlayback)
local cabin = require(game.ReplicatedStorage.TheEyeShared.Cabin)
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local ease, point = cabin.ease, cabin.point
local cues = {
	{0.225,"switch.wav",1.22,0.16}, {0.31,"switch.wav",0.54,0.09},
	{0.47,"bass.wav",1.45,0.10}, {0.72,"bass.wav",0.83,0.11},
	{0.945,"bass.wav",1.1,0.19}, {0.963,"switch.wav",0.88,0.13},
}

local function sound(parent, cue)
	local s = Instance.new("Sound")
	s.SoundId = "rbxasset://sounds/"..cue[2]
	s.PlaybackSpeed, s.Volume = cue[3], cue[4]
	s.RollOffMinDistance, s.RollOffMaxDistance = 4, 32
	s.Parent = parent
	s:Play()
	game.Debris:AddItem(s, 3)
end

-- A trajetória fica no referencial do chassi. O RootJoint absorve a troca
-- do chão pelo SeatWeld, inclusive quando ela chega entre dois quadros.
local function path(side, t, from, ground, sitting)
	local stride = ease(t, 0, 0.215)
	local lean = ease(t,0.15,0.25)*(1-ease(t,0.25,0.39))
	local approach = from:Lerp(ground,stride)
	local steps = math.clamp(math.ceil((from.Position-ground.Position).Magnitude/1.65),1,4)
	local phase = stride*steps*math.pi
	local walk = math.sin(math.pi*stride)
	approach *= F(0,0.10*math.abs(math.sin(phase))*walk+0.34*lean,-0.74*lean)*R(-0.15*lean,0,0)
	-- Recua com a folha, planta o pé interno e passa sob a travessa.
	local brace = ground*F(-side*0.12,-0.02,-0.14)*R(-0.16,-side*0.45,0)
	local rise = F(side*5.35,4.38,0.06)*R(0,side*0.72,0)*R(-0.35,0,side*0.09)
	local sill = F(side*4.02,5.28,-0.86)*R(0,side*0.26,0)*R(-0.27,0,side*0.14)
	local drop = sitting*F(side*0.49,-0.17,-0.14)*R(-0.09,side*0.24,-side*0.24)
	local torso = approach:Lerp(brace,ease(t,0.28,0.405))
	torso = torso:Lerp(rise,ease(t,0.38,0.55))
	torso = torso:Lerp(sill,ease(t,0.49,0.64))
	torso = torso:Lerp(drop,ease(t,0.595,0.765))
	return torso:Lerp(sitting,ease(t,0.77,0.915)), math.sin(phase)*walk
end

-- Alterna os apoios no chão, mesmo entrando de lado ou de costas.
local function approachLeg(from, ground, torso, sign, t)
	local distance = (ground.Position-from.Position).Magnitude
	local count = math.clamp(math.ceil(distance/1.6), 2, 5)
	local cursor = ease(t,0,0.215)*count
	local first = if sign < 0 then 0 else 1
	local index = math.floor((cursor-first)/2)*2+first
	local u = math.clamp(cursor-index,0,1)
	local stride = math.clamp(index-0.5,0,count)
	local nextStride = math.clamp(index+1.5,0,count)
	if index < 0 then nextStride = 0 elseif index+2 >= count then nextStride = count end
	if index == 1 then stride = 0 end
	local foot = from:Lerp(ground,(stride+(nextStride-stride)*ease(u,0,1))/count)
	local hip = torso*V(sign*0.5,-1,0)
	local toe = foot*V(sign*0.5,-3+0.22*math.min(distance,1)*math.sin(math.pi*u),0)
	local up = (hip-toe).Unit
	local right = torso.LookVector:Cross(up).Unit
	return torso:ToObjectSpace(CFrame.fromMatrix(hip-up,right,up))
end

local function animate(rig, side, t, now, frame, steering, rim, load, shock, original, exiting, seat)
	local char = rig.character
	local seated = ease(t,0.58,0.78)
	local breathing = math.sin(now*2.3+side)
	local pitch = if side < 0 then -0.105+0.028*load.Y else 0.025+0.05*load.Y
	local roll = load.Z*(if side < 0 then 0.034 else 0.055)
	local sitting = F(side*1.92,5.45+0.014*breathing-shock,-0.59)*R(pitch+0.008*breathing,0,roll)
	local torso, swing = sitting, 0
	local ground, from
	if t < 1 then
		ground = char:GetAttribute("CabinGround")
		from = if exiting then ground else char:GetAttribute("CabinFrom")
		if not ground or not from then return end
		torso, swing = path(side,t,from,ground,sitting)
	end
	local root = frame:ToObjectSpace(rig.root.CFrame)
	local weld = seat and seat:FindFirstChild("SeatWeld")
	if weld and weld.Part1 == rig.root then
		root = frame:ToObjectSpace(seat.CFrame)*weld.C0*weld.C1:Inverse()
	end
	local function set(joint, target)
		local m = joint.motor
		original[m] = m.Transform
		m.Transform = m.C0:Inverse()*target*m.C1
	end
	set(rig.waist,root:ToObjectSpace(torso))
	set(rig.neck,F(0,1,0)*R(-pitch*seated,-steering*0.09*seated,-roll*0.65)*F(0,0.5,0))
	local door = cabin.door(side,t)
	local pry = char:GetAttribute("CabinPry") or 0
	local age = now-math.abs(pry)
	for _, sign in {-1,1} do
		local outer = sign == side
		local lift = if outer then ease(t,0.51,0.70) else ease(t,0.38,0.56)
		local pedal = if side < 0 then 1.24+sign*0.06 else 1.12-sign*0.06
		local step = math.sin(math.pi*lift)
		local leg = F(sign*0.5,-1,0)*R(pedal*lift+0.49*step+sign*swing*0.53,0,sign*0.08*lift)*F(0,-1,0)
		if t < 0.26 and from and ground then
			leg = approachLeg(from,ground,torso,sign,t):Lerp(leg,ease(t,0.185,0.26))
		end
		set(if sign < 0 then rig.leftLeg else rig.rightLeg,leg)
		local stretch = if outer then ease(t,0.13,0.22)*(1-ease(t,0.31,0.41)) else 0
		local pull = if outer then ease(t,0.62,0.74)*(1-ease(t,0.78,0.87)) else 0
		local shoulder = V(sign*(1.36+0.12*pull),0.54+0.39*stretch,-0.16*pull)
		local arm = F(sign*1.49,0.5,0)*R(-sign*swing*0.42,0,sign*0.04)*F(0,-0.5,0)
		local function reach(goal, weight, grip)
			if weight <= 0 then return end
			local hand = torso:PointToObjectSpace(goal)
			local delta = shoulder-hand
			if delta.Magnitude < 0.01 then return end
			local up = delta.Unit
			local right = V(1,0,0)-up*up.X
			if right.Magnitude < 0.1 then right = up:Cross(V(0,0,1)) end
			right = right.Unit
			local center = shoulder-up*math.clamp(delta.Magnitude-1,0.28,1.0)
			if grip then center = hand+up end
			arm = arm:Lerp(CFrame.fromMatrix(center,right,up),weight)
		end
		if outer then
			reach(door*point(side,1.119,1.57,-0.038),ease(t,0.09,0.225)*(1-ease(t,0.32,0.45)))
			reach(door*point(side,0.92,1.457,0.382),ease(t,0.57,0.74)*(1-ease(t,0.90,1)))
		else
			reach(point(side,0.94,1.68,0.82),ease(t,0.31,0.49)*(1-ease(t,0.55,0.70)))
		end
		local settle = if outer then ease(t,0.90,1) else ease(t,0.62,0.78)
		if side < 0 then
			reach(rim*V(sign*cabin.radius,0,0),settle,true)
		else
			local rest = F(sign*1.45,0.51,0)*R(0.49+0.03*breathing,0,-sign*0.16)*F(0,-0.5,0)
			arm = arm:Lerp(rest,settle)
			if math.sign(pry) == sign and age >= 0 and age < 0.43 then
				local push = ease(age,0,0.13)*(1-ease(age,0.16,0.43))
				arm = arm:Lerp(F(sign*1.38,0.52,0)*R(1.78,0,sign*0.88)*F(0,-0.5,0),push)
			end
		end
		set(if sign < 0 then rig.leftArm else rig.rightArm,arm)
	end
end

return function(vehicle, original, tune)
	local rim = cabin.wheel
	local seats = {[-1]=vehicle:WaitForChild("DriverSeat"), [1]=vehicle:WaitForChild("PassengerSeat")}
	local steering, load, shock = 0, Vector3.zero, 0
	local wheels = {}
	for _, name in {"FrontLeft","FrontRight","RearLeft","RearRight"} do
		local mesh = vehicle:WaitForChild("Bodywork"):WaitForChild(name):WaitForChild(name)
		local side = if name:find("Left") then -1 else 1
		local front = name:find("Front") ~= nil
		local hub = cabin.point(side,0.951,0.5,if front then 1.64 else -1.48)
		table.insert(wheels,{mesh=mesh,hub=F(hub),side=side,front=front,travel=0})
	end
	local round = vehicle:GetAttribute("Round")
	local frame = vehicle:GetPivot()
	local now, near
	local doors = {[-1]={name="DoorL"}, [1]={name="DoorR"}}
	local function begin(dt)
		now = workspace:GetServerTimeNow()
		frame = playback.frame(vehicle)
		local camera = workspace.CurrentCamera
		near = camera and (camera.CFrame.Position-frame.Position).Magnitude < 145
		local reset = round ~= vehicle:GetAttribute("Round") or vehicle:GetAttribute("MatchState") == "Ready"
		round = vehicle:GetAttribute("Round")
		local target = vehicle:GetAttribute("Steer") or 0
		steering += (target-steering)*(if reset then 1 else 1-math.exp(-tune.SteerBlend*dt))
		rim = cabin.wheel*R(0,0,-steering*tune.RimAngle)
		load = load:Lerp(vehicle:GetAttribute("DriveLoad") or Vector3.zero, if reset then 1 else 1-math.exp(-dt*9))
		local front = vehicle:GetAttribute("FrontTravel") or Vector3.zero
		local rear = vehicle:GetAttribute("RearTravel") or Vector3.zero
		shock = if reset then 0 else math.max(shock*math.exp(-dt*14), math.min(0.045,rear.Z*0.065))
		local blend = if reset or not near then 1 else 1-math.exp(-dt*tune.WheelBlend)
		for _, wheel in wheels do
			local axle = if wheel.front then front else rear
			local rise = if wheel.side < 0 then axle.X else axle.Y
			wheel.travel += (rise-wheel.travel)*blend
		end
		for _, door in doors do door.t = 0 end
	end
	local function pose(player, rig)
		local char, h = rig.character, rig.humanoid
		if not (near or rig.isLocal) or h.Health <= 0 or player:GetAttribute("DownCause")
			or player:GetAttribute("Struggle") then return false end
		local start = char:GetAttribute("CabinStart")
		local side = if start then char:GetAttribute("CabinSide")
			else char:GetAttribute("CabinSeat") or (if h.SeatPart == vehicle.DriverSeat then -1 elseif h.SeatPart == vehicle.PassengerSeat then 1 else nil)
		if not side then return false end
		local t, exiting = 1, false
		if start then
			exiting = char:GetAttribute("CabinExit")
			local elapsed = math.clamp((now-start)/(if exiting then cabin.leave else cabin.enter),0,1)
			t = if exiting then 1-elapsed else elapsed
			local door = doors[side]
			if door.start ~= start then door.start, door.last = start, 0 end
			for _, cue in cues do
				local at = cue[1]
				if exiting then
					if at < 0.25 then at = 0.035
					elseif at < 0.4 then at = 0.115
					elseif at < 0.75 then at = 1-at
					else at -= 0.19 end
				end
				if door.last < at and elapsed >= at and elapsed-at < 0.12 then
					sound(if side < 0 then vehicle.DriverSeat else vehicle.PassengerSeat, cue)
				end
			end
			door.t, door.last = t, elapsed
		end
		rig.weight, rig.speed = 0, 0
		animate(rig, side, t, now, frame, steering, rim, load, shock, original, exiting, seats[side])
		return true
	end
	local function finish(renderPose, renderPath)
		frame = renderPose or vehicle:GetPivot()
		local path = renderPath or vehicle:GetAttribute("WheelPath") or Vector3.zero
		-- Reconstitui a pose absoluta, inclusive ao entrar no alcance ou após perda de quadros.
		for _, tire in wheels do
			local offset = tire.mesh:GetAttribute("HubOffset")
			if offset and near then
				local yaw = if tire.front then -steering*tune.TireAngle else 0
				local spin = -(path.X-tire.side*path.Y)/(cabin.unit*0.501)
				tire.mesh.CFrame = frame*tire.hub*F(0,tire.travel,0)*R(0,yaw,0)*R(spin,0,0)*offset
			end
		end
		local model = vehicle.Bodywork:FindFirstChild("Cabin")
		if not model then return end
		local base = R(0,-math.pi/2,0)
		for side, door in doors do
			local part, rail = model:FindFirstChild(door.name), model:FindFirstChild(door.name.."Rail")
			if part and rail and (near or door.open) then
				local hinge = frame*cabin.door(side,door.t)
				part.CFrame = hinge*F(point(side,1.0195,1.49953747,0.35))*base
				rail.CFrame = hinge*F(point(side,1.068,2.197,0.33))
				door.open = door.t ~= 0
			end
		end
		local wheel = model:FindFirstChild("Steering")
		if wheel and near then wheel.CFrame = frame*rim*base end
	end
	return begin, pose, finish
end
