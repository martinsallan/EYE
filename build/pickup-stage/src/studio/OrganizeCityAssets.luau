-- Rode em Edit depois de BuildCityInteriors.luau.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")

local scene = workspace.TheEyeChapter01
local city = scene.Workshop.CityOpening
assert(city:GetAttribute("InteriorsReady"), "Monte primeiro a praça e os interiores.")
if city:GetAttribute("AssetsOrganized") then
	return "Os modelos da cidade já estão organizados."
end

local count = 0

local function partsNamed(parent, names)
	local lookup = {}
	for _, name in names do
		lookup[name] = true
	end
	local matches = {}
	for _, child in parent:GetChildren() do
		if child:IsA("BasePart") and lookup[child.Name] then
			table.insert(matches, child)
		end
	end
	return matches
end

local function makeModel(parent, name, parts, pivot)
	if #parts == 0 then
		return nil
	end
	local model = Instance.new("Model")
	model.Name = name
	for _, part in parts do
		part.Parent = model
	end
	if pivot then
		model.WorldPivot = pivot
	end
	model.Parent = parent
	count += 1
	return model
end

local function collect(parent, name, names)
	return makeModel(parent, name, partsNamed(parent, names))
end

local function nearest(part, options, maxDistance, horizontal)
	local closest, distance = nil, maxDistance
	for _, option in options do
		local offset = part.Position - option.Position
		local gap = if horizontal then Vector3.new(offset.X, 0, offset.Z).Magnitude else offset.Magnitude
		if gap < distance then
			closest, distance = option, gap
		end
	end
	return closest
end

local function assemble(parent, anchors, accessoryNames, maxDistance, options)
	local byAnchor = {}
	for _, anchor in anchors do
		byAnchor[anchor] = { anchor }
	end
	for _, part in partsNamed(parent, accessoryNames) do
		local anchor = nearest(part, anchors, maxDistance, options and options.horizontal)
		if anchor then
			table.insert(byAnchor[anchor], part)
		end
	end
	local models = {}
	for i, anchor in anchors do
		local name = if options and options.label then options.label(i) else anchor.Name
		local pivot = if options and options.floorPivot then anchor.CFrame * CFrame.new(0, -anchor.Size.Y / 2, 0)
			else anchor.CFrame
		table.insert(models, makeModel(if options and options.destination then options.destination else parent,
			name, byAnchor[anchor], pivot))
	end
	return models
end

local function arrangeRecords(parent)
	local sheets = {}
	for _, part in parent:GetChildren() do
		if part:IsA("BasePart") then
			local prompt = part:FindFirstChild("ReadCityRecord", true)
			if prompt and prompt:IsA("ProximityPrompt") then
				table.insert(sheets, part)
			end
		end
	end
	assemble(parent, sheets, { "Linha da anotação" }, 1.5)
end

local first = scene.Route.Waypoints["001"].Position
local forward = (scene.Route.Waypoints["002"].Position - first).Unit
local streets = city["Ruas e calçadas"]
local poles = partsNamed(streets, { "Poste de iluminação" })
table.sort(poles, function(a, b)
	return (a.Position - first):Dot(forward) < (b.Position - first):Dot(forward)
end)
local lamps = streets:FindFirstChild("Luminárias")
if not lamps then
	lamps = Instance.new("Folder")
	lamps.Name = "Luminárias"
	lamps.Parent = streets
end
assemble(streets, poles, { "Braço da luminária", "Luminária apagada" }, 13, {
	destination = lamps,
	label = function(index)
		return ("Luminária %02d"):format(index)
	end,
	horizontal = true,
	floorPivot = true,
})
collect(streets, "Placa da oficina", { "Placa da oficina", "Poste da oficina" })
collect(streets, "Aviso da evacuação", { "Aviso da evacuação", "Poste do aviso" })
collect(streets, "Placa do Posto do Viaduto", { "Placa da rota", "Poste da rota" })
collect(streets, "Faixa da evacuação", { "Faixa da evacuação", "Poste de evacuação" })
collect(streets, "Travessia de pedestres", { "Faixa de pedestres" })
collect(streets, "Pavimentação", { "Rua transversal", "Calçada", "Calçada da rua transversal", "Calçada da praça",
	"Caminho para a oficina" })

local plaza = city["Praça da evacuação"]
collect(plaza, "Chafariz", { "Degrau do chafariz", "Fundo seco do chafariz", "Pedestal", "Taça inferior", "Coluna",
	"Taça superior", "Borda do chafariz", "Capeamento", "Ladrilho solto", "Placa da praça" })
collect(plaza, "Pavimentação da praça", { "Piso de pedra", "Acesso pelo passeio", "Faixa de ladrilhos", "Junta da calçada" })
collect(plaza, "Fila de embarque", { "Poste da fila", "Base do poste" })
assemble(plaza, partsNamed(plaza, { "Mureta do canteiro" }), { "Terra ressecada", "Tronco do ipê", "Galho do ipê" }, 8, {
	horizontal = true,
	label = function(index)
		return ("Canteiro com ipê %02d"):format(index)
	end,
})
assemble(plaza, partsNamed(plaza, { "Mala abandonada" }), { "Alça" }, 2)
local benches = assemble(plaza, partsNamed(plaza, { "Assento" }), { "Pé de ferro", "Apoio do encosto", "Ripa do encosto" }, 4, {
	label = function(index)
		return ("Banco %02d"):format(index)
	end,
})
arrangeRecords(plaza)
local shelter = collect(plaza, "Ponto de evacuação", { "Coluna do abrigo", "Painel traseiro do ponto", "Cobertura do ponto",
	"Placa do embarque" })
