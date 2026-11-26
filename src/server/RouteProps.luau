local function marker(parent, name, position, size, color)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Parent = parent
	return part
end

local function sign(part, title)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Sign"
	billboard.MaxDistance = 50
	billboard.Size = UDim2.fromOffset(155, 26)
	billboard.StudsOffset = Vector3.new(0, 2, 0)
	billboard.LightInfluence = 0
	billboard.Parent = part

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(17, 23, 33)
	label.BackgroundTransparency = 0.15
	label.Text = title
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.TextColor3 = part.Color
	label.Parent = billboard
	return billboard
end

return function(route, fuelPickupPercent)
	local start = route.Start.Position
	local finish = route.Finish.Position
	local side = (finish - start).Unit:Cross(Vector3.yAxis)
	local props = Instance.new("Folder")
	props.Name = "JourneyProps"

	local pickups = {}
	for index, fraction in { 0.4, 0.73 } do
		local offset = if index == 1 then 9 else -9
		local part = marker(props, "Fuel" .. index, start:Lerp(finish, fraction) + side * offset + Vector3.yAxis * 1.5,
			Vector3.new(2, 3, 2), Color3.fromRGB(255, 207, 110))
		pickups[index] = { part = part, sign = sign(part, ("Galão · +%g%%"):format(fuelPickupPercent)) }
	end

	local generator = marker(props, "GeneratorUpgrade", start:Lerp(finish, 0.4) - side * 9 + Vector3.yAxis * 1.5,
		Vector3.new(3, 3, 3), Color3.fromRGB(92, 245, 212))
	local upgrade = { part = generator, sign = sign(generator, "Eficiência do gerador") }
	local shelter = marker(props, "PartialShelterVolume", start:Lerp(finish, 0.4) + side * 18 + Vector3.yAxis * 3.5,
		Vector3.new(8, 7, 10), Color3.fromRGB(133, 194, 255))
	shelter.Transparency = 0.86
	local boundary = Instance.new("SelectionBox")
	boundary.Adornee = shelter
	boundary.Color3 = shelter.Color
	boundary.LineThickness = 0.045
	boundary.Parent = shelter
	sign(shelter, "Abrigo parcial")

	local destination = marker(props, "Destination", finish + Vector3.yAxis * 5,
		Vector3.new(10, 0.5, 0.8), Color3.fromRGB(255, 176, 56))
	sign(destination, "Torre do Eclipse")
	props.Parent = route
	return pickups, upgrade, shelter
end
