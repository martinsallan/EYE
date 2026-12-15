-- O estado compacto viaja com o veículo persistente. A sucata pode sair do streaming.
local C, V = CFrame.new, Vector3.new
local function wreck(scene, vehicle, frame)
	local body = vehicle.Bodywork:Clone()
	body.Name = "Carcaça"
	body.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	body:PivotTo(frame * vehicle:GetPivot():ToObjectSpace(vehicle.Bodywork:GetPivot()))
	for _, part in body:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.Color = part.Color:Lerp(Color3.fromHex("946654"), 0.63)
		end
	end
	-- O volume termina antes da tampa e deixa acesso pelo para-choque.
	local hull = Instance.new("Part")
	hull.Name = "Casco"
	hull:SetAttribute("FuelWreck", true)
	hull.Anchored = true
	hull.Transparency = 1
	hull.Size = V(8.3, 2.48, 8.95)
	hull.CFrame = frame * C(0, 0.82, 0)
	hull.Parent = body
	body.Parent = scene
	return body:FindFirstChild("FuelFiller", true).WorldPosition
end

return function(scene, vehicle, filler, cfg)
	local network = Instance.new("Folder")
	network.Name = "FuelNetwork"
	local cans, defaults, sources = {}, {}, {}
	local function node(id, kind, at, mount)
		assert(not network:FindFirstChild(id), "Ponto de combustível repetido: " .. id)
		local point = Instance.new("Folder")
		point.Name = id
		point:SetAttribute("Kind", kind)
		point:SetAttribute("At", at)
		point:SetAttribute("Mount", mount)
		point.Parent = network
		return point
	end
	local function can(id, frame, amount)
		assert(amount >= 0 and amount <= cfg.Capacity)
		local item = node(id, "Can")
		item:SetAttribute("Capacity", cfg.Capacity)
		table.insert(cans, item)
		defaults[item] = { amount = amount, origin = frame }
	end
	local function source(def, kind, frame)
		local point = node(def.Id, kind, frame)
		point:SetAttribute("Capacity", def.Reserve)
		sources[point] = def
		return point
	end
	node("Filler", "Tank", nil, vehicle:GetPivot():ToObjectSpace(filler.WorldCFrame))
	for index, mount in cfg.Slots do
		node("Rack" .. index, "Rack", nil, mount)
	end
	for _, marker in scene.Route.Resources.Fuel:GetChildren() do
		marker.Transparency = 1
		local amount = cfg.Road[marker.Name] or marker:GetAttribute("InitialFuel")
		if amount then
			can(marker.Name, marker.CFrame, amount)
		end
	end
	for _, site in cfg.Stations do
		local station = scene
		for _, key in site.Path do
			station = station[key]
		end
		local origin = station:GetPivot()
		for _, def in site.Cans do
			can(def.Id, origin * def.At, def.Amount)
		end
		for _, def in site.Pumps do
			local pump = station[def.Model]
			local part = pump.Bomba
			local outlet = part.CFrame * C(0.76, -0.04, -part.Size.Z / 2 - 0.52)
			local point = source(def, "Pump", outlet)
			local switch = node(def.Id .. "Switch", "Switch", origin * def.Switch)
			switch:SetAttribute("Link", point.Name)
			point:SetAttribute("Dial", pump.Ponteiro.CFrame)
			pump.Ponteiro.Transparency = 1
		end
		for _, def in site.Wrecks do
			local frame = origin * def.At
			local cap = wreck(scene, vehicle, frame)
			source(def, "Wreck", (frame.Rotation + cap) * C(0, 0.23, 1.45))
		end
	end
	return network, cans, defaults, sources
end
