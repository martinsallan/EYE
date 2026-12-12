-- Autoria manual no Edit sobre a entrega 2. Prévia descartável no cliente.
local run = game:GetService("RunService")
assert(game.PlaceId == 76527856800261 and (not run:IsRunning() or run:IsClient()))
local scene = workspace.TheEyeChapter01
local village, ascent, workshop = scene.PetrifiedVillage, scene.ViaductAscent, scene.Workshop
local title = "Estrada do viaduto"
assert(game.Lighting:GetAttribute("ChapterDuskAuthored") and not scene:FindFirstChild(title))
assert(workshop.CityOpening:FindFirstChild("Bairro dos Ipês"))
assert(#scene.Route.Waypoints:GetChildren() == 147)
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local M, hex = Enum.Material, Color3.fromHex
local iron, brass, cream, teal, rust = hex("343238"), hex("BE944D"), hex("F4DCAA"), hex("49736C"), hex("984737")
local wood, pine, brick = hex("674939"), hex("AD8057"), hex("A05F49")
local plaster, timber, metal = M.Concrete, M.Wood, M.Metal
local upright, along = R(0, 0, math.pi / 2), R(0, math.pi / 2, 0)
local function group(parent, name, frame)
	local m = Instance.new("Model")
	m.Name = name
	m.WorldPivot = frame
	m.Parent = parent
	return m
end

local function part(m, name, f, x, y, z, w, h, d, tint, mat, angle)
	local a = Instance.new("Part")
	a.Name = name
	a.Anchored = true
	a.CanCollide, a.CanTouch, a.CanQuery = false, false, false
	a.Size = V(w, h, d)
	a.CFrame = f * C(x, y, z) * (angle or CFrame.identity)
	a.Material = mat
	a.Color = tint
	a.CastShadow = math.min(w, h, d) > 0.18
	a.Parent = m
	return a
end
local function tube(m, name, f, x, y, z, len, dia, tint, mat, axis)
	local a = part(m, name, f, x, y, z, len, dia, dia, tint, mat, axis)
	a.Shape = Enum.PartType.Cylinder
	return a
end
local function light(a, range, power)
	local l = Instance.new("PointLight")
	l.Color = hex("FFCF94")
	l.Range = range
	l.Brightness = power
	l.Parent = a
end
local function sign(m, f, w, h, word, tint)
	local a = part(m, word, f, 0, 0, 0, w, h, 0.16, tint or iron, metal)
	local face = Instance.new("SurfaceGui")
	face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	face.PixelsPerStud = 36
	face.LightInfluence = 0.3
	face.MaxDistance = 135
	face.Parent = a
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.9, 0.84)
	label.Position = UDim2.fromScale(0.05, 0.08)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Text = word
	label.TextColor3 = cream
	label.Font = Enum.Font.Oswald
	label.Parent = face
	for _, k in { -1, 1 } do
		part(m, "Filete", f, 0, k * (h / 2 - 0.08), -0.1, w - 0.12, 0.055, 0.06, brass, metal)
	end
	return a
end

local function shutter(m, f, tint, style)
	part(m, "Marco", f, 0, 0, 0, 4.78, 4.98, 0.22, wood, timber)
	for _, k in { -1, 1 } do
		part(m, "Veneziana fechada", f, k * 1.09, 0, -0.18, 2.12, 4.56, 0.23, tint, M.WoodPlanks)
		part(m, "Travessa", f, 0, k * 1.49, -0.34, 4.31, 0.33, 0.18, pine, timber)
	end
	if style % 2 == 0 then
		part(m, "Escora", f, 0, 0, -0.44, 4.96, 0.38, 0.18, wood, timber, R(0, 0, 0.59))
	end
	part(m, "Peitoril", f, 0, -2.53, -0.21, 5.24, 0.36, 0.74, cream, plaster)
end

local ground = scene.Route.Arrival.Position.Y
local function base(x, z)
	return C(x, ground, z)
end
local kit = group(nil, title, base(-711, 466))
local stone, ash = hex("595765"), hex("777581")
local function beam(m, f, a, b, d, color, mat)
	local cf = CFrame.lookAt((a + b) / 2, b)
	return part(m, "Escora", f, cf.X, cf.Y, cf.Z, d, d, (b - a).Magnitude, color, mat, cf.Rotation)
end

