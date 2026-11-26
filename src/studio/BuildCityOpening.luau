-- Rode em Edit após confirmar o EYE pelo MCP.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")

local scene = workspace.TheEyeChapter01
local workshop = scene.Workshop
local oldCity = workshop:FindFirstChild("CityOpening")
if oldCity and oldCity:GetAttribute("WindowOpening") then
	return "O bairro com a casa já está presente."
end
local storage = game:GetService("ServerStorage")
local backupName = "CityOpening_Previous"
assert(not oldCity or not storage:FindFirstChild(backupName), "Já existe uma cópia do quarteirão anterior.")

local first = scene.Route.Waypoints["001"].Position
local second = scene.Route.Waypoints["002"].Position
local direction = Vector3.new(second.X - first.X, 0, second.Z - first.Z).Unit
local street = CFrame.lookAlong(first, direction)
local city = Instance.new("Model")
city.Name = "CityOpening"
city.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

local paving = Color3.fromRGB(112, 107, 100)
local asphalt = Color3.fromRGB(62, 59, 65)
local charcoal = Color3.fromRGB(49, 47, 48)
local cream = Color3.fromRGB(208, 192, 161)
local rust = Color3.fromRGB(129, 78, 60)
local teal = Color3.fromRGB(68, 98, 94)
local amber = Color3.fromRGB(255, 211, 143)
local white = Color3.fromRGB(216, 210, 195)
local glass = Color3.fromRGB(93, 117, 125)
local wood = Color3.fromRGB(104, 77, 57)

local function group(parent, name)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

local function block(parent, name, frame, size, color, material, solid)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = frame
	part.Color = color
	part.Material = material or Enum.Material.Concrete
	part.CanCollide = solid ~= false
	part.CanQuery = solid ~= false
	part.CanTouch = false
	part.Parent = parent
	return part
end

local function sign(parent, name, frame, width, height, copy, boardColor, textColor, face)
	local board = block(parent, name, frame, Vector3.new(width, height, 0.15), boardColor, Enum.Material.Metal, false)
	local surface = Instance.new("SurfaceGui")
	surface.Face = face or Enum.NormalId.Front
	surface.CanvasSize = Vector2.new(600, 600 * height / width)
	surface.LightInfluence = 0.2
	surface.Parent = board
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromScale(0.06, 0.08)
	text.Size = UDim2.fromScale(0.88, 0.84)
	text.Font = Enum.Font.GothamBold
	text.Text = copy
	text.TextColor3 = textColor
	text.TextScaled = true
	text.TextWrapped = true
	text.Parent = surface
end

local function roof(parent, frame, width, depth, eaves, rise, color)
	local pitch = math.atan2(rise, width / 2)
	local slope = math.sqrt((width / 2)^2 + rise^2)
	for _, side in { -1, 1 } do
		local pose = frame * CFrame.new(side * width / 4, eaves + rise / 2, 0)
			* CFrame.Angles(0, 0, -side * pitch)
		block(parent, "Telhado", pose, Vector3.new(slope + 1.4, 0.45, depth + 1.8), color, Enum.Material.Slate)
		for _, endZ in { -depth / 2, depth / 2 } do
			local gable = Instance.new("WedgePart")
			gable.Name = "Oitão"
			gable.Anchored = true
			gable.Size = Vector3.new(0.55, rise, width / 2)
			gable.CFrame = frame * CFrame.new(side * width / 4, eaves + rise / 2, endZ)
				* CFrame.Angles(0, -side * math.pi / 2, 0)
			gable.Material = Enum.Material.WoodPlanks
			gable.Color = cream
			gable.Parent = parent
		end
	end
end

local function window(parent, frame, width, height, glazed)
	local pane = block(parent, "Vidro", frame, Vector3.new(width, height, 0.12), glass, Enum.Material.Glass, false)
	pane.Transparency = if glazed then 0.87 else 0.28
	pane.Reflectance = 0
	for _, side in { -1, 1 } do
		block(parent, "Batente", frame * CFrame.new(side * width / 2, 0, 0),
			Vector3.new(0.22, height + 0.25, 0.32), cream, Enum.Material.Wood, false)
		block(parent, "Peitoril", frame * CFrame.new(0, side * height / 2, 0),
			Vector3.new(width + 0.3, 0.22, 0.5), cream, Enum.Material.Wood, false)
	end
end

local eyeModel = scene.Route:FindFirstChild("ColossalEye")
local seam = eyeModel and eyeModel:FindFirstChild("UpperSeam")
local eye = if seam and seam:IsA("BasePart") then seam.Position else scene.Route.EyeMarker.Position
local home = group(city, "Casa do jogador")
local homePosition = street:PointToWorldSpace(Vector3.new(-32, 0.25, 22))
local house = CFrame.lookAt(homePosition, Vector3.new(eye.X, homePosition.Y, eye.Z))

