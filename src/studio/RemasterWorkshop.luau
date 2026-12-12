-- Autoria manual, uma vez sobre a estrada retificada. Em Play só a prévia do cliente.
local RunService = game:GetService("RunService")
local lighting = game:GetService("Lighting")
local scene = workspace.TheEyeChapter01
local workshop = scene.Workshop
local garage = workshop.Garage
local finish = garage["Acabamento da oficina"]
local facade = finish["Fachada e acessos"]
local equipment = finish["Equipamento e elétrica"]
local origin = garage:GetAttribute("OriginalRoofFrame") * CFrame.new(0, -16.9, 0)
local name = "Oficina e avenida"
assert(
	game.PlaceId == 76527856800261 and (not RunService:IsRunning() or RunService:IsClient()),
	"Use Edit ou uma prévia no cliente."
)
assert(not workshop:FindFirstChild(name) and not lighting:GetAttribute("ChapterDuskAuthored"))
assert(
	scene.Landscape.TerrainAuthoring:GetAttribute("StraightRoad")
		and (origin.Position - Vector3.new(-711, 5.706, 754.29)).Magnitude < 0.01
)
assert(lighting:FindFirstChild("Chapter01_ColdDusk") and lighting:FindFirstChild("Atmosphere"))
local board = facade["Letreiro da oficina"]
local label = board.SurfaceGui.TextLabel
local V, C, rot = Vector3.new, CFrame.new, CFrame.Angles
local M, rgb = Enum.Material, Color3.fromRGB
local steel, stone, wood = M.Metal, M.Concrete, M.Wood
local iron, zinc, paint = rgb(55, 51, 58), rgb(145, 147, 143), rgb(64, 111, 107)
local brass, rust, cream = rgb(191, 145, 74), rgb(159, 70, 48), rgb(244, 220, 170)
local dark, plaster, base = rgb(34, 33, 38), rgb(205, 166, 122), rgb(97, 89, 84)
local timber, leaf, grass = rgb(101, 71, 57), rgb(95, 110, 69), rgb(161, 145, 76)
local upright, facing = rot(0, 0, math.pi / 2), rot(0, math.pi / 2, 0)

-- Coordenadas em studs na base da garagem. +Z sai para a avenida, +X aponta para a casa.
local function group(parent, title, x, y, z)
	local model = Instance.new("Model")
	model.Name = title
	model.WorldPivot = origin * C(x, y, z)
	model.Parent = parent
	return model
end

local kit = group(nil, name, 0, 0, 0)
local function part(parent, title, x, y, z, w, h, d, color, material, rotation, shape)
	local p = Instance.new("Part")
	p.Name = title
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = math.min(w, h, d) >= 0.16
	p.Size = V(w, h, d)
	p.CFrame = origin * C(x, y, z) * (rotation or CFrame.identity)
	p.Color = color
	p.Material = material
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end

local function tube(m, title, x, y, z, length, diameter, color, axis, material)
	return part(m, title, x, y, z, length, diameter, diameter, color, material or steel, axis, Enum.PartType.Cylinder)
end

local function bar(m, title, a, b, width, depth, color, material)
	local center = (a + b) * 0.5
	local p = part(m, title, center.X, center.Y, center.Z, width, depth, (a - b).Magnitude, color, material)
	p.CFrame = origin * CFrame.lookAt(center, b)
	return p
end

local function lettering(p, caption, color, side)
	local gui = Instance.new("SurfaceGui")
	gui.Face = side or Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 36
	gui.LightInfluence = 0.32
	gui.MaxDistance = 145
	gui.Parent = p
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromScale(0.05, 0.06)
	text.Size = UDim2.fromScale(0.9, 0.88)
	text.Font = Enum.Font.Oswald
	text.TextWrapped = false
	text.TextColor3 = color
	text.TextScaled = true
	text.Text = caption
	text.Parent = gui
end

