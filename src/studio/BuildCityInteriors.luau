-- Rode em Edit depois de BuildCityOpening.luau, com o EYE confirmado pelo MCP.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")

local scene = workspace.TheEyeChapter01
local city = scene.Workshop.CityOpening
assert(city:GetAttribute("WindowOpening"), "Monte primeiro o bairro com a casa do jogador.")
if city:GetAttribute("InteriorsReady") then
	return "A praça e os interiores já estão presentes."
end

local storage = game:GetService("ServerStorage")
assert(not storage:FindFirstChild("CityOpening_BeforeInteriors"), "Já existe uma cópia das fachadas anteriores.")
local originalPlaza = city["Praça da evacuação"]
local home = city["Casa do jogador"]
local garage = scene.Workshop.Garage
local first = scene.Route.Waypoints["001"].Position
local second = scene.Route.Waypoints["002"].Position
local street = CFrame.lookAlong(first, Vector3.new(second.X - first.X, 0, second.Z - first.Z).Unit)

local ink = Color3.fromRGB(50, 46, 42)
local iron = Color3.fromRGB(61, 66, 64)
local wood = Color3.fromRGB(112, 81, 59)
local pine = Color3.fromRGB(172, 139, 102)
local cream = Color3.fromRGB(223, 212, 187)
local paper = Color3.fromRGB(240, 229, 202)
local brick = Color3.fromRGB(136, 77, 61)
local teal = Color3.fromRGB(75, 109, 103)
local sage = Color3.fromRGB(91, 105, 71)
local stone = Color3.fromRGB(130, 124, 116)
local sand = Color3.fromRGB(181, 165, 138)
local amber = Color3.fromRGB(255, 211, 143)

local function group(name, parent)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

local function piece(parent, name, pose, size, color, material, solid)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = pose
	part.Color = color
	part.Material = material or Enum.Material.Concrete
	part.CanCollide = solid ~= false
	part.CanQuery = solid ~= false
	part.CanTouch = false
	part.Parent = parent
	return part
end

local function plaque(parent, name, pose, width, height, copy, background, textColor)
	local board = piece(parent, name, pose, Vector3.new(width, height, 0.12), background, Enum.Material.Wood, false)
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.CanvasSize = Vector2.new(600, 600 * height / width)
	surface.MaxDistance = 55
	surface.LightInfluence = 0.25
	surface.Parent = board
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.92, 0.83)
	label.Position = UDim2.fromScale(0.04, 0.085)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextWrapped = true
	label.TextColor3 = textColor
	label.Text = copy
	label.Parent = surface
end

local function record(parent, pose, title, copy, upright)
	local sheet = piece(parent, title, pose, if upright then Vector3.new(1.45, 1.06, 0.06)
		else Vector3.new(1.28, 0.065, 0.98), paper, Enum.Material.SmoothPlastic, false)
	for line = 0, 2 do
		local offset = if upright then CFrame.new(-0.08, 0.28 - line * 0.21, -0.04)
			else CFrame.new(-0.07, 0.036, -0.24 + line * 0.19)
		local size = if upright then Vector3.new(0.83 - line * 0.12, 0.025, 0.012)
			else Vector3.new(0.83 - line * 0.12, 0.012, 0.025)
		piece(parent, "Linha da anotação", pose * offset, size, ink, Enum.Material.SmoothPlastic, false)
	end
	local anchor = Instance.new("Attachment")
	anchor.Position = if upright then Vector3.new(0, 0, -0.15) else Vector3.new(0, 0.52, 0)
	anchor.Parent = sheet
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ReadCityRecord"
	prompt.ActionText = "Ler"
	prompt.ObjectText = title
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.MaxActivationDistance = 7
	prompt:SetAttribute("CityRecord", copy)
	prompt.Parent = anchor
end

local function tableAt(parent, name, pose, width, depth, height, color)
	piece(parent, name, pose * CFrame.new(0, height - 0.12, 0), Vector3.new(width, 0.24, depth), color, Enum.Material.WoodPlanks)
	for _, x in { -width / 2 + 0.28, width / 2 - 0.28 } do
		for _, z in { -depth / 2 + 0.24, depth / 2 - 0.24 } do
			piece(parent, "Pé", pose * CFrame.new(x, height / 2, z), Vector3.new(0.26, height, 0.26), wood, Enum.Material.Wood)
		end
	end
end

local function chair(parent, pose)
	piece(parent, "Assento", pose * CFrame.new(0, 0.87, 0), Vector3.new(1.55, 0.22, 1.49), pine, Enum.Material.Wood)
	piece(parent, "Base da cadeira", pose * CFrame.new(0, 0.35, 0), Vector3.new(1.08, 0.73, 0.98), wood, Enum.Material.Wood)
	piece(parent, "Encosto", pose * CFrame.new(0, 1.52, 0.64), Vector3.new(1.45, 1.2, 0.2), wood, Enum.Material.Wood)
end