local function homePart(name, x, y, z, sx, sy, sz, color, material, solid)
	return block(home, name, house * CFrame.new(x, y, z), Vector3.new(sx, sy, sz), color, material, solid)
end

homePart("Assoalho", 0, -0.26, 0, 20, 0.52, 16, wood, Enum.Material.WoodPlanks)
homePart("Varanda", 0, -0.32, -10, 20, 0.55, 4, wood, Enum.Material.WoodPlanks)
homePart("Degrau", 4, -0.53, -12.55, 6, 0.28, 1.3, paving)
for _, x in { -9.7, 9.7 } do
	homePart("Parede lateral", x, 4.6, 0, 0.6, 9.2, 16, cream, Enum.Material.Brick)
	homePart("Pilar da varanda", x * 0.84, 3.7, -11.7, 0.55, 7.5, 0.55, wood, Enum.Material.Wood)
end
homePart("Parede dos fundos", 0, 4.6, 7.7, 20, 9.2, 0.6, cream, Enum.Material.Brick)
homePart("Forro", 0, 9.15, 0, 20, 0.35, 16, cream, Enum.Material.WoodPlanks)
homePart("Cobertura da varanda", 0, 7.5, -10.1, 20.8, 0.45, 4.8, rust, Enum.Material.Slate)
for _, section in {
	{ -8.6, 4.6, 2.8, 9.2 }, { -0.25, 4.6, 2.9, 9.2 }, { 7.95, 4.6, 4.1, 9.2 },
	{ -4.425, 1.15, 5.55, 2.3 }, { -4.425, 7.65, 5.55, 3.1 }, { 3.55, 8.05, 4.7, 2.3 },
} do
	homePart("Alvenaria da fachada", section[1], section[2], -7.7, section[3], section[4], 0.6, cream, Enum.Material.Brick)
end
window(home, house * CFrame.new(-4.425, 4.2, -7.73), 5.44, 3.8, true)
for _, x in { 1.27, 5.83 } do
	homePart("Batente da porta", x, 3.4, -7.75, 0.13, 6.8, 0.75, wood, Enum.Material.Wood)
end
local door = homePart("Porta aberta", 5.45, 3.35, -9.7, 0.24, 6.7, 4, wood, Enum.Material.Wood, false)
door.CFrame *= CFrame.Angles(0, math.rad(12), 0)
roof(home, house, 20, 16, 9.2, 3.9, rust)
homePart("Chaminé", 5.7, 11.5, 3.3, 2.1, 5, 2.2, rust, Enum.Material.Brick)
homePart("Tapete", 3.4, 0.035, -5, 3.8, 0.07, 3.4, teal, Enum.Material.Fabric, false)
homePart("Estrado", -6, 0.7, 3, 4.6, 1.4, 6.7, wood, Enum.Material.WoodPlanks)
homePart("Colchão", -6, 1.49, 3, 4.4, 0.45, 6.4, white, Enum.Material.Fabric)
homePart("Cobertor", -6, 1.76, 1.85, 4.55, 0.15, 3.9, teal, Enum.Material.Fabric, false)
homePart("Travesseiro", -6, 1.81, 5.3, 3.2, 0.25, 1.15, cream, Enum.Material.Fabric, false)
homePart("Armário", 7.7, 3.25, 3.8, 3.2, 6.5, 3.25, wood, Enum.Material.WoodPlanks)
homePart("Banco da varanda", -4, 0.85, -10.6, 4.3, 0.45, 1.45, wood, Enum.Material.Wood)
local lamp = homePart("Luz da varanda", 6.4, 6.15, -8.18, 0.6, 0.75, 0.45, amber, Enum.Material.Neon, false)
local porchLight = Instance.new("PointLight")
porchLight.Color = amber
porchLight.Range = 14
porchLight.Brightness = 0.85
porchLight.Parent = lamp

local function facingStreet(x, z, rotation)
	return street * CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(rotation), 0)
end

