local playback = {}
local currentVehicle, visual

function playback.frame(vehicle)
	return if vehicle == currentVehicle and visual then visual else vehicle:GetPivot()
end

-- O relógio de WheelPath avança junto com o pivô aceito. Duas mensagens
-- recebidas no mesmo quadro podem pular amostras sem alterar a velocidade.
local function sampler(delay)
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
		if not b then return pose, path end
		local t = math.clamp((cursor-a.path.Z)/(b.path.Z-a.path.Z),0,1)
		return a.pose:Lerp(b.pose,t), a.path:Lerp(b.path,t)
	end
end

-- Só a geometria decorativa recebe a pose interpolada. Chassi e bancos
-- são as referências replicadas de colisão, entrada e saída.
function playback.attach(vehicle, delay)
	local sample = sampler(delay)
	local body = vehicle:WaitForChild("Bodywork")
	local mounts = {}
	local function register(part)
		local offset = part:GetAttribute("RideMount")
		if offset and part:IsA("BasePart") and part.Anchored and not part.CanCollide then
			mounts[part] = offset
		end
	end
	for _, part in body:GetDescendants() do register(part) end
	body.DescendantAdded:Connect(register)
	body.DescendantRemoving:Connect(function(part) mounts[part] = nil end)
	local wasNear = false
	return function(dt)
		local pose = vehicle:GetPivot()
		local camera = workspace.CurrentCamera
		local near = camera and (camera.CFrame.Position-pose.Position).Magnitude < 160
		local path = vehicle:GetAttribute("WheelPath") or Vector3.zero
		local frame, distance = sample(dt, pose, path, vehicle:GetAttribute("Round"),
			near and vehicle:GetAttribute("MatchState") == "Active")
		currentVehicle, visual = vehicle, frame
		if near or wasNear then
			for part, offset in mounts do
				part.CFrame = frame * offset
			end
		end
		wasNear = near
		return frame, distance
	end
end

return playback
