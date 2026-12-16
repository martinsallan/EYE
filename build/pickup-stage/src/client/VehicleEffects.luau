local pickup = require(game.ReplicatedStorage.TheEyeShared.PickupGeometry)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local parts = require(game:GetService("ReplicatedStorage").TheEyeShared.WorkshopParts)
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local iron = Color3.fromHex("343238")
local brass = Color3.fromHex("CD9952")
local ivory = Color3.fromHex("F4DCAA")
local cylinder = Enum.PartType.Cylinder

local function audio()
	local output = Instance.new("AudioDeviceOutput")
	output.Name = "Workshop"
	output.Parent = SoundService
	local tracks = {}
	for key, file in {
		stone = "bass.wav",
	} do
		local track = Instance.new("AudioPlayer")
		track.Name = key
		track.Asset = "rbxasset://sounds/" .. file
		track.Parent = output
		local wire = Instance.new("Wire")
		wire.SourceInstance = track
		wire.TargetInstance = output
		wire.Parent = track
		tracks[key] = track
	end
	return function(key, speed, volume)
		if not key then
			for _, track in tracks do
				track:Stop()
			end
			return
		end
		local track = tracks[key]
		track:Stop()
		if not speed then
			return
		end
		track.TimePosition = 0
		track.PlaybackSpeed = speed
		track.Volume = volume
		track:Play()
	end
end

local function fittings(vehicle)
	local group, part = parts.assembly("PickupTrim", F())
	local function lens(name, x, y, z, diameter, color)
		return part(name, F(x, y, z)*R(0, math.pi/2, 0), V(0.045, diameter, diameter), color, cylinder, Enum.Material.Neon)
	end
	for _, side in {-1, 1} do
		local lamp = lens("Headlamp", side*3.995, 5.368, -10.87, 0.94, ivory)
		local beam = Instance.new("SpotLight")
		beam.Face = Enum.NormalId.Right
		beam.Color, beam.Brightness, beam.Range, beam.Angle = ivory, 1.65, 59, 63
		beam.Parent = lamp
		lens("Auxiliary", side*1.786, 6.895, -12.18, 0.76, Color3.fromHex("F4B863"))
		for _, y in {4.34, 5.56} do
			part("Tail", F(side*4.45, y, 12.59), V(0.42, 0.42, 0.08),
				Color3.fromHex("D43322"), nil, Enum.Material.Neon)
		end
	end
	local latch = part("FuelLatch", F(), V(0.67, 0.13, 0.12), brass)
	local dial = F(-2.04, 6.25, -2.84)
	part("Rim", dial*R(0, math.pi/2, 0), V(0.12, 0.58, 0.58), brass, cylinder)
	part("Dial", dial*F(0, 0, 0.07)*R(0, math.pi/2, 0), V(0.04, 0.49, 0.49), iron, cylinder)
	local needle = part("Needle", F(), V(0.04, 0.22, 0.04), ivory)
	local crank = part("Crank", F(), V(0.38, 0.07, 0.07), brass)
	part("Bearing", F(-2.05, 3.21, 12.64)*R(0, math.pi/2, 0), V(0.33, 0.52, 0.52), iron, cylinder)
	group:ScaleTo(pickup.ratio)
	group:PivotTo(vehicle:GetPivot() * F(0, pickup.height(0), 0))
	group.Parent = workspace
	return function(pose, phase, turn, transfer)
		local origin = pose * F(0, pickup.height(0), 0)
		if group:GetPivot() ~= origin then
			group:PivotTo(origin)
		end
		crank.CFrame = pose*pickup.pose(F(-2.05, 3.21, 12.84))*R(0, 0, phase)
		needle.CFrame = pose*pickup.pose(dial*R(0, 0, turn)*F(0, 0.09, 0.12))
		latch.CFrame = pose*pickup.pose(F(1.32, 5.13, 12.84))*R(0, 0, transfer*1.5)
		latch.Material = if transfer > 0 then Enum.Material.Neon else Enum.Material.Metal
	end
end

-- Mantém a órbita livre e devolve a distância anterior ao desembarcar.
local function drivingCamera(player, vehicle)
	local current, offset, minimum, distance
	return function(character)
		local h = character and character:FindFirstChildOfClass("Humanoid")
		local seat = h and h.SeatPart
		local seated = seat == vehicle.DriverSeat or seat == vehicle.PassengerSeat
		if current and (current ~= h or not seated) then
			current.CameraOffset = offset
			player.CameraMinZoomDistance = minimum
			local maximum = player.CameraMaxZoomDistance
			player.CameraMaxZoomDistance = distance
			player.CameraMaxZoomDistance = maximum
			current = nil
		end
		local camera = workspace.CurrentCamera
		if seated and not current and camera then
			current, offset, minimum = h, h.CameraOffset, player.CameraMinZoomDistance
			distance = math.clamp((camera.Focus.Position-camera.CFrame.Position).Magnitude, minimum, player.CameraMaxZoomDistance)
			h.CameraOffset = V(-vehicle:GetPivot():PointToObjectSpace(seat.Position).X, 2.85, -1.7)
			player.CameraMinZoomDistance = math.min(26 * pickup.ratio, player.CameraMaxZoomDistance)
		end
	end
end

return function(vehicle)
	local sound = audio()
	local trim = fittings(vehicle)
	local previous = vehicle:GetPivot()
	local phase, turn, transfer = 0, 0, 0
	local filler = vehicle:WaitForChild("FuelNetwork"):WaitForChild("Filler")
	local player = Players.LocalPlayer
	local camera = drivingCamera(player, vehicle)
	local exposure, active
	local load, jolt = 0, 0
	RunService.PreRender:Connect(function(dt)
		local pose = vehicle:GetPivot()
		local playing = vehicle:GetAttribute("MatchState") == "Active"
		local character = player.Character
		camera(character)
		local state = character and character:GetAttribute("Exposure")
		local delta = pose.Position - previous.Position
		if playing then
			local yaw = previous.LookVector:Cross(pose.LookVector).Y
			turn += (math.clamp(yaw*24, -1.3, 1.3)-turn)*(1-math.exp(-dt*10))
			phase = (phase + delta.Magnitude*0.63) % (2*math.pi)
			transfer += ((if filler:GetAttribute("Busy") then 1 else 0)-transfer)*(1-math.exp(-dt*11))
			if state ~= exposure then
				if state == "Open" then
					sound("stone", 0.65, 0.33)
				elseif state == "Shelter" then
					sound("stone", 1.27, 0.14)
				end
			end
		elseif active then
			sound()
			phase, turn, transfer = 0, 0, 0
		end
		previous, exposure, active = pose, state, playing
		local grip = vehicle:GetAttribute("GripCount") or 0
		if playing and grip ~= load then jolt = 0.065 * (grip-load) end
		load = grip
		jolt = if playing then jolt * math.exp(-dt*9) else 0
		trim(pose * F(0, -jolt, 0) * R(-jolt*0.13, 0, 0), phase, turn, transfer)
	end)
end
