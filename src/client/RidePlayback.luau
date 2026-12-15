-- O relógio de WheelPath avança junto com o pivô aceito. Duas mensagens
-- recebidas no mesmo quadro podem pular amostras sem alterar a velocidade.
return function(delay)
	local samples = {}
	local cursor, last, round
	local idle = 0
	return function(dt, pose, path, currentRound, active)
		local time = path.Z
		if not active or round ~= currentRound or not last or time < last.path.Z
			or time-last.path.Z > 0.25 or (pose.Position-last.pose.Position).Magnitude > 12 then
			table.clear(samples)
			round, cursor, idle = currentRound, time-delay, 0
			last = {pose=pose, path=path}
			samples[1] = last
			return pose, path
		end
		idle += dt
		if time > last.path.Z then
			if idle > 0.14 then cursor = last.path.Z-delay end
			idle = 0
			last = {pose=pose, path=path}
			table.insert(samples,last)
		end
		-- Absorve variações de entrega sem prever movimento além de uma colisão.
		local backlog = time-cursor
		cursor = math.min(time, cursor + dt*math.clamp(1+(backlog-delay)*3,0.9,1.2))
		while #samples > 1 and samples[2].path.Z <= cursor do
			table.remove(samples,1)
		end
		local a,b = samples[1],samples[2]
		if not b then return a.pose, a.path end
		local t = math.clamp((cursor-a.path.Z)/(b.path.Z-a.path.Z),0,1)
		return a.pose:Lerp(b.pose,t), a.path:Lerp(b.path,t)
	end
end
