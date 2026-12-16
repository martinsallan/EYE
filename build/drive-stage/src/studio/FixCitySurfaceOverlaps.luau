-- Rode em Edit depois de OrganizeCityAssets.luau.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")

local scene = workspace.TheEyeChapter01
local city = scene.Workshop.CityOpening
assert(city:GetAttribute("AssetsOrganized"), "Organize os modelos da cidade primeiro.")
if city:GetAttribute("SurfaceOverlapsFixed") then
	return "As junções do bairro já foram corrigidas."
end

local count = 0
local function trim(part, amount, side)
	-- A face oposta à face cortada permanece no lugar.
	part.Size -= amount
	if side then
		part.CFrame *= CFrame.new(-amount * side / 2)
	end
	count += 1
end

local function trimNamed(root, name, amount, side)
	for _, part in root:GetDescendants() do
		if part:IsA("BasePart") and part.Name == name then
			trim(part, amount, side)
		end
	end
end

local function directionSign(value)
	return if value < 0 then -1 else 1
end

local function cutWallEnds(parent, wallThickness)
	trimNamed(parent, "Parede lateral", Vector3.new(0, 0, 2 * wallThickness))
end

local function fixFurniture(parent)
	trimNamed(parent, "Pé", Vector3.new(0, 0.16, 0), 1)
	trimNamed(parent, "Prateleira", Vector3.new(0.14, 0, 0.08))
	trimNamed(parent, "Fundo da estante", Vector3.new(0.16, 0, 0))
	trimNamed(parent, "Cabeceira", Vector3.new(0.09, 0, 0))
	trimNamed(parent, "Encosto", Vector3.new(0, 0, 0.08))
	trimNamed(parent, "Coberta", Vector3.new(-0.08, 0, 0))
end

local function fixRoof(model)
	for _, child in model:GetChildren() do
		if child:IsA("Model") and (child.Name == "Cobertura" or child.Name == "Cobertura da casa") then
			local tiles = {}
			for _, part in child:GetChildren() do
				if part:IsA("BasePart") and part.Name == "Telhado" then
					table.insert(tiles, part)
				end
			end
			if #tiles == 2 then
				-- A cumeeira passa a ter uma única aresta exposta em cada ponta.
				trim(tiles[1], Vector3.new(0, 0, 0.14))
			end
		end
	end
end

local start = scene.Route.Waypoints["001"].Position
local nextPoint = scene.Route.Waypoints["002"].Position
local travel = Vector3.new(nextPoint.X - start.X, 0, nextPoint.Z - start.Z).Unit
local boardingHouse = city["Pensão"]
local backHouse = city["Casa dos fundos"]
local function floorsOverlap(a, b)
	local delta = b.Position - a.Position
	for _, axis in { a.CFrame.RightVector, a.CFrame.ZVector, b.CFrame.RightVector, b.CFrame.ZVector } do
		local reach = (math.abs(axis:Dot(a.CFrame.RightVector)) * a.Size.X
			+ math.abs(axis:Dot(a.CFrame.ZVector)) * a.Size.Z
			+ math.abs(axis:Dot(b.CFrame.RightVector)) * b.Size.X
			+ math.abs(axis:Dot(b.CFrame.ZVector)) * b.Size.Z) / 2
		if math.abs(delta:Dot(axis)) >= reach then
			return false
		end
	end
	return true
end

local boardingFloor = boardingHouse.Interior["Paredes e pisos"]["Piso interno"]
local backFloor = backHouse.Interior["Paredes e pisos"]["Piso interno"]
local movedBoardingHouse = floorsOverlap(boardingFloor, backFloor)
if movedBoardingHouse then
	boardingHouse:PivotTo(boardingHouse:GetPivot() + travel * 17)
end

