-- Autoria manual sobre o snapshot 1. Em Play, prévia isolada no cliente.
local run = game:GetService("RunService")
assert(game.PlaceId == 76527856800261 and (not run:IsRunning() or run:IsClient()))
local workshop = workspace.TheEyeChapter01.Workshop
local city = workshop.CityOpening
local avenue = workshop["Oficina e avenida"]
local title = "Bairro dos Ipês"
assert(game.Lighting:GetAttribute("ChapterDuskAuthored") and not city:FindFirstChild(title))
assert(math.abs(city:GetAttribute("OpeningCityScale") - 1.3) < 0.001)
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local M, hex = Enum.Material, Color3.fromHex
local iron, brass, cream, teal, rust = hex("343238"), hex("BE944D"), hex("F4DCAA"), hex("49736C"), hex("984737")
local wood, pine, brick, gold = hex("674939"), hex("AD8057"), hex("A05F49"), hex("D49B52")
local plaster, timber, metal = M.Concrete, M.Wood, M.Metal
local upright, along = R(0, 0, math.pi / 2), R(0, math.pi / 2, 0)
local function group(parent, name, frame)
	local m = Instance.new("Model")
	m.Name = name
	m.WorldPivot = frame
	m.Parent = parent
	return m
end
local home = city["Casa do jogador"]
local kit = group(nil, title, home["Paredes e assoalho"].Assoalho.CFrame)
-- Os encaixes são locais ao objeto original, já na escala do bairro. Frente em -Z.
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