local function bed(parent, pose, cover)
	piece(parent, "Estrado", pose * CFrame.new(0, 0.46, 0), Vector3.new(3.85, 0.88, 5.7), wood, Enum.Material.WoodPlanks)
	piece(parent, "Cabeceira", pose * CFrame.new(0, 1.05, 2.79), Vector3.new(3.85, 2.08, 0.25), wood, Enum.Material.WoodPlanks)
	piece(parent, "Colchão", pose * CFrame.new(0, 1.08, 0), Vector3.new(3.67, 0.35, 5.43), cream, Enum.Material.Fabric)
	piece(parent, "Coberta", pose * CFrame.new(0.02, 1.3, -0.64), Vector3.new(3.72, 0.12, 3.91), cover, Enum.Material.Fabric, false)
	piece(parent, "Travesseiro", pose * CFrame.new(0, 1.37, 1.9), Vector3.new(2.6, 0.22, 1.0), paper, Enum.Material.Fabric, false)
end

local function cabinet(parent, name, pose, width, height, color)
	piece(parent, name, pose * CFrame.new(0, height / 2, 0), Vector3.new(width, height, 1.3), color, Enum.Material.Wood)
	for _, x in { -width / 4, width / 4 } do
		piece(parent, "Porta do armário", pose * CFrame.new(x, height / 2, -0.68),
			Vector3.new(width / 2 - 0.12, height - 0.15, 0.12), pine, Enum.Material.WoodPlanks, false)
		piece(parent, "Puxador", pose * CFrame.new(x * 0.4, height / 2, -0.77), Vector3.new(0.13, 0.27, 0.12),
			iron, Enum.Material.Metal, false)
	end
end

