-- Rode em Edit depois da escala, do terreno e da atmosfera da cidade.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")

local scene = workspace.TheEyeChapter01
local garage = scene.Workshop.Garage
local city = scene.Workshop.CityOpening
local streets = city["Ruas e calçadas"]
assert(city:GetAttribute("OpeningCityScale") == 1.3 and garage:FindFirstChild("Bancada de Nina"),
	"Monte e amplie os interiores da cidade antes de detalhar a oficina.")

local roof = garage.Roof
local originalRoof = garage:GetAttribute("OriginalRoofFrame") or roof.CFrame
local originalSize = garage:GetAttribute("OriginalRoofSize") or roof.Size
local frame = originalRoof * CFrame.new(0, -16.9, 0)
local concrete = Color3.fromRGB(124, 119, 111)
local brick = Color3.fromRGB(113, 75, 62)
local enamel = Color3.fromRGB(59, 94, 87)
local iron = Color3.fromRGB(46, 52, 53)
local zinc = Color3.fromRGB(94, 108, 109)
local pale = Color3.fromRGB(221, 210, 180)
local amber = Color3.fromRGB(255, 198, 122)
local cream = Color3.fromRGB(255, 231, 178)

local function model(name, parent)
	local group = Instance.new("Model")
	group.Name = name
	group.Parent = parent
	return group
end

local function piece(parent, name, pose, size, color, material, solid)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = pose
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = solid == true
	part.CanQuery = part.CanCollide
	part.CanTouch = false
	part.Parent = parent
	return part
end

local function partAt(parent, name, x, y, z, w, h, d, color, material, solid)
	return piece(parent, name, frame * CFrame.new(x, y, z), Vector3.new(w, h, d), color, material, solid)
end

local function downlight(parent, name, pose, size, color, range, brightness, angle, shadows)
	local lens = piece(parent, name, pose, size, color, Enum.Material.Neon)
	lens.CastShadow = false
	local light = Instance.new("SpotLight")
	light.Name = "Luz"
	light.Face = Enum.NormalId.Bottom
	light.Color = color
	light.Range = range
	light.Brightness = brightness
	light.Angle = angle
	light.Shadows = shadows
	light.Parent = lens
	return lens
end

-- Procure a cabeça mais próxima de cada poste mesmo em modelos que agrupam várias luminárias.
local poles, heads, signposts = {}, {}, {}
for _, part in streets:GetDescendants() do
	if not part:IsA("BasePart") then
		continue
	end
	if part.Name == "Poste de iluminação" then
		table.insert(poles, part)
	elseif part.Name == "Luminária apagada" or part.Name == "Carcaça da luminária" then
		table.insert(heads, part)
	elseif part.Name == "Poste de evacuação" or part.Name == "Poste da rota"
		or part.Name == "Poste da oficina" or part.Name == "Poste do aviso" then
		table.insert(signposts, part)
	end
