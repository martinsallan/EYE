-- Rode em Edit depois de BuildChapterTerrain.luau.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")

local scene = workspace.TheEyeChapter01
local landscape = scene.Landscape
local terrainState = landscape:FindFirstChild("TerrainAuthoring")
assert(terrainState and terrainState:GetAttribute("Ready"), "Monte primeiro o terreno do capítulo.")
local existing = landscape:FindFirstChild("Atmosfera do capítulo")
if existing then
	local legacy = existing:FindFirstChild("Vento e poeira")
	if not legacy then
		return { archivedWindZones = 0 }
	end
	local storage = game:GetService("ServerStorage")
	local archiveName = "Chapter01_LegacyWindZones"
	assert(not storage:FindFirstChild(archiveName), "Já existe um arquivo das zonas de vento.")
	legacy.Name = archiveName
	legacy.Parent = storage
	return { archivedWindZones = #legacy:GetChildren() }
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

local route = scene.Route
local nodes = route.Waypoints:GetChildren()
table.sort(nodes, function(a, b)
	return a.Name < b.Name
end)

local start = CFrame.lookAt(nodes[1].Position, nodes[2].Position)
local windDirection = (start:VectorToWorldSpace(Vector3.new(1, 0, -0.32)) * Vector3.new(1, 0, 1)).Unit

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

return { practicalLights = #lanterns:GetChildren() }
