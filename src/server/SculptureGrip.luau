local rig = require(game.ReplicatedStorage.TheEyeShared.SculptureRig)
local V, C, up = Vector3.new, CFrame.new, Vector3.yAxis
local function smooth(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Dimensões locais do GLB do capítulo. As malhas decorativas não têm
-- colisão. A ponta pousa na face superior da caixa da roda, longe do tanque.
local function fittings(vehicle)
	local chassis = vehicle.Chassis.Size
	local half = chassis.X / 2
	local rear = chassis.Z * 0.5
	local mounts = {}
	for i, seat in { vehicle.PassengerSeat, vehicle.DriverSeat } do
		local s = rig.limbs[i].s
		local body = vehicle:FindFirstChild("Bodywork")
		local arch = body
			and body:FindFirstChild("Caixa de roda traseira " .. (if i == 1 then "direita2" else "esquerda2"), true)
		local pad = if arch and arch:IsA("BasePart")
			then vehicle:GetPivot():PointToObjectSpace(arch.Position) + up * arch.Size.Y / 2
			else V(s * (half - 0.2), 2.25, rear * 0.7)
		local touch = pad + V(0, 0, 0.23)
		local hand = C(touch) * CFrame.Angles(-0.19, 0, 0) * C(0, 0.66, 2.65)
		mounts[i] = { seat = seat, hand = hand, touch = touch, sign = s }
	end
	return mounts, half, rear
end

return function(vehicle, c, nav)
	local mounts, half, rear = fittings(vehicle)
	local holding, hits, last, released = {}, {}, {}, {}
	local attack, marked, startSpeed, startSide, strain, lastPress
	local unsupported, clock, liftFrom
	local api = {}
	local function publish()
		local count = 0
		for i = 1, 2 do
			if holding[i] then
				count += 1
			end
			vehicle:SetAttribute(
				if i == 1 then "GripRight" else "GripLeft",
				if holding[i] then c.Presses - hits[i] else 0
			)
		end
		vehicle:SetAttribute("GripCount", count)
	end
	function api.clear()
		table.clear(holding)
		table.clear(last)
		table.clear(released)
		attack, marked, lastPress = nil, nil, -math.huge
		unsupported, clock, liftFrom = nil, 0, nil
		hits[1], hits[2] = 0, 0
		publish()
	end
	function api.any()
		return holding[1] or holding[2]
	end
	function api.prepare(speed, side)
		api.clear()
		startSpeed, startSide, strain = speed, side, 0
	end
	function api.balanced(v, side, yaw, dt)
		-- Uma curva sustentada desloca a traseira para fora da linha dos
		-- apoios. Oscilações curtas se cancelam. O arrasto normal é descontado.
		local lateral = side - startSide
		strain += (yaw * math.abs(v) * 0.22 - strain) * math.min(1, dt * 4)
		local drag = (if holding[1] then c.GripDrag else 0) + (if holding[2] then c.GripDrag else 0)
		local braking = math.max(0, startSpeed - v - drag * startSpeed)
		local launch = math.max(0, v - startSpeed - 5)
		local loss = math.abs(lateral + strain * 0.27) / c.Slip + braking / c.BrakeLoss + launch / 12
		return loss < (if attack then 0.82 else 1) and math.abs(side) < 4
	end
	local function drop(i)
		holding[i], released[i] = nil, clock
		publish()
	end
	function api.pry(player, i)
		if (i ~= 1 and i ~= 2) or not holding[i] then
			return
		end
		local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local now = workspace:GetServerTimeNow()
		if
			not h
			or h.Health <= 0
			or h.SeatPart ~= vehicle.PassengerSeat
			or vehicle.PassengerSeat.Occupant ~= h
			or now - lastPress < c.PressGap
			or vehicle:GetAttribute("EyeState") ~= "Acordado"
		then
			return
		end
		lastPress = now
		hits[i] += 1
		if hits[i] >= c.Presses then
			drop(i)
		else
			publish()
		end
	end
	local function index(seat)
		return if seat == mounts[1].seat then 1 else 2
	end
	function api.canStrike(seat)
		return holding[3 - index(seat)] == true
	end
	function api.raise(seat)
		attack = index(seat)
		liftFrom = mounts[attack].previous or mounts[attack].hand
		if holding[attack] then
			drop(attack)
		end
		marked = nil
	end

	function api.pose(car, mode, age, seat, root, now)
		clock = now
		local reaching = mode == "Reach"
		local weight = if reaching then age / c.ReachTime else 1
		local pose = { weight = weight, hands = {}, low = 5.1, bend = -0.21, bank = 0 }
		if reaching then
			pose.low = 4.8 + math.sin(math.pi * math.min(weight, 1)) * 1.8
			pose.bend = 0.12 - smooth(weight) * 0.38
		end
		for i, m in mounts do
			local sign = m.sign
			local hand = m.hand
			if reaching and not released[i] then
				hand += V(sign * 2.2, 3.6, 1.5) * math.sin(math.pi * math.min(weight, 1))
			elseif attack == i then
				-- Retira por fora do santo-antônio, alinha com o banco e
				-- compromete a mira antes de fechar os dedos.
				local t = if mode == "Hook" then math.min(1, age / c.Windup) else 1
				local hit = if mode == "Swipe" then smooth(age / c.Swipe) else 0
				local seatPos = car:PointToObjectSpace(seat.Position)
				local crown = car:PointToObjectSpace(root.Position) + up * 1.05
				if not marked or t < 0.85 then
					marked = V(seatPos.X + sign * 0.82, math.clamp(crown.Y, 3.05, 3.75), seatPos.Z)
				end
				local across = CFrame.lookAlong(marked, -Vector3.xAxis * sign) * C(0, 0.66, 2.65)
				local ready = across + V(sign * 2, 1.55, 0.25)
				local high = C(sign * (half + 3), 6.8, rear + 1.6)
				hand = if t < 0.43
					then liftFrom:Lerp(high, smooth(t / 0.43))
					else high:Lerp(ready, smooth((t - 0.43) / 0.57)):Lerp(across, hit)
				pose.bank = sign * (0.045 - 0.12 * hit)
				pose.low, pose.bend = 5.25 + 2.1 * t + 0.62 * hit, -0.29
			elseif not holding[i] then
				released[i] = released[i] or now
				hand = hand:Lerp(C(sign * (half + 3), 5.2, rear + 4), smooth((now - released[i]) / 0.28))
				pose.bank = sign * 0.075
			end
			m.previous = hand
			pose.hands[i] = car * hand
		end
		return pose
	end

	-- O punho fica fora da largura da carroceria durante a passagem.
	-- Sobre a caixa de roda a palma vem por cima. Dentro da cabine, só
	-- o corredor lateral entre painel e encosto admite os dedos.
	local function bodyClear(a: Vector3, b: Vector3, radius: number)
		local steps = math.max(1, math.ceil((a - b).Magnitude / 0.45))
		for k = 0, steps do
			local p = a:Lerp(b, k / steps)
			local x = math.abs(p.X)
			if x < half + 0.84 + radius and math.abs(p.Z) < rear + 0.65 + radius then
				if p.Y < 2.23 + radius and math.abs(p.Z) > 1.2 - radius then
					return false
				end
				if x < half - 0.32 + radius and p.Y < 3.7 + radius and p.Z > 0.84 - radius and p.Z < 2.25 + radius then
					return false
				end
				if x < half + radius and p.Y < 2.6 + radius and math.abs(p.Z) <= 1.2 then
					return false
				end
			end
		end
		return true
	end
	local function clear(pose, i, j)
		local car = pose.car
		local a, b, w, tip =
			car:PointToObjectSpace(j[1]),
			car:PointToObjectSpace(j[2]),
			car:PointToObjectSpace(j[3]),
			car:PointToObjectSpace(j[4])
		if
			(j[3] - pose.feet[i].Position).Magnitude > 0.42
			or not nav.clear(j[1], j[2], 0.76)
			or not nav.clear(j[2], j[3], 0.63)
			or not nav.clear(j[3], j[4], 0.49)
		then
			return false
		end
		if not bodyClear(a, b, 0.74) or not bodyClear(b, w, 0.56) or not bodyClear(w, tip, 0) then
			return false
		end
		local prev = last[i]
		if
			prev
			and (
				not nav.clear(prev.tip, j[4], 0.41)
				or not nav.clear(prev.wrist, j[3], 0.55)
				or not bodyClear(prev.localTip, tip, 0)
				or not bodyClear(prev.localWrist, w, 0.49)
			)
		then
			return false
		end
		last[i] = { tip = j[4], wrist = j[3], localTip = tip, localWrist = w }
		return true
	end

	function api.check(pose, mode, age, seat, root, now)
		if mode == "Reach" and age < c.ReachTime * 0.6 then
			return nil
		end
		local _, chains = rig.solve(pose.base, pose.look, pose.bend, pose.roll, pose.feet)
		-- Verifica a descida antes do impacto. Uma mão impedida não pode
		-- reaparecer segurando do outro lado de um obstáculo.
		if mode == "Reach" and age < c.ReachTime then
			for i = 1, 2 do
				if not released[i] and not clear(pose, i, chains[i]) then
					released[i] = now
				end
			end
			if released[1] and released[2] then
				return "miss"
			end
			return nil
		end
		local planted = false
		for i = 3, 4 do
			local foot = chains[i][3]
			local ground = nav.floor(foot - up)
			if ground and (foot - ground).Magnitude < 3.3 then
				planted = true
			end
		end
		if planted then
			unsupported = nil
		else
			unsupported = unsupported or now
		end
		if unsupported and (pose.speed < 4 or now - unsupported > 0.32) then
			return "miss"
		end
		for i, m in mounts do
			if (mode == "Reach" and not released[i]) or holding[i] then
				local j = chains[i]
				local ok = (j[4] - pose.car * m.touch).Magnitude < 0.38 and clear(pose, i, j)
				if ok then
					holding[i] = true
				elseif holding[i] then
					drop(i)
				end
			end
		end
		if not api.any() then
			return "miss"
		end
		if mode == "Reach" then
			publish()
			return "hold"
		end
		if attack then
			local j = chains[attack]
			if not holding[3 - attack] or index(seat) ~= attack or not clear(pose, attack, j) then
				return "miss"
			end
			if mode == "Swipe" and age >= c.Swipe then
				local head = root.Position + pose.car.UpVector * 1.05
				if
					(j[4] - head).Magnitude < 1.48
					and nav.clear(j[4], head, 0.38)
					and bodyClear(pose.car:PointToObjectSpace(j[4]), pose.car:PointToObjectSpace(head), 0.16)
				then
					return "capture"
				end
				return "miss"
			end
		end
		return nil
	end
	return api
end