local function bedroom(m)
	local f = home["Janela 01"].Vidro.CFrame
	tube(m, "Varão", f, 0, 3.2, 0.82, 10, 0.13, brass, metal)
	for _, k in { -1, 1 } do
		part(m, "Suporte", f, 4.7 * k, 3.2, 0.6, 0.16, 0.27, 0.75, iron, metal)
		for i = 0, 3 do
			part(
				m,
				"Prega de linho",
				f,
				k * (3.43 + 0.36 * i),
				-0.06,
				0.86,
				0.53,
				6.48 - i * 0.05,
				0.24,
				if i % 2 == 0 then teal else hex("659087"),
				M.Fabric,
				R(0, 0.35 * k, 0.035 * k)
			)
		end
		part(m, "Abraçadeira", f, k * 4, -1, 0.86, 1.7, 0.34, 0.48, gold, M.Fabric)
		part(m, "Folha da veneziana", f, k * 4.89, 0, -0.57, 2.52, 5.32, 0.25, teal, timber)
		for i = -3, 3 do
			part(m, "Palheta", f, k * 4.89, i * 0.61, -0.76, 2.2, 0.44, 0.18, hex("60847A"), timber, R(0.3, 0, 0))
		end
	end
	part(m, "Pingadeira", f, 0, -2.54, 0, 7.86, 0.25, 1.45, pine, timber)
	local tableTop = home:FindFirstChild("Mesa com rádio", true)
	local desk = tableTop["Mesa com rádio"].CFrame
	local radio = home:FindFirstChild("Rádio de pilha", true)["Rádio de pilha"].CFrame
	for i = -3, 3 do
		part(m, "Grade", radio, -0.25, i * 0.09, -0.431, 0.77, 0.04, 0.045, pine, metal)
	end
	tube(m, "Sintonia", radio, 0.39, -0.13, -0.47, 0.17, 0.31, brass, metal, along)
	part(m, "Escala", radio, 0.39, 0.2, -0.434, 0.56, 0.12, 0.06, cream, M.SmoothPlastic)
	for _, k in { -1, 1 } do
		part(m, "Alça", radio, 0.55 * k, 0.57, 0, 0.09, 0.34, 0.11, wood, timber)
		part(m, "Porta almofadada", home["Armário"].CFrame, k * 0.96, 0, -2.19, 1.81, 7.99, 0.22, teal, timber)
		part(m, "Puxador", home["Armário"].CFrame, k * 0.27, -0.49, -2.4, 0.12, 0.81, 0.19, brass, metal)
	end
	part(m, "Alça", radio, 0, 0.75, 0, 1.19, 0.1, 0.11, wood, timber)
	-- A luminária destaca o bilhete, sem tocar na folha ou no Attachment.
	local lamp = group(m, "Pendente", desk * C(0.8, 4.84, 0.37))
	local l = lamp:GetPivot()
	tube(lamp, "Fio", l, 0, 2.37, 0, 3.69, 0.08, iron, metal, upright)
	tube(lamp, "Soquete", l, 0, 0.52, 0, 0.72, 0.45, iron, metal, upright)
	tube(lamp, "Cúpula", l, 0, 0.1, 0, 0.43, 1.74, teal, metal, upright)
	tube(lamp, "Aro", l, 0, -0.14, 0, 0.1, 1.81, brass, metal, upright)
	light(tube(lamp, "Leitoso", l, 0, -0.31, 0, 0.31, 1.19, cream, M.Neon, upright), 14, 1.29)
	-- A chave já foi levada. Sobra o gancho e a marca na madeira.
	local rack = home["Paredes e assoalho"]["Parede dos fundos"].CFrame * C(3, 0.02, -0.51)
	part(m, "Porta-chaves", rack, 0, 0, 0, 3.3, 1.98, 0.24, wood, timber)
	sign(m, rack * C(0, 0.45, -0.19), 3, 0.72, "OFICINA", teal)
	for j = -1, 1 do
		tube(m, "Gancho", rack, j, -0.26, -0.31, 0.41, 0.12, brass, metal, along)
		tube(m, "Ponta", rack, j, -0.15, -0.49, 0.27, 0.12, brass, metal, upright)
	end
	local clock = home["Paredes e assoalho"].Assoalho.CFrame * C(12.1, 8.12, 0) * R(0, math.pi / 2, 0)
	tube(m, "Relógio", clock, 0, 0, 0, 0.34, 2.94, teal, metal, along)
	tube(m, "Mostrador", clock, 0, 0, -0.19, 0.08, 2.61, cream, plaster, along)
	part(m, "Minutos", clock, 0, 0.49, -0.27, 0.09, 1.1, 0.06, iron, metal)
	part(m, "Horas", clock, 0.31, -0.18, -0.27, 0.83, 0.14, 0.06, iron, metal, R(0, 0, -0.52))
	local bed = home["Cama 01"].Estrado.CFrame
	part(m, "Cabeceira", bed, 0, 1.91, 4.43, 6.05, 3.4, 0.32, wood, M.WoodPlanks)
	for _, k in { -1, 1 } do
		part(m, "Montante", bed, k * 2.89, 1.57, 4.37, 0.32, 4.91, 0.41, pine, timber)
		part(m, "Pé do banco", home["Banco da varanda"].CFrame, k * 2.26, -0.73, 0, 0.48, 1.05, 1.64, wood, timber)
	end
	local mat = home.Tapete
	for _, k in { -1, 1 } do
		part(m, "Orla", mat.CFrame, 0, 0.052, k * 1.91, 4.91, 0.025, 0.15, gold, M.Fabric)
	end
	local porch = home.Varanda["Cobertura da varanda"].CFrame
	part(m, "Testeira", porch, 0, -0.32, -3.15, 27.24, 0.78, 0.26, teal, timber)
	for i = -6, 6 do
		part(m, "Caibro", porch, i * 2.12, -0.46, 0, 0.28, 0.37, 6.95, wood, timber)
	end
	for _, k in { -1, 1 } do
		part(m, "Mão francesa", porch, k * 9.49, -1.58, -2.12, 0.36, 3.22, 0.4, wood, timber, R(0, 0, k * 0.78))
	end
	sign(m, f * C(5.26, 0.12, -0.48), 1.52, 1.15, "17", teal)
end