-- Ombreiras, marquise e letreiro esmaltado com medalhão de chave de boca.
local front = group(kit, "Marquise", 0, 14.33, 12.83)
part(front, "Testeira de óxido", 0, 14.81, 14.45, 39.8, 0.48, 3.5, rust, steel, rot(0.11, 0, 0))
part(front, "Dobra frontal", 0, 14.51, 16.21, 40, 0.53, 0.18, rust, steel)
part(front, "Friso", 0, 14.47, 16.32, 39.7, 0.09, 0.07, cream, steel)
part(front, "Chanfro da dobra", 0, 14.78, 16.27, 39.98, 0.18, 0.18, rust, steel, rot(math.pi / 4, 0, 0))
for _, x in { -15.65, 14.48 } do
	part(front, "Chapa de reparo", x, 14.52, 16.37, 2.18, 0.58, 0.08, base, steel)
	for _, dx in { -0.83, 0.83 } do
		tube(front, "Rebite", x + dx, 14.52, 16.43, 0.1, 0.15, zinc, facing)
	end
end
for _, x in { -17.9, -13.45, 10.35, 17.9 } do
	bar(front, "Mão francesa", V(x, 11.55, 12.65), V(x, 14.4, 15.9), 0.31, 0.32, iron, steel)
	part(front, "Defensa de aço", x, 2.39, 12.78, 0.87, 2.8, 0.23, iron, steel)
	for y = 2, 3.2, 0.55 do
		part(front, "Pintura de segurança", x, y, 12.92, 0.85, 0.22, 0.06, brass, steel, rot(0, 0, -0.29))
	end
end
for y = 8.58, 14, 0.64 do
	part(front, "Régua de enrolar", 14.12, y, 12.49, 6.76, 0.105, 0.13, iron, steel)
end
part(front, "Puxador da porta", 14.12, 8.25, 12.52, 6.78, 0.24, 0.27, brass, steel)
local sign = group(kit, "Emblema de Nina", 0, 17.7, 13.3)
for _, side in { -1, 1 } do
	part(sign, "Filete", 0, 17.7 + side * 1.47, 13.28, 24.18, 0.11, 0.12, brass, steel)
	part(sign, "Moldura", 12 * side, 17.7, 13.28, 0.11, 2.89, 0.12, brass, steel)
	for _, y in { 16.55, 18.85 } do
		tube(sign, "Rebite", 11.63 * side, y, 13.3, 0.18, 0.16, zinc, facing)
	end
end
tube(sign, "Aro de latão", -9.36, 17.7, 13.43, 0.44, 4.9, brass, facing)
tube(sign, "Esmalte", -9.36, 17.7, 13.71, 0.22, 4.45, rust, facing)
local function wrench(m, x, y, z, s, angle)
	local function tool(title, u, v, w, h, tilt)
		local a = C(x, y, z) * rot(0, 0, angle) * C(u * s, v * s, 0)
		part(m, title, a.X, a.Y, a.Z, w * s, h * s, 0.11, cream, steel, rot(0, 0, angle + tilt))
	end
	tool("Haste", 0, 0, 0.35, 2.48, 0)
	for _, k in { -1, 1 } do
		tool("Boca", k * 0.26, 1.05, 0.34, 0.79, -k * 0.83)
		tool("Ponta", k * 0.49, 1.52, 0.29, 0.57, 0)
	end
	local a = C(x, y, z) * rot(0, 0, angle) * C(0, -1.27 * s, 0)
	tube(m, "Olhal", a.X, a.Y, z, 0.125, 0.88 * s, cream, facing)
	tube(m, "Furo", a.X, a.Y, z + 0.08, 0.07, 0.4 * s, iron, facing)
end
wrench(sign, -9.36, 17.7, 13.9, 1, -0.72)

-- A faixa baixa absorve batidas. Reboco quebrado revela tijolo em poucos pontos.
local wall = group(kit, "Barra pintada", 0, 0, -12.09)
part(wall, "Meia parede", 0, 1.94, -12, 34.56, 3.9, 0.16, paint, stone)
part(wall, "Faixa", 0, 4.18, -12, 34.56, 0.28, 0.16, rust, stone)
for _, k in { -1, 1 } do
	part(wall, "Meia parede lateral", 17.21 * k, 1.94, 0, 0.15, 3.9, 23.94, paint, stone)
	part(wall, "Faixa lateral", 17.21 * k, 4.18, 0, 0.15, 0.28, 23.94, rust, stone)
	part(wall, "Pilar", 6.28 * k, 8.3, -11.81, 0.5, 16.6, 0.59, iron, steel)
	for _, z in { -10, -2, 5, 12.6 } do
		part(wall, "Coluna", 17 * k, 8.42, z, 0.48, 16.84, 0.55, iron, steel)
	end
