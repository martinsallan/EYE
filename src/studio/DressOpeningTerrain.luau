-- Rode em Edit com o terreno do capítulo e a cidade ampliada.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")

local scene = workspace.TheEyeChapter01
local landscape = scene.Landscape
assert(landscape.TerrainAuthoring:GetAttribute("Ready"), "Monte o terreno do capítulo primeiro.")

local route = scene.Route
local origin = route.Waypoints["001"].Position
local direction = route.Waypoints["002"].Position - origin
local frame = CFrame.lookAlong(origin, (direction * Vector3.new(1, 0, 1)).Unit)
local terrainOnly = RaycastParams.new()
terrainOnly.FilterType = Enum.RaycastFilterType.Include
terrainOnly.FilterDescendantsInstances = { workspace.Terrain }

local dressing = Instance.new("Folder")
dressing.Name = "Afloramentos da cidade"
local stone = {
	Color3.fromRGB(87, 84, 83), Color3.fromRGB(98, 93, 89), Color3.fromRGB(109, 101, 93),
	Color3.fromRGB(97, 91, 86), Color3.fromRGB(107, 102, 97),
}
local earth = Color3.fromRGB(122, 102, 81)
local rng = Random.new(498211)

local function ground(x, z)
	local here = frame:PointToWorldSpace(Vector3.new(x, 190, z))
	return workspace:Raycast(here, -Vector3.yAxis * 225, terrainOnly)
end

local function geometry(class, parent, name, size, pose, color, material, solid)
	local part = Instance.new(class)
	part.Name = name
	part.Anchored = true
	part.CanCollide = solid == true
	part.CanQuery = part.CanCollide
	part.CanTouch = false
	part.Size = size
	part.CFrame = pose
	part.Color = color
	part.Material = material
	part.Parent = parent
	return part
end

-- Divida cada face irregular em dois triângulos retângulos para salvar a cena com peças nativas.
local function face(parent, a, b, c, color, material)
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then
		a, c = c, a
	elseif ac:Dot(ac) > bc:Dot(bc) then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local normal = ac:Cross(ab)
	if normal.Magnitude < 0.035 then
		return
	end
	local right, back = normal.Unit, bc.Unit
	local up = back:Cross(right)
	local height = math.abs(ab:Dot(up))
	for _, half in { { b, ab, right, back }, { c, ac, -right, -back } } do
		local length = math.abs(half[2]:Dot(back))
		if length > 0.06 and height > 0.06 then
			geometry("WedgePart", parent, "Face de rocha", Vector3.new(0.065, height, length),
				CFrame.fromMatrix((a + half[1]) / 2, half[3], up, half[4]), color, material, true)
		end
	end
end

local function tint(color, amount)
	return color:Lerp(if amount >= 0 then Color3.new(1, 1, 1) else Color3.new(), math.abs(amount))
end

local function group(name, parent)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

-- Uma seção transversal com dois ressaltos acompanha a encosta e termina dentro do terreno.
local function outcrop(parent, x, z, length, depth, height, yaw)
	local pose = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local profile = {
		{ -0.55, -0.45 }, { -0.37, 0.5 }, { -0.21, 0.29 }, { -0.1, 0.9 },
		{ 0.16, 0.56 }, { 0.55, -0.6 },
	}
	local columns = {}
	local span = math.ceil(length / 7.5)
	for i = 0, span do
		local t = i / span
		local fade = math.clamp(math.min(t, 1 - t) * 4, 0, 1)
		local sweep = math.noise(t * 2, x) * depth * 0.42
		local column = {}
		for row, strip in profile do
			local p = pose:PointToWorldSpace(Vector3.new((t - 0.5) * length + rng:NextNumber(-1.2, 1.2), 0,
				sweep + strip[1] * depth * (0.34 + fade * 0.66) + rng:NextNumber(-0.6, 0.6)))
			local hit = assert(ground(p.X, p.Z), "Afloramento fora do terreno.")
			local seam = math.noise(i * 0.42, row * 1.25, z) * 0.58
			local exposure = height * (strip[2] + seam) * fade - (1 - fade) * 0.95
			column[row] = hit.Position + Vector3.yAxis * exposure
		end
		columns[i + 1] = column
	end
	for i = 1, span do
		local a, b = columns[i], columns[i + 1]
		for row = 1, #profile - 1 do
			local material = if row == 1 or row == 4 then Enum.Material.Rock else Enum.Material.Sandstone
			local color = tint(stone[row], rng:NextNumber(-0.085, 0.035))
			face(parent, a[row], b[row], b[row + 1], color, material)
			face(parent, a[row], b[row + 1], a[row + 1], color, material)
		end
	end