local function roof(m, a)
	local f, w, d = a.CFrame, a.Size.X, a.Size.Z
	local k = if a.CFrame.RightVector.Y > 0 then -1 else 1
	a.Color = rust
	-- Uma fiada inteira por perfil, com extremidade de barro e rufo na empena.
	for i = 0, 7 do
		tube(
			m,
			"Fiada de barro",
			f,
			k * w * (0.48 - i * 0.135),
			0.28,
			0,
			d + 0.14,
			0.39,
			if i % 3 == 0 then hex("B55A3B") else hex("A35039"),
			M.Slate,
			along
		)
	end
	part(m, "Tabeira", f, 0, -0.14, -d / 2 - 0.095, w, 0.79, 0.18, wood, timber)
	part(m, "Testeira lateral", f, k * (w / 2 - 0.08), -0.21, 0, 0.24, 0.85, d, wood, timber)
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
local function sideWall(m, a, floor, tint, style)
	local side = math.sign(floor.CFrame:PointToObjectSpace(a.Position).X)
	local f = a.CFrame * C(side * a.Size.X / 2, -a.Size.Y / 2, 0) * R(0, -side * math.pi / 2, 0)
	local d = a.Size.Z
	part(m, "Fundação", f, 0, 0.61, -0.06, d, 1.54, 0.2, hex("84756A"), plaster)
	part(m, "Friso", f, 0, 1.53, -0.06, d, 0.28, 0.18, tint, plaster)
	shutter(m, f * C(-d * 0.21, 5.92, 0), tint, style)
	if a.Size.Y > 15 then
		shutter(m, f * C(-d * 0.21, 13.41, 0), tint, style + 1)
	end
	local shop = city[m.Name]:FindFirstChild("Letreiro")
	if shop then
		sign(m, f * C(d * 0.19, 7.38, -0.11), d * 0.4, 2.54, shop.SurfaceGui.TextLabel.Text, tint)
	end
	local x = side * (d / 2 - 1.18)
	part(m, "Descida pluvial", f, x, a.Size.Y / 2, -0.26, a.Size.Y, 0.39, 0.39, iron, metal, upright).Shape =
		Enum.PartType.Cylinder
	for _, y in { 2.14, a.Size.Y - 1.34 } do
		tube(m, "Cinta", f, x, y, -0.26, 0.28, 0.49, brass, metal, upright)
	end
	local b = f * C(-side * (d / 2 - 1.81), 1.8, -0.03)
	for i = 0, 2 do
		part(m, "Perda de reboco", b, 0.28 * i, 0.49 * i, 0, 3.1 - i, 0.58, 0.052, brick, M.Brick)
	end
end

local function furniture(m, a, tint)
	local f, w, d = a.CFrame, a.Size.X, a.Size.Z
	if a.Name == "Balcão" then
		part(m, "Balcão pintado", f, 0, -1.67, -d / 2 + 0.11, w - 0.31, 2.97, 0.21, tint, M.WoodPlanks)
		part(m, "Rodapé", f, 0, -2.94, -d / 2 - 0.03, w - 0.2, 0.4, 0.14, iron, metal)
		for i = -2, 2 do
			part(m, "Régua", f, w * i * 0.22, -1.51, -d / 2 - 0.03, 0.14, 2.44, 0.14, pine, timber)
		end
		part(m, "Filete", f, 0, -0.22, -d / 2 - 0.06, w, 0.14, 0.16, brass, metal)
	elseif a.Name == "Mesa" or a.Name == "Escrivaninha de Lia" or a.Name == "Mesa com rádio" then
		for _, k in { -1, 1 } do
			part(m, "Gaveta", f, k * w * 0.21, -0.58, -d / 2 + 0.16, w * 0.4, 0.77, 0.29, tint, timber)
			part(m, "Puxador", f, k * w * 0.21, -0.57, -d / 2 - 0.09, 0.65, 0.12, 0.19, brass, metal)
		end
	elseif a.Name == "Coberta" or a.Name == "Cobertor" then
		for i = 1, 2 do
			part(
				m,
				"Barra tecida",
				f,
				0,
				a.Size.Y / 2 + 0.012,
				-d / 2 + i * 0.32,
				w - 0.03,
				0.035,
				0.14,
				cream,
				M.Fabric
			)
		end
		part(m, "Dobra", f, 0, 0.13, d / 2 - 0.27, w, 0.22, 0.64, tint, M.Fabric)
	elseif a.Name == "Luminária interna" then
		tube(m, "Prato", f, 0, 0.17, 0, 0.23, 2.24, tint, metal, upright)
		tube(m, "Bocal", f, 0, 0.41, 0, 0.38, 0.51, iron, metal, upright)
		a.Material = M.Neon
		a:FindFirstChildOfClass("PointLight").Brightness = 0.96
	end
end

