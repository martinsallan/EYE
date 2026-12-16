-- O chassi é cinemático. Velocidade e curva vêm dos deslocamentos já aceitos
-- pelo FreeDrive, inclusive depois de uma colisão ou perda do piloto.
local dynamics = require(script.Parent.DriveDynamics)
local grip = require(script.Parent.SculptureGrip)
local up, V = Vector3.yAxis, Vector3.new
local function flat(p)
	return V(p.X, 0, p.Z)
end

return function(vehicle, config, nav)
	local c = config.Chase
	local hands = grip(vehicle, c, nav)
	local api = { velocity = 0, pry = hands.pry }
	local rng = Random.new()
	local approachWidth: number
	local previous, car, acceleration, yaw
	local time, untilBurst, rest, cooldown, replan, stuck
	local waypoint, bearing, flank, lastGoal
	local mode, since
	local function enter(state)
		mode, since = state, time
	end
	function api.reset()
		hands.clear()
		time, untilBurst, rest, cooldown, replan, stuck = 0, 0, 0, 0, 0, 0
		previous, waypoint, bearing, lastGoal = nil, nil, nil, nil
		api.velocity, acceleration, yaw = 0, 0, 0
		flank = if rng:NextNumber() < 0.5 then -1 else 1
		approachWidth = rng:NextNumber(1.5, 4.5)
		enter("Trail")
	end
	function api.firstGap()
		return c.FirstGap + rng:NextNumber(-c.GapVariation, c.GapVariation)
	end
	api.reset()
	function api.observe(dt)
		time += dt
		car = dynamics.track[vehicle] or vehicle:GetPivot()
		if previous then
			local v = (car.Position - previous.Position):Dot(car.LookVector) / dt
			v = math.clamp(v, -config.VehicleSpeed, config.VehicleSpeed)
			acceleration = math.clamp((v - api.velocity) / dt, -config.DriveBraking, config.DriveAcceleration)
			api.velocity = v
			local rate = math.asin(math.clamp(previous.RightVector:Dot(car.LookVector), -1, 1)) / dt
			yaw += (rate - yaw) * math.min(1, dt * 6)
		end
		previous = car
	end
	function api.committed()
		return mode == "Reach" or mode == "Haul" or mode == "Hook" or mode == "Swipe"
	end
	function api.retarget(seat)
		if mode == "Haul" and not hands.canStrike(seat) and hands.any() then
			return if seat == vehicle.DriverSeat then vehicle.PassengerSeat else vehicle.DriverSeat
		end
		return nil
	end
	local function miss()
		hands.clear()
		cooldown, untilBurst, replan = time + c.Recovery, 0, 0
		flank = -flank
		approachWidth = rng:NextNumber(1.5, 4.5)
		enter("Slip")
	end
	function api.leave()
		if api.committed() then
			miss()
		end
		waypoint, replan = nil, 0
	end
	function api.blocked()
		replan = 0
		if api.committed() then
			miss()
		end
		if time > stuck then
			stuck = time + 0.72
			flank = -flank
		end
	end

	-- Sonda o caminho imediato. O alvo previsto muda mais depressa que
	-- a geometria, por isso só guardamos o desvio enquanto for útil.
	local function steer(pos, goal, fallback)
		local delta = flat(goal - pos)
		if delta.Magnitude < 0.35 then
			return fallback
		end
		if
			time >= replan
			or not lastGoal
			or (goal - lastGoal).Magnitude > 9
			or (waypoint and flat(waypoint - pos).Magnitude < 2)
		then
			local stop = pos + delta.Unit * math.min(delta.Magnitude, 32)
			local point = nav.waypoint(pos, stop, nil, flank)
			waypoint = if point == stop then nil else point
			replan, lastGoal = time + 0.27, goal
		end
		local dir = flat((waypoint or goal) - pos)
		return if dir.Magnitude > 0.1 then dir.Unit else fallback
	end

	function api.plan(frame, speed, seat, dt)
		local pos = frame.Position
		local forward = flat(car.LookVector).Unit
		local right = forward:Cross(up)
		local delta = pos - car.Position
		local back, side = -delta:Dot(forward), delta:Dot(right)
		local v = api.velocity
		local age = time - since
		-- A raiz segue por inércia durante o bote. O erro lateral não é
		-- corrigido instantaneamente nem a criatura é soldada ao carro.
		if api.committed() then
			if
				back - v * dt < 12.55
				or back > c.ReachStart + 5
				or v < -2
				or bearing:Dot(forward) < 0.82
				or not hands.balanced(v, side, yaw, dt)
			then
				miss()
			elseif mode == "Haul" then
				if age >= c.Hold or not hands.any() then
					miss()
				elseif age >= c.AttackDelay and hands.canStrike(seat) then
					hands.raise(seat)
					enter("Hook")
				end
			elseif mode == "Hook" and age >= c.Windup then
				enter("Swipe")
			end
		end
		if mode == "Slip" and time < cooldown then
			return mode, math.max(0, speed - 48 * dt), frame.LookVector
		end
		if api.committed() then
			local desired = math.clamp(v + (back - v * dt - c.Follow) * 3.6, 0, c.Sprint)
			local direction = if mode == "Reach" then bearing else (bearing * 0.55 + forward * 0.45).Unit
			return mode, desired, direction
		end

		local distance = flat(delta).Magnitude
		local lead = math.clamp((distance - c.Follow) / c.Sprint, 0, c.Lead)
		local ahead = CFrame.Angles(0, -yaw * lead * 0.48, 0):VectorToWorldSpace(forward)
		local advance = math.clamp(v + acceleration * lead * 0.35, -config.VehicleSpeed * config.ReverseSpeedRatio, config.VehicleSpeed)
		local rear = car.Position - forward * c.Follow
		local goal = rear + ahead * (advance * lead)
		local aligned = frame.LookVector:Dot(forward)
		local flanking = back < 12.65 or (back < c.Follow and math.abs(side) >= 2.45)
		if back < 10 and math.abs(side) < 15 then
			-- Contorna a dianteira antes de procurar a traseira, também em ré.
			local sign = if math.abs(side) > 2 then math.sign(side) else flank
			goal = car.Position + right * sign * 17 - forward * math.clamp(back, -14, 13)
		elseif flanking then
			goal = rear - forward * 6 + right * math.clamp(side, -13, 13)
		elseif distance > 32 then
			goal += right * flank * math.min(approachWidth, (distance - 32) * 0.22)
		end
		-- Não pedir ao planejador para atravessar a posição atual do carro.
		local heading = steer(pos, if flanking then goal else rear, forward)
		if not waypoint and not flanking then
			local diff = flat(goal - pos)
			if diff.Magnitude > 1 then
				heading = diff.Unit
			end
			if back < 25 and math.abs(side) < 2.45 then
				heading = (forward - right * side * 0.22).Unit
			end
		end
		if
			back >= 12.65
			and back - v * dt <= c.ReachStart
			and math.abs(side) < 2.45
			and aligned > 0.92
			and v >= -1
			and time >= cooldown
			and nav.clear(pos + up * 7, car.Position + up * 6, 1)
		then
			bearing = forward
			hands.prepare(v, side)
			enter("Reach")
			return mode, math.clamp(v + (back - v * dt - c.Follow) * 3.6, 0, c.Sprint), bearing
		end
		if time >= untilBurst and time >= rest then
			untilBurst = time + c.SprintSeconds * rng:NextNumber(0.98, 1.08)
			rest = untilBurst + c.Breath
		end
		local sprint = time < untilBurst and (distance > 29 or v > 12)
		local cap = if sprint then c.Sprint elseif distance > 29 then config.VehicleSpeed * 0.84 else 19
		local approach = math.max(0, back - v * dt - c.Follow)
		if not flanking and not waypoint and math.abs(side) < 2.45 then
			cap = math.min(cap, math.max(0, v) + approach * 3.5)
		else
			cap = math.min(cap, flat((waypoint or goal) - pos).Magnitude * 2.7)
		end
		local alignment = frame.LookVector:Dot(heading)
		if alignment < 0.7 then
			cap *= math.max(0, alignment)
		end
		local state = if sprint then "Gallop" else "Trail"
		if mode ~= state then
			enter(state)
		end
		return mode, cap, heading
	end

	function api.contact(seat, root)
		if api.committed() then
			return hands.pose(vehicle:GetPivot(), mode, time - since, seat, root, time)
		end
		return nil
	end
	function api.validate(pose, seat, root)
		pose.car = vehicle:GetPivot()
		if not api.committed() then
			return false
		end
		local result = hands.check(pose, mode, time - since, seat, root, time)
		if result == "hold" then
			enter("Haul")
			pose.mode = mode
		elseif result == "miss" or result == "capture" then
			miss()
			pose.mode = mode
			return result == "capture"
		end
		return false
	end
	return api
end
