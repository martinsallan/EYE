-- Rode em Edit após confirmar o EYE pelo MCP.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")

local scene = workspace.TheEyeChapter01
local workshop = scene.Workshop
if workshop:FindFirstChild("CityOpening") then
	return "CityOpening já está presente."
end

local first = scene.Route.Waypoints["001"].Position
local second = scene.Route.Waypoints["002"].Position
local direction = Vector3.new(second.X - first.X, 0, second.Z - first.Z).Unit
local street = CFrame.lookAlong(first, direction)
local city = Instance.new("Model")
city.Name = "CityOpening"
city.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

local concrete = Color3.fromRGB(105, 100, 97)
local shopfront = Color3.fromRGB(67, 74, 78)
local trim = Color3.fromRGB(44, 48, 52)
local amber = Color3.fromRGB(255, 208, 134)

local function part(parent, name, size, frame, color, material)
	local block = Instance.new("Part")
	block.Name = name
	block.Size = size
	block.CFrame = frame
	block.Color = color
	block.Material = material or Enum.Material.Concrete
	block.Anchored = true
	block.Parent = parent
	return block
end

local function sign(parent, name, size, frame, copy, textColor)
	local board = part(parent, name, size, frame, trim, Enum.Material.Metal)
	board.CanCollide = false
	board.CanQuery = false
	board.CanTouch = false
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Back
	surface.CanvasSize = Vector2.new(640, 640 * size.Y / size.X)
	surface.LightInfluence = 0.2
	surface.Parent = board
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromScale(0.05, 0.08)
	text.Size = UDim2.fromScale(0.9, 0.84)
	text.Font = Enum.Font.GothamBold
	text.Text = copy
	text.TextColor3 = textColor
	text.TextScaled = true
	text.TextWrapped = true
	text.Parent = surface
end

for _, lot in {
	{ "Mercado", -33, -32, 22, 12, concrete },
	{ "Farmácia", 32, -37, 18, 10, Color3.fromRGB(95, 112, 104) },
	{ "Correios", -35, -68, 26, 16, Color3.fromRGB(117, 109, 97) },
	{ "Rodoviária", 36, -80, 26, 14, concrete },
} do
	local name, x, z, width, height, color = table.unpack(lot)
	local facingRoad = if x < 0 then math.pi / 2 else -math.pi / 2
	local front = street * CFrame.new(x, 0, z) * CFrame.Angles(0, facingRoad, 0)
	part(city, name, Vector3.new(width, height, 17), front * CFrame.new(0, height / 2, -8.5), color)
	part(city, "Porta de aço", Vector3.new(width * 0.52, 6, 0.3), front * CFrame.new(0, 3, 0.18),
		shopfront, Enum.Material.CorrodedMetal)
	sign(city, name .. " · placa", Vector3.new(width * 0.8, 1.7, 0.2), front * CFrame.new(0, 7.5, 0.25),
		string.upper(name), Color3.fromRGB(234, 226, 211))
end

sign(city, "Faixa de evacuação", Vector3.new(24, 2.2, 0.15), street * CFrame.new(0, 10, -19),
	"EVACUAÇÃO ENCERRADA", amber)
for _, x in { -12, 12 } do
	part(city, "Poste da faixa", Vector3.new(0.25, 11.5, 0.25), street * CFrame.new(x, 5.75, -19),
		trim, Enum.Material.Metal)
end
sign(city, "Último aviso", Vector3.new(8, 4, 0.18), street * CFrame.new(-9, 3.1, -2),
	"A cidade foi evacuada.\nQuando o Olho abrir, fique no campo do carro.\nOs registros estão no Posto do Viaduto.", amber)
part(city, "Poste da saída", Vector3.new(0.3, 6, 0.3), street * CFrame.new(14, 3, -51),
	trim, Enum.Material.Metal)
sign(city, "Placa do posto", Vector3.new(10, 2.1, 0.18), street * CFrame.new(14, 5.1, -50.8),
	"POSTO DO VIADUTO ↑", amber)

local function shot(name, position, target)
	city:SetAttribute(name, CFrame.lookAt(street:PointToWorldSpace(position), street:PointToWorldSpace(target)))
end

shot("StreetStart", Vector3.new(-6, 24, 1), Vector3.new(15, 25, -110))
shot("StreetEnd", Vector3.new(0, 19, -6), Vector3.new(18, 20, -110))
shot("CarStart", Vector3.new(-8, 5.3, 9), Vector3.new(0, 2.3, -5))
shot("CarEnd", Vector3.new(-6.5, 4.7, 8), Vector3.new(0, 2.4, -8))

city.Parent = workshop
return "CityOpening instalada na oficina."