local function awning(m, a, tint)
	local f, w, d = a.CFrame, a.Size.X, a.Size.Z
	a.Color = tint
	part(m, "Bainha", f, 0, -0.31, -d / 2, w, 0.56, 0.2, tint, metal)
	part(m, "Viés", f, 0, -0.54, -d / 2 - 0.12, w, 0.09, 0.06, cream, metal)
	for i = -4, 4 do
		part(m, "Lona listrada", f, w * i / 9, 0.25, 0, w / 18, 0.06, d, cream, M.Fabric)
		part(m, "Aba", f, w * i / 9, -0.09, -d / 2 - 0.12, w / 18, 0.77, 0.05, cream, M.Fabric)
	end
	for _, k in { -1, 1 } do
		part(m, "Tirante", f, k * (w / 2 - 0.79), 1.27, -0.03, 0.14, 0.14, 4.96, iron, metal, R(-0.51, 0, 0))
	end
end
local addresses = {
	{ "Casa dos fundos", "C78E77", "546E69" },
	{ "Casa do fim da rua", "94A79A", "755144" },
	{ "Casa do jogador", "E0BE8C", "49736C" },
	{ "Casa verde", "8EB5A0", "3D6762" },
	{ "Casa de esquina", "E1BA88", "974C38" },
	{ "Sobrado", "BE8E7C", "507472" },
	{ "Correios", "D6B679", "76473B" },
	{ "Mercearia", "D69872", "406F68" },
	{ "Pensão", "B3A1A0", "734438" },
	{ "Farmácia", "95B4AB", "456864" },
}
for i, spec in addresses do
	local building = city[spec[1]]
	local floor = building:FindFirstChild(if building == home then "Assoalho" else "Piso interno", true)
	local f = floor.CFrame * C(0, floor.Size.Y / 2, 0)
	local m = group(kit, building.Name, f)
	local paint, tint = hex(spec[2]), hex(spec[3])
	if building == home then
		bedroom(m)
	end
	for _, a in building:GetDescendants() do
		if not a:IsA("BasePart") then
			continue
		end
		local n, g, w, h, d = a.Name, a.CFrame, a.Size.X, a.Size.Y, a.Size.Z
		if a.Material == M.Brick and n ~= "Chaminé" then
			a.Material = plaster
			a.Color = paint
			if n == "Parede lateral" then
				sideWall(m, a, floor, tint, i)
			elseif n == "Parede dos fundos" then
				part(m, "Barra interna", g, 0, -h / 2 + 1.64, -d / 2 - 0.04, w - 0.9, 3.32, 0.09, tint, plaster)
				part(m, "Roda-meio", g, 0, -h / 2 + 3.36, -d / 2 - 0.05, w - 0.9, 0.15, 0.14, pine, timber)
				part(m, "Fundação", g, 0, -h / 2 + 0.61, d / 2 + 0.05, w, 1.54, 0.19, wood, plaster)
			elseif math.abs(a.Position.Y - h / 2 - 5.9) < 0.4 then
				part(m, "Barrado", g, 0, -h / 2 + 0.73, -d / 2 - 0.055, w, 1.48, 0.16, tint, plaster)
				part(m, "Filete", g, 0, -h / 2 + 1.55, -d / 2 - 0.06, w, 0.14, 0.15, cream, plaster)
			end
		elseif n == "Oitão" then
			a.Color = paint
			a.Material = plaster
		elseif n == "Telhado" then
			roof(m, a)
		elseif n == "Platibanda" then
			part(m, "Cimalha", g, 0, 0.43, 0, w + 0.48, 0.38, d + 0.48, tint, plaster)
			part(m, "Chapéu", g, 0, 0.67, 0, w + 0.72, 0.18, d + 0.72, cream, plaster)
		elseif n == "Vidraça" then
			part(m, "Pingadeira", g, 0, -h / 2 - 0.13, -0.4, w + 0.81, 0.32, 0.71, cream, plaster)
			part(m, "Verga", g, 0, h / 2 + 0.16, -0.39, w + 0.71, 0.33, 0.56, tint, plaster)
			for _, k in { -1, 1 } do
				part(m, "Vista", g, k * (w / 2 + 0.04), 0, -0.39, 0.26, h, 0.26, tint, timber)
			end
		elseif n == "Porta entreaberta" or n == "Porta aberta" then
			for _, k in { -1, 1 } do
				part(m, "Almofada", g, -w / 2 - 0.06, 1.94 * k, 0, 0.14, 3.4, d - 0.82, tint, timber)
			end
			if building == home then
				part(m, "Espelho", g, -0.27, -0.42, -2.15, 0.12, 0.92, 0.41, iron, metal)
				tube(m, "Maçaneta", g, -0.45, -0.42, -2.15, 0.32, 0.37, brass, metal)
			end
		elseif n == "Soleira" then
			part(m, "Verga", g, 0, 9.05, 1.03, w + 0.62, 0.46, 0.79, tint, timber)
			if building.Name == "Pensão" then
				sign(m, g * C(0, 11.1, 0.81), 10, 2.52, "PENSÃO", tint)
			end
		elseif n == "Marquise" then
			awning(m, a, tint)
		elseif n == "Letreiro" then
			-- À frente da lona, apoiado nas duas extremidades da marquise.
			g = g * C(0, -0.45, -3.86)
			a.CFrame = g
			for _, k in { -1, 1 } do
				part(m, "Suporte da placa", g, k * (w / 2 - 0.44), -0.97, 0.22, 0.21, 1.28, 0.36, iron, metal)
			end
			a.Color = iron
			local label = a.SurfaceGui.TextLabel
			label.Font = Enum.Font.Oswald
			label.TextColor3 = cream
			for _, k in { -1, 1 } do
				part(m, "Friso", g, 0, k * (h / 2 - 0.1), -0.12, w - 0.24, 0.075, 0.06, brass, metal)
			end
		else
			furniture(m, a, tint)
		end
	end