if shelter then
	local roof = shelter:FindFirstChild("Cobertura do ponto")
	local closest, distance = nil, 6
	if roof then
		for _, bench in benches do
			local gap = (bench:GetPivot().Position - roof.Position).Magnitude
			if gap < distance then
				closest, distance = bench, gap
			end
		end
	end
	if closest then
		closest.Parent = shelter
	end
	local register = plaza:FindFirstChild("Lista do último ônibus")
	if register and register:IsA("Model") then
		register.Parent = shelter
	end
end
local noticeBoard = collect(plaza, "Mural da defesa civil", { "Mural de recados", "Suporte do mural", "Título do mural", "Retalho de cartaz" })
local notice = plaza:FindFirstChild("Comunicado da defesa civil")
if noticeBoard and notice and notice:IsA("Model") then
	notice.Parent = noticeBoard
end

local function arrangeFurniture(parent)
	arrangeRecords(parent)
	local tableNames = { "Mesa", "Mesa de jantar", "Escrivaninha de Lia", "Mesa de massa", "Balcão", "Mesa com rádio", "Bancada de manutenção" }
	assemble(parent, partsNamed(parent, tableNames), { "Pé" }, 9)
	local tables = {}
	for _, child in parent:GetChildren() do
		if child:IsA("Model") and table.find(tableNames, child.Name) then
			table.insert(tables, child)
		end
	end
	assemble(parent, partsNamed(parent, { "Assento" }), { "Base da cadeira", "Encosto" }, 3)
	assemble(parent, partsNamed(parent, { "Estrado" }), { "Cabeceira", "Colchão", "Coberta", "Cobertor", "Travesseiro" }, 5, {
		label = function(index)
			return ("Cama %02d"):format(index)
		end,
	})
	assemble(parent, partsNamed(parent, { "Guarda-roupa", "Arquivo de receitas", "Chaves dos quartos", "Armário dos hóspedes" }),
		{ "Porta do armário", "Puxador" }, 3)
	assemble(parent, partsNamed(parent, { "Fundo da estante" }), { "Lateral da estante", "Prateleira", "Embalagem" }, 5, {
		label = function(index)
			return ("Estante %02d"):format(index)
		end,
	})
	collect(parent, "Cabide e casaco", { "Cabide de Mateus", "Casaco azul no cabide", "Manga do casaco" })
	collect(parent, "Massa e pães", { "Tábua enfarinhada", "Pão coberto de farinha" })
	collect(parent, "Brinquedos de Bia", { "Tapetinho de Bia", "Bloco de madeira" })
	collect(parent, "Rádio de pilha", { "Rádio de pilha", "Antena" })
	collect(parent, "Encomendas devolvidas", { "Encomenda devolvida" })
	collect(parent, "Chaves devolvidas", { "Chave devolvida" })
	local onTable = { ["Massa e pães"] = true, ["Rádio de pilha"] = true, ["Encomendas devolvidas"] = true,
		["Chaves devolvidas"] = true, ["Caixa registradora"] = true, ["Estojo de primeiros socorros"] = true,
		["Estojo de ferramentas"] = true }
	for _, child in parent:GetChildren() do
		local sheet = if child:IsA("Model") then child:FindFirstChild(child.Name) else nil
		local isRecord = sheet and sheet:IsA("BasePart") and sheet:FindFirstChild("ReadCityRecord", true)
		if child:IsA("PVInstance") and (onTable[child.Name] or isRecord) then
			local closest, distance = nil, 5
			for _, surface in tables do
				local gap = (child:GetPivot().Position - surface:GetPivot().Position).Magnitude
				if surface ~= child and gap < distance then
					closest, distance = surface, gap
				end
			end
			if closest then
				child.Parent = closest
			end
		end
	end
end

local function arrangeWindows(parent, paneName, frameNames)
	assemble(parent, partsNamed(parent, { paneName }), frameNames, 4, {
		label = function(index)
			return ("Janela %02d"):format(index)
		end,
	})
end

for _, building in city:GetChildren() do
	local interior = building:FindFirstChild("Interior")
	if interior then
		arrangeFurniture(interior)
		arrangeWindows(interior, "Vidraça", { "Moldura", "Peitoril", "Travessa da vidraça" })
		collect(interior, "Entrada", { "Porta entreaberta", "Maçaneta", "Batente", "Soleira" })
		collect(interior, "Escada e patamares", { "Degrau", "Guarda-corpo", "Guarda-corpo frontal", "Pilar do guarda-corpo",
			"Patamar superior", "Passarela frontal" })
		collect(interior, "Paredes e pisos", { "Fachada", "Parede lateral", "Parede dos fundos", "Forro", "Piso interno", "Piso superior" })
		collect(building, "Cobertura", { "Telhado", "Oitão", "Platibanda" })
	end
end

local home = city["Casa do jogador"]
arrangeFurniture(home)
arrangeFurniture(home["Objetos dos moradores"])
arrangeWindows(home, "Vidro", { "Batente", "Peitoril" })
collect(home, "Entrada da casa", { "Porta aberta", "Batente da porta" })
collect(home, "Varanda", { "Varanda", "Degrau", "Pilar da varanda", "Cobertura da varanda", "Luz da varanda" })
collect(home, "Cobertura da casa", { "Telhado", "Oitão", "Chaminé" })
collect(home, "Paredes e assoalho", { "Alvenaria da fachada", "Parede dos fundos", "Parede lateral", "Assoalho", "Forro" })
arrangeFurniture(scene.Workshop.Garage["Bancada de Nina"])

city:SetAttribute("AssetsOrganized", true)
return { newModels = count, lamps = #lamps:GetChildren() }