end
assert(#poles > 0 and #poles == #heads, "As luminárias urbanas precisam de um poste e uma carcaça cada.")

local matches, used = {}, {}
for _, pole in poles do
	local nearest, distance = nil, 4
	for _, head in heads do
		local offset = (head.Position - pole.Position) * Vector3.new(1, 0, 1)
		if offset.Magnitude < distance then
			nearest, distance = head, offset.Magnitude
		end
	end
	assert(nearest and not used[nearest], "Confira a posição das carcaças dos postes.")
	matches[pole], used[nearest] = nearest, true
end

local decoration = model("Acabamento da oficina")
local structure = model("Estrutura e cobertura", decoration)
local facade = model("Fachada e acessos", decoration)
local equipment = model("Equipamento e elétrica", decoration)

local slope = math.rad(11)
local roofWidth, roofDepth = originalSize.X + 1.7, originalSize.Z + 3.2
local roofCenter = 20.05
local function roofY(z)
	return roofCenter + math.tan(slope) * z
end
local tilted = frame * CFrame.new(0, roofCenter, 0) * CFrame.Angles(-slope, 0, 0)
local roofLength = roofDepth / math.cos(slope)
for x = -20, 20, 1.25 do
	piece(structure, "Nervura da chapa", tilted * CFrame.new(x, 0.39, 0), Vector3.new(0.115, 0.12, roofLength - 0.16),
		zinc, Enum.Material.Metal)
end
for _, side in { -1, 1 } do
	piece(structure, "Arremate lateral", tilted * CFrame.new(side * (roofWidth / 2 - 0.15), 0, 0),
		Vector3.new(0.3, 0.81, roofLength), iron, Enum.Material.Metal)
	for z = -12, 12, 1 do
		local height = roofY(z) - 17
		partAt(structure, "Fechamento metálico", side * 18.17, 16.91 + height / 2, z, 0.36, height, 1,
			if z % 2 == 0 then zinc else iron, Enum.Material.Metal)
	end
	partAt(structure, "Rodapé lateral", side * 19.11, 1.21, -0.45, 0.32, 2.42, 25.08, concrete, Enum.Material.Concrete, true)
	partAt(structure, "Alvenaria do embasamento", side * 19.14, 3.19, -0.45, 0.26, 1.54, 25.08, brick, Enum.Material.Brick)
	partAt(structure, "Pingadeira lateral", side * 19.19, 4.02, -0.45, 0.44, 0.14, 25.08, zinc, Enum.Material.Metal)
	for _, z in { -11.8, 0, 11.35 } do
		partAt(structure, "Pilar externo", side * 19.13, 8.62, z, 0.56, 17.24, 0.73, iron, Enum.Material.Metal, true)
	end
end
partAt(structure, "Fechamento traseiro", 0, 17.36, -12.95, 36.9, 0.91, 0.5, zinc, Enum.Material.Metal)
for _, z in { -10, -2, 5, 12.6 } do
	partAt(structure, "Viga transversal", 0, roofY(z) - 0.8, z, 37.1, 0.92, 0.52, iron, Enum.Material.Metal)
end
partAt(structure, "Calha frontal", 0, roofY(15.15) - 0.26, 15.35, roofWidth, 0.47, 0.64, iron, Enum.Material.Metal)
partAt(structure, "Descida da calha", -18.9, 11.34, 14.95, 0.3, 22.68, 0.31, zinc, Enum.Material.Metal)

partAt(facade, "Verga da fachada", 0, 15.33, 12.23, 37.7, 2, 1.2, enamel, Enum.Material.Metal, true)
partAt(facade, "Bandeira de vidro", 0, 19.25, 12.48, 36.9, 5.65, 0.38, Color3.fromRGB(62, 78, 76), Enum.Material.Glass)
for x = -18, 18, 3 do
	partAt(facade, "Montante da bandeira", x, 19.25, 12.73, 0.22, 5.66, 0.2, iron, Enum.Material.Metal)
end
for _, y in { 16.425, 22.075 } do
	partAt(facade, "Travessa da bandeira", 0, y, 12.73, 37.35, 0.24, 0.24, iron, Enum.Material.Metal)
end
for _, x in { -17.9, -13.45, 10.35, 17.9 } do
	partAt(facade, "Coluna de aço", x, 7.2, 12.21, 0.75, 14.4, 0.98, enamel, Enum.Material.Metal, true)
	partAt(facade, "Sapata de concreto", x, 0.49, 12.21, 1.12, 0.98, 1.36, concrete, Enum.Material.Concrete, true)
end
partAt(facade, "Peitoril de tijolos", -15.68, 2.12, 12.23, 3.68, 4.24, 0.84, brick, Enum.Material.Brick, true)
partAt(facade, "Vidro do balcão", -15.68, 7.05, 12.24, 3.65, 5.58, 0.27, zinc, Enum.Material.Glass, true)
for _, y in { 4.34, 7.1, 9.88 } do
	partAt(facade, "Grade do balcão", -15.68, y, 12.44, 3.76, 0.16, 0.21, iron, Enum.Material.Metal)
end
partAt(facade, "Portinhola suspensa", 14.12, 11.3, 12.2, 6.8, 6.18, 0.46, enamel, Enum.Material.Metal, true)

local board = partAt(facade, "Letreiro da oficina", 0, 17.7, 13.06, 24.4, 3.25, 0.36, enamel, Enum.Material.Metal)
local surface = Instance.new("SurfaceGui")
surface.Face = Enum.NormalId.Back
surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
surface.PixelsPerStud = 40
surface.LightInfluence = 0.15
surface.Parent = board
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(0.94, 0.82)
label.Position = UDim2.fromScale(0.03, 0.09)
label.BackgroundTransparency = 1
label.Font = Enum.Font.GothamBold
label.TextColor3 = pale
label.TextScaled = true
label.Text = "OFICINA DA NINA"
label.Parent = surface

for _, x in { -10.5, 8 } do
	partAt(facade, "Guia pintada da baia", x, 0.01, 8, 0.22, 0.055, 19, Color3.fromRGB(178, 139, 72), Enum.Material.Concrete)
end
for _, x in { -6.5, 6.5 } do
	partAt(equipment, "Calha de oficina", x, 12.05, 0, 5.6, 0.28, 0.8, iron, Enum.Material.Metal)
	downlight(equipment, "Tubo de oficina", frame * CFrame.new(x, 11.86, 0), Vector3.new(5.28, 0.12, 0.44),
		cream, 23, 2.15, 115, false)
end
for _, x in { -8.5, 13.8 } do
	downlight(equipment, "Luz da marquise", frame * CFrame.new(x, 14.3, 12.98), Vector3.new(2.8, 0.17, 0.52),
		amber, 24, 2.65, 110, false)
end
downlight(equipment, "Luz da bancada de Nina", frame * CFrame.new(12.55, 7.1, -8.6), Vector3.new(5.4, 0.16, 0.48),
		cream, 12, 1.6, 105, false)

local shelving = model("Estante de peças", equipment)
for _, x in { -16.6, -7.4 } do
	partAt(shelving, "Montante da estante", x, 4.05, -10.41, 0.25, 8.1, 1.95, enamel, Enum.Material.Metal, true)
end
for _, y in { 0.55, 3, 5.42, 7.72 } do
	partAt(shelving, "Prateleira", -12, y, -10.41, 9, 0.23, 2.03, iron, Enum.Material.DiamondPlate, true)
end
for _, stock in {
	{ -13.9, 1.29, 3.4, brick }, { -9.5, 1.29, 2.1, zinc }, { -14.1, 3.74, 2.75, enamel },
	{ -10.6, 3.74, 2.25, brick }, { -12.1, 6.16, 4.25, concrete }, { -10.3, 8.45, 2.2, enamel },
} do
	partAt(shelving, "Caixa de peças", stock[1], stock[2], -10.52, stock[3], 1.25, 1.42, stock[4], Enum.Material.Metal)
	partAt(shelving, "Puxador da caixa", stock[1], stock[2] + 0.04, -9.76, 0.72, 0.115, 0.1, iron, Enum.Material.Metal)
end

local toolWall = model("Painel de ferramentas", equipment)
partAt(toolWall, "Chapa perfurada", 12.5, 5.22, -11.87, 7.68, 3.17, 0.24, iron, Enum.Material.DiamondPlate)
for _, x in { 9.55, 10.4, 11.48, 12.55, 13.76, 15.05 } do
	local length = 0.75 + (x % 1) * 0.85
	partAt(toolWall, "Ferramenta pendurada", x, 5.28, -11.67, 0.15, length, 0.13, zinc, Enum.Material.Metal)
	partAt(toolWall, "Cabo de ferramenta", x, 5.28 - length / 2, -11.62, 0.23, 0.43, 0.19, brick, Enum.Material.Metal)
end
partAt(equipment, "Quadro elétrico", 17.14, 5.05, 7.75, 0.7, 2.4, 2.04, enamel, Enum.Material.Metal, true)
partAt(equipment, "Conduíte do quadro", 17.32, 9.87, 7.75, 0.16, 7.3, 0.16, zinc, Enum.Material.Metal)

garage:SetAttribute("OriginalRoofFrame", originalRoof)
garage:SetAttribute("OriginalRoofSize", originalSize)
roof.CFrame = tilted
roof.Size = Vector3.new(roofWidth, 0.7, roofLength)
roof.Material = Enum.Material.Metal
roof.Color = zinc:Lerp(iron, 0.52)
local previous = garage:FindFirstChild(decoration.Name)
if previous then
	previous:Destroy()
end
decoration.Parent = garage

local function replaceLight(parent, name, pose, size, range, brightness, angle, shadows)
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	downlight(parent, name, pose, size, amber, range, brightness, angle, shadows)
end

for _, head in matches do
	head.Name = "Carcaça da luminária"
	local lensPose = head.CFrame * CFrame.new(0, -head.Size.Y / 2 - 0.068, 0)
	replaceLight(head, "Difusor âmbar", lensPose, Vector3.new(head.Size.X * 0.89, 0.13, head.Size.Z * 0.86),
		27, 3.2, 110, true)
end
for _, pole in signposts do
	local pose = pole.CFrame * CFrame.new(0, pole.Size.Y / 2 + 0.18, 0)
	replaceLight(pole, "Balizador de sinalização", pose, Vector3.new(0.48, 0.32, 0.48), 12, 1.15, 98, false)
end

local atmosphere = scene.Landscape:FindFirstChild("Atmosfera do capítulo")
local serviceLights = atmosphere and atmosphere:FindFirstChild("Luzes de serviço")
local oldGarageLight = serviceLights and serviceLights:FindFirstChild("Garage")
if oldGarageLight then
	oldGarageLight:Destroy()
end

return { streetlights = #poles, signposts = #signposts, workshop = #decoration:GetDescendants() }