end
for _, p in { { -5.6, 1.1, 4 }, { 3.9, 3.58, 3 }, { -15.8, 5.3, 3 }, { 8.6, 0.5, 2 } } do
	for i = 1, p[3] do
		local y = p[2] + (i - 1) * 0.31
		part(
			wall,
			"Tijolo aparente",
			p[1] + (i % 2) * 0.43,
			y,
			if y > 4.35 then -12.04 else -11.89,
			1.4 - i * 0.16,
			0.265,
			0.08,
			if i % 2 == 1 then rust else base,
			M.Brick
		)
	end
end
local mural = part(wall, "Painel pintado", 0, 10.35, -12, 11.5, 3.42, 0.15, paint, stone)
lettering(mural, "MOTORES  •  ELÉTRICA", cream)
for _, x in { -12, 12 } do
	part(wall, "Caixilho", x, 11.65, -11.98, 8.6, 4.68, 0.19, iron, steel)
	for i = -1, 1 do
		part(wall, "Vidro fosco", x + i * 2.76, 11.65, -11.84, 2.56, 4.24, 0.16, rgb(105, 132, 146), M.Glass)
	end
	part(wall, "Basculante", x, 11.4, -11.7, 8.5, 0.18, 0.18, iron, steel)
end
for _, x in { -6.5, 6.5 } do
	for _, dx in { -2, 2 } do
		tube(wall, "Tirante", x + dx, 16.01, 0, 7.74, 0.09, iron, upright)
	end
end
for _, x in { 10.45, 14.65 } do
	bar(wall, "Suporte da calha", V(x, 7.23, -12), V(x, 7.23, -8.46), 0.14, 0.17, iron, steel)
end
part(wall, "Refletor", 12.55, 7.25, -8.6, 5.64, 0.19, 0.7, paint, steel)
for i, x in { 9.55, 10.4, 11.48, 12.55, 13.76, 15.05 } do
	local y = 5.64 + (x % 1) * 0.425
	if i % 2 == 0 then
		part(wall, "Cabeça de martelo", x, y, -11.62, 0.65, 0.26, 0.22, zinc, steel)
	else
		for _, k in { -1, 1 } do
			part(wall, "Garra", x + k * 0.13, y, -11.62, 0.14, 0.41, 0.17, zinc, steel, rot(0, 0, -k * 0.52))
		end
	end
end
part(wall, "Gaveteiro", 14, 1.58, -8.72, 3.3, 2.74, 2.32, iron, steel)
for i = 1, 3 do
	part(wall, "Gaveta", 14, i * 0.81, -7.48, 3.12, 0.73, 0.18, rust, steel)
	part(wall, "Chanfro", 14, i * 0.81 + 0.33, -7.42, 3.11, 0.11, 0.11, brass, steel, rot(math.pi / 4, 0, 0))
	part(wall, "Puxador", 14, i * 0.81 + 0.1, -7.33, 1.42, 0.13, 0.15, zinc, steel)
end
-- Enrolador do lado do quadro. Mangueira com queda vertical e terminal de latão.
local reel = group(kit, "Enrolador", 17.12, 5, 0.7)
tube(reel, "Carretel", 16.98, 5, 0.7, 0.45, 3.62, rust)
for i = 0, 3 do
	tube(reel, "Mangueira", 16.64 - i * 0.2, 5, 0.7, 0.18, 3.08, dark)
end
tube(reel, "Disco", 15.91, 5, 0.7, 0.16, 3.56, paint)
tube(reel, "Eixo", 15.72, 5, 0.7, 0.32, 0.77, brass)
for i = 0, 4 do
	local a = i * 2 * math.pi / 5
	tube(reel, "Alívio", 15.81, 5 + math.cos(a) * 1.09, 0.7 + math.sin(a) * 1.09, 0.06, 0.72, iron)
end
tube(reel, "Mangueira", 16.11, 3.67, 2.16, 2.7, 0.18, dark, upright)
tube(reel, "Engate", 16.11, 2.13, 2.16, 0.55, 0.29, brass, upright)

