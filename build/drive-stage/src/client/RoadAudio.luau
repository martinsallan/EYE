local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local function connect(source, target)
	local wire = Instance.new("Wire")
	wire.SourceInstance = source
	wire.TargetInstance = target
	wire.Parent = source
end

-- Três faixas do mesmo ruído de vento. A ressonância e o pulso
-- acompanham a marcha, sem depender das teclas do piloto.
local function layer(output, name, speed, cutoff, resonance, pulse)
	local track = Instance.new("AudioPlayer")
	track.Name = name
	track.Asset = "rbxasset://sounds/action_falling.ogg"
	track.Looping = true
	track.PlaybackSpeed = speed
	track.Volume = 0
	track.Parent = output
	local filter = Instance.new("AudioFilter")
	filter.FilterType = Enum.AudioFilterType.Lowpass12dB
	filter.Frequency = cutoff
	filter.Q = resonance
	filter.Parent = track
	connect(track, filter)
	if pulse then
		pulse.Depth = 0.86
		pulse.Parent = filter
		connect(filter, pulse)
		connect(pulse, output)
	else
		connect(filter, output)
	end
	return function(volume, blend, rpm)
		if rpm then
			filter.Frequency = cutoff + rpm*115
			pulse.Frequency = 7 + rpm*12
			track.PlaybackSpeed = speed + rpm*0.32
		end
		track.Volume += (volume-track.Volume)*blend
		if volume > 0 and not track.IsPlaying then
			track:Play()
		elseif volume == 0 and track.Volume < 0.001 and track.IsPlaying then
			track:Stop()
			track.TimePosition = 0
		end
	end
end

return function(gui, vehicle, config)
	local output = Instance.new("AudioDeviceOutput")
	output.Name = "Road"
	output.Parent = SoundService
	local wind = layer(output, "Wind", 0.72, 1700, 0.7)
	local tires = layer(output, "Tires", 1.24, 820, 1.1)
	local motor = layer(output, "Engine", 0.46, 88, 5, Instance.new("AudioTremolo"))
	local knock = Instance.new("AudioPlayer")
	knock.Name = "Springs"
	knock.Asset = "rbxasset://sounds/bass.wav"
	knock.Parent = output
	connect(knock, output)
	local cooldown, impact = 0, 0
	local speed, elapsed = 0, 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		local rear = vehicle:GetAttribute("RearTravel")
		impact = math.max(impact, if rear then rear.Z else 0)
		if elapsed < 0.05 then
			return
		end
		local position = vehicle:GetPivot().Position
		local camera = workspace.CurrentCamera
		local distance = if camera then (position-camera.CFrame.Position).Magnitude else math.huge
		local match = vehicle:GetAttribute("MatchState")
		local active = match == "Active"
		local running = active and (vehicle:GetAttribute("Fuel") or 0) > 0
		local load = vehicle:GetAttribute("DriveLoad") or Vector3.zero
		local travel = math.abs(load.X)/config.VehicleSpeed
		local loose = (vehicle:GetAttribute("FrontTravel") or Vector3.zero).Z
		local power = math.max(0, math.sign(load.X)*load.Y)
		local brake = math.max(0,-math.sign(load.X)*load.Y-0.5)
		local blend = 1-math.exp(-elapsed*7)
		speed = if running then speed+(travel-speed)*blend else 0
		local duck = if os.clock() < (gui:GetAttribute("AlertUntil") or 0) then 0.2 else 1
		local near = math.clamp((78-distance)/58, 0, 1)*duck
		local breeze = 0.042 + 0.011*math.sin(os.clock()*0.79)
		wind(if active or match == "Ready" then breeze*duck else 0, blend)
		tires((0.10+0.035*loose+0.065*brake)*speed*near, blend)
		motor(if running then (0.09+0.09*speed+0.065*power)*near else 0, blend, speed+0.22*power)
		cooldown = math.max(0,cooldown-elapsed)
		if not active then
			cooldown = 0
			if knock.IsPlaying then knock:Stop() end
		elseif impact > 0.19 and near > 0 and cooldown == 0 then
			knock.TimePosition = 0
			knock.PlaybackSpeed = 1.14 - math.min(impact,1)*0.4
			knock.Volume = math.min(0.14,impact*0.29)*near
			knock:Play()
			cooldown = 0.42
		end
		impact, elapsed = 0, 0
	end)
end
