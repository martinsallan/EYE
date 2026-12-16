local parts = require(game.ReplicatedStorage.TheEyeShared.WorkshopParts)
local F, R, V = CFrame.new, CFrame.Angles, Vector3.new
local iron, brass = Color3.fromHex("343238"), Color3.fromHex("BE944D")
local teal, ivory = Color3.fromHex("49736C"), Color3.fromHex("F4DCAA")
local rust, amber = Color3.fromHex("944737"), Color3.fromHex("FFBC59")
local cylinder = Enum.PartType.Cylinder

local function plate(part, frame, caption, width)
	local metal = part("Esmalte", frame, V(width, 0.54, 0.06), iron)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.CanvasSize = Vector2.new(width * 100, 54)
	gui.Parent = metal
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.TextColor3, label.TextScaled, label.Font = ivory, true, Enum.Font.Oswald
	label.Text = caption
	label.Parent = gui
	return label
end

local function rack(part, index)
	part("Sapata", F(0, -0.77, 0), V(1.15, 0.086, 1.02), iron)
	for _, s in { -1, 1 } do
		part("Guia", F(s * 0.55, -0.38, 0), V(0.06, 0.78, 0.86), teal)
		part("Cinta", F(s * 0.36, -0.3, 0.36), V(0.11, 0.88, 0.065), iron)
		part("Rebite", F(s * 0.36, -0.63, 0.405) * R(0, math.pi / 2, 0), V(0.055, 0.09, 0.09), brass, cylinder)
	end
	part("Travessa", F(0, -0.25, 0.4), V(1.13, 0.15, 0.1), teal)
	local latch = part("Trava", F(0, -0.25, 0.49), V(0.4, 0.13, 0.1), brass)
	plate(part, F(0, -0.41, -0.39), "0" .. index, 0.65)
	return function(node, frame)
		local locked = node:GetAttribute("Stored")
		latch.CFrame = frame * F(0, -0.25, 0.49) * R(0, 0, if locked then 0 else 1.16)
	end
end

local function breaker(part)
	part("Caixa", F(0, 0, -0.13), V(1.54, 1.52, 0.32), teal)
	part("Canal", F(), V(0.63, 1.1, 0.18), iron)
	plate(part, F(0, 0.99, 0.02), "BOMBA", 1.68)
	for _, s in { -1, 1 } do
		part("Eixo", F(s * 0.49, 0, 0.09), V(0.2, 0.36, 0.36), brass, cylinder)
	end
	local lever = part("Braço", F(), V(0.21, 0.79, 0.18), brass)
	local grip = part("Manopla", F(), V(0.93, 0.23, 0.23), rust, cylinder)
	return function(_, frame, progress)
		local hinge = frame * F(0, 0, 0.1) * R(-0.54 - progress * 1.98, 0, 0)
		lever.CFrame = hinge * F(0, -0.38, 0)
		grip.CFrame = hinge * F(0, -0.74, 0)
	end
end

local function outlet(part, pump)
	local side = if pump then -1 else 1
	local face = if pump then R(0, math.pi, 0) else F()
	if pump then
		part("Base", F(0, 0, 0.46), V(0.75, 1.23, 0.19), teal)
		part("União", F(0, 0, 0.27) * R(0, math.pi / 2, 0), V(0.58, 0.37, 0.37), iron, cylinder)
	else
		part("Linha de retorno", F(0, 0, -0.74) * R(0, math.pi / 2, 0), V(1.5, 0.15, 0.15), iron, cylinder)
		part("Cotovelo", F(0, -0.12, -1.45) * R(0, 0, math.pi / 2), V(0.35, 0.24, 0.24), brass, cylinder)
		for i = 1, 3 do
			part("Faixa", F(-1.26 + i * 0.44, -0.68, -0.22) * R(0, 0, -0.4), V(0.18, 0.53, 0.08), brass)
		end
	end
	part("Registro", F() * R(0, math.pi / 2, 0), V(0.28, 0.49, 0.49), brass, cylinder)
	part("Bico", F(0, -0.18, side * 0.09) * R(0, 0, math.pi / 2), V(0.44, 0.19, 0.19), iron, cylinder)
	local lamp = part("Piloto", F(0, 0, side * 0.16) * R(0, math.pi / 2, 0), V(0.08, 0.33, 0.33), rust, cylinder)
	local label = plate(part, F(if pump then -0.78 else 0, 0.73, if pump then 0.32 else 0) * face, "", 2.15)
	local needle = if pump then part("Ponteiro", F(), V(0.12, 0.88, 0.09), rust) else nil
	local last
	return function(node, _, t)
		local online, busy = node:GetAttribute("Online"), node:GetAttribute("Busy")
		local ratio = node:GetAttribute("Amount") / node:GetAttribute("Capacity")
		local state = if not online
			then "DESLIGADA"
			elseif ratio <= 0 then "ESGOTADO"
			elseif busy then "EM USO"
			elseif pump then "LIGADA"
			else "EXTRAIR"
		if state ~= last then
			label.Text = state
			lamp.Material = if online and ratio > 0 then Enum.Material.Neon else Enum.Material.Metal
			last = state
		end
		lamp.Color = if ratio <= 0
			then iron
			elseif not online then rust
			elseif busy and math.sin(t * 10) > 0 then ivory
			else amber
		if needle then
			local dial = node:GetAttribute("Dial")
			needle.CFrame = dial
				* R(0, 0, 0.54)
				* F(0, -0.36, 0)
				* R(0, 0, 0.9 - (if online then ratio * 1.8 else 0) + (if busy then math.sin(t * 19) * 0.055 else 0))
				* F(0, 0.36, 0)
		end
	end
end

return function(node, frame)
	local kind = node:GetAttribute("Kind")
	local model, part = parts.assembly(kind, frame)
	local update
	if kind == "Rack" then
		update = rack(part, node.Name:sub(5))
	elseif kind == "Switch" then
		update = breaker(part)
	elseif kind == "Tank" then
		part("Centro", F(), V(0.05, 0.05, 0.05), iron).Transparency = 1
		update = function() end
	else
		update = outlet(part, kind == "Pump")
	end
	model.Parent = workspace
	return model, update
end