-- Compressor horizontal com reservatório, cinta e manômetro. Uma única caixa sólida.
local compressor = group(kit, "Compressor", 0, 0, -9.35)
local collision = part(compressor, "Volume", 0, 1.56, -9.35, 6.65, 3.22, 2.45, iron, steel)
collision.Transparency, collision.CanCollide, collision.CanQuery = 1, true, true
tube(compressor, "Reservatório", 0, 1.87, -9.35, 6.46, 2.54, rust)
for _, k in { -1, 1 } do
	part(compressor, "Cavalete", k * 2.14, 0.49, -9.35, 0.47, 1.1, 2.1, iron, steel)
	tube(compressor, "Cinta", k * 2.14, 1.87, -9.35, 0.24, 2.66, iron)
	part(compressor, "Chapa", k * 2.14, 1.87, -8, 0.46, 0.57, 0.12, iron, steel)
	tube(compressor, "Parafuso", k * 2.14, 1.87, -7.89, 0.12, 0.22, zinc, facing)
	part(compressor, "Calço", k * 2.14, 0.12, -9.35, 0.86, 0.28, 2.42, iron, steel)
	local cap = part(compressor, "Tampo abaulado", k * 3.2, 1.87, -9.35, 1.12, 2.53, 2.53, rust, steel)
	Instance.new("SpecialMesh", cap).MeshType = Enum.MeshType.Sphere
end
part(compressor, "Base do motor", 0, 3.22, -9.35, 4.24, 0.28, 1.85, iron, steel)
tube(compressor, "Motor", -0.97, 4.08, -9.39, 2.2, 1.48, paint)
for x = -1.6, -0.4, 0.25 do
	tube(compressor, "Aleta", x, 4.08, -9.39, 0.09, 1.62, iron)
end
for i = 0, 3 do
	part(compressor, "Cabeçote", 0.84, 3.57 + i * 0.36, -9.35, 1.19, 0.29, 1.4, zinc, steel)
end
tube(compressor, "Latão", 1.76, 4.08, -8.95, 1.48, 0.19, brass, upright)
tube(compressor, "Manômetro", 1.76, 4.99, -8.89, 0.53, 1.16, iron, facing)
tube(compressor, "Mostrador", 1.76, 4.99, -8.59, 0.12, 0.94, cream, facing)
part(compressor, "Agulha", 1.67, 5.09, -8.5, 0.08, 0.53, 0.06, rust, steel, rot(0, 0, 0.72))
lettering(part(compressor, "Marca", 0, 1.85, -8.06, 2.18, 0.94, 0.09, iron, steel), "AR  •  08", cream)
local path = { V(1, 4.79, -9.6), V(1, 5.65, -9.6), V(3.05, 5.65, -9.6), V(3.05, 3, -9.6) }
for i = 2, #path do
	bar(compressor, "Tubulação", path[i - 1], path[i], 0.18, 0.18, brass, steel)
end

local tyres = group(kit, "Borracharia", -14.62, 0, 6.6)
for i = 1, 3 do
	local x, y = -14.62 + i % 2 * 0.15, i * 0.98 - 0.49
	tube(tyres, "Pneu", x, y, 6.6, 0.97, 3.78, dark, upright, M.Rubber)
	tube(tyres, "Friso", x, y, 6.6, 0.36, 3.86, iron, upright, M.Rubber)
end
tube(tyres, "Aro", -14.47, 2.98, 6.6, 0.13, 2.23, base, upright)
tube(tyres, "Cubo", -14.47, 3.08, 6.6, 0.16, 1.62, iron, upright)
local stack = part(tyres, "Volume", -14.62, 1.46, 6.6, 3.28, 2.98, 3.28, dark, steel)
stack.Transparency, stack.CanCollide, stack.CanQuery = 1, true, true
local drain = group(kit, "Canaleta", 0, -0.026, 10)
part(drain, "Leito", 0, -0.033, 10, 14, 0.047, 0.98, dark, steel)
for _, k in { -1, 1 } do
	part(drain, "Perfil", 0, -0.007, 10 + k * 0.47, 14, 0.058, 0.09, base, steel)
end
for i = -14, 14 do
	part(drain, "Grelha", i * 0.48, -0.007, 10, 0.28, 0.057, 0.84, base, M.DiamondPlate)
end
for _, side in { -1, 1 } do
	for i = 0, 2 do
		part(
			wall,
			"Marca de baia",
			side * 7,
			0.002,
			-5.2 + i * 1.05,
			2.72,
			0.04,
			0.44,
			brass,
			stone,
			rot(0, side * 0.52, 0)
		)
	end
end