end

local square = city["Praça da evacuação"]
local fountain = square.Chafariz["Taça superior"].CFrame.Position
local plaza = group(kit, "Praça dos Ipês", C(fountain.X, 5.9, fountain.Z))
for _, a in square:GetDescendants() do
	if not a:IsA("BasePart") then
		continue
	end
	local f, w = a.CFrame, a.Size.X
	if a.Name == "Assento" then
		for _, k in { -1, 1 } do
			part(plaza, "Cinta de banco", f, k * 2.5, 0.17, 0, 0.17, 0.06, 2.38, teal, metal)
			part(plaza, "Borda do assento", f, 0, 0, k * 1.18, w, 0.27, 0.11, wood, timber)
		end
	elseif a.Name == "Mala abandonada" then
		for _, k in { -1, 1 } do
			part(plaza, "Correia", f, 0.61 * k, 0, 0, 0.14, 1.39, 0.96, wood, timber)
			part(plaza, "Fivela", f, 0.61 * k, 0.23, -0.5, 0.23, 0.23, 0.07, brass, metal)
		end
		part(plaza, "Etiqueta", f, 0.26, 0.04, -0.48, 0.29, 0.47, 0.05, cream, M.Fabric, R(0, 0, 0.31))
	elseif a.Name == "Cobertura do ponto" then
		part(plaza, "Testeira", f, 0, -0.21, -2.95, 14.1, 0.72, 0.28, rust, metal)
		for j = -4, 4 do
			part(plaza, "Nervura", f, j * 1.56, 0.17, 0, 0.12, 0.18, 6.12, teal, metal)
		end
		light(part(plaza, "Calha", f, 0, -0.27, 0.4, 6, 0.19, 0.38, cream, M.Neon), 16, 1.24)
	elseif a.Name == "Mural de recados" then
		part(plaza, "Chapéu do mural", f, 0, 2, 0, 7.36, 0.39, 1.35, rust, metal, R(0.14, 0, 0))
		for _, k in { -1, 1 } do
			part(plaza, "Moldura", f, 3.2 * k, 0, -0.18, 0.25, 3.62, 0.25, teal, timber)
		end
	elseif a.Name == "Título do mural" or a.Name == "Placa do embarque" then
		a.Color = iron
		a.Material = metal
		a.SurfaceGui.TextLabel.Font = Enum.Font.Oswald
		a.SurfaceGui.TextLabel.TextColor3 = cream
		for _, k in { -1, 1 } do
			part(plaza, "Filete", f, 0, k * a.Size.Y / 2, -0.08, w, 0.055, 0.05, brass, metal)
		end
	elseif a.Name == "Mureta do canteiro" then
		for j = 1, 5 do
			part(
				plaza,
				"Ipê",
				f,
				math.sin(j * 2) * 1.94,
				8.62 + 1.03 * j,
				math.cos(j * 2) * 1.52,
				4.55,
				3.79,
				4.21,
				if j % 2 == 0 then hex("B99447") else hex("827D46"),
				M.Grass,
				R(0.07 * j, j, 0.14)
			)
		end
	elseif a.Name == "Taça superior" then
		tube(plaza, "Aro do chafariz", f, 0.23, 0, 0, 0.13, 2.74, teal, metal)
		tube(plaza, "Bico seco", f, 0.64, 0, 0, 0.83, 0.35, brass, metal)
	elseif a.Name == "Taça inferior" then
		tube(plaza, "Aro do chafariz", f, 0.25, 0, 0, 0.17, 4.87, teal, metal)
	end
