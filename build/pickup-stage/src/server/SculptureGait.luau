local rig = require(game.ReplicatedStorage.TheEyeShared.SculptureRig)
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local up = Vector3.yAxis
local function smooth(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

return function(nav, initial)
	local legs, feet = {}, {}
	local load, compression, lean, tilt = 0, 0, 0, 0
	local pulse, phase, clock = 0, 0, 0
	local lastSpeed, inertia, bank = 0, 0, 0
	local releasing = {}
	local gaze = initial * V(0, 6, -40)
	local function contact(frame, i, lead)
		local limb = rig.limbs[i]
		local sign = if i <= 2 then 1 else -1
		for _, inset in { 0, 2.6, 5.2, 7.5 } do
			local spot = frame * V(limb.d.X, 0, limb.d.Z + sign * inset - lead)
			local p, n = nav.floor(spot)
			if p and n and nav.clear(frame.Position + up * 2, p + up * 1.1, 0.45) then
				local dir = n:Cross(frame.RightVector).Unit
				local tip = p + dir * (if i <= 2 then 3.6 else 2)
				local toe = nav.floor(tip)
				if toe and math.abs(toe.Y - tip.Y) < 1 and nav.clear(p + up * 0.6, tip + up * 0.6, 0.42) then
					return CFrame.lookAlong(p + n * limb.d.Y + up * math.max(0, toe.Y - tip.Y), dir, n)
				end
			end
		end
		return nil
	end
	for i, l in rig.limbs do
		local foot = contact(initial, i, 0) or initial * C(l.d)
		legs[i] = { rest = foot, time = 0 }
		feet[i] = foot
	end

	return function(frame, speed, mode, age, aim, arm, dt, grip)
		clock += dt
		local blend = 1 - math.exp(-dt * 6)
		local sprint = math.clamp(speed / 38, 0, 1)
		local running = mode == "Gallop" or mode == "Trail" or grip ~= nil
		inertia += ((if running or mode == "Slip" then math.clamp((speed - lastSpeed) / dt / 75, -1, 1) else 0) - inertia) * blend
		lastSpeed = speed
		bank += ((if grip then grip.bank elseif mode == "Slip" then load * 0.13 * (1 - smooth(age / 0.8)) else 0) - bank) * blend
		local pressing = mode == "Brace" or mode == "Windup"
		local inspecting = mode == "Inspect" or mode == "Climb" or (arm and arm.port)
		local low = if grip
			then grip.low
			elseif mode == "Slip" then 4.6 * (1 - smooth(age / 1.1))
			elseif running then 2.6 * sprint + math.max(0, inertia)
			elseif inspecting then 8.45
			elseif mode == "Strike" or mode == "Catch" then 6.7
			elseif pressing then 4.2
			else 1.55 * sprint
		if mode == "Climb" then
			low = 8.45 - 7.6 * smooth(age / 0.91)
		end
		compression += (low - compression) * (1 - math.exp(-dt * 4.3))
		lean += ((if grip then grip.bend elseif inspecting then -0.29 elseif pressing then 0.14 else -0.12 * sprint) - inertia * 0.13 - lean) * blend
		gaze = gaze:Lerp(aim, 1 - math.exp(-dt * (if running then 10 else 4)))
		local impact = 0
		local duration = 0.42 - 0.25 * sprint
		local cadence = 0.31 - 0.19 * sprint
		pulse *= math.exp(-dt * 9)
		phase -= dt
		-- Alterna diagonais. A traseira parte depois da dianteira.
		if phase <= 0 then
			local worst, index = 0, nil
			for i, l in rig.limbs do
				local leg = legs[i]
				local distance = (leg.rest.Position - frame * l.d).Magnitude
				if
					not leg.to
					and distance > worst
					and (not arm or arm.index ~= i)
					and (not grip or i > 2)
					and (speed > 0.5 or distance > 2.1)
				then
					worst, index = distance, i
				end
			end
			if index then
				local front = if index == 1 or index == 3 then 1 else 2
				local started = false
				for _, i in { front, front + 2 } do
					local leg = legs[i]
					if leg.to or (grip and i <= 2) or (arm and arm.index == i) then
						continue
					end
					local to = contact(
						frame,
						i,
						math.min(if running then 8.1 else 6.2, speed * (duration + cadence * 0.55 - dt * 0.65))
					)
					if to and (to.Position - leg.rest.Position).Magnitude > 0.85 then
						leg.from, leg.to, leg.time, leg.duration = leg.rest, to, if i > 2 then -0.05 else 0, duration
						started = true
					end
				end
				if started then
					phase = cadence
					load = if front == 1 then -1 else 1
				end
			end
		end
		for i, leg in legs do
			if leg.to then
				leg.time += dt
				local t = math.clamp(leg.time / leg.duration, 0, 1)
				local lift = math.sin(math.pi * t)
				local swing = leg.from:Lerp(leg.to, smooth(t)) + up * (1.15 + sprint * 1.42) * lift
				leg.rest = swing * R(-0.23 * lift, 0, 0)
				if t >= 1 then
					leg.rest, leg.to = leg.to, nil
					pulse = 1
					if not grip or i > 2 then
						impact = i
					end
				end
			end
			if grip and i <= 2 then
				if not releasing[i] then
					releasing[i] = { start = frame:ToObjectSpace(feet[i]) }
				end
				feet[i] = (frame * releasing[i].start):Lerp(grip.hands[i], smooth(grip.weight))
				releasing[i].last = frame:ToObjectSpace(feet[i])
				releasing[i].time = 0
				leg.rest, leg.to = frame * C(rig.limbs[i].d), nil
			elseif releasing[i] then
				local drop = releasing[i]
				if drop.time == 0 then
					leg.rest = contact(frame, i, 0) or frame * C(rig.limbs[i].d)
				end
				drop.time += dt
				feet[i] = (frame * drop.last):Lerp(leg.rest, smooth(drop.time / 0.48))
					+ up * (1.4 * math.sin(math.pi * math.min(1, drop.time / 0.48)))
				if drop.time >= 0.48 then
					releasing[i] = nil
				end
			else
				feet[i] = leg.rest
			end
		end
		tilt += ((if speed > 0.5 then load * 0.065 else 0) - tilt) * blend
		local base = frame
			* C(-tilt * 5, math.sin(clock * 1.93) * 0.11 - compression - pulse * 0.32, 0)
			* R(0, tilt * 0.42, tilt + bank * 0.45)
		local roll = -tilt * 1.55 + math.sin(clock * 1.35) * 0.023 + bank
		if arm then
			local i = arm.index
			local prep = arm.prep
			local ready = arm.ready
			local reach = feet[i]:Lerp(ready, smooth(prep))
			local extension = smooth(arm.extend)
			feet[i] = reach:Lerp(arm.goal, extension) + up * (arm.arc * math.sin(math.pi * extension))
			roll += rig.limbs[i].s * 0.095 * (prep - arm.extend * 2)
		end
		return {
			base = base,
			look = gaze,
			bend = lean,
			roll = roll,
			feet = table.clone(feet),
			impact = impact,
			mode = mode,
			speed = speed,
		}
	end
end