-- Bordas da avenida até a travessia. Não alterar as sondas nem elevar o piso.
local road = group(kit, "Guias e remendos", 0, 0, 16)
for _, k in { -1, 1 } do
	local start = if k == 1 then 40 else 23
	for z = start, 128, 8 do
		part(
			road,
			"Guia de concreto",
			k * 14.42,
			0.05,
			z + 3.91,
			0.4,
			0.49,
			7.82,
			if z % 3 == 0 then base else rgb(155, 143, 125),
			stone
		)
	end
	for z = 23, 123, 20 do
		part(
			road,
			"Bordo gasto",
			12.74 * k,
			0.008,
			z + 5,
			0.26,
			0.025,
			if z == 123 then 8 else 19.88,
			rgb(198, 180, 143),
			stone
		)
	end
	for z = 36, 119, 38 do
		part(road, "Recape", k * 9, 0.006, z + k * 4, 4.1, 0.021, 2.5, rgb(55, 53, 63), M.Asphalt, rot(0, 0.07 * k, 0))
	end
end

-- Cruzetas em uma só margem. Os cabos flecham para fora do eixo visual do Olho.
local grid = group(kit, "Rede da avenida", 19.5, 0, 27)
local points = { 27, 72.8, 140.4 }
for i, z in points do
	local pole = group(grid, "Poste " .. i, 19.5, -0.1, z)
	local low = if i == 1 then -0.14 else 13
	part(pole, "Madeira tratada", 19.5, (19.04 + low) / 2, z, 0.67, 19.04 - low, 0.67, timber, wood)
	part(pole, "Cruzeta", 19.5, 17.8, z, 5.86, 0.42, 0.46, timber, wood)
	part(pole, "Base", 19.5, 1.22, z, 0.95, 2.8, 0.95, base, stone)
	for _, y in { 2.61, 12.64, 17.28 } do
		part(pole, "Abraçadeira", 19.5, y, z, 0.76, 0.32, 0.76, iron, steel)
	end
	for _, k in { -1, 1 } do
		local x = 19.5 + k * 2.35
		tube(pole, "Isolador", x, 18.34, z, 0.75, 0.44, iron, upright)
		bar(pole, "Escora", V(19.5, 15.65, z), V(x, 17.72, z), 0.2, 0.19, iron, steel)
		if i > 1 then
			local function wire(t)
				return V(x, 18.6 - 6 * t * (1 - t), points[i - 1] + (z - points[i - 1]) * t)
			end
			for j = 1, 6 do
				bar(grid, "Cabo", wire((j - 1) / 6), wire(j / 6), 0.075, 0.075, dark, steel)
			end
		end
	end
end
local function lantern(x, z, k, new)
	local m = group(grid, "Arandela", x, 12.8, z)
	local head = x - k * 2.78
	bar(m, "Suporte", V(x, 10.95, z), V(head, 12.8, z), 0.22, 0.21, iron, steel)
	tube(m, "Cúpula", head, 12.59, z, 0.45, 1.84, iron, upright)
	tube(m, "Aro", head, 12.36, z, 0.16, 1.92, brass, upright)
	local lens = tube(m, "Lente", head, 12.17, z, 0.24, 1.26, rgb(255, 196, 114), upright, M.Neon)
	if new then
		part(m, "Braço", x - k * 1.46, 12.8, z, 3, 0.28, 0.3, iron, steel)
		local bulb = Instance.new("SpotLight")
		bulb.Face, bulb.Color = Enum.NormalId.Left, lens.Color
		bulb.Range, bulb.Angle, bulb.Brightness = 27, 110, 2.6
		bulb.Parent = lens
	end
end
for i, z in points do
	lantern(19.5, z, 1, i == 1)
end
lantern(-19.5, 92.3, -1, false)

local verge = group(kit, "Beira da rua", 0, 0, 18)
local function agave(x, y, z, s)
	local m = group(verge, "Piteira", x, y, z)
	for i = 1, 7 do
		local angle = i * 2.4
		local h = s * (1.45 + i % 3 * 0.48)
		local d = i / 8
		local dir = rot(0, angle, 0) * rot(0, 0, d)
		local pos = V(x, y - 0.18, z) + dir * V(0, h / 2, 0)
		part(m, "Folha", pos.X, pos.Y, pos.Z, 0.23 * s, h, 0.53 * s, if i % 3 == 0 then grass else leaf, M.Grass, dir)
	end
