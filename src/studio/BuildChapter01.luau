-- Rode em Edit após confirmar o place pelo MCP. Este arquivo fica fora do Rojo.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE no Studio em Edit.")
assert(not workspace:FindFirstChild("TheEyeChapter01"), "O capítulo já está presente.")
local scene = Instance.new("Model")
scene.Name = "TheEyeChapter01"
local rock = Color3.fromRGB(102, 98, 105)
local sand = Color3.fromRGB(137, 120, 102)
local asphalt = Color3.fromRGB(62, 61, 69)
local amber = Color3.fromRGB(255, 186, 90)
local teal = Color3.fromRGB(90, 205, 190)
local pale = Color3.fromRGB(206, 213, 216)

local function folder(parent, name)
	local object = Instance.new("Folder")
	object.Name = name
	object.Parent = parent
	return object
end

local function block(parent, name, size, frame, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = frame
	part.Color = color
	part.Material = material or Enum.Material.Concrete
	part.Anchored = true
	part.Parent = parent
	return part
end

local function guide(part)
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	return part
end

local function sign(parent, name, title, frame, color, range)
	local post = block(parent, name, Vector3.new(1, 8, 1), frame, rock, Enum.Material.Metal)
	local board = Instance.new("BillboardGui")
	board.Name = "Sign"
	board.Size = UDim2.fromOffset(220, 34)
	board.StudsOffsetWorldSpace = Vector3.yAxis * 5
	board.MaxDistance = range
	board.LightInfluence = 0
	board.Parent = post
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(24, 25, 30)
	label.BackgroundTransparency = 0.12
	label.Text = title
	label.TextColor3 = color
	label.TextSize = 17
	label.Font = Enum.Font.GothamBold
	label.Parent = board
	return post
end

local route = folder(scene, "Route")
local waypoints = folder(route, "Waypoints")
local resources = folder(route, "Resources")
local fuel = folder(resources, "Fuel")
local road = folder(scene, "Road")
local points = {
	Vector3.new(-790, 0.45, 720), Vector3.new(-790, 0.45, 460), Vector3.new(-755, 0.45, 325),
	Vector3.new(-675, 0.45, 210), Vector3.new(-565, 0.45, 118), Vector3.new(-430, 0.45, 65),
	Vector3.new(-295, 0.45, -5), Vector3.new(-225, 0.45, -120), Vector3.new(-225, 0.45, -260),
	Vector3.new(-265, 1.45, -405), Vector3.new(-238, 23.45, -530), Vector3.new(-150, 53.45, -645),
	Vector3.new(-36, 76.45, -735), Vector3.new(94, 78.45, -782), Vector3.new(150, 78.45, -782),
}

local path = { points[1] }
for i = 2, #points - 1 do
	local before, corner, after = points[i - 1], points[i], points[i + 1]
	local enter = corner + (before - corner).Unit * 32
	local exit = corner + (after - corner).Unit * 32
	table.insert(path, enter)
	for step = 1, 6 do
		local t = step / 6
		table.insert(path, enter:Lerp(corner, t):Lerp(corner:Lerp(exit, t), t))
	end
end
table.insert(path, points[#points])

local sampled = { path[1] }
local distances = { 0 }
for i = 2, #path do
	local a, b = path[i - 1], path[i]
	local count = math.ceil((b - a).Magnitude / 19)
	for step = 1, count do
		local last = sampled[#sampled]
		local position = a:Lerp(b, step / count)
		table.insert(sampled, position)
		table.insert(distances, distances[#distances] + (position - last).Magnitude)
	end
end

local function at(distance)
	for i = 2, #sampled do
		if distance <= distances[i] then
			local a, b = sampled[i - 1], sampled[i]
			local alpha = (distance - distances[i - 1]) / (distances[i] - distances[i - 1])
			return CFrame.lookAlong(a:Lerp(b, alpha), b - a)
		end
	end
	return CFrame.lookAlong(sampled[#sampled], sampled[#sampled] - sampled[#sampled - 1])
end

for i, position in sampled do
	if i < #sampled then
		local node = guide(block(waypoints, ("%03d"):format(i), Vector3.one, CFrame.new(position), amber))
		node.Transparency = 1
	end
	if i > 1 then
		local from = sampled[i - 1]
		local span = (position - from).Magnitude
		local frame = CFrame.lookAlong(from:Lerp(position, 0.5), position - from)
		block(road, "Undercut", Vector3.new(36, 1.1, span + 2.4), frame * CFrame.new(0, -0.65, 0), sand)
		block(road, "Pavement", Vector3.new(21, 0.7, span + 1.9), frame * CFrame.new(0, -0.35, 0), asphalt, Enum.Material.Asphalt)
		if i % 2 == 0 then
			guide(block(road, "CenterStripe", Vector3.new(0.35, 0.03, span * 0.55), frame * CFrame.new(0, 0.018, 0), amber))
		end
		if math.max(from.Y, position.Y) > 3 then
			local bottom = frame.Position.Y * 0.5
			local direction = Vector3.new(frame.LookVector.X, 0, frame.LookVector.Z)
			block(road, "Embankment", Vector3.new(31, frame.Position.Y, span + 2.4),
				CFrame.lookAlong(Vector3.new(frame.X, bottom - 2, frame.Z), direction), sand, Enum.Material.Slate)
		end
	end
end

local arrival = guide(block(route, "Arrival", Vector3.new(21, 0.1, 1.5), at(distances[#distances]), amber, Enum.Material.Neon))
arrival:SetAttribute("Label", "ao posto ao pé do viaduto")
local eye = guide(block(route, "EyeMarker", Vector3.one, CFrame.new(-210, 230, -840), amber))
eye.Transparency = 1

local workshop = folder(scene, "Workshop")
local village = folder(scene, "PetrifiedVillage")
local viaduct = folder(scene, "ViaductAscent")

local function pad(parent, frame, x, z, width, length, color)
	block(parent, "Apron", Vector3.new(width, 1, length), frame * CFrame.new(x, -0.52, z), color)
end

local function building(parent, name, frame, w, h, d, color)
	local group = folder(parent, name)
	block(group, "Back", Vector3.new(w, h, 1.4), frame * CFrame.new(0, h / 2, -d / 2), color)
	for _, side in { -1, 1 } do
		block(group, "Side", Vector3.new(1.4, h, d), frame * CFrame.new(side * w / 2, h / 2, 0), color)
	end
	block(group, "Roof", Vector3.new(w + 3, 1, d + 2), frame * CFrame.new(0, h, 0), rock)
	return group
end

local function can(name, frame, title, amount)
	local part = guide(block(fuel, name, Vector3.new(2.4, 2.8, 1.8), frame * CFrame.new(0, 1.4, 0), amber, Enum.Material.Metal))
	part:SetAttribute("FuelAmount", amount)
	part:SetAttribute("Label", title)
end

local start = at(0)
pad(workshop, start, 0, 13, 34, 34, sand)
building(workshop, "Garage", start * CFrame.new(0, 0, 13) * CFrame.Angles(0, math.pi, 0), 28, 13, 20, Color3.fromRGB(163, 113, 82))
sign(workshop, "WorkshopSign", "OFICINA", start * CFrame.new(-12, 4, 0), amber, 145)
local spawn = Instance.new("SpawnLocation")
spawn.Name = "WorkshopSpawn"
spawn.Size = Vector3.new(5, 0.6, 5)
spawn.CFrame = start * CFrame.new(-4.5, 0.3, 4)
spawn.Anchored = true
spawn.Transparency = 1
spawn.CanCollide = false
spawn.Duration = 0
spawn.Neutral = true
spawn.Parent = scene
local vehicle = workspace.TheEyeTransportTest.Vehicle:Clone()
vehicle:PivotTo(start * CFrame.new(0, 0.55, 0))
vehicle.Parent = scene

local first = at(355)
pad(workshop, first, 18, 0, 30, 34, sand)
building(workshop, "FirstFuelBay", first * CFrame.new(22, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0), 16, 10, 13, Color3.fromRGB(162, 126, 85))
sign(workshop, "FuelSign", "ABASTECIMENTO", first * CFrame.new(12, 4, 12), amber, 170)
can("ExitFuel", first * CFrame.new(12, 0, 0), "Galão da saída", 58)

local town = at(925)
pad(village, town, 20, 0, 40, 47, sand)
pad(village, town, -30, -4, 47, 59, sand)
building(village, "Store", town * CFrame.new(20, 0, 1) * CFrame.Angles(0, -math.pi / 2, 0), 20, 11, 16, Color3.fromRGB(151, 130, 135))
building(village, "RepairShop", town * CFrame.new(-17, 0, 2) * CFrame.Angles(0, math.pi / 2, 0), 17, 10, 12, Color3.fromRGB(110, 155, 149))
building(village, "DryHouse", town * CFrame.new(-43, 0, -17) * CFrame.Angles(0, math.pi / 2, 0), 18, 10, 11, Color3.fromRGB(162, 145, 131))
building(village, "OldHouse", town * CFrame.new(33, 0, -26) * CFrame.Angles(0, -math.pi / 2, 0), 18, 13, 12, rock)
can("VillageFuel", town * CFrame.new(18, 0, 1), "Galão do armazém", 67)
can("CacheFuel", town * CFrame.new(-45, 0, -17), "Galão da casa seca", 28)
guide(block(resources, "GeneratorUpgrade", Vector3.new(3, 2.5, 2.5), town * CFrame.new(-15, 1.25, 2), teal, Enum.Material.Metal))
local shelter = guide(block(resources, "PartialShelterVolume", Vector3.new(11, 7, 12),
	town * CFrame.new(-19, 3.5, 2), teal))
shelter.Transparency = 0.87
local boundary = Instance.new("SelectionBox")
boundary.Adornee = shelter
boundary.Color3 = teal
boundary.LineThickness = 0.035
boundary.Parent = shelter
sign(village, "VillageSign", "POVOADO PETRIFICADO", town * CFrame.new(13, 4, 22), pale, 180)
sign(village, "CacheSign", "CASA SECA", town * CFrame.new(-36, 4, -22), amber, 85)
local tower = town * CFrame.new(45, 0, -47)
for _, x in { -7, 7 } do
	for _, z in { -7, 7 } do
		block(village, "WaterTowerLeg", Vector3.new(2, 61, 2), tower * CFrame.new(x, 30.5, z), rock, Enum.Material.Metal)
	end
end
local cistern = block(village, "WaterTower", Vector3.new(19, 28, 28),
	tower * CFrame.new(0, 64, 0) * CFrame.Angles(0, 0, math.pi / 2), teal, Enum.Material.Metal)
cistern.Shape = Enum.PartType.Cylinder
for _, offset in { Vector3.new(-31, 0, 8), Vector3.new(26, 0, -10), Vector3.new(-49, 0, 14) } do
	local statue = town * CFrame.new(offset)
	block(village, "PetrifiedTorso", Vector3.new(2.1, 3.6, 1.4), statue * CFrame.new(0, 1.8, 0), rock, Enum.Material.Slate)
	local head = block(village, "PetrifiedHead", Vector3.one * 1.6, statue * CFrame.new(0, 4.1, 0), rock, Enum.Material.Slate)
	head.Shape = Enum.PartType.Ball
end

local hill = at(1570)
pad(viaduct, hill, 11, 0, 22, 30, sand)
can("AscentFuel", hill * CFrame.new(13, 0, 0), "Último galão", 36)
sign(viaduct, "LastFuelSign", "ÚLTIMO GALÃO", hill * CFrame.new(16, 4, 7), amber, 150)
for i = 1, 4 do
	local frame = at(1360 + i * 73)
	local offset = if i % 2 == 0 then 33 else -36
	block(viaduct, "RockCut", Vector3.new(20, frame.Y + 11, 43),
		CFrame.new(frame.Position + frame.RightVector * offset - Vector3.yAxis * (frame.Y / 2 - 3)),
		rock, Enum.Material.Slate)
end

local finish = at(distances[#distances])
pad(viaduct, finish, 0, 2, 39, 36, sand)
block(viaduct, "StationFoundation", Vector3.new(39, finish.Y, 36),
	CFrame.new(finish.Position - Vector3.yAxis * (finish.Y / 2 + 1.12)) * finish.Rotation, sand, Enum.Material.Slate)
building(viaduct, "ArrivalStation", finish * CFrame.new(-14, 0, 1) * CFrame.Angles(0, math.pi / 2, 0), 14, 11, 11, Color3.fromRGB(170, 132, 86))
sign(viaduct, "ArrivalSign", "POSTO DO VIADUTO", finish * CFrame.new(11, 4, 2), amber, 225)
local bridge = finish * CFrame.new(0, 0, -33)
for _, side in { -1, 1 } do
	for i = -2, 2 do
		block(viaduct, "ViaductPier", Vector3.new(8, 123, 8),
			bridge * CFrame.new(i * 49, 61.5 - finish.Y, side * 7), rock)
	end
end
block(viaduct, "ViaductDeck", Vector3.new(226, 6, 23), bridge * CFrame.new(0, 124 - finish.Y, 0), rock)
for _, side in { -1, 1 } do
	block(viaduct, "ViaductParapet", Vector3.new(226, 1.4, 1), bridge * CFrame.new(0, 128 - finish.Y, side * 11), pale)
end

local landscape = Instance.new("Folder")
landscape.Name = "Landscape"
local function landscapePart(name, size, frame, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = frame
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.Parent = landscape
	return part
end

landscapePart("WorkshopPlain", Vector3.new(720, 1, 830), CFrame.new(-743, -0.44, 360),
	Color3.fromRGB(122, 113, 105), Enum.Material.Ground)
landscapePart("VillagePlain", Vector3.new(690, 1, 730), CFrame.new(-408, -0.41, -131),
	Color3.fromRGB(110, 102, 101), Enum.Material.Ground)
landscapePart("ViaductPlain", Vector3.new(985, 1, 515), CFrame.new(-94, -0.38, -744),
	Color3.fromRGB(98, 94, 99), Enum.Material.Ground)

local nodes = scene.Route.Waypoints:GetChildren()
table.sort(nodes, function(a, b) return a.Name < b.Name end)
local rng = Random.new(2704)
for i = 7, #nodes - 7, 7 do
	local before = nodes[i - 1].Position
	local after = nodes[i + 1].Position
	local current = nodes[i].Position
	local side = (after - before):Cross(Vector3.yAxis).Unit
	for _, direction in { -1, 1 } do
		local distance = rng:NextInteger(70, 160)
		local center = current + side * distance * direction
		local height = rng:NextInteger(3, if i < 105 then 12 else 28)
		local width = rng:NextInteger(10, 28)
		local tint = rng:NextInteger(83, 113)
		landscapePart("SlateOutcrop", Vector3.new(width, height, width * 0.75),
			CFrame.new(center.X, height * 0.36, center.Z) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0.12),
			Color3.fromRGB(tint + 7, tint, tint + 2), Enum.Material.Slate)
	end
end

local function preserveLandmark(parent, name, prefix)
	local landmark = Instance.new("Model")
	landmark.Name = name
	landmark.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	landmark.Parent = parent
	for _, part in parent:GetChildren() do
		if part:IsA("BasePart") and string.sub(part.Name, 1, #prefix) == prefix then
			part.Parent = landmark
		end
	end
end
preserveLandmark(scene.PetrifiedVillage, "WaterTowerLandmark", "WaterTower")
preserveLandmark(scene.ViaductAscent, "ViaductLandmark", "Viaduct")
landscape.Parent = scene
scene.Parent = workspace

return { distance = distances[#distances], rise = finish.Y - start.Y, waypoints = #sampled }
