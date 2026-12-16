-- Executar uma vez em Edit, depois de RemasterRoad. O pivô fica na porta da loja.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning())
local scene = workspace.TheEyeChapter01
local route, ascent = scene.Route, scene.ViaductAscent
local kit = scene["Estrada do viaduto"]
local old, trim = ascent.ArrivalStation, kit.ArrivalStation
local service = scene.Landscape["Atmosfera do capítulo"]["Luzes de serviço"].ArrivalStation
assert(old.Roof and trim.Bomba and trim.VIADUTO and not ascent:FindFirstChild("Saída do posto"))
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local M, hex = Enum.Material, Color3.fromHex
local metal, wood, plaster = M.Metal, M.Wood, M.Concrete
local iron, brass, ivory = hex("343238"), hex("BE944D"), hex("F4DCAA")
local teal, rust, paint = hex("49736C"), hex("984737"), hex("EAC398")
local pine, walnut, ash = hex("B78757"), hex("654637"), hex("706877")
local frame = trim:GetPivot() * C(0, 0, 5)
local road = C(route.Arrival.Position)
local apron
for _, part in ascent:GetChildren() do
	if part.Name == "Apron" and (part.Position - road.Position).Magnitude < 8 then
		apron = part
	end
end
assert(apron, "Confira o pátio do posto.")
local function group(parent, name, pivot)
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = pivot
	model.Parent = parent
	return model
end

local function block(parent, name, cf, size, color, material, solid)
	local part = Instance.new("Part")
	part.Name, part.Anchored = name, true
	part.Size, part.CFrame = size, cf
	part.Material, part.Color = material, color
	part.CanCollide, part.CanTouch, part.CanQuery = solid == true, false, solid == true
	part.CastShadow = size.Magnitude > 2
	part.Parent = parent
	return part
end

local function sign(parent, cf, width, height, text, color)
	local panel = trim.VIADUTO:Clone()
	panel.Name, panel.CFrame, panel.Size = text, cf, V(width, height, 0.16)
	panel.Color = color
	panel.SurfaceGui.TextLabel.Text = text
	panel.SurfaceGui.MaxDistance = 175
	panel.Parent = parent
	for _, k in {-1, 1} do
		block(parent, "Filete", cf*C(0, k*(height/2-0.09), -0.1), V(width-0.18, 0.055, 0.06), brass, metal)
	end
end

local function lamp(parent, cf, length, radius)
	block(parent, "Calha", cf*C(0, 0.14, 0), V(length+0.36, 0.24, 0.84), iron, metal)
	local tube = block(parent, "Lâmpada", cf, V(length, 0.17, 0.49), hex("FFD094"), M.Neon)
	local light = Instance.new("PointLight")
	light.Range, light.Brightness = radius, 1.15
	light.Color, light.Parent = hex("FFCF94"), tube
end

local station = group(nil, "ArrivalStation", frame)
local shell = group(station, "Loja", frame)
local canopy = group(station, "Marquise", frame)
local interior = group(station, "Café", frame)
local exit = group(nil, "Saída do posto", road)
-- Piso e cobertura contínuos. O abrigo termina no eixo de cada soleira.
block(shell, "Piso", frame*C(0, -0.21, 11), V(33, 0.66, 23), hex("A58C74"), plaster, true)
block(shell, "Laje", frame*C(0, 10.9, 11), V(33.6, 0.8, 23.6), ash, plaster, true)
local zone = block(station, "Interior", frame*C(0, 5.31, 11), V(32, 10.38, 22), iron, plaster)
zone.Transparency, zone.CastShadow = 1, false
zone:AddTag("EyeShelter")
for i = -3, 3 do
	block(shell, "Junta", frame*C(i*4, 0.126, 11), V(0.04, 0.01, 21), ash, plaster)
end
for i = 1, 5 do
	block(shell, "Junta", frame*C(0, 0.126, i*4), V(31, 0.01, 0.04), ash, plaster)
end