-- Testeira e empenas em coordenadas da boca da baia. A rua fica em -Z local.
local function bay(building, tint, paint, word, style)
	local roof = building.Roof
	local w, d = roof.Size.X - 3, roof.Size.Z - 2
	local h = roof.Position.Y - ground
	local f = base(roof.Position.X, roof.Position.Z) * roof.CFrame.Rotation * R(0, math.pi, 0) * C(0, 0, -d / 2)
	local m = group(kit, building.Name, f)
	local house = style >= 3
	for _, p in building:GetChildren() do
		if p.Name == "Side" or p.Name == "Back" then
			p.Color = tint
			p.Material = plaster
		end
	end
	roof.Color = wood
	roof.Material = timber
	for _, k in { -1, 1 } do
		local x = k * w / 2
		part(m, "Pé direito", f, x, h / 2, -0.15, 1.48, h, 0.4, paint, timber)
		part(m, "Sapata", f, x, 0.9, -0.21, 1.55, 1.8, 0.49, iron, plaster)
		part(m, "Barra", f, x + k * 0.72, 1.13, d / 2, 0.09, 2.28, d, paint, plaster)
		part(m, "Friso", f, x + k * 0.72, 2.36, d / 2, 0.12, 0.14, d, cream, plaster)
		local wall = f * C(x + k * 0.74, h * 0.53, d / 2) * R(0, -k * math.pi / 2, 0)
		shutter(m, wall, paint, style)
		for i = 1, 3 do
			part(
				m,
				"Reboco exposto",
				wall,
				3.3 - i * 0.19,
				-h * 0.53 + 2.4 + i * 0.27,
				-0.02,
				1.8 - i * 0.33,
				0.28,
				0.09,
				brick,
				plaster
			)
		end
		beam(m, f, V(x, h - 2.8, -0.2), V(x, h - 0.5, -1.27), 0.3, wood, timber)
		part(m, "Rodapé", f, x - k * 0.72, 0.76, d / 2, 0.1, 1.55, d, paint, plaster)
		if house or style == 1 then
			local slope = f * C(0, h + 0.72 + (d + 3) * 0.07, d / 2 + k * (d + 3) / 4) * R(k * 0.27, 0, 0)
			part(m, "Água de barro", slope, 0, 0, 0, w + 3.6, 0.44, (d + 3) * 0.52, rust, M.Slate)
			for i = -4, 4 do
				tube(
					m,
					"Fiada",
					slope,
					0,
					0.21,
					i * (d + 3) * 0.063,
					w + 3.7,
					0.39,
					if i % 3 == 0 then brick else hex("B85D40"),
					M.Slate
				)
			end
			-- Fecho escalonado sob o telhado.
			for i = 1, 4 do
				local rise = (d + 3) * 0.035
				part(
					m,
					"Empena",
					f,
					x,
					h + 0.48 + (i - 0.5) * rise,
					d / 2,
					1.3,
					rise + 0.02,
					(d + 3) * (1 - i * 0.2),
					tint,
					plaster
				)
			end
		else
			part(m, "Platibanda", f, x + k * 1.49, h + 0.6, d / 2, 0.32, 1.7, d + 2.25, paint, metal)
			part(m, "Rufo", f, x + k * 1.49, h + 1.48, d / 2, 0.48, 0.14, d + 2.5, brass, metal)
		end
	end
	part(m, "Viga", f, 0, h - 0.41, -0.7, w + 3, 1.36, 1.2, paint, timber)
	part(m, "Cinta", f, 0, h - 1.02, -1.35, w + 3, 0.18, 0.13, brass, metal)
	sign(m, f * C(0, h - 0.1, -1.49), w - 1, 2.22, word)
	part(m, "Piso", f, 0, 0.034, d / 2, w - 1.4, 0.09, d, hex("948274"), plaster)
	local lamp = part(m, "Calha", f, 0, h - 1.02, 2.2, 4.2, 0.22, 0.59, hex("BC956A"), M.Neon)
	if style == 2 or style == 3 then
		light(lamp, 15, 1.03)
	end
	if house then
		shutter(m, f * C(4.5, 5, d - 0.73), paint, style)
		part(m, "Aparador", f, 4, 2, d - 2, 5, 0.35, 2.3, pine, timber)
		for _, k in { -1, 1 } do
			part(m, "Cavalete", f, 4 + 2 * k, 1, d - 2, 0.31, 2, 2, wood, timber)
		end
	elseif style ~= 2 then
		-- Bomba mecânica e mangueira na parede oposta à aproximação.
		local pump = f * C(w / 2 - 2.5, 0, d * 0.57)
		part(m, "Bomba", pump, 0, 2.9, 0, 2.64, 5.8, 2, rust, metal)
		part(m, "Visor", pump, 0, 4.67, -1.02, 2.28, 1.5, 0.16, cream, metal)
		for i = -2, 2 do
			part(m, "Escala", pump, i * 0.37, 5, -1.12, 0.08, 0.42, 0.08, iron, metal)
		end
		part(m, "Ponteiro", pump, 0, 4.55, -1.14, 0.12, 0.88, 0.09, rust, metal, R(0, 0, -0.54))
		for _, x in { -2, -1.5 } do
			tube(m, "Mangueira", pump, x, 2.8, 0, 3.9, 0.22, iron, M.SmoothPlastic, upright)
		end
		for _, y in { 0.89, 4.68 } do
			tube(m, "Conexão", pump, -1.65, y, 0, 0.98, 0.25, brass, metal)
		end
	end
