-- Rode em Edit após ScaleOpeningCity.luau. Passe um número para limitar os blocos de cada execução.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")

local scene = workspace.TheEyeChapter01
local route = scene.Route
local city = scene.Workshop.CityOpening
local landscape = scene.Landscape
local terrain = workspace.Terrain
assert(city:GetAttribute("OpeningCityScale"), "Monte a cidade ampliada antes do terreno.")

local VOXEL = 4
local CHUNK = 112
local LAND_RADIUS = 408
local DRY_CITY_DISTANCE = 445

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

local function blend(a, b, weight)
	return a + (b - a) * weight
end

local function smooth(a, b, v)
	local t = math.clamp((v - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

local nodes = route.Waypoints:GetChildren()
table.sort(nodes, function(a, b)
	return a.Name < b.Name
end)
table.insert(nodes, route.Arrival)
local origin = nodes[1].Position
local startFrame = CFrame.lookAlong(origin, flat(nodes[2].Position - origin).Unit)

local segments = {}
local tripLength = 0
for i = 2, #nodes do
	local from = nodes[i - 1].Position
	local to = nodes[i].Position
	local span = flat(to - from)
	local length = (to - from).Magnitude
	if length > 0 then
		table.insert(segments, {
			from = from, to = to, span = span, length = length, dot = span:Dot(span), distance = tripLength,
		})
		tripLength += length
	end
end

local function along(distance)
	for _, segment in segments do
		if distance <= segment.distance + segment.length then
			local point = segment.from:Lerp(segment.to, (distance - segment.distance) / segment.length)
			return CFrame.lookAlong(point, segment.span.Unit)
		end
	end
	local last = segments[#segments]
	return CFrame.lookAlong(last.to, last.span.Unit)
end

local function nearest(point, candidates)
	local closest, bestSquared, side, progress
	for _, segment in candidates do
		local delta = flat(point - segment.from)
		local t = math.clamp(delta:Dot(segment.span) / segment.dot, 0, 1)
		local offset = delta - segment.span * t
		local d2 = offset:Dot(offset)
		if not bestSquared or d2 < bestSquared then
			bestSquared = d2
			closest = segment.from:Lerp(segment.to, t)
			side = segment.span.Unit:Cross(Vector3.yAxis):Dot(offset)
			progress = segment.distance + t * segment.length
		end
	end
	return closest, math.sqrt(bestSquared), side, progress
end

-- X e Z são relativos ao início da avenida. Os raios são independentes para alongar as cristas.
local ridges = {
	{ -171, 172, 152, 113, 93 }, { -75, 124, 132, 94, 68 }, { 110, 148, 158, 112, 84 },
	{ 192, 224, 190, 139, 105 }, { -282, 22, 130, 160, 57 },
	{ -149, -323, 144, 231, 48 }, { 190, -383, 170, 124, 61 }, { 28, -620, 155, 134, 59 },
	{ 318, -516, 185, 112, 64 }, { 258, -805, 177, 103, 46 }, { 610, -714, 148, 181, 54 },
	{ 389, -1045, 175, 213, 65 }, { 750, -1050, 191, 132, 45 },
	{ 460, -1319, 156, 192, 68 }, { 600, -1458, 157, 151, 63 }, { 814, -1563, 198, 117, 69 },
	{ 1114, -1604, 194, 149, 80 },
}

local function rectangularEdge(x, z, minX, maxX, minZ, maxZ)
	local dx = math.max(minX - x, x - maxX, 0)
	local dz = math.max(minZ - z, z - maxZ, 0)
	return math.sqrt(dx * dx + dz * dz)
end

local plots = {
	{ along(355), -34, 45, -28, 29, 23 },
	{ along(925), -70, 67, -62, 51, 30 },
	{ along(1570), -16, 31, -19, 20, 19 },
	{ along(tripLength), -28, 33, -25, 27, 27 },
}

local viewLines = {}
local eye = route:FindFirstChild("ColossalEye")
local seam = eye and eye:FindFirstChild("UpperSeam")
local eyePosition = if seam then seam.Position else route.EyeMarker.Position
for _, name in { "WindowStart", "WindowEnd" } do
	local pose = city:GetAttribute(name)
	local ray = pose.LookVector * (eyePosition - pose.Position).Magnitude
	local span = flat(ray)
	table.insert(viewLines, { start = pose.Position, ray = ray, span = span, dot = span:Dot(span) })
end

local function profile(point, candidates): (number?, Enum.Material?)
	local center, distance, side, progress = nearest(point, candidates)
	if distance > LAND_RADIUS then
		return nil
	end
	local p = startFrame:PointToObjectSpace(point)
	local x, z = p.X, p.Z
	local noise = math.noise(x / 112, z / 112, 2.7)
	local detail = math.noise(x / 30, z / 30, 9.1)
	local grain = math.noise(x / 12, z / 12, 5.4)
	local hill = 0
	for _, ridge in ridges do
		local dx = (x - ridge[1]) / ridge[3]
		local dz = (z - ridge[2]) / ridge[4]
		local core = math.max(0, 1 - dx * dx - dz * dz)
		hill += core ^ 1.65 * ridge[5]
	end

	local flank = smooth(22, 104, distance)
	local behind = smooth(45, 109, z)
	local escarpment = smooth(1330, 1720, progress)
	local canyon = smooth(27, 109, side) * escarpment
	local height = blend(center.Y - 0.52,
		center.Y + 4 + noise * 19 + detail * 9 + grain * 1.6 + hill, flank)
	local valleyFloor = origin.Y - 3.1 + noise * 3.5 + detail * 2.5
	height = blend(height, valleyFloor + math.max(0, hill - 35) * 0.24, canyon * 0.96)

	-- A vala seca acompanha o lado baixo do vale e abre para a garganta do viaduto.
	local ditchCenter = 47 + math.noise(progress / 96, 5.1) * 14
	local ditch = math.max(0, 1 - math.abs(side - ditchCenter) / 8)
		* smooth(270, 440, progress) * (1 - smooth(1310, 1500, progress))
	local backDitch = math.max(0, 1 - math.abs(z - (58 + noise * 15)) / 10) * behind
	height -= ditch * 2.65 + backDitch * 2.15

	-- Terraplenagens existentes no bairro e nos quatro pontos de parada.
	local cityEdge = rectangularEdge(x, z, -85, 109, -277, 48)
	local cityBlend = 1 - smooth(0, 34, cityEdge)
	height = blend(height, origin.Y - 0.47, cityBlend)
	for _, plot in plots do
		local localPoint = plot[1]:PointToObjectSpace(point)
		local edge = rectangularEdge(localPoint.X, localPoint.Z, plot[2], plot[3], plot[4], plot[5])
		local weight = 1 - smooth(0, plot[6], edge)
		height = blend(height, plot[1].Position.Y - 0.51, weight)
	end

	-- O pavimento é a referência de altura para as sondas do carro.
	local roadBed = 1 - smooth(17.5, 22.5, distance)
	height = blend(height, center.Y - 1.08, roadBed)
	height = blend(height, origin.Y - 2, smooth(365, LAND_RADIUS, distance))
	height = math.max(origin.Y - 4.2, height)

	for _, view in viewLines do
		local delta = flat(point - view.start)
		local t = math.clamp(delta:Dot(view.span) / view.dot, 0, 1)
		local gap = (delta - view.span * t).Magnitude
		if gap < 26 and t > 0 then
			local cap = view.start.Y + view.ray.Y * t - 3
			height = blend(height, math.min(height, cap), 1 - smooth(10, 26, gap))
		end
	end

	local material = Enum.Material.Ground
	if distance < 25 or (ditch > 0.12 and detail > -0.18) or backDitch > 0.24 then
		material = Enum.Material.Sandstone
	elseif (hill > 24 and detail + noise > -0.11) or (escarpment > 0.46 and distance > 28 and canyon < 0.87 and detail > -0.14) then
		material = if grain < 0.05 then Enum.Material.Rock else Enum.Material.Slate
	elseif progress >= DRY_CITY_DISTANCE and noise * 0.45 + detail + grain * 0.19 > 0.13 then
		material = Enum.Material.Grass
	end
	return height, material
end

local minX, maxX, minZ, maxZ = origin.X, origin.X, origin.Z, origin.Z
for _, node in nodes do
	local p = node.Position
	minX, maxX = math.min(minX, p.X), math.max(maxX, p.X)
	minZ, maxZ = math.min(minZ, p.Z), math.max(maxZ, p.Z)
end
local function gridMin(value)
	return math.floor((value - LAND_RADIUS) / CHUNK) * CHUNK
end

local tiles = {}
for z = gridMin(minZ), maxZ + LAND_RADIUS, CHUNK do
	for x = gridMin(minX), maxX + LAND_RADIUS, CHUNK do
		local midpoint = Vector3.new(x + CHUNK / 2, origin.Y, z + CHUNK / 2)
		local _, gap = nearest(midpoint, segments)
		if gap < LAND_RADIUS + CHUNK * 0.72 then
			local candidates = {}
			for _, segment in segments do
				local radius = LAND_RADIUS + CHUNK * 0.72 + segment.length
				if flat(segment.from - midpoint).Magnitude < radius then
					table.insert(candidates, segment)
				end
			end
			table.insert(tiles, { x = x, z = z, segments = candidates })
		end
	end
end

local function writeTile(tile)
	local heights, mats = {}, {}
	local cells = CHUNK / VOXEL
	local base = math.floor((origin.Y - 22) / VOXEL) * VOXEL
	local tallest = base
	for i = 1, cells do
		heights[i], mats[i] = {}, {}
		for k = 1, cells do
			local point = Vector3.new(tile.x + (i - 0.5) * VOXEL, origin.Y, tile.z + (k - 0.5) * VOXEL)
			local h, m = profile(point, tile.segments)
			heights[i][k], mats[i][k] = h, m
			if h then
				tallest = math.max(tallest, h)
			end
		end
	end
	if tallest == base then
		return
	end
	local top = math.ceil((tallest + VOXEL) / VOXEL) * VOXEL
	local region = Region3.new(Vector3.new(tile.x, base, tile.z), Vector3.new(tile.x + CHUNK, top, tile.z + CHUNK))
	local channels = terrain:ReadVoxelChannels(region, VOXEL, { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" })
	local materials, solids, liquids = channels.SolidMaterial, channels.SolidOccupancy, channels.LiquidOccupancy
	local depth = (top - base) / VOXEL
	for i = 1, cells do
		for k = 1, cells do
			local height = heights[i][k]
			if height then
				-- Colunas que já contêm terreno ou água permanecem disponíveis ao autor do place.
				local occupied = false
				for j = 1, depth do
					if solids[i][j][k] > 0 or liquids[i][j][k] > 0 then
						occupied = true
						break
					end
				end
				if not occupied then
					-- A superfície é interpolada a partir dos centros dos voxels.
					local densityHeight = height - VOXEL / 2
					local layers = math.ceil((densityHeight - base) / VOXEL)
					for j = 1, layers do
						local bottom = base + (j - 1) * VOXEL
						solids[i][j][k] = math.clamp((densityHeight - bottom) / VOXEL, 0, 1)
						materials[i][j][k] = if densityHeight - bottom < 8 then mats[i][k] else Enum.Material.Rock
					end
				end
			end
		end
	end
	terrain:WriteVoxelChannels(region, VOXEL, {
		SolidMaterial = materials, SolidOccupancy = solids, LiquidOccupancy = liquids,
	})
end

local status = landscape:FindFirstChild("TerrainAuthoring")
if not status then
	status = Instance.new("Folder")
	status.Name = "TerrainAuthoring"
	status.Parent = landscape
end

local function removeCityVegetation()
	local cityHills = landscape["Vegetação e marcos"]["Encostas da cidade"]
	local storage = game:GetService("ServerStorage")
	local removed = storage:FindFirstChild("Chapter01_CityVegetation")
	if not removed then
		removed = Instance.new("Folder")
		removed.Name = "Chapter01_CityVegetation"
		removed.Parent = storage
	end
	for _, model in cityHills:GetChildren() do
		if model.Name == "Capim seco" then
			model.Parent = removed
		elseif model.Name == "Ipê ressecado" then
			for _, piece in model:GetChildren() do
				if piece.Name == "Folhagem" then
					piece.Parent = removed
				end
			end
		end
	end
end

local function replaceCityGrass()
	local base = math.floor((origin.Y - 22) / VOXEL) * VOXEL
	local top = math.ceil((origin.Y + 164) / VOXEL) * VOXEL
	local cells = CHUNK / VOXEL
	local layers = (top - base) / VOXEL
	for _, tile in tiles do
		local midpoint = Vector3.new(tile.x + CHUNK / 2, origin.Y, tile.z + CHUNK / 2)
		local _, _, _, progress = nearest(midpoint, tile.segments)
		if progress < DRY_CITY_DISTANCE + CHUNK then
			local region = Region3.new(Vector3.new(tile.x, base, tile.z), Vector3.new(tile.x + CHUNK, top, tile.z + CHUNK))
			local channels = terrain:ReadVoxelChannels(region, VOXEL, { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" })
			local changed = false
			for i = 1, cells do
				for k = 1, cells do
					local point = Vector3.new(tile.x + (i - 0.5) * VOXEL, origin.Y, tile.z + (k - 0.5) * VOXEL)
					local _, distance, _, at = nearest(point, tile.segments)
					if distance <= LAND_RADIUS and at < DRY_CITY_DISTANCE then
						for j = 1, layers do
							if channels.SolidMaterial[i][j][k] == Enum.Material.Grass then
								channels.SolidMaterial[i][j][k] = Enum.Material.Ground
								changed = true
							end
						end
					end
				end
			end
			if changed then
				terrain:WriteVoxelChannels(region, VOXEL, {
					SolidMaterial = channels.SolidMaterial,
					SolidOccupancy = channels.SolidOccupancy,
					LiquidOccupancy = channels.LiquidOccupancy,
				})
			end
			task.wait()
		end
	end
end

local cursor = status:GetAttribute("NextTile") or 1
local limit = tonumber((...)) or #tiles
if cursor <= #tiles then
	local last = math.min(cursor + math.max(1, math.floor(limit)) - 1, #tiles)
	for i = cursor, last do
		writeTile(tiles[i])
		status:SetAttribute("NextTile", i + 1)
		task.wait()
	end
	if last < #tiles then
		return { tilesDone = last, totalTiles = #tiles }
	end
end
if status:GetAttribute("Ready") then
	if not status:GetAttribute("DryCity") then
		replaceCityGrass()
		removeCityVegetation()
		status:SetAttribute("DryCity", true)
	end
	return { tilesDone = #tiles, totalTiles = #tiles, ready = true }
end

local cast = RaycastParams.new()
cast.FilterType = Enum.RaycastFilterType.Include
cast.FilterDescendantsInstances = { terrain }
local function terrainAt(position)
	return workspace:Raycast(Vector3.new(position.X, origin.Y + 220, position.Z), -Vector3.yAxis * 248, cast)
end

for _, distance in { 0, 225, 355, 925, 1220, 1570, tripLength - 5 } do
	local where = along(distance).Position
	local hit = terrainAt(where)
	assert(hit and hit.Position.Y < where.Y + 0.16 and hit.Position.Y > where.Y - 3.8,
		("Verifique a base do terreno junto à estrada no stud %d."):format(distance))
end

local ambient = Instance.new("Folder")
ambient.Name = "Vegetação e marcos"
local palettes = {
	Color3.fromRGB(103, 96, 70), Color3.fromRGB(126, 113, 76), Color3.fromRGB(95, 103, 70),
	Color3.fromRGB(114, 112, 83),
}
local bark = Color3.fromRGB(89, 74, 64)
local stone = Color3.fromRGB(110, 104, 107)
local rust = Color3.fromRGB(109, 95, 77)
local chalk = Color3.fromRGB(234, 216, 174)
local rng = Random.new(7349)

local function prop(parent, name, frame, size, color, material, round, collision)
	local item = Instance.new("Part")
	item.Name = name
	item.Anchored = true
	item.CanCollide = collision == true
	item.CanQuery = item.CanCollide
	item.CanTouch = false
	item.Size = size
	item.CFrame = frame
	item.Color = color
	item.Material = material
	if round then
		item.Shape = Enum.PartType.Ball
	end
	item.Parent = parent
	return item
end

local function branch(model, base, tip, width, color)
	local d = tip - base
	local pose = CFrame.lookAt((base + tip) / 2, tip)
	prop(model, "Galho", pose, Vector3.new(width, width, d.Magnitude), color, Enum.Material.Wood, false, false)
end

local function plant(hit, dry, kind, zone)
	local point = hit.Position
	local model = Instance.new("Model")
	model.Name = kind
	local size = rng:NextNumber(0.75, 1.38)
	local color = palettes[rng:NextInteger(1, #palettes)]
	if kind == "Ipê ressecado" then
		local base = point - Vector3.yAxis * 0.22
		local crown = base + Vector3.new(rng:NextNumber(-1, 1), 10.2, rng:NextNumber(-1, 1)) * size
		branch(model, base, crown, 1.1 * size, bark)
		for i = 1, 5 do
			local yaw = i * math.pi * 0.76 + rng:NextNumber(-0.26, 0.26)
			local start = base:Lerp(crown, rng:NextNumber(0.58, 0.86))
			local tip = start + Vector3.new(math.cos(yaw) * 4.15, rng:NextNumber(2, 4.1), math.sin(yaw) * 4.15) * size
			branch(model, start, tip, 0.37 * size, bark)
			if not dry and i % 2 == 1 then
				prop(model, "Folhagem", CFrame.new(tip), Vector3.new(5.6, 2.7, 4.9) * size,
					color, Enum.Material.Grass, true, false)
			end
		end
	elseif kind == "Capim seco" then
		for i = 1, 4 do
			local offset = Vector3.new(rng:NextNumber(-0.52, 0.52), 0, rng:NextNumber(-0.52, 0.52))
			local blade = offset + Vector3.new(offset.X * 0.92, rng:NextNumber(1, 2.5) * size, offset.Z * 0.92)
			branch(model, point + offset, point + blade, 0.09 * size, color)
		end
	else
		local shape = Vector3.new(rng:NextNumber(2.5, 5.1), rng:NextNumber(1.2, 2.5), rng:NextNumber(2.4, 4.5)) * size
		local pose = CFrame.new(point + Vector3.yAxis * (shape.Y * 0.21)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0.11)
		prop(model, "Rocha", pose, shape, stone, Enum.Material.Slate, true, true)
	end
	model.WorldPivot = CFrame.new(point)
	model.Parent = zone
end

local groups = {}
for _, name in { "Encostas da cidade", "Vale e povoado", "Subida e viaduto", "Balizadores da estrada" } do
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = ambient
	groups[name] = folder
end
local placed = 0
for _, patch in {
	{ 0, -96, 104, 83, 45, 34, "Encostas da cidade" },
	{ 0, 102, 105, 61, 53, 29, "Encostas da cidade" },
	{ 288, -73, 0, 36, 59, 18, "Encostas da cidade" },
	{ 414, 64, -10, 28, 60, 17, "Encostas da cidade" },
	{ 625, -61, 2, 29, 43, 13, "Vale e povoado" },
	{ 800, 74, 12, 29, 47, 12, "Vale e povoado" },
	{ 1034, -76, 0, 31, 44, 14, "Vale e povoado" },
	{ 1170, 59, 2, 26, 39, 13, "Vale e povoado" },
	{ 1380, -72, 0, 28, 55, 15, "Subida e viaduto" },
	{ 1640, -75, 0, 30, 63, 14, "Subida e viaduto" },
	{ 1830, 81, 0, 28, 58, 14, "Subida e viaduto" },
} do
	local frame = along(patch[1])
	for i = 1, patch[6] do
		local point = frame:PointToWorldSpace(Vector3.new(patch[2] + rng:NextNumber(-patch[4], patch[4]),
			0, patch[3] + rng:NextNumber(-patch[5], patch[5])))
		local _, gap = nearest(point, segments)
		local hit = terrainAt(point)
		if hit and gap > 31 and hit.Normal.Y > 0.70 then
			local p = startFrame:PointToObjectSpace(point)
			if rectangularEdge(p.X, p.Z, -85, 109, -277, 48) > 9 then
				local kind = if i % 5 == 0 then "Ipê ressecado" elseif i % 4 == 0 then "Afloramento" else "Capim seco"
				plant(hit, i % 2 == 0, kind, groups[patch[7]])
				placed += 1
			end
		end
	end
end

for _, distance in { 285, 315, 415, 525, 665, 830, 1010, 1120, 1270, 1390, 1460, 1650, 1730, 1830, 1930 } do
	local frame = along(distance)
	for _, side in { -1, 1 } do
		local hit = terrainAt(frame:PointToWorldSpace(Vector3.new(side * 17.5, 0, 0)))
		if hit and math.abs(hit.Position.Y - frame.Y) < 1.9 then
			local pose = CFrame.lookAlong(hit.Position, frame.LookVector)
			local model = Instance.new("Model")
			model.Name = "Balizador"
			prop(model, "Estaca", pose * CFrame.new(0, 1.12, 0), Vector3.new(0.33, 2.65, 0.31), rust, Enum.Material.Metal)
			prop(model, "Refletor", pose * CFrame.new(0, 2.19, 0), Vector3.new(0.48, 0.36, 0.42), chalk, Enum.Material.SmoothPlastic)
			model.WorldPivot = pose
			model.Parent = groups["Balizadores da estrada"]
		end
	end
end

-- Preserve as peças de paisagem anteriores fora da cena para permitir recuperação.
local storage = game:GetService("ServerStorage")
assert(not storage:FindFirstChild("Chapter01_LegacyLandscape"), "Já existe um arquivo da paisagem anterior.")
local archive = Instance.new("Folder")
archive.Name = "Chapter01_LegacyLandscape"
local function archiveParts(parent, names)
	local folder = Instance.new("Folder")
	folder.Name = parent.Name
	folder.Parent = archive
	for _, part in parent:GetChildren() do
		if part:IsA("BasePart") and names[part.Name] then
			part.Parent = folder
		end
	end
end
archiveParts(landscape, { WorkshopPlain = true, VillagePlain = true, ViaductPlain = true, SlateOutcrop = true })
archiveParts(scene.ViaductAscent, { RockCut = true })
archive.Parent = storage
ambient.Parent = landscape
removeCityVegetation()
status:SetAttribute("DryCity", true)
status:SetAttribute("Ready", true)
return { tilesDone = #tiles, totalTiles = #tiles, ready = true, plantsAndRocks = placed }