local function building(name, frame, width, depth, height, color, business, peaked)
	local model = group(city, name)
	block(model, "Alvenaria", frame * CFrame.new(0, height / 2, depth / 2),
		Vector3.new(width, height, depth), color, Enum.Material.Brick)
	block(model, "Rodapé", frame * CFrame.new(0, 0.62, -0.12), Vector3.new(width, 1.24, 0.24), paving)
	block(model, "Entrada", frame * CFrame.new(0, 2.9, -0.18), Vector3.new(3.2, 5.8, 0.35), wood, Enum.Material.WoodPlanks)
	for _, side in { -1, 1 } do
		window(model, frame * CFrame.new(side * width * 0.28, 4, -0.21), width * 0.24, 2.8, false)
		if height > 12 then
			window(model, frame * CFrame.new(side * width * 0.25, height - 3.3, -0.21), width * 0.19, 2.5, false)
		end
	end
	if business then
		sign(model, "Letreiro", frame * CFrame.new(0, 7.15, -0.37), width * 0.78, 1.65, business, charcoal, cream)
		block(model, "Marquise", frame * CFrame.new(0, 5.92, -1.55) * CFrame.Angles(math.rad(7), 0, 0),
			Vector3.new(width + 0.6, 0.36, 3.5), if color == rust then teal else rust, Enum.Material.Metal)
		block(model, "Vitrine fechada", frame * CFrame.new(width * 0.28, 3.9, -0.34),
			Vector3.new(width * 0.24, 2.8, 0.2), charcoal, Enum.Material.CorrodedMetal)
	end
	if peaked then
		roof(model, frame * CFrame.new(0, 0, depth / 2), width, depth, height, 3.4, if color == rust then charcoal else rust)
	else
		block(model, "Platibanda", frame * CFrame.new(0, height, depth / 2),
			Vector3.new(width + 1.2, 0.78, depth + 1.1), charcoal, Enum.Material.Metal)
	end
end

building("Mercearia", facingStreet(-20, -51, -90), 19, 15, 9.4, rust, "MERCEARIA", false)
building("Sobrado", facingStreet(-24, -77, -83), 18, 17, 15.5, cream, nil, true)
building("Casa verde", facingStreet(26, -29, 83), 17, 15, 8.7, teal, nil, true)
building("Casa de esquina", facingStreet(24, -60, 94), 19, 15, 9.8, cream, nil, true)
building("Farmácia", facingStreet(19, -134, 90), 23, 16, 12.5, teal, "FARMÁCIA", false)
building("Correios", facingStreet(-22, -152, -90), 23, 18, 13.3, cream, "CORREIOS", false)
building("Casa dos fundos", facingStreet(48, -117, 179), 18, 14, 9.7, rust, nil, true)
building("Pensão", facingStreet(52, -141, 24), 21, 18, 15, cream, nil, false)
building("Casa do fim da rua", facingStreet(-31, -188, -102), 19, 18, 9.4, teal, nil, true)

local streets = group(city, "Ruas e calçadas")
local function streetPart(name, x, y, z, sx, sy, sz, color, material, solid)
	return block(streets, name, street * CFrame.new(x, y, z), Vector3.new(sx, sy, sz), color, material, solid)
end

for _, curb in { { -13, -113, 191 }, { 13, -39, 102 }, { 13, -155, 98 } } do
	streetPart("Calçada", curb[1], -0.1, curb[2], 3.5, 0.66, curb[3], paving, Enum.Material.Concrete)
end
streetPart("Rua transversal", 41, -0.27, -98, 62, 0.54, 14, asphalt, Enum.Material.Asphalt)
streetPart("Calçada da rua transversal", 42, -0.09, -108, 58, 0.62, 3.5, paving, Enum.Material.Concrete)
streetPart("Calçada da praça", 42, -0.09, -88.5, 58, 0.62, 3.5, paving, Enum.Material.Concrete)
for x = -8.25, 8.25, 2.75 do
	streetPart("Faixa de pedestres", x, 0.027, -92, 1.28, 0.025, 4.3, white, Enum.Material.SmoothPlastic, false)
end

local footpathStart = house:PointToWorldSpace(Vector3.new(4, -0.34, -13.5))
local footpathEnd = Vector3.new(street:PointToWorldSpace(Vector3.new(-12, 0, 1)).X, footpathStart.Y,
	street:PointToWorldSpace(Vector3.new(-12, 0, 1)).Z)
local footpath = CFrame.lookAt((footpathStart + footpathEnd) / 2, footpathEnd)
block(streets, "Caminho para a oficina", footpath, Vector3.new(5.2, 0.28, (footpathEnd - footpathStart).Magnitude + 0.45),
	paving, Enum.Material.Pavement)
sign(streets, "Placa da oficina", street * CFrame.new(-14.9, 3.5, 6), 6, 1.35, "OFICINA →", teal, cream, Enum.NormalId.Back)
streetPart("Poste da oficina", -14.9, 1.6, 5.8, 0.25, 3.2, 0.25, charcoal, Enum.Material.Metal)
sign(streets, "Aviso da evacuação", street * CFrame.new(-13.9, 4.2, -15), 6.1, 3.3,
	"A CIDADE FOI EVACUADA\n\nQuando o Olho abrir, fique no campo do carro.\nOs registros estão no Posto do Viaduto.", charcoal, amber, Enum.NormalId.Back)
streetPart("Poste do aviso", -13.9, 1.95, -15.2, 0.28, 3.9, 0.28, charcoal, Enum.Material.Metal)
sign(streets, "Placa da rota", street * CFrame.new(15.9, 5.15, -146), 9, 2.1,
	"POSTO DO VIADUTO ↑", teal, cream, Enum.NormalId.Back)