end
bay(village.RepairShop, hex("90A99A"), teal, "ABRIGO PARCIAL", 2)
bay(village.Store, hex("DBAA76"), rust, "ARMAZÉM", 1)
bay(village.DryHouse, hex("D1B792"), teal, "CASA SECA", 3)
bay(village.OldHouse, hex("948894"), wood, "PENSÃO", 4)
bay(workshop.FirstFuelBay, hex("DCAC75"), teal, "POSTO  •  SAÍDA", 0)
bay(ascent.ArrivalStation, hex("EAC398"), rust, "VIADUTO", 0)

local tower = village.WaterTowerLandmark
local tank = tower.WaterTower
local tf = base(tank.Position.X, tank.Position.Z)
local water = group(kit, "Caixa d'água", tf)
tank.Color = teal
for _, y in { 54.5, 57, 71.5, 73.5 } do
	tube(water, "Aro", tf, 0, y, 0, 0.64, 28.7, if y == 57 then cream else iron, metal, upright)
end
tube(water, "Tampa", tf, 0, 74, 0, 0.65, 27, rust, metal, upright)
tube(water, "Prumada", tf, -5.5, 28, 7, 56, 1.1, rust, metal, upright)
for i = 0, 2 do
	for k = 0, 3 do
		local face = tf * R(0, k * math.pi / 2, 0) * C(0, 18 * i, 7)
		beam(water, face, V(-7, 0, 0), V(7, 18, 0), 0.68, iron, metal)
		part(water, "Cinta", face, 0, 18, 0, 16, 1, 2.16, rust, metal)
	end
end
local statues = group(kit, "Êxodo", base(-742, -179.61))
for _, p in village:GetChildren() do
	if p.Name == "PetrifiedTorso" then
		local f = base(p.Position.X, p.Position.Z)
		local side = if p.Position.X < -750 then -1 else 1
		p.Color = stone
		for _, k in { -1, 1 } do
			part(statues, "Perna", f, k * 0.57, 0.95, k * 0.32, 1.02, 1.94, 1.34, stone, M.Slate, R(k * 0.13, 0, 0))
			part(
				statues,
				"Braço",
				f,
				k * 1.42,
				2.83,
				0.18,
				0.86,
				1.97,
				1,
				ash,
				M.Slate,
				R(if k == side then 0.94 else 0.18, 0, k * 0.11)
			)
			part(statues, "Lascas", f, k * 0.74, 1.62, k * 0.61, 0.69, 0.74, 0.61, ash, M.Slate, R(0, 0.2, k * 0.1))
		end
		part(statues, "Testa", f, 0, 4.53, 0, 1.55, 0.72, 1.48, stone, M.Slate, R(0, side * 0.19, 0))
		part(statues, "Mala", f, -side * 1.61, 1.07, 0.33, 0.93, 1.54, 2.2, stone, M.Slate)
	end
end
-- O contorno e o letreiro internos continuam em ChapterIdentity.
local volume = scene.Route.Resources.PartialShelterVolume
local edge = volume.CFrame * C(volume.Size.X / 2, -volume.Size.Y / 2, 0)
local entry = group(kit, "Soleira", edge)
for _, k in { -1, 1 } do
	part(entry, "Baliza", edge, 0, 1.1, k * 6, 0.47, 2.2, 0.47, brass, metal)
	for i = 1, 3 do
		part(entry, "Pintura", edge, 0.4, 0.048, k * (6 - i * 0.82), 0.68, 0.06, 0.33, cream, plaster, R(0, 0.38, 0))
	end