end
local streets = city["Ruas e calçadas"]
local road = group(kit, "Passeio e travessia", C(-711, 5.706, 617.79))
local banner = streets["Faixa da evacuação"]["Faixa da evacuação"]
banner.SurfaceGui.TextLabel.Font = Enum.Font.Oswald
banner.SurfaceGui.TextLabel.TextColor3 = cream
for _, k in { -1, 1 } do
	part(road, "Bainha da faixa", banner.CFrame, 0, k * 1.1, 0.11, 28.96, 0.1, 0.08, gold, M.Fabric)
	for z = 474, 610, 8 do
		if k < 0 or z < 598 then
			part(
				road,
				"Guia",
				C(-711, 5.756, z - 3.91),
				k * 14.42,
				0,
				0,
				0.4,
				0.49,
				7.82,
				if z % 3 == 0 then hex("998879") else hex("82786D"),
				plaster
			)
		end
	end
	for x = -690, -626, 8 do
		part(road, "Guia transversal", C(x, 5.75, 609.66), 0, 0, 10.2 * k, 7.84, 0.49, 0.48, hex("978777"), plaster)
	end
end
for _, a in streets["Pavimentação"]:GetChildren() do
	if a.Name == "Calçada" or a.Name == "Calçada da praça" or a.Name == "Calçada da rua transversal" then
		local long = a.Size.Z > a.Size.X
		local len = math.max(a.Size.X, a.Size.Z)
		for z = 6, len, 12 do
			part(
				road,
				"Junta",
				a.CFrame * (if long then CFrame.identity else along),
				0,
				a.Size.Y / 2,
				z - len / 2,
				4.49,
				0.034,
				0.09,
				wood,
				plaster
			)
		end
	end
end
for _, a in streets["Luminárias"]:GetDescendants() do
	if a.Name == "Poste de iluminação" and a.Position.X > -680 then
		part(road, "Sapata", a.CFrame, 0, -5.73, 0, 0.89, 1.79, 0.89, hex("948171"), plaster)
		part(road, "Abraçadeira", a.CFrame, 0, -4.83, 0, 0.92, 0.24, 0.92, teal, metal)
	end
end
local verge = avenue["Beira da rua"]
local originals = {}
for _, plant in verge:GetChildren() do
	local other = originals[plant.Name]
	if not other or plant:GetPivot().Z > other:GetPivot().Z then
		originals[plant.Name] = plant
	end
end
local function plant(name, x, z, scale)
	local a = originals[name]:Clone()
	a:ScaleTo(scale)
	a:PivotTo(C(x, if name == "Piteira" then 5.58 else 5.21, z) * R(0, x, 0))
	a.Parent = road
end
for _, pos in
	{ { -768, 746 }, { -734, 595 }, { -685, 589 }, { -639, 650 }, { -660, 590 }, { -735, 515 }, { -684, 537 } }
do
	plant("Ipê de estiagem", pos[1], pos[2], 0.88)
end
for _, pos in
	{
		{ -761, 747 },
		{ -753, 749 },
		{ -740, 748 },
		{ -735, 646 },
		{ -685, 644 },
		{ -681, 627 },
		{ -632, 627 },
		{
			-734,
			555,
		},
		{
			-687,
			580,
		},
		{
			-734,
			520,
		},
	}
do
	plant("Piteira", pos[1], pos[2], 1.27)
end
kit.Parent = city
return #kit:GetDescendants()