for _, building in city:GetChildren() do
	local interior = building:FindFirstChild("Interior")
	if interior then
		local shell = interior["Paredes e pisos"]
		cutWallEnds(shell, 0.48)
		for _, name in { "Forro", "Piso interno", "Piso superior" } do
			local floor = shell:FindFirstChild(name)
			if floor then
				trim(floor, Vector3.new(0, 0, 0.16))
				-- Preserve a junta com os patamares do andar superior.
				if name ~= "Piso superior" then
					trim(floor, Vector3.new(0.16, 0, 0))
				else
					trim(floor, Vector3.new(0.08, 0, 0), 1)
				end
			end
		end
		trimNamed(interior, "Patamar superior", Vector3.new(0.08, 0, 0), -1)
		trimNamed(interior, "Patamar superior", Vector3.new(0, 0, 0.08), 1)
		trimNamed(interior, "Passarela frontal", Vector3.new(0.08, 0, 0), -1)
		trimNamed(interior, "Passarela frontal", Vector3.new(0, 0, 0.08), -1)
		trimNamed(interior, "Degrau", Vector3.new(0, 0, 0.005))
		trimNamed(interior, "Pilar do guarda-corpo", Vector3.new(0.03, 0, 0))
		trimNamed(interior, "Batente", Vector3.new(0, 0.055, 0), -1)
		trimNamed(interior, "Batente", Vector3.new(0, 0.055, 0), 1)
		trimNamed(interior, "Moldura", Vector3.new(0, 0.29, 0))
		trimNamed(interior, "Peitoril", Vector3.new(0.08, 0, 0))
		trimNamed(interior, "Travessa da vidraça", Vector3.new(0, 0.13, 0))
		fixFurniture(interior)
		fixRoof(building)
	end
end

local home = city["Casa do jogador"]
local homeShell = home["Paredes e assoalho"]
cutWallEnds(homeShell, 0.6)
trimNamed(homeShell, "Forro", Vector3.new(0.16, 0, 0.16))
for _, part in homeShell:GetChildren() do
	if part:IsA("BasePart") and part.Name == "Alvenaria da fachada" and part.Size.Y < 3.2 then
		trim(part, Vector3.new(0.07, 0, 0))
		if part.Size.X > 5 then
			trim(part, Vector3.new(0.016, 0, 0), 1)
		end
	end
end
trimNamed(home["Entrada da casa"], "Porta aberta", Vector3.new(0, 0.07, 0), -1)
fixRoof(home)
fixFurniture(home["Objetos dos moradores"])

local garage = scene.Workshop.Garage
local rear = garage:FindFirstChild("Back")
if rear then
	for _, side in garage:GetChildren() do
		if side:IsA("BasePart") and side.Name == "Side" then
			local direction = directionSign(side.CFrame:PointToObjectSpace(rear.Position).Z)
			trim(side, Vector3.new(0, 0, rear.Size.Z / 2), direction)
		end
	end
end
fixFurniture(garage["Bancada de Nina"])

local plaza = city["Praça da evacuação"]
local fountain = plaza.Chafariz
trimNamed(fountain, "Borda do chafariz", Vector3.new(0.17, 0, 0))
trimNamed(fountain, "Capeamento", Vector3.new(0.24, 0, 0))
for _, part in plaza["Pavimentação da praça"]:GetChildren() do
	if part:IsA("BasePart") and part.Name == "Junta da calçada" then
		if part.Size.Z > part.Size.X then
			trim(part, Vector3.new(0, 0, 2.25))
		else
			part.CFrame += Vector3.yAxis * 0.025
			count += 1
			trim(part, Vector3.new(0, -0.06, 0), -1)
		end
	end
end
trimNamed(plaza, "Apoio do encosto", Vector3.new(0, 0, 0.045))
trimNamed(plaza, "Poste da fila", Vector3.new(0, 0.04, 0), -1)

local junction = city["Ruas e calçadas"]["Pavimentação"]["Rua transversal"]
junction.CFrame -= Vector3.yAxis * 0.045
count += 1

-- Nos trechos retos do bairro, apare as emendas que a estrada sobrepõe nas curvas.
for _, name in { "Pavement", "Undercut" } do
	local straight = {}
	for _, part in scene.Road:GetChildren() do
		if part:IsA("BasePart") and part.Name == name then
			local distance = (part.Position - start):Dot(travel)
			if distance >= 0 and distance <= 225 and part.CFrame.LookVector:Dot(travel) > 0.999999 then
				table.insert(straight, part)
			end
		end
	end
	table.sort(straight, function(a, b)
		return (a.Position - b.Position):Dot(travel) < 0
	end)
	for i = 2, #straight do
		local a, b = straight[i - 1], straight[i]
		local displacement = b.Position - a.Position
		local distance = displacement:Dot(travel)
		local overlap = (a.Size.Z + b.Size.Z) / 2 - distance
		if overlap > 0.02 and overlap < 3 and (displacement - travel * distance).Magnitude < 0.025 then
			local seamOffset = if name == "Undercut" then 0.075 else 0
			trim(a, Vector3.new(0, 0, overlap / 2 - seamOffset), -1)
			trim(b, Vector3.new(0, 0, overlap / 2 + seamOffset), 1)
		end
	end
end

city:SetAttribute("SurfaceOverlapsFixed", true)
return { piecesAdjusted = count, boardingHouseMoved = movedBoardingHouse }