end
-- Totens nas âncoras originais. A indicação de recurso segue no galão.
local function marker(post, word, color)
	local f = base(post.Position.X, post.Position.Z) * R(0, math.pi, 0)
	local m = group(kit, post.Name, f)
	post.Sign.Enabled = false
	post.Color = iron
	part(m, "Sapato", f, 0, 1, 0, 1.31, 2, 1.31, iron, plaster)
	for _, y in { 1.65, 4.6, 5.25 } do
		part(m, "Tarja", f, 0, y, 0, 1.34, 0.33, 1.34, brass, metal)
	end
	part(m, "Caixa", f, 0, 8, 0, 10.43, 3.43, 1.13, color, metal)
	for _, yaw in { 0, math.pi } do
		local text = if post == village.CacheSign then (if yaw == 0 then "RODOVIA  →" else "←  RODOVIA") else word
		sign(m, f * R(0, yaw, 0) * C(0, 8, -0.62), 10, 3, text)
	end
	part(m, "Refletor", f, 0, 9.9, 0, 4, 0.25, 1, hex("B6935D"), M.Neon)
end
marker(workshop.FuelSign, "ABASTECIMENTO", rust)
marker(village.VillageSign, "POVOADO PETRIFICADO", teal)
marker(village.CacheSign, "CASA SECA", teal)
marker(ascent.LastFuelSign, "ÚLTIMO GALÃO", rust)
marker(ascent.ArrivalSign, "POSTO DO VIADUTO", teal)

local last = base(-692, scene.Route.Resources.Fuel.AscentFuel.Position.Z)
local stop = group(kit, "Ponto de apoio", last)
for _, k in { -1, 1 } do
	part(stop, "Pilar", last, 0, 4.6, k * 4.5, 0.68, 9.2, 0.68, teal, metal)
	beam(stop, last, V(0, 6, k * 4.5), V(-4, 9, k * 4.5), 0.44, iron, metal)
	part(stop, "Travessa", last, -3, 9, k * 4.5, 9, 0.47, 0.51, iron, metal)
end
part(stop, "Marquise", last, -3, 9.52, 0, 9.3, 0.62, 11, rust, metal)
part(stop, "Friso", last, -7.65, 9.39, 0, 0.12, 0.27, 11.14, cream, metal)
light(part(stop, "Tubo", last, -5, 9.1, 0, 0.52, 0.25, 4.8, cream, M.Neon), 15, 2)
part(stop, "Painel", last, 0, 3.3, 0, 0.31, 5, 8.9, wood, M.WoodPlanks)
sign(stop, last * C(-0.24, 4, 0) * along, 7.4, 2.5, "←  VIADUTO")

-- Bordos em módulos longos, com intervalo nas entradas. Nada consulta as peças novas.
local road = group(kit, "Recape e acostamento", base(-711, 466))
local function entrance(z)
	return math.abs(z - 382) < 29 or math.abs(z + 195) < 49 or math.abs(z + 832) < 29 or z < -1242
end
for i = 0, 86 do
	local z = 456 - i * 20
	local f = base(-711, z)
	for _, k in { -1, 1 } do
		if not entrance(z) then
			part(road, "Bordo", f, k * 9.93, 0.012, 0, 0.19, 0.026, 19.93, hex("DCC69F"), plaster)
			if (i + k) % 4 == 0 then
				part(road, "Balizador", f, k * 13, 1.05, 0, 0.41, 2.38, 0.43, iron, plaster)
				part(road, "Olho de gato", f, k * 13, 1.98, 0, 0.45, 0.39, 0.46, cream, metal)
			end
		end
	end
	if i % 3 == 1 then
		local x = if i % 2 == 0 then 6 else -5
		part(road, "Recape", f, x, 0.004, 0, 4 + i % 4, 0.022, 6 + i % 8, hex("403C42"), M.Asphalt, R(0, 0.033, 0))
		part(road, "Junta fria", f, x, 0.016, 2.6, 4.5, 0.021, 0.16, iron, M.Asphalt, R(0, 0.12, 0))
	end
end
local verge = workshop["Oficina e avenida"]["Beira da rua"]
local cast = RaycastParams.new()
cast.FilterType = Enum.RaycastFilterType.Include
cast.FilterDescendantsInstances = { workspace.Terrain }
local function surface(x, z)
	local hit = workspace:Raycast(V(x, 190, z), V(0, -300, 0), cast)
	return if hit then C(hit.Position) else base(x, z)
