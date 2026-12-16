local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local rig = require(storage.TheEyeShared.SculptureRig)
local route = require(script.Parent.SculptureRoute)
local gait = require(script.Parent.SculptureGait)
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local up = Vector3.yAxis
local function flat(v)
	return V(v.X, 0, v.Z)
end
local function direction(v, fallback)
	return if flat(v).Magnitude > 0.01 then flat(v).Unit else fallback
end
local function facing(p, d)
	return CFrame.lookAlong(p, d)
end
local function candidate(p, now, vehicle)
	if
		not p
		or p.Parent ~= Players
		or p:GetAttribute("DownCause")
		or p:GetAttribute("Struggle")
		or (p:GetAttribute("GraceEnd") or 0) > now
		or (p:GetAttribute("GrabGrace") or 0) > now
	then
		return nil
	end
	local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if h and h.Health > 0 and h.RootPart and (not h.RootPart.Anchored or p.Character:GetAttribute("CabinStart")) then
		local seat = h.SeatPart
		if not seat and not h.Sit then
			return h.RootPart
		elseif
			vehicle
			and (seat == vehicle.DriverSeat or seat == vehicle.PassengerSeat)
			and seat.Occupant == h
			and (seat.Position - h.RootPart.Position).Magnitude < 4
		then
			return h.RootPart, seat
		end
	end
	return nil, nil
end