-- A fachada de cada parede aponta para -Z local. Vãos livres até a verga.
local function wall(base, width, openings)
	local function band(name, x, y, z, w, h, d, tint, mat, solid)
		return block(shell, name, base*C(x, y, z), V(w, h, d), tint, mat, solid)
	end
	local function panel(left, right, height)
		local w, x = right-left, (right+left)/2
		band("Reboco", x, height/2, 0, w, height, 0.8, paint, plaster, true)
		band("Barra pintada", x, 1.03, 0, w, 1.94, 0.85, teal, plaster)
		band("Friso", x, 2.22, 0, w, 0.18, 0.87, rust, plaster)
	end
	local cursor = -width/2
	for _, opening in openings do
		local x, w, door = table.unpack(opening)
		panel(cursor, x-w/2, 8.2)
		cursor = x+w/2
		local sill = if door then 0 else 3.1
		for _, k in {-1, 1} do
			band("Batente", x+k*(w/2+0.06), (8.2+sill)/2, 0, 0.3, 8.2-sill, 1.02, walnut, wood)
		end
		band("Verga", x, 8.16, 0, w+0.75, 0.3, 1.04, walnut, wood)
		if door then
			band("Soleira", x, 0.15, 0, w, 0.08, 0.91, brass, metal)
			band("Degrau", x, -0.19, -1.08, w+0.9, 0.48, 1.34, ash, plaster, true)
			sign(shell, base*C(x, 9.04, -0.53), w+0.5, 1.35, "ABRIGO", teal)
		else
			panel(x-w/2, x+w/2, sill)
			band("Peitoril", x, sill, 0, w+0.66, 0.28, 1.36, ivory, plaster, true)
			band("Bandeira", x, 7.08, 0, w, 0.17, 0.29, teal, metal)
			for _, k in {-1, 1} do
				band("Divisão", x+k*w/6, 7.56, 0, 0.11, 0.92, 0.24, teal, metal)
			end
		end
	end
	panel(cursor, width/2, 8.2)
	band("Cinta", 0, 9.35, 0, width, 2.3, 0.8, paint, plaster, true)
	band("Platibanda", 0, 11.45, -0.92, width+1.4, 2.48, 0.32, rust, metal)
	band("Rufo", 0, 12.72, -0.92, width+1.52, 0.18, 0.52, brass, metal)
end

local side = frame*C(16, 0, 11)*R(0, -math.pi/2, 0)
wall(frame, 32.8, {{-9.5, 8}, {0, 7, true}, {9.5, 8}})
wall(side, 21.2, {{-4, 6.5, true}, {5, 7}})
wall(frame*C(-16, 0, 11)*R(0, math.pi/2, 0), 21.2, {{4, 8}})
wall(frame*C(0, 0, 22)*R(0, math.pi, 0), 32.8, {})
sign(shell, side*C(0, 11.53, -1.18), 19, 2.22, "POSTO DO VIADUTO", iron)
sign(shell, frame*C(0, 11.53, -1.18), 20, 2.22, "VIADUTO   •   CAFÉ", iron)
-- Cobertura da bomba, com mãos francesas, emendas e chapa remendada.
block(canopy, "Cobertura", frame*C(0, 10.07, -3.28), V(34, 0.36, 6.68), teal, metal, true)
block(canopy, "Testeira", frame*C(0, 9.92, -6.62), V(34.2, 0.8, 0.26), teal, metal)
block(canopy, "Filete", frame*C(0, 9.71, -6.77), V(34.1, 0.1, 0.08), ivory, metal)
for i = -4, 4 do
	block(canopy, "Nervura", frame*C(i*4, 10.31, -3.47), V(0.14, 0.16, 5.98), iron, metal)
end
block(canopy, "Remendo", frame*C(9.8, 10.27, -4.84), V(3.52, 0.07, 2.74), rust, metal)
for _, k in {-1, 1} do
	local column = frame*C(k*14.94, 0, -5.56)
	block(canopy, "Pilar", column*C(0, 5, 0), V(0.58, 10, 0.58), teal, metal, true)
	block(canopy, "Sapata", column*C(0, 0.68, 0), V(1, 1.42, 1), ash, plaster)
	block(canopy, "Anel", column*C(0, 1.62, 0), V(0.66, 0.32, 0.66), brass, metal)
	block(canopy, "Escora", column*C(-k*1.28, 8.65, 0)*R(0, 0, k*0.74), V(3.6, 0.33, 0.38), iron, metal)
	block(canopy, "Terça", column*C(0, 9.64, 2.46), V(0.46, 0.56, 6.32), iron, metal)
end
local pump = frame*C(-10, 0, -4.4)
local island = group(station, "Bomba mecânica", pump)
block(island, "Ilha", pump*C(-0.41, 0.12, 0), V(6.6, 0.38, 3.7), ash, plaster, true)
local shift = (pump*C(0, 3.21, 0)).Position - trim.Bomba.Position
for _, part in trim:GetChildren() do
	if table.find({"Bomba", "Visor", "Escala", "Ponteiro", "Conexão", "Mangueira"}, part.Name) then
		local copy = part:Clone()
		copy.CFrame += shift
		copy.CanCollide, copy.CanQuery = copy.Name == "Bomba", copy.Name == "Bomba"
		copy.Parent = island
	end
end
local entrance = service:Clone()
entrance.Name, entrance.CFrame, entrance.Parent = "Luz da entrada", frame*C(0, 9.71, -3.82), canopy
lamp(canopy, side*C(-4, 9.98, -0.86), 2.5, 12)

-- Balcão afastado do fundo. Passagem pelas duas pontas e atrás do caixa.
local counter = frame*C(-4, 0, 13.1)
block(interior, "Balcão", counter*C(0, 1.62, 0), V(12, 3, 2.5), teal, M.WoodPlanks, true)
block(interior, "Tampo", counter*C(0, 3.22, 0), V(12.52, 0.31, 2.9), pine, wood, true)
block(interior, "Rodapé", counter*C(0, 0.48, 0), V(12.12, 0.43, 2.64), walnut, wood)
for i = -2, 2 do
	block(interior, "Ripa", counter*C(i*2.42, 1.86, -1.28), V(0.17, 2.39, 0.12), walnut, wood)