end
local hills = group(kit, "Encostas", base(-711, -720))
local function plant(name, f, scale, gray)
	local a = verge[name]:Clone()
	a:ScaleTo(scale)
	a:PivotTo(f * C(0, -0.41, 0) * R(0, if name == "Cerca" then 0 else f.Z, 0))
	if gray then
		for i, p in a:GetDescendants() do
			if p:IsA("BasePart") then
				p.Color = if i % 3 == 0 then ash else stone
				p.Material = M.Slate
			end
		end
	end
	a.Parent = hills
end
local rng = Random.new(735)
for i = 0, 36 do
	local z = 445 - i * 46
	local k = if i % 2 == 0 then 1 else -1
	if not entrance(z) then
		local foot = surface(-711 + k * rng:NextInteger(24, 31), z)
		plant("Ipê de estiagem", foot, rng:NextNumber(0.78, 1.42), i % 4 == 0 or z < -450)
		plant("Piteira", base(-711 + k * 15, z + 6), 1.6, z < -580)
		if i % 3 == 0 then
			plant("Cerca", base(-711 - k * 17, z), 1, false)
		end
		for j = 1, if z < -510 and z > -960 then 6 else 2 do
			local cut = j > 2
			local rock = surface(-711 + k * (if cut then 32 + j * 2 else 20 + j * 3), z + 8 * j - 15)
			local size = if cut then rng:NextInteger(12, 25) else rng:NextInteger(3, 8)
			part(
				hills,
				"Ardósia",
				rock,
				0,
				size * 0.15,
				0,
				size * 0.94,
				size,
				size * 1.32,
				if j % 2 == 0 then stone else ash,
				M.Slate,
				R(0.12, k * 0.29, k * 0.23)
			)
		end
	end
end
for _, v in { { -768, -198 }, { -667, -173 }, { -752, -156 }, { -682, -255 }, { -684, 405 }, { -739, -1242 } } do
	plant("Ipê de estiagem", surface(v[1], v[2]), 1.45, v[2] < 0)
end
-- Os pares de pilares ficam além de Arrival. Distribuir quatro vãos simétricos em cinco.
local bridge = ascent.ViaductLandmark
local deck = bridge.ViaductDeck
local bf = base(deck.Position.X, deck.Position.Z)
local span = group(kit, "Vãos", bf)
local top = deck.Position.Y - ground - deck.Size.Y / 2
for _, pier in bridge:GetChildren() do
	if pier.Name == "ViaductPier" then
		local x = math.round((pier.Position.X - bf.X) / 49)
		if x == 0 then
			local twin = pier:Clone()
			twin.Position += V(21, 0, 0)
			twin.Parent = bridge
			x = -1
		else
			x = math.sign(x) * (2 * math.abs(x) + 1)
		end
		pier.Position = V(bf.X + x * 21, pier.Position.Y, pier.Position.Z)
	end
end
for x = -105, 105, 42 do
	part(span, "Capitel", bf, x, top - 1.61, 0, 15, 3.28, 22, ash, plaster)
	part(span, "Base", bf, x, 2, 0, 10, 7, 24, stone, plaster)
	for _, k in { -1, 1 } do
		for _, s in { -1, 1 } do
			beam(span, bf, V(x, top - 13, k * 7), V(x + s * 14, top - 1, k * 7), 4.1, ash, plaster)
		end
		part(span, "Junta", bf, x, top + 2, k * 11.56, 0.49, 5.9, 0.3, iron, metal)
	end
end
for _, k in { -1, 1 } do
	part(span, "Longarina", bf, 0, top - 0.92, k * 8, 226, 1.94, 2.9, stone, plaster)
	part(span, "Guarda-corpo", bf, 0, top + 9, k * 11, 226, 0.46, 0.47, rust, metal)
	for x = -110, 110, 10 do
		part(span, "Montante", bf, x, top + 7.8, k * 11, 0.47, 2.5, 0.46, iron, metal)
	end
end
-- Indicação de abrigo legível antes da curva de entrada a pé.
sign(
	kit.RepairShop,
	base(-728, village.RepairShop.Roof.Position.Z + 9.33) * R(0, math.pi, 0) * C(0, 8.72, 0),
	11.8,
	1.84,
	"ABRIGO PARCIAL",
	teal
)
kit.Parent = scene
return #kit:GetDescendants()