return function(vehicle, config, incapacitate)
	local nav = route(vehicle)
	local chase = require(script.Parent.SculptureChase)(vehicle, config, nav)
	local seat, roadMode
	local remote = Instance.new("RemoteEvent")
	remote.Name = "SculpturePose"
	local sample, awake, frame, walk
	local elapsed, speed, clock = 0, 0, 0
	local mode, since = "Wake", 0
	local target, known, site, port, arm, way, dash
	local nextThink, nextPlan, nextRush, seen, visit, stalled, bias = 0, 0, 0, 0, 0, 0, 1
	local api = {}
	local sent = setmetatable({}, { __mode = "k" })
	remote.OnServerEvent:Connect(function(player)
		local now = os.clock()
		if sample and (sent[player] or 0) < now then
			sent[player] = now + 2
			remote:FireClient(player, sample, awake)
		end
	end)
	remote.Parent = storage
	local function enter(name)
		mode, since = name, clock
	end
	function api.reset()
		chase.reset()
		seat, roadMode = nil, false
		frame, walk, sample, awake = nil, nil, nil, false
		target, known, site, port, arm, way, dash = nil, nil, nil, nil, nil, nil, nil
		elapsed, speed, clock = 0, 0, 0
		nextThink, nextPlan, nextRush, seen, visit, stalled, bias = 0, 0, 0, 0, 0, 0, 1
		enter("Wake")
		remote:FireAllClients(nil, false)
	end
	local function choosePort(previous)
		local best, cost = nil, math.huge
		for _, p in site.ports do
			local score = (p.at - known).Magnitude * 2 + (p.stand - frame.Position).Magnitude * 0.38
			if previous == p then
				score += 75
			end
			if (p.at - known).Magnitude < 5.2 then
				score -= 34
			end
			if score < cost then
				best, cost = p, score
			end
		end
		port = best
		visit = clock
		nextPlan = 0
	end
	local function detect(now)
		nav.refresh()
		local best, cost, where, inside, riding = nil, math.huge, nil, nil, nil
		for _, player in Players:GetPlayers() do
			local root, passenger = candidate(player, now, vehicle)
			if not root then
				continue
			end
			local pos = root.Position
			local distance = (pos - frame.Position).Magnitude
			local house = not passenger and nav.site(pos) or nil
			local visible = distance < 230 and nav.clear(frame * V(0, 13, -2), pos, 0.18)
			local motion = if passenger
				then math.abs(chase.velocity)
				else math.min(16, root.AssemblyLinearVelocity.Magnitude)
			local audible = distance < 44 + motion * (if passenger then 7 else 0.8) or (house and distance < 170)
			local score = distance
				+ (if house then 12 else 0)
				- (if player == target then 18 else 0)
				+ (if visible then 0 else 16)
				- motion * 0.45
			if not passenger and visible and distance < 14 then
				score -= 14
			end
			if (visible or audible) and score < cost then
				best, cost, where, inside, riding = player, score, pos, house, passenger
			end
		end
		if best then
			local changed = best ~= target or site ~= inside or seat ~= riding
			seat = riding
			target, known, site, seen = best, where, inside, clock
			if changed then
				port, way = nil, nil
				nextPlan = 0
				if site then
					choosePort(nil)
				end
			elseif port and (port.at - known).Magnitude > 6 and clock - visit > 1.2 then
				for _, other in site.ports do
					if (other.at - known).Magnitude < 5.2 then
						choosePort(nil)
						break
					end
				end
			end
		elseif not candidate(target, now, vehicle) or clock - seen > 2.8 then
			target, site, port, seat = nil, nil, nil, nil
			if clock - seen > 5 and known then
				known, way = nil, nil
				nextPlan = 0
			end
		end
	end
	-- A mesma IK da apresentação verifica o alcance. Só a cadeia em uso
	-- é resolvida no servidor. As sondas incluem a palma e a ponta dos dedos.
	local function clearChain(base, look, bend, roll, feet, index)
		local _, joints = rig.solve(base, look, bend, roll, feet, index)
		local j = joints[index]
		if nav.clear(j[1], j[2], 0.78) and nav.clear(j[2], j[3], 0.65) and nav.clear(j[3], j[4], 0.92) then
			return j
		end
		return nil
	end

	local function feasible(plan, point)
		local i = plan.index
		local feet = {}
		local last = nil
		for k = 0, 6 do
			local u = k / 6
			feet[i] = plan.ready:Lerp(plan.goal, u) + up * (plan.arc * math.sin(math.pi * u))
			local tilt = sample.roll + rig.limbs[i].s * 0.095 * (1 - 2 * u)
			local j = clearChain(sample.base, sample.look, sample.bend, tilt, feet, i)
			if not j or (last and (not nav.clear(last[4], j[4], 0.82) or not nav.clear(last[3], j[3], 0.6))) then
				return false
			end
			last = j
		end
		return last and (last[4] - point).Magnitude < 2.3
	end

	local function beginStrike(point, opening)
		local d = if opening then -opening.out else direction(point - frame.Position, frame.LookVector)
		local first = if frame:PointToObjectSpace(point).X >= 0 then 1 else 2
		local wrist = point - d * 2.65 + up * 0.66
		if not opening then
			arm = {
				index = first,
				goal = facing(wrist, d),
				ready = frame * C(rig.limbs[first].s * 5.6, 5, -5) * R(0.13, 0, 0),
				arc = 0,
				prep = 0,
				extend = 0,
				victim = target,
			}
			enter("Windup")
			return
		end
		local setback = (opening.stand - opening.at):Dot(opening.out)
		local outside = opening.at + opening.out * math.max(5.2, setback - 5)
		local right = d:Cross(up)
		-- Tenta o eixo do vão e depois as duas bordas, primeiro com a mão mais próxima.
		-- A trajetória escolhida fica travada até terminar o golpe.
		local margin = math.min(2.75, opening.width * 0.5 - 1.15)
		for _, offset in { 0, margin * rig.limbs[first].s, -margin * rig.limbs[first].s } do
			for _, index in { first, 3 - first } do
				local lane = opening.at + right * offset
				local shift = if offset == 0 then Vector3.zero else right * (lane - point):Dot(right)
				local ready = outside + right * offset + up * (if offset == 0 then 0 else 1.6)
				local goal = facing(wrist, d)
				if offset ~= 0 then
					goal = CFrame.lookAt(wrist + shift, point + up * 0.66)
				end
				local plan = {
					index = index,
					goal = goal,
					ready = facing(ready, d),
					arc = 1.65,
					port = opening,
					prep = 0,
					extend = 0,
					victim = target,
				}
				if feasible(plan, point) then
					arm = plan
					enter("Windup")
					return
				end
			end
		end
		choosePort(opening)
		enter("Search")
	end
	local function attackPoint(root)
		local pos = root.Position
		if port then
			local offset = pos - port.at
			local depth = -offset:Dot(port.out)
			if depth < -0.35 or depth > 4.6 or math.abs(offset:Dot(port.out:Cross(up))) > 2.65 then
				return nil
			end
			local point = V(pos.X, if port.window then port.at.Y else pos.Y, pos.Z)
			if not nav.clear(port.at + port.out * 2, point, 0.78) then
				return nil
			end
			return point
		end
		if not nav.site(pos) and nav.clear(frame * V(0, 4, -1), pos, 0.85) then
			return pos
		end
		return nil
	end
	local function safeArm(p)
		local j = clearChain(p.base, p.look, p.bend, p.roll, p.feet, arm.index)
		if not j then
			return nil
		end
		local last = arm.last
		if last and (not nav.clear(last[4], j[4], 0.82) or not nav.clear(last[3], j[3], 0.6)) then
			return nil
		end
		arm.last = j
		return j[4]
	end

	local function update(now, dt)
		clock += dt
		local age = clock - since
		local pos = frame.Position
		local forward = frame.LookVector
		local desired, heading = 0, forward
		chase.observe(dt)
		local other = chase.retarget(seat)
		if other and other.Occupant then
			local player = Players:GetPlayerFromCharacter(other.Occupant.Parent)
			local _, occupied = candidate(player, now, vehicle)
			if occupied == other then
				target, seat, seen = player, other, clock
			end
		end
		local busy = arm or mode == "Brace" or mode == "Rush" or mode == "Recover" or chase.committed()
		if clock >= nextThink then
			if not busy then
				detect(now)
			else
				nav.refresh()
			end
			nextThink = clock + 0.18
		end
		local root, actualSeat = candidate(target, now, vehicle)
		if seat ~= actualSeat then
			root = nil
			nextThink = 0
		end
		local riding = seat and root and clock - seen < 0.4
		if chase.committed() then
			riding = seat and root
			if riding then
				known, seen = root.Position, clock
			end
		end
		local aim = known or pos + forward * 36 + up * 6
		if roadMode and not riding then
			chase.leave()
			roadMode = false
			way, nextPlan = nil, 0
			enter("Recover")
			age = 0
		end
		if riding and (roadMode or not busy) then
			roadMode = true
			local nextMode
			nextMode, desired, heading = chase.plan(frame, speed, seat, dt)
			if mode ~= nextMode then
				enter(nextMode)
			end
			aim = root.Position + up
		elseif mode == "Wake" and age < 0.85 then
			desired = 0
		elseif mode == "Brace" then
			if age >= 0.94 then
				enter("Rush")
			end
		elseif mode == "Rush" then
			heading = dash
			desired = config.VehicleSpeed * 1.08
			if age > 0.98 or not nav.corridor(pos, pos + dash * 4) then
				enter("Recover")
				nextRush = clock + 4.6
				desired = 0
			end
		elseif mode == "Recover" then
			if arm then
				arm.extend = math.max(0, arm.retract * (1 - age / 0.43))
				arm.prep = math.clamp(1 - (age - 0.43) / 0.55, 0, 1)
			end
			if age > 1.22 then
				arm = nil
				enter("Search")
				nextThink = 0
			end
		elseif arm then
			if mode == "Climb" then
				arm.prep = math.clamp(age / 0.76, 0, 1)
				arm.extend = math.clamp((age - 0.76) / 0.65, 0, 1)
				if age > 1.94 then
					arm.retract = arm.extend
					enter("Recover")
					choosePort(port)
				end
			elseif mode == "Windup" then
				arm.prep = math.clamp(age / 0.8, 0, 1)
				if age >= 1.05 then
					enter("Strike")
				end
			elseif mode == "Strike" then
				arm.extend = math.clamp(age / 0.32, 0, 1)
				if age > 0.5 then
					arm.retract = arm.extend
					enter("Recover")
				end
			elseif mode == "Catch" and age > 0.68 then
				arm.retract = arm.extend
				enter("Recover")
			end
		elseif known then
			local to = flat(known - pos)
			local dist = to.Magnitude
			local direct = direction(to, forward)
			local stand = if port then port.stand else known - direct * 10.5
			if not port and dist < 16 and not nav.clear(pos + up * 4, known, 0.85) then
				stand = pos + direct:Cross(up) * bias * 15
			end
			local remaining = flat(stand - pos).Magnitude
			if port and remaining < 1.65 then
				heading = if math.abs((port.at - port.stand):Dot(port.out:Cross(up))) > 4
					then direction(port.at - pos, -port.out)
					else -port.out
				if mode ~= "Inspect" then
					enter("Inspect")
					age = 0
				end
				aim = port.at
				if age > 0.86 and forward:Dot(heading) > 0.975 and root then
					local point = attackPoint(root)
					if point then
						beginStrike(point, port)
					elseif age > 2.35 then
						local side = if frame:PointToObjectSpace(port.at).X >= 0 then 1 else 2
						if not port.ledge then
							choosePort(port)
							enter("Search")
							return
						end
						local hand = port.ledge + frame.RightVector * rig.limbs[side].s * 5.6
						local goal = facing(hand, -port.out) * R(math.rad(22), 0, 0)
						arm = {
							index = side,
							goal = goal,
							ready = goal * R(1.02, 0, 0) + port.out * 2 - up * 4,
							port = port,
							arc = 0,
							prep = 0,
							extend = 0,
						}
						enter("Climb")
					end
				end
			elseif
				not port
				and dist <= 14
				and root
				and clock - seen < 0.35
				and nav.clear(pos + up * 4, known, 0.85)
			then
				heading = direct
				if speed < 4 and forward:Dot(direct) > 0.89 then
					local point = attackPoint(root)
					if point then
						beginStrike(point, nil)
					else
						desired = 3
					end
				end
			else
				if clock >= nextPlan or not way or (flat(way - pos).Magnitude < 1.6 and clock >= nextPlan - 0.3) then
					way = nav.waypoint(pos, stand, site, bias)
					nextPlan = clock + 0.45
				end
				heading = direction(way - pos, forward)
				local alignment = forward:Dot(heading)
				local pursue = dist > 25 and clock - seen < 0.6
				local nextMode = if pursue then "Pursue" else "Search"
				if mode ~= nextMode then
					enter(nextMode)
				end
				desired = math.min(if pursue then 17 else 8, remaining * 2.4, flat(way - pos).Magnitude * 3)
					* math.clamp(alignment * 1.6, 0, 1)
				if
					root
					and dist > 45
					and dist < 94
					and clock > nextRush
					and alignment > 0.987
					and forward:Dot(direct) > 0.96
					and nav.corridor(pos, pos + forward * 40)
				then
					dash = forward
					enter("Brace")
					desired = 0
				end
				if port and clock - visit > 14 and remaining > 4 then
					choosePort(port)
				end
			end
		else
			if mode ~= "Search" then
				enter("Search")
			end
			-- Busca pelo eixo da via quando o grupo se afastou entre ciclos.
			if clock >= nextPlan then
				way = nil
				local nearest, sound = math.huge, nil
				for _, p in Players:GetPlayers() do
					local r = candidate(p, now, vehicle)
					if r and (r.Position - pos).Magnitude < nearest then
						nearest = (r.Position - pos).Magnitude
						sound = r.Position
					end
				end
				if sound then
					way = nav.roadStep(pos, sound)
				end
				nextPlan = clock + 1
			end
			if way and flat(way - pos).Magnitude > 2 then
				heading = direction(way - pos, forward)
				desired = (if math.abs(chase.velocity) > 5 then 24 else 8) * math.max(0, forward:Dot(heading))
			end
			aim = pos + forward * 25 + up * 5 + frame.RightVector * math.sin(clock) * 19
		end

		local turn = math.atan2(-frame.RightVector:Dot(heading), forward:Dot(heading))
		local cap = dt * (if speed > 12 then 1.32 else 2.05)
		local rotated = frame * R(0, math.clamp(turn, -cap, cap), 0)
		local accel = if roadMode
			then config.Chase.Acceleration
			elseif mode == "Rush" then 104
			elseif desired < speed then 52
			else 21
		speed += math.clamp(desired - speed, -dt * accel, dt * accel)
		local new = pos
		if speed > 0.01 then
			local p = pos + rotated.LookVector * speed * dt
			local floor = nav.floor(p)
			if floor and nav.corridor(pos, p) then
				new = floor
				stalled = 0
			else
				speed = 0
				if roadMode then
					chase.blocked()
				end
				stalled += dt
				nextPlan = math.min(nextPlan, clock + 0.15)
			end
		elseif way and (way - pos).Magnitude < 0.1 and known then
			stalled += dt
		end
		if stalled > 0.75 then
			bias = -bias
			stalled, nextPlan = 0, 0
			if port then
				choosePort(port)
			end
		end
		frame = C(new) * rotated.Rotation
		local contact = if roadMode then chase.contact(seat, root) else nil
		local pose = walk(frame, speed, mode, clock - since, aim, arm, dt, contact)
		if roadMode and chase.validate(pose, seat, root) then
			local valid, occupied = candidate(target, now, vehicle)
			if valid == root and occupied == seat then
				incapacitate(target, "Sculpture")
				pose.mode = "Catch"
			end
		end
		if roadMode then
			pose.first = not sample
			pose.grip = vehicle:GetAttribute("GripCount")
			pose.right = vehicle:GetAttribute("GripRight") > 0
			pose.side = if seat == vehicle.DriverSeat then -1 else 1
		end
		if arm and (arm.extend > 0 or arm.prep >= 1) then
			local tip = safeArm(pose)
			if not tip then
				arm.last = nil
				pose.feet[arm.index] = sample.feet[arm.index]
				if mode ~= "Recover" then
					if mode == "Climb" then
						choosePort(port)
					end
					arm.retract = math.max(0, arm.extend - 0.2)
					enter("Recover")
				end
			elseif mode == "Strike" and arm.extend >= 0.91 and root and target == arm.victim then
				local center = root.Position + up * (if arm.port and arm.port.window then 1.32 else 0)
				if (tip - center).Magnitude <= 2.65 and nav.clear(tip, center, 0.45) and attackPoint(root) then
					incapacitate(target, "Sculpture")
					enter("Catch")
					pose.mode = "Catch"
				end
			end
		end
		sample = pose
		remote:FireAllClients(pose, true)
	end
	function api.step(now, dt, open)
		if not open then
			if awake then
				awake = false
				chase.reset()
				seat, roadMode = nil, false
				known, target, way, site, port = nil, nil, nil, nil, nil
				nextPlan = 0
				remote:FireAllClients(sample, false)
			end
			return
		end
		if not awake then
			if not frame then
				nav.refresh()
				local at = vehicle:GetPivot().Position
				for _, p in Players:GetPlayers() do
					local root, occupied = candidate(p, now, vehicle)
					if root then
						at = root.Position
						if occupied then
							seat = occupied
							at = vehicle:GetPivot().Position
							break
						end
					end
				end
				local start = nav.origin(at, if seat then vehicle:GetPivot() else nil, chase.firstGap())
				if not start then
					return
				end
				frame = facing(start, direction(at - start, -Vector3.zAxis))
				walk = gait(nav, frame)
			elseif arm then
				arm.retract = arm.extend
				enter("Recover")
			elseif sample and sample.car then
				enter("Recover")
			else
				enter("Wake")
			end
			speed, elapsed, nextThink, awake = 0, 0, 0, true
		end
		elapsed += dt
		local distant = known and (known - frame.Position).Magnitude > 135 and not arm
		if elapsed >= (if distant then 1 / 9 else 1 / 18) then
			update(now, math.min(0.15, elapsed))
			elapsed = 0
		end
	end
	api.pry = chase.pry
	return api
end
