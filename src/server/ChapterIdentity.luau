local steel = Color3.fromRGB(54, 69, 73)
local rubber = Color3.fromRGB(35, 38, 42)
local brass = Color3.fromRGB(230, 168, 92)
local oxide = Color3.fromRGB(162, 70, 45)
local cream = Color3.fromRGB(244, 220, 170)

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
	mount("Exhaust", Vector3.new(0.25, 2.3, 0.25), -3.02, 1.35, 3.5, steel)
	mount("ExhaustTip", Vector3.new(0.3, 0.25, 0.52), -3.02, 2.5, 3.65, rubber)
	mount("Dashboard", Vector3.new(3.8, 0.3, 0.42), 0, 1.35, -1.28, steel)
	mount("PilotHandle", Vector3.new(0.75, 0.13, 0.2), -1.65, 1.63, -1.25, brass)
end

local parts = require(game:GetService("ReplicatedStorage").TheEyeShared.WorkshopParts)

local function fuelCan(marker)
	local group = parts.can(marker.CFrame)
	group.Parent = marker
	return group
end

return {
	dressVehicle = dressVehicle,
	fuelCan = fuelCan,
}
