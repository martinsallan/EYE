local playback = require(script.Parent.RidePlayback)
local pickup = require(game.ReplicatedStorage.TheEyeShared.PickupGeometry)
local config = require(game.ReplicatedStorage.TheEyeShared.CycleConfig).Chapter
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
	group:PivotTo(playback.frame(vehicle) * F(0, pickup.height(0), 0))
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
	local current, offset, minimum, maximum, distance, focus
	local blend = 0
	return function(character, dt)
		local h = character and character:FindFirstChildOfClass("Humanoid")
		local seat = h and h.SeatPart
		local start = character and character:GetAttribute("CabinStart")
		local active = start or seat == vehicle.DriverSeat or seat == vehicle.PassengerSeat
			or (character and character:GetAttribute("CabinSeat"))
		local camera = workspace.CurrentCamera
		if current and (h ~= current or not active and blend < 0.005) then
			current.CameraOffset = offset
			player.CameraMinZoomDistance = minimum
			player.CameraMaxZoomDistance = maximum
			current, blend = nil, 0
		end
		if active and not current and camera then
			current, offset, minimum = h, h.CameraOffset, player.CameraMinZoomDistance
			maximum = player.CameraMaxZoomDistance
			distance = math.clamp((camera.Focus.Position-camera.CFrame.Position).Magnitude, minimum, player.CameraMaxZoomDistance)
			focus = h.RootPart and h.RootPart.CFrame*offset
		end
		if not current or not h.RootPart then return end
		local exiting = start and character:GetAttribute("CabinExit")
		local hold = exiting and workspace:GetServerTimeNow()-start < 1.14
		local target = if active and (not exiting or hold) then 1 else 0
		local k = 1-math.exp(-dt*6)
		blend += (target-blend)*k
		local root = h.RootPart.CFrame
		local car = playback.frame(vehicle)
		local load = vehicle:GetAttribute("DriveLoad") or Vector3.zero
		local speed = load.X/config.VehicleSpeed
		local ahead = (vehicle:GetAttribute("Steer") or 0)*math.abs(speed)
		local forward = V(car.LookVector.X,0,car.LookVector.Z).Unit
		local level = CFrame.lookAlong(car.Position,forward)
		local aim = level*V(1.55*ahead,8.12+0.17*load.Y,-2.4-2.5*speed)
		local wanted = (root*offset):Lerp(aim,blend)
		focus = (focus or root.Position):Lerp(wanted,1-math.exp(-dt*config.Ride.CameraBlend))
		h.CameraOffset = root:PointToObjectSpace(focus)
		local far = math.min(26*pickup.ratio, maximum)
		if target == 1 and player.CameraMaxZoomDistance ~= maximum then
			player.CameraMaxZoomDistance = maximum
		end
		player.CameraMinZoomDistance = minimum+(far-minimum)*blend
		if target == 0 and distance < far then
			player.CameraMaxZoomDistance = distance+(far-distance)*blend
		end
	end
end

return function(vehicle)
	local sound = audio()
	local trim = fittings(vehicle)
	local previous = playback.frame(vehicle)
	local phase, turn, transfer = 0, 0, 0
	local filler = vehicle:WaitForChild("FuelNetwork"):WaitForChild("Filler")
	local player = Players.LocalPlayer
	local camera = drivingCamera(player, vehicle)
	local exposure, active
	RunService:BindToRenderStep("EyeRideCamera", Enum.RenderPriority.Camera.Value-1, function(dt)
		local pose = playback.frame(vehicle)
		local playing = vehicle:GetAttribute("MatchState") == "Active"
		local character = player.Character
		camera(character, dt)
		local state = character and character:GetAttribute("Exposure")
		local delta = pose.Position - previous.Position
		if playing then
			local load = vehicle:GetAttribute("DriveLoad") or Vector3.zero
			turn += (-load.Z*1.25-turn)*(1-math.exp(-dt*10))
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
		trim(pose, phase, turn, transfer)
	end)

	-- A órbita pode ser encurtada por uma parede ou pela troca do SeatWeld.
	-- Dissolve apenas a folha e sua moldura quando a lente entra no arco.
	local faded = {}
	RunService:BindToRenderStep("EyeDoorClearance", Enum.RenderPriority.Camera.Value+1, function()
		local view = workspace.CurrentCamera
		local char = player.Character
		local cabin = vehicle.Bodywork:FindFirstChild("Cabin")
		local boarding = char and (char:GetAttribute("CabinStart") or char:GetAttribute("CabinSeat"))
		if view and boarding and cabin then
			for _, name in {"DoorL","DoorR"} do
				local door = cabin:FindFirstChild(name)
				local rail = cabin:FindFirstChild(name.."Rail")
				if not door or not rail then continue end
				local point = door.CFrame:PointToObjectSpace(view.CFrame.Position)
				local half = door.Size*0.5
				local gap = (point-point:Max(-half):Min(half)).Magnitude
				local fade = math.clamp((2-gap)/1.15,0,1)
				for _, part in {door, rail} do
					if fade > 0 then
						faded[part] = faded[part] or part.LocalTransparencyModifier
						part.LocalTransparencyModifier = math.max(faded[part],fade)
					elseif faded[part] then
						part.LocalTransparencyModifier = faded[part]
						faded[part] = nil
					end
				end
			end
		else
			for part, original in faded do
				if part.Parent then part.LocalTransparencyModifier = original end
			end
			table.clear(faded)
		end
	end)
end