streetPart("Poste da rota", 15.9, 2.5, -146.2, 0.27, 5, 0.27, charcoal, Enum.Material.Metal)
for _, x in { -11.1, 11.1 } do
	streetPart("Poste de evacuação", x, 5.6, -96, 0.28, 11.2, 0.28, charcoal, Enum.Material.Metal)
end
sign(streets, "Faixa da evacuação", street * CFrame.new(0, 10.1, -96), 22.3, 1.8, "EVACUAÇÃO ENCERRADA",
	rust, white, Enum.NormalId.Back)

for _, location in { { -15, -43 }, { 15, -58 }, { -15, -95 }, { 16, -161 }, { -15, -200 } } do
	local x, z = location[1], location[2]
	local arm = if x < 0 then 1 else -1
	streetPart("Poste de iluminação", x, 5, z, 0.35, 10, 0.35, charcoal, Enum.Material.Metal)
	streetPart("Braço da luminária", x + arm, 9.85, z, 2.25, 0.22, 0.24, charcoal, Enum.Material.Metal)
	streetPart("Luminária apagada", x + 2.14 * arm, 9.65, z, 0.75, 0.26, 0.52, paving, Enum.Material.Metal)
end

local plaza = group(city, "Praça da evacuação")
local square = street * CFrame.new(40, 0.02, -79)
block(plaza, "Piso da praça", square * CFrame.new(0, -0.22, 0), Vector3.new(29, 0.55, 16), paving, Enum.Material.Pavement)
for _, x in { -9.5, 9.5 } do
	block(plaza, "Banco", square * CFrame.new(x, 1.02, 4), Vector3.new(5.5, 0.24, 1.75), wood, Enum.Material.WoodPlanks)
	block(plaza, "Encosto", square * CFrame.new(x, 1.92, 4.75), Vector3.new(5.5, 0.95, 0.22), wood, Enum.Material.WoodPlanks)
	for _, leg in { -1.9, 1.9 } do
		block(plaza, "Pé do banco", square * CFrame.new(x + leg, 0.52, 4), Vector3.new(0.24, 0.94, 1.08), charcoal)
	end
end
for _, bag in { { -9, -2.4, 17, rust }, { -5.2, -3.7, -23, teal }, { 5.8, -2.6, 32, wood } } do
	local pose = square * CFrame.new(bag[1], 0.67, bag[2]) * CFrame.Angles(0, math.rad(bag[3]), 0)
	block(plaza, "Mala largada", pose, Vector3.new(1.9, 1.2, 0.74), bag[4], Enum.Material.Fabric)
	block(plaza, "Alça da mala", pose * CFrame.new(0, 0.66, 0), Vector3.new(0.53, 0.2, 0.2), charcoal)
end
sign(plaza, "Ponto de embarque", square * CFrame.new(1, 3.9, 5), 7.2, 1.52,
	"EVACUAÇÃO · PONTO DE EMBARQUE", teal, cream, Enum.NormalId.Back)
block(plaza, "Poste do aviso", square * CFrame.new(1, 1.75, 5.17), Vector3.new(0.26, 3.5, 0.26), charcoal)

local stalk = square * CFrame.new(9.4, 0, -4.4)
block(plaza, "Canteiro", stalk * CFrame.new(0, 0.42, 0), Vector3.new(5.1, 0.74, 4.8), rust, Enum.Material.Brick)
block(plaza, "Tronco", stalk * CFrame.new(0, 4.9, 0), Vector3.new(0.74, 8.4, 0.74), wood, Enum.Material.Wood)
for _, limb in { { -1, 6.4, -28 }, { 1.05, 7.3, 31 }, { -0.8, 8.55, -31 } } do
	block(plaza, "Galho seco", stalk * CFrame.new(limb[1], limb[2], 0)
		* CFrame.Angles(0, 0, math.rad(limb[3])), Vector3.new(0.27, 3.55, 0.27), wood, Enum.Material.Wood)
end

local spawn = scene.WorkshopSpawn
local eyeStart = house:PointToWorldSpace(Vector3.new(-4.425, 4.24, -3.88))
local eyeEnd = house:PointToWorldSpace(Vector3.new(-4.425, 4.38, -5.55))
city:SetAttribute("WindowStart", CFrame.lookAt(eyeStart, eye - Vector3.yAxis * 100))
city:SetAttribute("WindowEnd", CFrame.lookAt(eyeEnd, eye))
city:SetAttribute("PreviousSpawn", spawn.CFrame)
city:SetAttribute("WindowOpening", true)
if oldCity then
	oldCity.Name = backupName
	oldCity.Parent = storage
end
spawn.CFrame = house * CFrame.new(-4.425, 0.3, -2.65)
city.Parent = workshop

return "Bairro montado e nascimento movido para dentro da casa."