end

local function scree(parent, x, z, width, depth, count)
	for _ = 1, count do
		local angle = rng:NextNumber(0, 2 * math.pi)
		local radius = math.sqrt(rng:NextNumber())
		local hit = ground(x + math.cos(angle) * radius * width, z + math.sin(angle) * radius * depth)
		if hit and hit.Normal.Y > 0.65 then
			local size = rng:NextNumber(0.46, 2.6)
			local base = CFrame.new(hit.Position) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), rng:NextNumber(-0.18, 0.18))
			geometry("CornerWedgePart", parent, "Lascas e cascalho", Vector3.new(size, size * 0.41, size * 0.74),
				base * CFrame.new(0, size * 0.075, 0), tint(earth, rng:NextNumber(-0.16, 0.23)), Enum.Material.Sandstone)
		end
	end
end

-- Muretas de pedra seca fecham a transição dos lotes planos para a encosta.
local function retainingWall(parent, x, z, length, yaw)
	local pose = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local count = math.ceil(length / 4.3)
	local span = length / count
	for i = 1, count do
		local t = (i - 0.5) / count
		local point = pose:PointToWorldSpace(Vector3.new((t - 0.5) * length, 0, math.sin(t * math.pi) * -0.8))
		local hit = assert(ground(point.X, point.Z), "Mureta fora do terreno.")
		local base = CFrame.new(hit.Position) * pose.Rotation
		local height = 1.45 + math.sin(t * math.pi) * 0.8
		geometry("Part", parent, "Núcleo da mureta", Vector3.new(span + 0.1, height, 1.1),
			base * CFrame.new(0, height / 2 - 0.28, 0.07), stone[1], Enum.Material.Rock, true)
		for row = 1, 3 do
			local hue = tint(stone[2], rng:NextNumber(-0.14, 0.12))
			local width = span * rng:NextNumber(0.87, 0.96)
			local offset = rng:NextNumber(-0.15, 0.15)
			geometry("Part", parent, "Pedra aparelhada", Vector3.new(width, height / 3 - 0.045, 1.26),
				base * CFrame.new(offset, (row - 0.5) * height / 3 - 0.28, -0.015)
					* CFrame.Angles(0, rng:NextNumber(-0.04, 0.04), 0), hue, Enum.Material.Slate)
		end
	end
end

for _, sector in {
	{ "Encosta atrás da oficina", {
		{ -44, 66, 66, 16, 4.1, 0.14 }, { 15, 72, 81, 16, 3.6, -0.13 },
		{ 58, 82, 56, 18, 4.7, -0.12 },
	}, { 19, 56, 63, 11, 43 } },
	{ "Ombro da praça", {
		{ 116, -110, 37, 12, 2.35, 1.42 }, { 127, -84, 39, 14, 3.1, 1.21 },
	}, { 112, -98, 7, 34, 38 } },
	{ "Corte na saída da avenida", {
		{ -100, -236, 63, 15, 3.25, -1.45 }, { -115, -276, 61, 17, 4.5, -1.32 },
		{ -105, -322, 60, 17, 3.7, -1.24 },
	}, { -92, -269, 10, 38, 46 } },
} do
	local zone = group(sector[1], dressing)
	for _, bank in sector[2] do
		outcrop(zone, table.unpack(bank))
	end
	scree(zone, table.unpack(sector[3]))
	task.wait()
end

local walls = group("Muretas dos lotes", dressing)
retainingWall(walls, -17, 48, 52, 0.025)
retainingWall(walls, 105, -107, 32, math.rad(89))

local prior = landscape:FindFirstChild(dressing.Name)
if prior then
	prior:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = dressing.Name
folder.Parent = landscape
for _, zone in dressing:GetChildren() do
	zone.Parent = folder
	task.wait()
end
dressing:Destroy()
return #folder:GetDescendants()
