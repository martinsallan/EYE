-- Integra apenas grandezas escalares. Nenhum subpasso dispara consultas no mundo.
local dynamics = {}
local abs, clamp, exp = math.abs, math.clamp, math.exp

-- Referência do servidor para a perseguição, independente da cabine suspensa.
dynamics.track = setmetatable({}, { __mode = "k" })

function dynamics.new()
	return {
		speed = 0, power = 0, shift = 0, rack = 0, rate = 0, steer = 0,
		heights = table.create(4, 0), velocities = table.create(4, 0),
		travel = table.create(4, 0),
	}
end

function dynamics.drive(state: typeof(dynamics.new()), config, dt: number, pedal: number, input: number, loose: number, drag: number)
	local tune = config.Ride
	local count = math.ceil(dt * 120)
	local h = dt / count
	local distance, turn = 0, 0
	local initial = state.speed
	for _ = 1, count do
		local v = state.speed
		local speed = abs(v) / config.VehicleSpeed
		local target = pedal * config.VehicleSpeed * (if pedal < 0 then config.ReverseSpeedRatio else 1 - drag)
		local braking = v * pedal < 0
		local limit = config.DriveBraking
		if braking then
			target = 0
			-- Nas manobras, passe pelo zero logo. Preserve o freio original durante o agarrão.
			if drag == 0 then
				local low = clamp((tune.ManeuverSpeed-abs(v))/4, 0, 1)
				limit += (tune.ManeuverBrake-limit)*low
			end
		elseif pedal == 0 then
			limit = tune.Coast + tune.RollingDrag * abs(v)
		elseif state.shift > 0 then
			target = 0
		elseif abs(target) > abs(v) then
			state.power += (1 - state.power) * (1 - exp(-tune.LaunchRate * h))
			limit = config.DriveAcceleration * (tune.LaunchPower + (1-tune.LaunchPower)*state.power)
				* (1 - tune.PowerFalloff * speed^2)
		end
		if braking or pedal == 0 then state.power = 0 end
		state.shift = math.max(0, state.shift - h)
		state.speed = v + clamp(target - v, -limit*h, limit*h)
		if braking and state.speed == 0 then state.shift = tune.ShiftDelay end
		local step = (v + state.speed) * h * 0.5

		-- Resposta crítica exata. A cremalheira desacelera antes do batente.
		local frequency = if input == 0 then tune.CenterRate
			elseif input * state.rack < 0 then tune.ReversalRate else tune.SteerRate
		local error = state.rack - input
		local slope = state.rate + frequency * error
		local decay = exp(-frequency*h)
		state.rack = input + (error + slope*h)*decay
		state.rate = (state.rate - frequency*slope*h)*decay
		if abs(state.rack-input) < 0.0001 and abs(state.rate) < 0.005 then
			state.rack, state.rate = input, 0
		end
		local lock = tune.LowLock + (tune.HighLock - tune.LowLock)*speed
		local grip = 1 - loose*tune.LooseLoss*speed
		local shaped = state.rack * (tune.CenterGain + (1-tune.CenterGain)*abs(state.rack))
		local desired = shaped * lock * grip / tune.LowLock
		local before = state.steer
		state.steer += (desired - before) * (1 - exp(-h*tune.GripRate*grip))
		if abs(desired-state.steer) < 0.0001 then state.steer = desired end
		distance += step
		turn += 0.5 * (before + state.steer) * tune.LowLock * config.DriveTurnPerStud * step
	end
	return distance, turn, (state.speed - initial) / dt
end

-- Ordem FL, FR, RL, RR. Quatro molas sustentam um único corpo rígido.
-- As diferenças diagonais que o plano não representa ficam nos pneus.
function dynamics.suspend(state, tune, dt, ground, upY, halfTrack, halfBase, accel, lateral, hands)
	local pitch = halfBase * math.tan(tune.Pitch) * clamp(accel, -1, 1)
	local roll = halfTrack * math.tan(tune.Roll) * clamp(lateral/tune.LateralLoad, -1, 1)
	local count = math.ceil(dt*120)
	local h = dt/count
	local w = tune.SpringRate
	local settled = true
	local offsets = state.travel
	for i = 1, 4 do
		local load = (if i <= 2 then pitch else -pitch - hands*tune.GripSag)
			+ (if i%2 == 0 then roll else -roll)
		local goal = ground[i] + load/upY
		local y, v = state.heights[i], state.velocities[i]
		for _ = 1, count do
			v += ((goal-y)*w*w - 2*tune.Damping*w*v)*h
			y += v*h
		end
		if abs(goal-y) < 0.0001 and abs(v) < 0.002 then
			y, v = goal, 0
		else
			settled = false
		end
		state.heights[i], state.velocities[i] = y, v
		offsets[i] = (y-ground[i])*upY
	end
	local a,b,c,d = offsets[1],offsets[2],offsets[3],offsets[4]
	local heave = (a+b+c+d)*0.25
	local nose = (a+b-c-d)*0.25
	local bank = (b+d-a-c)*0.25
	local twist = (ground[1]+ground[4]-ground[2]-ground[3])*0.25*upY
	-- Os batentes limitam primeiro a atitude, depois o curso de cada roda.
	local preload = math.max(0, abs(twist)-tune.Compression)
	heave -= preload
	local scale = 1
	for i = 1, 4 do
		local residual = if i == 1 or i == 4 then twist-preload else -twist-preload
		local lift = heave + (if i <= 2 then nose else -nose) + (if i%2 == 0 then bank else -bank)
		if lift > 0 then
			scale = math.min(scale, math.max(0, tune.Extension+residual)/lift)
		elseif lift < 0 then
			scale = math.min(scale, math.max(0, tune.Compression-residual)/-lift)
		end
		offsets[i] = lift
	end
	for i = 1, 4 do
		local residual = if i == 1 or i == 4 then twist-preload else -twist-preload
		offsets[i] = clamp(residual - offsets[i]*scale, -tune.Extension, tune.Compression)
	end
	return preload+heave*scale, math.atan(nose*scale/halfBase), math.atan(bank*scale/halfTrack), settled
end

return dynamics
