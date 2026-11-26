local steel = Color3.fromRGB(54, 69, 73)
local rubber = Color3.fromRGB(35, 38, 42)
local brass = Color3.fromRGB(230, 168, 92)
local oxide = Color3.fromRGB(162, 70, 45)
local cream = Color3.fromRGB(244, 220, 170)
local teal = Color3.fromRGB(81, 172, 159)

local function piece(parent, frame, name, size, color, material, shape)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = frame
	part.Color = color
	part.Material = material or Enum.Material.Metal
	part.Shape = shape or Enum.PartType.Block
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Parent = parent
	return part
end

local function sign(part, face, title, color)
	local surface = Instance.new("SurfaceGui")
	surface.Face = face
	surface.LightInfluence = 0
	surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	surface.CanvasSize = Vector2.new(480, 64)
	surface.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = title
	label.TextColor3 = color
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = surface
end

local function model(parent, name)
	local group = Instance.new("Model")
	group.Name = name
	group.Parent = parent
	return group
end

local function dressVehicle(vehicle)
	local group = model(vehicle, "SalvageRig")
	local frame = vehicle:GetPivot()
	local function mount(name, size, x, y, z, color, material)
		return piece(group, frame * CFrame.new(x, y, z), name, size, color, material)
	end

	mount("FrontBumper", Vector3.new(7.8, 0.65, 0.55), 0, 0.08, -4.13, steel)
	mount("Radiator", Vector3.new(4, 1.15, 1.15), 0, 0.82, -3.18, oxide)
	for i = -3, 3 do
		mount("Grille", Vector3.new(0.13, 0.66, 0.12), i * 0.46, 0.83, -3.8, steel)
	end
	for _, side in { -1, 1 } do
		mount("RunningBoard", Vector3.new(0.65, 0.18, 4), side * 3.52, -0.14, 0, steel)
		mount("HeadlampHousing", Vector3.new(0.95, 0.8, 0.74), side * 2.75, 0.87, -3.48, steel)
		mount("Headlamp", Vector3.new(0.7, 0.55, 0.12), side * 2.75, 0.87, -3.89, cream, Enum.Material.Neon)
		mount("RearLamp", Vector3.new(0.55, 0.36, 0.12), side * 3, 0.42, 4.08, oxide, Enum.Material.Neon)
		for _, z in { -2.6, 2.6 } do
			piece(group, frame * CFrame.new(side * 3.65, 0.08, z), "Tire",
				Vector3.new(0.8, 2.25, 2.25), rubber, Enum.Material.Rubber, Enum.PartType.Cylinder)
			piece(group, frame * CFrame.new(side * 4.07, 0.08, z), "Hub",
				Vector3.new(0.16, 0.94, 0.94), brass, nil, Enum.PartType.Cylinder)
		end
	end

	local tank = mount("FuelTank", Vector3.new(3.4, 1.15, 1.4), 0.75, 0.95, 2.72, oxide)
	sign(tank, Enum.NormalId.Back, "TANQUE", cream)
	for _, x in { -0.35, 1.88 } do
		mount("TankStrap", Vector3.new(0.2, 1.21, 1.46), x, 0.95, 2.72, steel)
	end
	mount("FuelCap", Vector3.new(0.54, 0.23, 0.54), 0.76, 1.6, 2.71, brass)
	mount("Generator", Vector3.new(1.55, 1.46, 1.6), -2.18, 1.08, 2.78, steel)
	for i = 0, 3 do
		mount("CoolingFin", Vector3.new(1.3, 0.1, 0.19), -2.18, 1.84, 2.2 + i * 0.36, teal)
	end
	mount("Exhaust", Vector3.new(0.25, 2.3, 0.25), -3.02, 1.35, 3.5, steel)
	mount("ExhaustTip", Vector3.new(0.3, 0.25, 0.52), -3.02, 2.5, 3.65, rubber)
	mount("Dashboard", Vector3.new(3.8, 0.3, 0.42), 0, 1.35, -1.28, steel)
	mount("PilotHandle", Vector3.new(0.75, 0.13, 0.2), -1.65, 1.63, -1.25, brass)