end
local register = counter*C(-3.6, 3.37, 0)*R(0, -0.12, 0)
block(interior, "Gaveta", register*C(0, 0.25, 0), V(2.1, 0.5, 1.7), iron, metal)
block(interior, "Caixa", register*C(0, 0.82, -0.24), V(1.89, 0.79, 0.96), rust, metal)
sign(interior, register*C(0, 0.86, -0.77), 1.62, 0.59, "0,00", iron)
for i = -2, 2 do
	block(interior, "Tecla", register*C(i*0.31, 0.57, 0.52), V(0.19, 0.14, 0.21), ivory, metal)
end
for _, x in {-11, 4, 11} do
	local shelf = frame*C(x, 0, 20.74)
	for _, k in {-1, 1} do
		block(interior, "Montante", shelf*C(k*2.88, 3.36, 0), V(0.24, 6.48, 1.39), walnut, wood, true)
	end
	for i = 0, 3 do
		block(interior, "Prateleira", shelf*C(0, 0.87+1.7*i, 0), V(5.67, 0.17, 1.39), pine, wood, true)
	end
	for i, tint in {rust, ivory, teal, brass, iron, rust} do
		local h = 0.72+(i%3)*0.24
		local y = 0.96+1.7*((i+math.abs(x))%3)
		local at = shelf*C(i*0.78-2.7, y+h/2, -0.18)
		block(interior, "Lata", at*R(0, 0, math.pi/2), V(h, 0.62, 0.62), tint, metal).Shape = Enum.PartType.Cylinder
		block(interior, "Rótulo", at, V(0.47, 0.28, 0.65), ivory, M.SmoothPlastic)
	end
end
sign(interior, frame*C(-3.5, 6.56, 21.45), 7.62, 2.64, "CAFÉ   •   PÃO DE QUEIJO", rust)
local tableFrame = frame*C(9.6, 0, 12.55)
block(interior, "Pé da mesa", tableFrame*C(0, 1.45, 0), V(0.65, 2.7, 0.65), iron, metal, true)
block(interior, "Mesa", tableFrame*C(0, 2.9, 0), V(4.42, 0.3, 3.38), pine, wood, true)
for _, k in {-1, 1} do
	local bench = tableFrame*C(0, 0, k*2.63)
	block(interior, "Banco", bench*C(0, 1.54, 0), V(4.2, 0.36, 1.32), rust, wood, true)
	for _, s in {-1, 1} do
		block(interior, "Cavalete", bench*C(s*1.58, 0.76, 0), V(0.3, 1.32, 1.08), walnut, wood, true)
	end
	local cup = tableFrame*C(k*0.77, 3.31, k*0.64)
	block(interior, "Copo", cup*R(0, 0, math.pi/2), V(0.52, 0.46, 0.46), ivory, M.SmoothPlastic).Shape = Enum.PartType.Cylinder
	block(interior, "Café", cup*C(0, 0.27, 0)*R(0, 0, math.pi/2), V(0.035, 0.38, 0.38), walnut, M.SmoothPlastic).Shape = Enum.PartType.Cylinder
	local beam = frame*C(0, 10.18, 11+k*5.8)
	block(interior, "Viga", beam, V(31.2, 0.64, 0.47), walnut, wood)
	lamp(interior, beam*C(-k*4.6, -0.57, 0), 4, 19)
end

-- O pátio original continua sob o asfalto. Preservar a altura de contato das rodas.
block(exit, "Pavement", road*C(0, -0.675, -48), V(21, 1.35, 96), hex("3E3D45"), M.Asphalt, true)
block(exit, "Undercut", road*C(0, -0.775, -56), V(36, 1.35, 80), hex("897866"), plaster, true)
for i = 0, 7 do
	block(exit, "CenterStripe", road*C(0, 0.018, -6-12*i), V(0.35, 0.03, 6), hex("FFBA5A"), plaster)
end
for _, k in {-1, 1} do
	block(exit, "Bordo", road*C(9.93*k, 0.012, -56), V(0.19, 0.026, 80), ivory, plaster)
	for i = 0, 2 do
		local post = road*C(k*13, 0, -44-22*i)
		block(exit, "Balizador", post*C(0, 1.05, 0), V(0.41, 2.38, 0.43), iron, plaster)
		block(exit, "Refletor", post*C(0, 1.98, 0), V(0.45, 0.39, 0.46), ivory, metal)
	end
end

-- Substituir apenas a antiga baia e seu acabamento após preparar o conjunto.
apron.Size = V(62, 1, 43)
apron.CFrame = road*C(-11.5, -0.52, 1)
old:Destroy()
trim:Destroy()
service:Destroy()
station.Parent = ascent
exit.Parent = ascent
return {station = #station:GetDescendants(), exit = #exit:GetDescendants()}