local function shelf(parent, pose, width, colors)
	piece(parent, "Fundo da estante", pose * CFrame.new(0, 1.75, 0.6), Vector3.new(width, 3.5, 0.24), wood, Enum.Material.Wood)
	for _, side in { -1, 1 } do
		piece(parent, "Lateral da estante", pose * CFrame.new(side * width / 2, 1.75, 0),
			Vector3.new(0.15, 3.5, 1.25), wood, Enum.Material.Wood)
	end
	for row = 0, 2 do
		local y = 0.42 + row * 1.33
		piece(parent, "Prateleira", pose * CFrame.new(0, y, 0), Vector3.new(width, 0.15, 1.25), pine, Enum.Material.WoodPlanks)
		for _, item in { -1, 1 } do
			local height = 0.31 + 0.12 * ((row + item) % 3)
			piece(parent, "Embalagem", pose * CFrame.new(item * width * 0.27, y + 0.08 + height / 2, -0.1),
				Vector3.new(0.48 + 0.09 * row, height, 0.46), colors[(row + item) % #colors + 1], Enum.Material.SmoothPlastic, false)
		end
	end
end

local function fabric(parent, name, pose, width, depth, color)
	piece(parent, name, pose * CFrame.new(0, 0.026, 0), Vector3.new(width, 0.052, depth), color, Enum.Material.Fabric, false)
end

local function light(parent, pose)
	local fixture = piece(parent, "Luminária interna", pose, Vector3.new(1.25, 0.27, 1.25), cream, Enum.Material.Glass, false)
	local bulb = Instance.new("PointLight")
	bulb.Brightness = 0.65
	bulb.Range = 17
	bulb.Color = amber
	bulb.Parent = fixture
end

local function makeWindow(parent, frame, centerX, bottom, top, width)
	local height = top - bottom
	local pose = frame * CFrame.new(centerX, (bottom + top) / 2, 0.24)
	local pane = piece(parent, "Vidraça", pose, Vector3.new(width, height, 0.15),
		Color3.fromRGB(113, 132, 136), Enum.Material.Glass)
	pane.Transparency = 0.72
	for _, side in { -1, 1 } do
		piece(parent, "Moldura", pose * CFrame.new(side * width / 2, 0, 0),
			Vector3.new(0.18, height + 0.22, 0.58), pine, Enum.Material.Wood)
		piece(parent, "Peitoril", pose * CFrame.new(0, side * height / 2, 0),
			Vector3.new(width + 0.18, 0.19, 0.68), pine, Enum.Material.Wood)
	end
	piece(parent, "Travessa da vidraça", pose, Vector3.new(0.14, height, 0.24), pine, Enum.Material.Wood, false)
end

local function shell(parent, frame, width, depth, height, exterior, upper)
	local wall = 0.48
	local door = 4.9
	local doorTop = 6.7
	local windowWidth = width * 0.24
	local function band(low, high, openings)
		local edge = -width / 2
		local function segment(untilX)
			if untilX - edge > 0.03 then
				piece(parent, "Fachada", frame * CFrame.new((edge + untilX) / 2, (low + high) / 2, wall / 2),
					Vector3.new(untilX - edge, high - low, wall), exterior, Enum.Material.Brick)
			end
		end
		for _, opening in openings do
			segment(opening[1])
			edge = opening[2]
		end
		segment(width / 2)
	end

	local entrance = { -door / 2, door / 2 }
	local function windowsAt(center, low, high)
		local openings = {}
		for _, side in { -1, 1 } do
			local x = side * center
			table.insert(openings, { x - windowWidth / 2, x + windowWidth / 2 })
			makeWindow(parent, frame, x, low, high, windowWidth)
		end
		return openings
	end
	local ground = windowsAt(width * 0.28, 2.6, 5.4)
	band(0, 2.6, { entrance })
	band(2.6, 5.4, { ground[1], entrance, ground[2] })
	band(5.4, doorTop, { entrance })
	if height > 12 then
		local low = height - 4.55
		local high = height - 2.05
		band(doorTop, low, {})
		band(low, high, windowsAt(width * 0.25, low, high))
		band(high, height, {})
	else
		band(doorTop, height, {})
	end
	for _, side in { -1, 1 } do
		piece(parent, "Parede lateral", frame * CFrame.new(side * (width - wall) / 2, height / 2, depth / 2),
			Vector3.new(wall, height, depth), exterior, Enum.Material.Brick)
		piece(parent, "Batente", frame * CFrame.new(side * door / 2, doorTop / 2, 0.16),
			Vector3.new(0.18, doorTop, 0.72), pine, Enum.Material.Wood)
	end
	piece(parent, "Parede dos fundos", frame * CFrame.new(0, height / 2, depth - wall / 2),
		Vector3.new(width, height, wall), exterior, Enum.Material.Brick)
	piece(parent, "Forro", frame * CFrame.new(0, height - 0.32, depth / 2),
		Vector3.new(width, 0.33, depth), cream, Enum.Material.WoodPlanks)
	local floorMaterial = if height > 12 and not upper then Enum.Material.Marble else Enum.Material.WoodPlanks
	piece(parent, "Piso interno", frame * CFrame.new(0, -0.12, depth / 2),
		Vector3.new(width, 0.36, depth), if floorMaterial == Enum.Material.Marble then cream else pine, floorMaterial)
	piece(parent, "Soleira", frame * CFrame.new(0, -0.16, -0.74), Vector3.new(door + 0.25, 0.36, 1.7), stone)
	local doorPose = frame * CFrame.new(door / 2 - 0.24, doorTop / 2, 1.95) * CFrame.Angles(0, math.rad(-8), 0)
	piece(parent, "Porta entreaberta", doorPose, Vector3.new(0.18, doorTop - 0.18, 3.75), wood, Enum.Material.WoodPlanks, false)
	piece(parent, "Maçaneta", doorPose * CFrame.new(-0.15, -0.46, 1.35), Vector3.new(0.18, 0.17, 0.4), iron, Enum.Material.Metal, false)
	light(parent, frame * CFrame.new(0, if upper then 6.15 else math.min(height - 0.7, 7.6), depth * 0.46))
end

local function stairs(parent, frame, width, depth)
	local upperHeight = 6.75
	local stairX = -width / 2 + 2.6
	local stairWidth = 4.05
	local startZ = 4.1
	local endZ = depth - 2.75
	local stairLength = endZ - startZ
	local steps = 12
	local tread = stairLength / steps
	for step = 1, steps do
		local rise = upperHeight * step / steps
		piece(parent, "Degrau", frame * CFrame.new(stairX, rise / 2, startZ + (step - 0.5) * tread),
			Vector3.new(stairWidth, rise, tread + 0.005), pine, Enum.Material.WoodPlanks)
	end
	local edge = stairX + stairWidth / 2 + 0.16
	piece(parent, "Piso superior", frame * CFrame.new((edge + width / 2) / 2, upperHeight - 0.16, depth / 2),
		Vector3.new(width / 2 - edge, 0.32, depth), pine, Enum.Material.WoodPlanks)
	piece(parent, "Patamar superior", frame * CFrame.new((-width / 2 + edge) / 2, upperHeight - 0.16, (endZ + depth) / 2),
		Vector3.new(width / 2 + edge, 0.32, depth - endZ), pine, Enum.Material.WoodPlanks)
	piece(parent, "Passarela frontal", frame * CFrame.new((-width / 2 + edge) / 2, upperHeight - 0.16, startZ / 2),
		Vector3.new(width / 2 + edge, 0.32, startZ), pine, Enum.Material.WoodPlanks)
	piece(parent, "Guarda-corpo", frame * CFrame.new(edge + 0.11, upperHeight + 1.2, (endZ + startZ) / 2),
		Vector3.new(0.19, 0.2, stairLength), wood, Enum.Material.Wood)
	for _, z in { startZ + 0.12, (startZ + endZ) / 2, endZ - 0.12 } do
		piece(parent, "Pilar do guarda-corpo", frame * CFrame.new(edge + 0.11, upperHeight + 0.6, z),
			Vector3.new(0.19, 1.2, 0.19), wood, Enum.Material.Wood)
	end
	piece(parent, "Guarda-corpo frontal", frame * CFrame.new(stairX, upperHeight + 0.64, startZ - 0.08),
		Vector3.new(stairWidth + 0.27, 1.28, 0.16), wood, Enum.Material.Wood)
	light(parent, frame * CFrame.new(0, 13.75, depth * 0.65))
	return frame * CFrame.new(0, upperHeight, 0)
end

local function dwelling(parent, frame, width, depth, color)
	fabric(parent, "Tapete gasto", frame * CFrame.new(0, 0.061, depth * 0.37), 4.4, 3.1, color)
	bed(parent, frame * CFrame.new(-width / 2 + 3.2, 0.06, depth - 4.1), color)
	cabinet(parent, "Guarda-roupa", frame * CFrame.new(width / 2 - 2.1, 0.06, depth - 1.35), 2.85, 4.35, wood)
	local desk = frame * CFrame.new(width / 2 - 2.9, 0.06, depth * 0.54)
	tableAt(parent, "Mesa", desk, 3.7, 2.45, 2.12, pine)
	chair(parent, desk * CFrame.new(-0.23, 0, -2.2) * CFrame.Angles(0, math.pi, 0))
	return desk * CFrame.new(0, 2.16, -0.42)
end

local function belongings(parent, frame, width, depth, name)
	local corner = frame * CFrame.new(-width / 2 + 2.1, 0.07, 3.1)
	if name == "Casa verde" then
		local coat = Color3.fromRGB(80, 108, 145)
		piece(parent, "Cabide de Mateus", corner * CFrame.new(-1.62, 4.05, 0), Vector3.new(0.2, 0.33, 1.4), pine, Enum.Material.Wood)
		piece(parent, "Casaco azul no cabide", corner * CFrame.new(-1.26, 3.24, 0),
			Vector3.new(0.39, 1.71, 0.83), coat, Enum.Material.Fabric, false)
		for _, z in { -0.51, 0.51 } do
			piece(parent, "Manga do casaco", corner * CFrame.new(-1.28, 3.16, z),
				Vector3.new(0.33, 1.12, 0.23), coat, Enum.Material.Fabric, false)
		end
	elseif name == "Casa de esquina" then
		tableAt(parent, "Mesa de massa", corner, 2.8, 2.05, 2.06, pine)
		piece(parent, "Tábua enfarinhada", corner * CFrame.new(0.08, 2.106, 0), Vector3.new(1.85, 0.09, 1.28), paper, Enum.Material.Wood)
		for _, x in { -0.45, 0.48 } do
			local loaf = piece(parent, "Pão coberto de farinha", corner * CFrame.new(x, 2.24, -0.08),
				Vector3.new(0.62, 0.39, 0.74), Color3.fromRGB(192, 143, 84), Enum.Material.Sand, false)
			loaf.Shape = Enum.PartType.Ball
		end
	elseif name == "Casa dos fundos" then
		fabric(parent, "Tapetinho de Bia", corner, 2.6, 2.28, Color3.fromRGB(146, 94, 88))
		for height, tint in { brick, pine, teal } do
			piece(parent, "Bloco de madeira", corner * CFrame.new((height - 2) * 0.06, (height - 0.43) * 0.36, 0.23)
				* CFrame.Angles(0, height * 0.17, 0), Vector3.new(0.41, 0.36, 0.41), tint, Enum.Material.Wood, false)
		end
	else
		local bowl = piece(parent, "Pote de água do cachorro", corner * CFrame.Angles(0, 0, math.pi / 2),
			Vector3.new(0.23, 1.12, 1.12), teal, Enum.Material.Metal, false)
		bowl.Shape = Enum.PartType.Cylinder
		piece(parent, "Coleira reserva", frame * CFrame.new(-width / 2 + 0.69, 2.9, depth * 0.35),
			Vector3.new(0.22, 1.1, 0.35), brick, Enum.Material.Leather, false)
	end
end

local function merchant(parent, frame, width, depth, kind)
	local counterZ = depth * 0.66
	local counter = frame * CFrame.new(1.1, 0.06, counterZ)
	tableAt(parent, "Balcão", counter, width * 0.62, 1.95, 2.65, wood)
	fabric(parent, "Capacho", frame * CFrame.new(0, 0.061, 2.1), 3.35, 2.05, teal)

	if kind == "mercearia" then
		shelf(parent, frame * CFrame.new(-width / 2 + 1.14, 0.06, depth * 0.36) * CFrame.Angles(0, -math.pi / 2, 0),
			5.5, { teal, paper, brick })
		shelf(parent, frame * CFrame.new(width / 2 - 1.14, 0.06, depth * 0.36) * CFrame.Angles(0, math.pi / 2, 0),
			5.5, { cream, brick, sage })
		piece(parent, "Caixa registradora", counter * CFrame.new(-2.7, 2.92, 0.11), Vector3.new(1.13, 0.56, 0.85), iron,
			Enum.Material.Metal)
	elseif kind == "farmacia" then
		shelf(parent, frame * CFrame.new(-3.4, 0.06, depth - 1.21), 5.45, { paper, cream, teal })
		shelf(parent, frame * CFrame.new(3.4, 0.06, depth - 1.21), 5.45, { paper, teal, iron })
		cabinet(parent, "Arquivo de receitas", frame * CFrame.new(-width / 2 + 1.32, 0.06, 3.7)
			* CFrame.Angles(0, -math.pi / 2, 0), 3.2, 3.8, teal)
		piece(parent, "Estojo de primeiros socorros", counter * CFrame.new(3.1, 2.87, 0), Vector3.new(1.49, 0.44, 0.77),
			teal, Enum.Material.Metal)
	elseif kind == "correios" then
		for _, x in { -4, 4 } do
			shelf(parent, frame * CFrame.new(x, 0.06, depth - 1.23), 5.65, { pine, sand, paper })
		end
		for _, parcel in { { -3.65, 0.42, 0.14 }, { -1.9, 0.3, -0.15 }, { 3.85, 0.55, 0.14 } } do
			piece(parent, "Encomenda devolvida", counter * CFrame.new(parcel[1], 2.65 + parcel[2] / 2, parcel[3]),
				Vector3.new(1.16, parcel[2], 0.8), sand, Enum.Material.Cardboard)
		end
	else
		for _, x in { -3.15, 2.8 } do
			cabinet(parent, "Chaves dos quartos", frame * CFrame.new(x, 0.06, depth - 1.13), 3.7, 3.3, wood)
		end
		for _, x in { -2.4, -2.1, -1.8 } do
			piece(parent, "Chave devolvida", counter * CFrame.new(x, 2.68, 0.17),
				Vector3.new(0.28, 0.06, 0.39), iron, Enum.Material.Metal, false)
		end
	end
	return counter * CFrame.new(0.78, 2.69, -0.26)
end

local lots = {
	{ "Mercearia", "mercearia", "Caderno de Rosa",
		"Deixei água no balcão para a fila da praça. Saiu tudo em minutos. O caminhão do viaduto não chegou, e quando o céu clareou de novo só dava para ouvir os vidros tremendo.", brick },
	{ "Sobrado", "sobrado", "Diário de Lia",
		"Meu pai subiu para ajeitar a antena. Do quarto vi a coisa abrir uma fenda, bem por cima da colina. Quando voltei a olhar, ele ainda segurava a antena na mesma posição.", teal },
	{ "Casa verde", "casa", "Bilhete de Joana",
		"Mateus, deixei a porta aberta e seu casaco azul no cabide. A gente vai esperar na praça até chamarem o último ônibus.", teal },
	{ "Casa de esquina", "casa", "Receita de Dona Nair",
		"Pão de domingo: separar dois para o carteiro. Se a sirene tocar outra vez, levar só os remédios. A massa pode ficar na mesa.", brick },
	{ "Farmácia", "farmacia", "Registro de Clara",
		"Anotei que a pele do Olavo ficou cinza primeiro onde a luz batia. Na hora em que a fenda fechou, parou de avançar. Deixei minhas medições com a equipe do posto.", teal },
	{ "Correios", "correios", "Última rota de Bento",
		"Rua baixa interrompida. Levei o malote dos moradores pela estrada do viaduto. O posto é o último ponto respondendo no rádio.", cream },
	{ "Casa dos fundos", "casa", "Lista de Olavo",
		"Chaves, remédio da mãe, rádio de pilha. Brinquedos da Bia no bolso de fora. Bento disse para seguir a placa do viaduto se a praça esvaziar.", sage },
	{ "Pensão", "pensao", "Livro de hóspedes de Célia",
		"Quarto 3, equipe do posto. Saíram antes da sirene e pediram que eu guardasse os mapas. Três hóspedes voltaram para buscar as chaves. Só ouvi dois passos na escada depois disso.", brick },
	{ "Casa do fim da rua", "casa", "Carta de Miguel",
		"Daqui de casa dava para ver as luzes do posto piscando. Se o rádio da oficina voltar a pegar, procure por eles. Levei o cachorro e deixei nossa chave no lugar de sempre.", teal },
}

local originalParts = {
	Alvenaria = true, ["Rodapé"] = true, Entrada = true, Vidro = true, Batente = true, Peitoril = true,
	["Vitrine fechada"] = true,
}
local buildings = {}
for _, lot in lots do
	local name, use, title, memo, accent = table.unpack(lot)
	local original = city:FindFirstChild(name)
	assert(original and original:IsA("Model"), "Lote ausente: " .. name)
	local mass = original:FindFirstChild("Alvenaria")
	assert(mass and mass:IsA("BasePart"), "Fachada ausente: " .. name)
	local width, height, depth = mass.Size.X, mass.Size.Y, mass.Size.Z
	local frame = mass.CFrame * CFrame.new(0, -height / 2, -depth / 2)
	local upper = use == "sobrado" or use == "pensao"
	local interior = group("Interior")
	shell(interior, frame, width, depth, height, mass.Color, upper)
	local threshold = Instance.new("Attachment")
	threshold.Name = "EntradaInterior"
	threshold.Position = Vector3.new(0, 2.2, 0)
	threshold.Parent = interior.Soleira
	local upperFrame = if upper then stairs(interior, frame, width, depth) else nil
	local notePose
	if use == "sobrado" then
		local tablePose = frame * CFrame.new(3.6, 0.06, 5.0)
		tableAt(interior, "Mesa de jantar", tablePose, 4.6, 2.7, 2.16, pine)
		chair(interior, tablePose * CFrame.new(0, 0, 2.1))
		bed(interior, upperFrame * CFrame.new(-0.6, 0, depth - 4.8), accent)
		local desk = upperFrame * CFrame.new(width / 2 - 2.66, 0, 6)
		tableAt(interior, "Escrivaninha de Lia", desk, 3.35, 2.1, 2.12, pine)
		notePose = desk * CFrame.new(0, 2.16, -0.32)
	elseif use == "casa" then
		notePose = dwelling(interior, frame, width, depth, accent)
		belongings(interior, frame, width, depth, name)
		plaque(interior, "Retrato e nome da família", frame * CFrame.new(width / 2 - 2.65, 4.7, depth - 0.55),
			3.5, 1.1, if name == "Casa verde" then "Joana e Mateus" elseif name == "Casa de esquina" then "Cozinha da Nair"
				elseif name == "Casa dos fundos" then "Olavo e Bia" else "Miguel e André", wood, cream)
	else
		notePose = merchant(interior, frame, width, depth, use)
		if use == "pensao" then
			bed(interior, upperFrame * CFrame.new(4.7, 0, depth - 4.75), accent)
			bed(interior, upperFrame * CFrame.new(4.7, 0, 5.5), teal)
			cabinet(interior, "Armário dos hóspedes", upperFrame * CFrame.new(-2.6, 0, depth - 1.14), 3.0, 4.1, wood)
		end
	end
	record(interior, notePose * CFrame.Angles(0, math.rad(-8), 0), title, memo)
	table.insert(buildings, { model = original, interior = interior })
end

local homeInterior = group("Objetos dos moradores")
local homeFrame = home.Assoalho.CFrame * CFrame.new(0, home.Assoalho.Size.Y / 2, 0)
local homeDesk = homeFrame * CFrame.new(-0.32, 0, 5.8)
tableAt(homeInterior, "Mesa com rádio", homeDesk, 4.3, 2.35, 2.18, wood)
piece(homeInterior, "Rádio de pilha", homeDesk * CFrame.new(-1.13, 2.55, 0.09),
	Vector3.new(1.21, 0.73, 0.64), iron, Enum.Material.Metal)
piece(homeInterior, "Antena", homeDesk * CFrame.new(-1.46, 3.3, 0.12) * CFrame.Angles(0, 0, math.rad(-20)),
	Vector3.new(0.06, 1.4, 0.06), stone, Enum.Material.Metal, false)
record(homeInterior, homeDesk * CFrame.new(0.85, 2.22, -0.4), "Bilhete de Nina",
	"Deixei a chave na oficina. A praça ficou vazia antes do amanhecer. Se ouvir a sirene, procure a loja do posto no pé do viaduto. Nem dentro do carro a gente escapa do Olho.")

local garageInterior = group("Bancada de Nina")
local workbench = street * CFrame.new(-9.65, 0, 19.6)
tableAt(garageInterior, "Bancada de manutenção", workbench, 5.7, 2.45, 2.45, pine)
piece(garageInterior, "Estojo de ferramentas", workbench * CFrame.new(-1.65, 2.73, 0),
	Vector3.new(1.75, 0.55, 0.98), brick, Enum.Material.Metal)
record(garageInterior, workbench * CFrame.new(0.72, 2.49, -0.56), "Caderno da oficina",
	"A tampa dourada fica atrás, do lado direito. Deixei combustível para passar do viaduto. Se a pedra começar a subir pelas pernas, entre na loja e espere passar. — Nina")

local plaza = group(originalPlaza.Name)
local square = street * CFrame.new(46.5, 0.05, -79.3)
local function plazaPart(name, x, y, z, sx, sy, sz, color, material, solid)
	return piece(plaza, name, square * CFrame.new(x, y, z), Vector3.new(sx, sy, sz), color, material, solid)
end

plazaPart("Piso de pedra", 0, -0.12, 0, 41, 0.44, 18, stone, Enum.Material.Pavement)
plazaPart("Acesso pelo passeio", -26.25, -0.1, -3.2, 12.9, 0.36, 4.1, stone, Enum.Material.Pavement)
for _, z in { -7.8, 7.8 } do
	plazaPart("Faixa de ladrilhos", 0, 0.106, z, 40.2, 0.023, 0.42, sand, Enum.Material.Slate, false)
end
for _, x in { -16, -12, -8, 8, 12, 16 } do
	plazaPart("Junta da calçada", x, 0.107, 0, 0.045, 0.023, 17.3, ink, Enum.Material.Slate, false)
end
for _, z in { -4.9, 0, 4.9 } do
	plazaPart("Junta da calçada", 0, 0.108, z, 39.4, 0.024, 0.049, ink, Enum.Material.Slate, false)
end

local fountain = square * CFrame.new(-2, 0.1, 0)
local function drum(name, pose, diameter, height, tint)
	local part = piece(plaza, name, pose * CFrame.Angles(0, 0, math.pi / 2),
		Vector3.new(height, diameter, diameter), tint, Enum.Material.Slate)
	part.Shape = Enum.PartType.Cylinder
end
drum("Degrau do chafariz", fountain * CFrame.new(0, 0.14, 0), 9.2, 0.28, sand)
drum("Fundo seco do chafariz", fountain * CFrame.new(0, 0.33, 0), 7.95, 0.18, stone)
drum("Pedestal", fountain * CFrame.new(0, 1.05, 0), 1.85, 1.52, stone)
drum("Taça inferior", fountain * CFrame.new(0, 1.95, 0), 3.15, 0.38, sand)
drum("Coluna", fountain * CFrame.new(0, 2.52, 0), 0.52, 1.15, stone)
drum("Taça superior", fountain * CFrame.new(0, 3.16, 0), 1.72, 0.32, sand)
for edge = 0, 11 do
	local pose = fountain * CFrame.Angles(0, edge * math.pi / 6, 0) * CFrame.new(0, 0.75, -4.02)
	piece(plaza, "Borda do chafariz", pose, Vector3.new(2.15, 0.96, 0.54), stone, Enum.Material.Slate)
	piece(plaza, "Capeamento", pose * CFrame.new(0, 0.53, 0), Vector3.new(2.19, 0.21, 0.64), sand, Enum.Material.Slate)
end
for _, detail in { { -1.4, -1.5, 19 }, { 2.3, 0.55, -21 }, { -2.3, 1.4, -35 } } do
	local pose = fountain * CFrame.new(detail[1], 0.44, detail[2]) * CFrame.Angles(0, math.rad(detail[3]), 0)
	piece(plaza, "Ladrilho solto", pose, Vector3.new(0.62, 0.055, 0.59), sand, Enum.Material.Slate, false)
end
plaque(plaza, "Placa da praça", fountain * CFrame.new(0, 0.84, -4.34), 2.55, 0.48, "PRAÇA DOS IPÊS", iron, paper)

local function bench(pose)
	piece(plaza, "Assento", pose * CFrame.new(0, 0.89, 0), Vector3.new(4.6, 0.21, 1.61), pine, Enum.Material.WoodPlanks)
	for _, height in { 1.47, 1.76 } do
		piece(plaza, "Ripa do encosto", pose * CFrame.new(0, height, 0.72),
			Vector3.new(4.6, 0.18, 0.2), pine, Enum.Material.WoodPlanks)
	end
	for _, leg in { -1.7, 1.7 } do
		piece(plaza, "Pé de ferro", pose * CFrame.new(leg, 0.49, 0), Vector3.new(0.25, 0.95, 1.25), iron, Enum.Material.Metal)
		piece(plaza, "Apoio do encosto", pose * CFrame.new(leg, 1.22, 0.72), Vector3.new(0.19, 1.36, 0.17), iron, Enum.Material.Metal)
	end
end
bench(square * CFrame.new(-10.3, 0.1, -4.48) * CFrame.Angles(0, math.rad(-59), 0))
bench(square * CFrame.new(4.14, 0.1, 5.65) * CFrame.Angles(0, math.rad(28), 0))

for _, tree in { { -16.7, 4.65, -16 }, { 16.95, 4.3, 24 } } do
	local pose = square * CFrame.new(tree[1], 0.08, tree[2]) * CFrame.Angles(0, math.rad(tree[3]), 0)
	piece(plaza, "Mureta do canteiro", pose * CFrame.new(0, 0.25, 0), Vector3.new(4.65, 0.5, 3.78), brick, Enum.Material.Brick)
	piece(plaza, "Terra ressecada", pose * CFrame.new(0, 0.51, 0), Vector3.new(4.12, 0.12, 3.23), wood, Enum.Material.Ground)
	piece(plaza, "Tronco do ipê", pose * CFrame.new(0, 3.68, 0) * CFrame.Angles(0, 0, math.rad(7)),
		Vector3.new(0.57, 6.3, 0.6), wood, Enum.Material.Wood)
	for _, branch in { { -1.24, 4.51, -0.1, 34 }, { 0.85, 5.17, 0.18, -47 }, { -0.69, 6.48, 0, 18 } } do
		piece(plaza, "Galho do ipê", pose * CFrame.new(branch[1], branch[2], branch[3])
			* CFrame.Angles(0, 0, math.rad(branch[4])), Vector3.new(0.23, 2.65, 0.26), wood, Enum.Material.Wood)
	end
end

local shelter = square * CFrame.new(12.2, 0.1, -4.6) * CFrame.Angles(0, math.pi, 0)
for _, x in { -4.8, 4.8 } do
	for _, z in { -1.9, 1.9 } do
		piece(plaza, "Coluna do abrigo", shelter * CFrame.new(x, 2.5, z),
			Vector3.new(0.24, 5.2, 0.25), iron, Enum.Material.Metal)
	end
end
piece(plaza, "Cobertura do ponto", shelter * CFrame.new(0, 5.16, 0) * CFrame.Angles(math.rad(4), 0, 0),
	Vector3.new(10.5, 0.22, 4.5), teal, Enum.Material.Metal)
piece(plaza, "Painel traseiro do ponto", shelter * CFrame.new(0, 2.1, 1.95),
	Vector3.new(9.45, 4.0, 0.19), iron, Enum.Material.Metal)
bench(shelter * CFrame.new(0.15, 0, 0.83))
plaque(plaza, "Placa do embarque", shelter * CFrame.new(0, 4.72, -2.18), 9.2, 0.64, "PONTO DE EVACUAÇÃO", teal, paper)
record(plaza, shelter * CFrame.new(3.83, 2.48, 1.79), "Lista do último ônibus",
	"Embarcaram Joana, Mateus e os vizinhos da rua baixa. Bento segue a pé com o malote. Quando a luz voltou, a fila se espalhou. O segundo ônibus ficou sem motorista.", true)

local board = square * CFrame.new(-14.55, 0.1, -4.85) * CFrame.Angles(0, math.pi, 0)
for _, x in { -2.25, 2.25 } do
	piece(plaza, "Suporte do mural", board * CFrame.new(x, 1.9, 0.08), Vector3.new(0.24, 3.8, 0.21), wood, Enum.Material.Wood)
end
piece(plaza, "Mural de recados", board * CFrame.new(0, 2.58, 0), Vector3.new(5.0, 2.64, 0.26), pine, Enum.Material.WoodPlanks)
plaque(plaza, "Título do mural", board * CFrame.new(0, 3.55, -0.16), 3.9, 0.53, "AVISOS DA PRAÇA", teal, paper)
record(plaza, board * CFrame.new(0, 2.53, -0.19), "Comunicado da defesa civil",
	"Ao ouvir a sirene, procure abrigo. No Posto do Viaduto, entre na loja. A cobertura das bombas não protege. A rota para a Torre do Eclipse continua sob o viaduto.", true)
for _, x in { -1.62, 1.61 } do
	piece(plaza, "Retalho de cartaz", board * CFrame.new(x, 2.58, -0.17) * CFrame.Angles(0, 0, x * 0.08),
		Vector3.new(0.72, 0.92, 0.025), if x > 0 then cream else sand, Enum.Material.SmoothPlastic, false)
end

for _, bag in { { 7.9, 0.71, 1.1, 17, brick }, { 10.8, 0.57, 2.03, -22, teal }, { 13.6, 0.73, 1.12, 32, wood } } do
	local pose = square * CFrame.new(bag[1], bag[2], bag[3]) * CFrame.Angles(0, math.rad(bag[4]), 0)
	piece(plaza, "Mala abandonada", pose, Vector3.new(1.54, 1.03, 0.69), bag[5], Enum.Material.Fabric, false)
	piece(plaza, "Alça", pose * CFrame.new(0, 0.58, 0), Vector3.new(0.48, 0.18, 0.16), ink, Enum.Material.SmoothPlastic, false)
end
for _, p in { { 7.7, 4.4 }, { 10.21, 5.08 }, { 12.81, 5.64 } } do
	plazaPart("Poste da fila", p[1], 0.77, p[2], 0.14, 1.36, 0.14, iron, Enum.Material.Metal, false)
	plazaPart("Base do poste", p[1], 0.15, p[2], 0.49, 0.11, 0.49, iron, Enum.Material.Metal, false)
end

local archive = Instance.new("Folder")
archive.Name = "CityOpening_BeforeInteriors"
for _, entry in buildings do
	local backup = Instance.new("Folder")
	backup.Name = entry.model.Name
	backup.Parent = archive
	for _, item in entry.model:GetChildren() do
		if originalParts[item.Name] then
			item.Parent = backup
		end
	end
	entry.interior.Parent = entry.model
end
originalPlaza.Parent = archive
archive.Parent = storage
plaza.Parent = city
homeInterior.Parent = home
garageInterior.Parent = garage
city:SetAttribute("InteriorsReady", true)
return "Praça, dez interiores no bairro e bancada da oficina montados."