end

local function fuelCan(marker)
	local group = model(marker, "Jerrycan")
	local frame = marker.CFrame
	local function detail(name, size, x, y, z, color)
		return piece(group, frame * CFrame.new(x, y, z), name, size, color)
	end
	detail("PressedSteel", Vector3.new(1.78, 1.74, 0.94), 0, -0.43, 0, oxide)
	detail("Shoulder", Vector3.new(1.49, 0.24, 0.9), 0, 0.52, 0, oxide)
	for _, x in { -0.63, 0.22 } do
		detail("HandlePost", Vector3.new(0.17, 0.36, 0.29), x, 0.75, 0, steel)
	end
	detail("Handle", Vector3.new(1.12, 0.19, 0.32), -0.2, 0.98, 0, steel)
	detail("Cap", Vector3.new(0.4, 0.25, 0.56), 0.64, 0.73, 0, brass)
	for _, side in { -1, 1 } do
		for _, angle in { -0.63, 0.63 } do
			piece(group, frame * CFrame.new(0, -0.46, side * 0.5) * CFrame.Angles(0, 0, angle),
				"StampedRib", Vector3.new(0.12, 1.27, 0.06), Color3.fromRGB(105, 48, 34))
		end
		local badge = detail("FuelBadge", Vector3.new(1.32, 0.27, 0.07), 0, -0.44, 0.54 * side, brass)
		sign(badge, if side == 1 then Enum.NormalId.Back else Enum.NormalId.Front, "COMBUSTÍVEL", rubber)
	end
	return group
end

local function dressShelter(volume)
	local group = model(volume, "ShelterStructure")
	local half = volume.Size / 2
	local frame = volume.CFrame
	for _, x in { -half.X, half.X } do
		for _, z in { -half.Z, half.Z } do
			piece(group, frame * CFrame.new(x, 0, z), "Upright", Vector3.new(0.22, volume.Size.Y, 0.22), steel)
			piece(group, frame * CFrame.new(x, -half.Y + 0.74, z), "Reflector", Vector3.new(0.28, 0.38, 0.28), brass)
		end
	end
	for _, z in { -half.Z, half.Z } do
		local lintel = piece(group, frame * CFrame.new(0, half.Y - 0.35, z), "ShelterLintel",
			Vector3.new(volume.Size.X, 0.66, 0.3), steel)
		sign(lintel, if z > 0 then Enum.NormalId.Back else Enum.NormalId.Front, "ABRIGO PARCIAL", cream)
		piece(group, frame * CFrame.new(0, -half.Y + 0.07, z), "Threshold",
			Vector3.new(volume.Size.X, 0.09, 0.18), brass)
	end
	for _, x in { -half.X, half.X } do
		piece(group, frame * CFrame.new(x, -half.Y + 0.07, 0), "Threshold",
			Vector3.new(0.18, 0.09, volume.Size.Z), brass)
	end
	local entrance = piece(group, frame * CFrame.new(half.X, half.Y - 0.43, 0) * CFrame.Angles(0, math.pi / 2, 0),
		"RoadsideLintel", Vector3.new(volume.Size.Z, 0.86, 0.3), steel)
	sign(entrance, Enum.NormalId.Back, "ABRIGO PARCIAL", cream)
	piece(group, frame * CFrame.new(0, half.Y + 0.45, 0), "CorrugatedCanopy",
		Vector3.new(volume.Size.X + 0.5, 0.22, volume.Size.Z + 0.5), steel)
	for x = -half.X + 0.5, half.X - 0.5 do
		piece(group, frame * CFrame.new(x, half.Y + 0.59, 0), "RoofRib",
			Vector3.new(0.11, 0.095, volume.Size.Z + 0.55), teal)
	end
	volume.Transparency = 1
	local guide = volume:FindFirstChildOfClass("SelectionBox")
	if guide then
		guide.Visible = false
	end
end

return {
	dressVehicle = dressVehicle,
	fuelCan = fuelCan,
	dressShelter = dressShelter,
}
