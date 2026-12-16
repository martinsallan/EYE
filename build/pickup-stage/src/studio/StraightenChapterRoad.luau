-- Migração única em Edit, depois de BuildChapterTerrain e dos acabamentos da cidade.
-- Execute novamente se interrompida entre blocos. A rota antiga guia o Terrain até o fim.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning())
local scene = workspace.TheEyeChapter01
local route = scene.Route
local landscape = scene.Landscape
local state = landscape.TerrainAuthoring
assert(state:GetAttribute("Ready") and not state:GetAttribute("StraightRoad"))
local nodes = route.Waypoints:GetChildren()
table.sort(nodes, function(a, b) return a.Name < b.Name end)
table.insert(nodes, route.Arrival)
local origin = nodes[1].Position
local axis = CFrame.lookAt(origin, nodes[2].Position)
assert(#nodes == 148 and axis.LookVector.Z < -0.99999 and nodes[#nodes].Position.Y > origin.Y + 70)

local distances = { 0 }
local segments = {}
for i = 2, #nodes do
	local p, q = nodes[i-1].Position, nodes[i].Position
	local span = (q - p) * Vector3.new(1, 0, 1)
	distances[i] = distances[i-1] + (q - p).Magnitude
	segments[i-1] = { p = p, span = span, dot = span:Dot(span) }
end
local length = distances[#nodes]
local function straight(d)
	return axis * CFrame.new(0, 0, -d)
end

local function original(d)
	for i, seg in segments do
		if distances[i+1] >= d then
			local a = (d - distances[i]) / (distances[i+1] - distances[i])
			return CFrame.lookAlong(seg.p:Lerp(nodes[i+1].Position, a), nodes[i+1].Position - seg.p)
		end
	end
	return nodes[#nodes].CFrame
end

local function project(point)
	local best, side, at = math.huge
	for i, seg in segments do
		local delta = (point - seg.p) * Vector3.new(1, 0, 1)
		local t = math.clamp(delta:Dot(seg.span) / seg.dot, 0, 1)
		local gap = delta - seg.span * t
		if gap.Magnitude < best then
			best = gap.Magnitude
			side = gap:Dot(seg.span.Unit:Cross(Vector3.yAxis))
			at = distances[i] + t * (distances[i+1] - distances[i])
		end
	end
	return side, at
end

local road = { Pavement = {}, Undercut = {}, CenterStripe = {}, Embankment = {} }
for _, part in scene.Road:GetChildren() do
	local _, d = project(part.Position)
	table.insert(road[part.Name], { part = part, d = d })
end
for _, list in road do
	table.sort(list, function(a, b) return a.d < b.d end)
end
assert(#road.Pavement == #segments and #road.Undercut == #segments and #road.CenterStripe == 74)

local function smooth(a, b, v)
	local t = math.clamp((v-a)/(b-a), 0, 1)
	return t*t*(3-2*t)
end

-- Cristas em coordenadas laterais e distância percorrida. Mantém a garganta
-- baixa à direita e eleva o corte à esquerda na antiga subida.
local ridges = {
	{-149, 323, 144, 231, 48}, {190, 383, 170, 124, 61},
	{-170, 616, 151, 195, 59}, {160, 725, 167, 146, 53},
	{-196, 930, 170, 200, 52}, {172, 1060, 152, 181, 45},
	{-142, 1250, 158, 192, 57}, {185, 1350, 150, 160, 44},
	{-120, 1510, 145, 160, 64}, {-157, 1710, 170, 185, 79},
	{-142, 1950, 145, 164, 69}, {215, 2130, 155, 171, 60},
}
local plots = {
	{355, -34, 45, 29}, {925, -70, 67, 63},
	{1570, -16, 31, 20}, {length, -32, 33, 28},
}
local function profile(x, d, radius)
	local side = math.abs(x)
	local noise = math.noise(x/112, -d/112, 2.7)
	local detail = math.noise(x/30, -d/30, 9.1)
	local hill = 0
	for _, ridge in ridges do
		local core = 1 - ((x-ridge[1])/ridge[3])^2 - ((d-ridge[2])/ridge[4])^2
		if core > 0 then hill += core^1.65 * ridge[5] end
	end
	local cut = smooth(1300, 1740, d)
	local canyon = smooth(27, 102, x) * cut
	local h = 4 + noise*16 + detail*6 + hill
	h += (math.max(-3.8, noise*3 + detail - 3) - h)*canyon
	local ditch = math.max(0, 1-math.abs(x-47-math.noise(d/96, 5.1)*14)/10)
		* smooth(360, 470, d) * (1-smooth(1310, 1500, d))
	h = -0.5 + (h+0.5)*smooth(24, 103, radius) - 2.65*ditch
	for _, plot in plots do
		local edge = math.max(plot[2]-x, x-plot[3], math.abs(d-plot[1])-plot[4])
		h = -0.51 + (h+0.51)*smooth(0, 32, edge)
	end
	h = -0.86 + (h+0.86)*smooth(18, 25, radius)
	h += (-2-h)*smooth(360, 408, radius)
	local mat = Enum.Material.Ground
	if radius < 25 or ditch > 0.15 then
		mat = Enum.Material.Sandstone
	elseif (hill > 24 or (cut > 0.46 and canyon < 0.87)) and detail > -0.14 then
		mat = if noise > 0 then Enum.Material.Rock else Enum.Material.Slate
	elseif d >= 445 and noise*0.45 + detail > 0.13 then
		mat = Enum.Material.Grass
	end
	return origin.Y + math.max(-4.2, h), mat
end

-- Mesmo leito de rocha, raio e grade de BuildChapterTerrain. Fora do novo
-- corredor, retirar somente as colunas contínuas da base gerada do capítulo.
local terrain = workspace.Terrain
local base = math.floor((origin.Y - 22)/4)*4
local tiles = {}
local size = 112
for z = -1792, 448, size do
	for x = -1232, 672, size do
		local cx, cz = x+56, z+56
		local old = {}
		for _, seg in segments do
			local dx, dz = cx-seg.p.X, cz-seg.p.Z
			if dx*dx+dz*dz < 510^2 then table.insert(old, seg) end
		end
		if #old > 0 or math.abs(cx-origin.X) < 490 then
			table.insert(tiles, {x=x, z=z, old=old})
		end
	end
end
local function wasLand(tile, x, z)
	for _, seg in tile.old do
		local dx, dz = x-seg.p.X, z-seg.p.Z
		local t = math.clamp((dx*seg.span.X + dz*seg.span.Z)/seg.dot, 0, 1)
		if (dx-t*seg.span.X)^2 + (dz-t*seg.span.Z)^2 <= 408^2 then return true end
	end
	return false
end

local function reshape(tile)
	local region = Region3.new(Vector3.new(tile.x, base, tile.z), Vector3.new(tile.x+size, 200, tile.z+size))
	local mats, occ = terrain:ReadVoxels(region, 4)
	local changed = false
	for i, column in ipairs(occ) do
		local wx = tile.x + i*4 - 2
		local x = wx-origin.X
		for k = 1, size/4 do
			local wz = tile.z + k*4 - 2
			local d = origin.Z-wz
			-- Preservar a praça, os quintais e o afloramento da saída.
			local weight = smooth(267, 375, d)
			weight *= 1 - smooth(45, 72, -x)*(1-smooth(377, 450, d))
			if weight == 0 then continue end
			local radius = math.sqrt(x*x + math.max(0, d-length)^2)
			local top = #column
			while top > 0 and column[top][k] == 0 do top -= 1 end
			if top > 0 then
				if not wasLand(tile, wx, wz) or mats[i][1][k] ~= Enum.Material.Rock then continue end
				local generated = true
				for j = 1, top do
					if (j < top and column[j][k] < 1) or mats[i][j][k] == Enum.Material.Water then
						generated = false
						break
					end
				end
				if not generated then continue end
			elseif radius > 408 then
				continue
			end
			local layers, mat = 0, Enum.Material.Air
			if radius <= 408 then
				local h, surface = profile(x, d, radius)
				layers, mat = (h-2-base)/4, surface
				if weight < 1 and top > 0 then
					local old = top-1+column[top][k]
					layers = old+(layers-old)*weight
					if weight < 0.5 then mat = mats[i][top][k] end
				end
			elseif weight < 1 then
				layers = (top-1+column[top][k])*(1-weight)
				mat = mats[i][top][k]
			end
			for j = 1, math.max(top, math.ceil(layers)) do
				column[j][k] = math.clamp(layers-j+1, 0, 1)
				mats[i][j][k] = if j > math.ceil(layers) then Enum.Material.Air
					elseif layers-j >= 1 then Enum.Material.Rock else mat
			end
			changed = true
		end
	end
	if changed then terrain:WriteVoxels(region, 4, mats, occ) end
end

local cursor = state:GetAttribute("StraightTile") or 1
local limit = tonumber((...)) or #tiles
for i = cursor, #tiles do
	if i >= cursor + limit then return {done=i-1, total=#tiles} end
	reshape(tiles[i])
	state:SetAttribute("StraightTile", i+1)
	if i%6 == 0 then task.wait() end
end

-- Os comprimentos reais incluem a antiga rampa. Cada peça ocupa exatamente
-- seu intervalo, sem as sobreposições antes necessárias nas curvas.
for i, entry in road.Pavement do
	local d = (distances[i]+distances[i+1])/2
	local span = distances[i+1]-distances[i]
	for _, part in {entry.part, road.Undercut[i].part} do
		local surface = if part.Name == "Pavement" then 0 else -0.1
		local first = if i == 1 then (if surface == 0 then 0.95 else 1.2) else 0
		part.Size = Vector3.new(part.Size.X, 1.35, span+first)
		part.CFrame = straight(d-first/2)*CFrame.new(0, surface-0.675, 0)
	end
	if i%2 == 1 then
		road.CenterStripe[(i+1)/2].part.CFrame = straight(d)*CFrame.new(0, 0.018, 0)
	end
end

local archive = Instance.new("Folder")
archive.Name = "Chapter01_SlopeSupports"
archive.Parent = game.ServerStorage
for _, entry in road.Embankment do entry.part.Parent = archive end
scene.ViaductAscent.StationFoundation.Parent = archive

local function move(item, delta)
	if item:IsA("Model") or item:IsA("BasePart") then
		item:PivotTo(delta*item:GetPivot())
	elseif item:IsA("Folder") then
		for _, child in item:GetChildren() do move(child, delta) end
	end
end
local function shift(d)
	return straight(d)*original(d):Inverse()
end
local exit, town, last, finish = shift(355), shift(925), shift(1570), shift(length)
for _, item in scene.Workshop:GetChildren() do
	if item.Name == "FirstFuelBay" or item.Name == "FuelSign"
		or (item.Name == "Apron" and (item.Position-origin).Magnitude > 200) then
		move(item, exit)
	end
end
move(scene.PetrifiedVillage, town)
for _, item in scene.ViaductAscent:GetChildren() do
	local fuel = item.Name == "LastFuelSign" or (item.Name == "Apron" and item.Size.X == 22)
	move(item, if fuel then last else finish)
end
for _, part in route.Resources:GetDescendants() do
	if part:IsA("BasePart") then
		move(part, if part.Name == "ExitFuel" then exit elseif part.Name == "AscentFuel" then last else town)
	end
end
for _, part in landscape["Atmosfera do capítulo"]:GetDescendants() do
	if part:IsA("BasePart") then
		local delta = ({ FirstFuelBay=exit, Store=town, ArrivalStation=finish })[part.Name]
		if delta then move(part, delta) end
	end
end

-- A lateral do prédio antigo ocupava os dois studs finais da faixa esquerda.
local setback = CFrame.new(-3, 0, 0)
move(scene.ViaductAscent.ArrivalStation, setback)
move(landscape["Atmosfera do capítulo"]["Luzes de serviço"].ArrivalStation, setback)
for _, pad in scene.ViaductAscent:GetChildren() do
	if pad.Name == "Apron" and pad.Size.X == 39 then
		pad.Size += Vector3.new(6, 0, 0)
		pad.Position -= Vector3.new(3, 0, 0)
	end
end

local cast = RaycastParams.new()
cast.FilterType = Enum.RaycastFilterType.Include
cast.FilterDescendantsInstances = {terrain}
-- Enterre os pés dos pilares sem deslocar o tabuleiro.
for _, pier in scene.ViaductAscent.ViaductLandmark:GetChildren() do
	if pier.Name == "ViaductPier" then
		local top = pier.Position.Y + pier.Size.Y/2
		local bottom = origin.Y - 6
		pier.Size = Vector3.new(pier.Size.X, top-bottom, pier.Size.Z)
		pier.Position = Vector3.new(pier.Position.X, (top+bottom)/2, pier.Position.Z)
	end
end
for _, zone in landscape["Vegetação e marcos"]:GetChildren() do
	for _, model in zone:GetChildren() do
		local pivot = model:GetPivot()
		local x, d = project(pivot.Position)
		if origin.Z-pivot.Z < 267 then continue end
		local frame = original(d)
		local yaw = CFrame.lookAlong(frame.Position, frame.LookVector*Vector3.new(1,0,1))
		local target = straight(d)*CFrame.new(x, 0, 0)
		local hit = workspace:Raycast(target.Position+Vector3.yAxis*200, -Vector3.yAxis*230, cast)
		if hit then
			model:PivotTo(CFrame.new(hit.Position)*yaw.Rotation:Inverse()*pivot.Rotation)
		end
	end
end

for i, node in nodes do node.CFrame = straight(distances[i]) end
local sky = Vector3.new(-711, 950, -3300)
route.EyeMarker.Position = sky
route.ColossalEye:PivotTo(CFrame.lookAlong(sky, sky-straight(length/2).Position))
state:SetAttribute("StraightRoad", true)
state:SetAttribute("StraightTile", nil)
return {length=length, arrival=tostring(route.Arrival.Position)}
