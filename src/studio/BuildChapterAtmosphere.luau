-- Rode em Edit depois de BuildChapterTerrain.luau.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")

local scene = workspace.TheEyeChapter01
local landscape = scene.Landscape
local terrainState = landscape:FindFirstChild("TerrainAuthoring")
assert(terrainState and terrainState:GetAttribute("Ready"), "Monte primeiro o terreno do capítulo.")
local CollectionService = game:GetService("CollectionService")
local function markWindZone(zone, intensity)
	zone:SetAttribute("WindIntensity", intensity)
	CollectionService:AddTag(zone, "ChapterWindZone")
end

local existing = landscape:FindFirstChild("Atmosfera do capítulo")
if existing then
	local count = 0
	for _, zone in existing["Vento e poeira"]:GetChildren() do
		if zone:IsA("BasePart") then
			local roundStreak = zone:FindFirstChild("Fios de poeira")
			local intensity = if roundStreak and roundStreak:IsA("ParticleEmitter") then roundStreak.Rate / 2.6
				else zone:GetAttribute("WindIntensity") or 1
			markWindZone(zone, intensity)
			for _, name in { "Fios de poeira", "Poeira suspensa" } do
				local emitter = zone:FindFirstChild(name)
				if emitter and emitter:IsA("ParticleEmitter") then
					emitter.Enabled = false
					emitter:Clear()
				end
			end
			count += 1
		end
	end
	return { windZones = count, lightingPreserved = true }
end

local Lighting = game:GetService("Lighting")
local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
local gradeName = "Chapter01_ColdDusk"
assert(not Lighting:FindFirstChild(gradeName), "Já existe uma correção de cor com esse nome.")