end
for _, p in
	{
		{ -20, 16, 0.9 },
		{ -21, 23, 1.2 },
		{ -19.9, 26, 0.62 },
		{ -21, 41, 0.8 },
		{ -22, 65, 1.2 },
		{ -20.6, 93, 0.61 },
		{ -21.1, 105, 0.98 },
		{ 21.4, 25, 0.8 },
		{ 20.3, 29, 0.64 },
		{ 22, 50, 1 },
		{ 20, 64, 0.62 },
		{ 21, 101, 0.84 },
	}
do
	agave(p[1], -0.12, p[2], p[3])
end
for _, x in { -21.4, 22 } do
	local start = if x < 0 then 18 else 32
	local fence = group(verge, "Cerca", x, -0.12, start)
	for i = 0, 3 do
		part(fence, "Mourão", x, 1.4, start + i * 6, 0.56, 3.24, 0.56, timber, wood, rot(0, 0, 0.024 * i))
	end
	for y = 1, 2.3, 1.23 do
		part(fence, "Travessa", x + math.sign(x) * 0.31, y, start + 9, 0.22, 0.54, 18.3, timber, wood)
	end
end

local function tree(x, z, s)
	local m = group(verge, "Ipê de estiagem", x, -0.5, z)
	local foot = V(x, -0.5, z)
	local fork = foot + V(0.65, 7, 0) * s
	bar(m, "Tronco", foot, fork, s * 1.47, s * 1.39, timber, wood)
	for i, offset in { V(-3.2, 3, 0), V(2.8, 3.4, -1.8), V(0, 5.85, 0.4), V(1.2, 2.28, 3) } do
		local tip = fork + offset * s
		bar(m, "Galho", fork, tip, 0.82 * s, 0.85 * s, timber, wood)
		part(
			m,
			"Copa",
			tip.X,
			tip.Y + s,
			tip.Z,
			4.7 * s,
			3.69 * s,
			4.22 * s,
			if i == 3 then rgb(153, 140, 74) else leaf,
			M.Grass,
			rot(i * 0.04, i * 0.86, i * 0.07)
		)
		part(
			m,
			"Broto",
			tip.X - 1.19 * s,
			tip.Y + s * 2.55,
			tip.Z + s,
			2.61 * s,
			2.4 * s,
			2.8 * s,
			grass,
			M.Grass,
			rot(0, i, -0.16)
		)
	end
end
tree(-26, 26, 1.18)
tree(26, 47, 0.97)
tree(-24.8, 71, 0.85)

-- O cliente mantém a atmosfera histórica nas cópias sem este atributo.
for _, p in garage:GetChildren() do
	if p.Name == "Side" or p.Name == "Back" then
		p.Color = plaster
	end
end
for _, p in facade:GetChildren() do
	if p.Name == "Coluna de aço" or p.Name == "Portinhola suspensa" then
		p.Color = paint
	end
end
board.Color = iron
label.Font = Enum.Font.Oswald
label.TextColor3 = cream
label.Size = UDim2.fromScale(0.75, 0.84)
label.Position = UDim2.fromScale(0.215, 0.08)
for _, p in equipment:GetChildren() do
	if p.Name == "Tubo de oficina" then
		p.Luz.Brightness = 1.47
	end
end
local atmosphere = lighting.Atmosphere
lighting.ClockTime = 17.81
lighting.Brightness = 2.12
lighting.ExposureCompensation = 0.17
lighting.Ambient = rgb(116, 108, 133)
lighting.OutdoorAmbient = rgb(150, 148, 178)
lighting.Sky.MoonAngularSize = 2
atmosphere.Density = 0.31
atmosphere.Haze = 1.52
atmosphere.Offset = 0.08
atmosphere.Glare = 0.06
atmosphere.Color = rgb(176, 174, 242)
atmosphere.Decay = rgb(113, 105, 170)
local grade = lighting.Chapter01_ColdDusk
grade.TintColor = rgb(255, 241, 241)
grade.Contrast = 0.04
grade.Brightness = 0.008
grade.Saturation = -0.05
if not workspace.Terrain:FindFirstChildOfClass("Clouds") then
	local clouds = Instance.new("Clouds")
	clouds.Name = "ChapterStormClouds"
	clouds.Cover = 0.44
	clouds.Density = 0.34
	clouds.Color = rgb(152, 147, 181)
	clouds.Parent = workspace.Terrain
end
kit.Parent = workshop
lighting:SetAttribute("ChapterDuskAuthored", true)
return #kit:GetDescendants()