local environment = Instance.new("Folder")
environment.Name = "Atmosfera do capítulo"
local previous = Instance.new("Configuration")
previous.Name = "Configuração anterior"
previous.Parent = environment
for _, name in { "ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "ExposureCompensation" } do
	previous:SetAttribute(name, Lighting[name])
end
previous:SetAttribute("GlobalWind", workspace.GlobalWind)
previous:SetAttribute("HadAtmosphere", atmosphere ~= nil)
if atmosphere then
	for _, name in { "Color", "Decay", "Density", "Offset", "Haze", "Glare" } do
		previous:SetAttribute(name, atmosphere[name])
	end
end

local windZones = Instance.new("Folder")
windZones.Name = "Vento e poeira"
windZones.Parent = environment
local route = scene.Route
local nodes = route.Waypoints:GetChildren()
table.sort(nodes, function(a, b)
	return a.Name < b.Name
end)
table.insert(nodes, route.Arrival)

local function horizontal(v)
	return Vector3.new(v.X, 0, v.Z)
end

local start = CFrame.lookAt(nodes[1].Position, nodes[2].Position)
local windDirection = horizontal(start:VectorToWorldSpace(Vector3.new(1, 0, -0.32))).Unit
local terrainRay = RaycastParams.new()
terrainRay.FilterType = Enum.RaycastFilterType.Include
terrainRay.FilterDescendantsInstances = { workspace.Terrain, scene.Road }
terrainRay.RespectCanCollide = true

local function groundAt(position)
	local hit = workspace:Raycast(position + Vector3.yAxis * 25, -Vector3.yAxis * 56, terrainRay)
	return if hit then hit.Position else nil
end

local count = 0
local function windAt(position, height, width, intensity)
	local ground = groundAt(position)
	if not ground or math.abs(ground.Y - position.Y) > 8 then
		return
	end
	count += 1
	local gust = Instance.new("Part")
	gust.Name = ("Rajada %02d"):format(count)
	gust.Anchored = true
	gust.CanCollide = false
	gust.CanQuery = false
	gust.CanTouch = false
	gust.CastShadow = false
	gust.Transparency = 1
	gust.Size = Vector3.new(width, 1.65, 11)
	gust.CFrame = CFrame.lookAlong(ground + Vector3.yAxis * height, windDirection)
	markWindZone(gust, intensity)
	gust.Parent = windZones
end

-- Rajadas mais próximas nas ruas iniciais, com concentrações nas curvas e nas paradas.
local checkpoints = {
	{ 17, 2.1, 26, 1.18 }, { 47, 3.4, 31, 1.25 }, { 88, 2.4, 31, 1.15 },
	{ 139, 3.1, 33, 1.2 }, { 184, 2.3, 32, 1.12 }, { 238, 3.3, 36, 1.22 },
	{ 309, 2.2, 37, 1.36 }, { 363, 2.4, 33, 0.92 }, { 454, 2.7, 34, 1.05 },
	{ 535, 3.0, 34, 0.95 }, { 615, 2.1, 36, 1.1 }, { 703, 2.8, 34, 0.94 },
	{ 790, 2.5, 36, 0.9 }, { 875, 3.1, 29, 0.86 }, { 955, 2.5, 30, 0.86 },
	{ 1035, 2.2, 34, 0.95 }, { 1135, 3.1, 35, 1.05 }, { 1220, 2.9, 35, 1.2 },
	{ 1315, 3.3, 33, 1.18 }, { 1405, 3.9, 34, 1.18 }, { 1485, 3.4, 34, 1.23 },
	{ 1580, 3.1, 31, 1.08 }, { 1650, 3.75, 33, 1.25 }, { 1745, 3.6, 34, 1.25 },
	{ 1840, 3.85, 36, 1.36 }, { 1920, 3.7, 35, 1.35 }, { 1980, 3.2, 34, 1.25 },
}
local distance, nextCheckpoint = 0, 1
for i = 2, #nodes do
	local from, to = nodes[i - 1].Position, nodes[i].Position
	local span = (to - from).Magnitude
	while checkpoints[nextCheckpoint] and checkpoints[nextCheckpoint][1] <= distance + span do
		local entry = checkpoints[nextCheckpoint]
		local point = from:Lerp(to, (entry[1] - distance) / span)
		windAt(point - windDirection * 12, entry[2], entry[3], entry[4])
		nextCheckpoint += 1
	end
	distance += span
end
windAt(start:PointToWorldSpace(Vector3.new(-66, 0, 40)), 3.25, 24, 1.18)

local lanterns = Instance.new("Folder")
lanterns.Name = "Luzes de serviço"
lanterns.Parent = environment
local function lightEntrance(building, power, range)
	local roof = building and building:FindFirstChild("Roof")
	if not roof or not roof:IsA("BasePart") then
		return
	end
	local lamp = Instance.new("Part")
	lamp.Name = building.Name
	lamp.Anchored = true
	lamp.CanCollide = false
	lamp.CanQuery = false
	lamp.CanTouch = false
	lamp.CastShadow = false
	lamp.Material = Enum.Material.Neon
	lamp.Color = Color3.fromRGB(231, 180, 108)
	lamp.Size = Vector3.new(1.5, 0.22, 0.56)
	lamp.CFrame = roof.CFrame * CFrame.new(0, -roof.Size.Y / 2 - 0.18, roof.Size.Z / 2 - 1.25)
	local light = Instance.new("PointLight")
	light.Name = "Luz âmbar"
	light.Color = lamp.Color
	light.Brightness = power
	light.Range = range
	light.Parent = lamp
	lamp.Parent = lanterns
end
if not scene.Workshop.Garage:FindFirstChild("Acabamento da oficina") then
	lightEntrance(scene.Workshop.Garage, 1.7, 25)
end
lightEntrance(scene.Workshop.FirstFuelBay, 1.45, 20)
lightEntrance(scene.PetrifiedVillage.Store, 1.08, 17)
lightEntrance(scene.ViaductAscent.ArrivalStation, 1.8, 23)

assert(count >= 22, "A rota precisa de emissores bem apoiados do início até o viaduto.")
Lighting.ClockTime = 17.68
Lighting.Brightness = 1.72
Lighting.ExposureCompensation = -0.085
Lighting.Ambient = Color3.fromRGB(83, 82, 97)
Lighting.OutdoorAmbient = Color3.fromRGB(117, 122, 143)
if not atmosphere then
	atmosphere = Instance.new("Atmosphere")
	atmosphere.Parent = Lighting
end
atmosphere.Density = 0.205
atmosphere.Offset = 0.20
atmosphere.Haze = 0.64
atmosphere.Glare = 0
atmosphere.Color = Color3.fromRGB(176, 183, 199)
atmosphere.Decay = Color3.fromRGB(79, 84, 109)

local grade = Instance.new("ColorCorrectionEffect")
grade.Name = gradeName
grade.Contrast = 0.08
grade.Saturation = -0.22
grade.Brightness = -0.025
grade.TintColor = Color3.fromRGB(224, 233, 251)
grade.Parent = Lighting
workspace.GlobalWind = windDirection * 21 + Vector3.yAxis * 0.45
environment.Parent = landscape

return { windZones = count, practicalLights = #lanterns:GetChildren() }
