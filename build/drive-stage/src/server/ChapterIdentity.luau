local pickup = require(game.ReplicatedStorage.TheEyeShared.PickupGeometry)
-- Montagem em Edit a partir do pacote aprovado. A cena guarda o resultado.
local storage = game:GetService("ServerStorage")
local parts = require(game.ReplicatedStorage.TheEyeShared.WorkshopParts)
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local scale = 4.4
local steel = Color3.fromHex("443C3B")
local brass = Color3.fromHex("E4AE56")

local function assemble(vehicle)
	local source = storage:FindFirstChild("EyePickupV01")
	assert(source, "Importe o modelo 107528246548424 em ServerStorage.EyePickupV01")
	assert(not storage:FindFirstChild("SalvageBody") and vehicle.Bodywork:FindFirstChild("FuelFiller", true))
	local frame = vehicle:GetPivot()
	local body, part = parts.assembly("Bodywork", frame)
	-- O importador gira a frente +X para -X. Centralizar entre eixos
	-- mantém a média das quatro sondas exatamente no pivô do chassi.
	local origin = source.PickupBody_Node:GetPivot()
	local base = frame * F(0, -0.55, 0.08 * scale) * R(0, -math.pi/2, 0)
	for _, name in {"PickupBody", "Glass", "FrontLeft", "FrontRight", "RearLeft", "RearRight"} do
		local original = source[name .. "_Node"][name]
		local localPose = origin:ToObjectSpace(original.CFrame)
		local mesh = original:Clone()
		mesh.Anchored = true
		mesh.CanCollide, mesh.CanTouch, mesh.CanQuery = false, false, false
		mesh.Size = original.Size * scale
		mesh.CFrame = base * (localPose.Rotation + localPose.Position * scale)
		mesh.Color = Color3.new(1, 1, 1)
		if name == "Glass" then
			mesh.Transparency = 0.61
			mesh.Color = Color3.fromHex("617483")
			mesh.CastShadow = false
		else
			assert(mesh.TextureID ~= "", "Falta o atlas de desgaste")
		end
		if name == "Glass" or name == "PickupBody" then
			mesh.Parent = body
		else
			local x = if name:find("Left") then -0.951 else 0.951
			local z = if name:find("Front") then -1.56 else 1.56
			local wheel = Instance.new("Model")
			wheel.Name = name
			wheel.WorldPivot = frame * F(x*scale, 0.5*scale-0.55, z*scale)
			wheel:SetAttribute("Wheel", true)
			mesh.Parent = wheel
			wheel.Parent = body
		end
	end
	assert(math.abs(body.PickupBody.Size.X - 24.96) < 0.1, "Confira a escala do pacote")
	-- Tanque apoiado no piso da caçamba, bocal atravessando a tampa traseira.
	part("Tank", F(1.32, 5.18, 10.85), V(2.62, 1.16, 1.67), Color3.fromHex("824433"))
	for _, x in {0.44, 2.2} do
		part("Strap", F(x, 5.19, 10.85), V(0.16, 1.2, 1.72), steel)
	end
	local function disc(name, z, length, diameter, color)
		return part(name, F(1.32, 5.13, z)*R(0, math.pi/2, 0), V(length, diameter, diameter), color, Enum.PartType.Cylinder)
	end
	disc("Neck", 12.08, 0.93, 0.79, steel)
	disc("Flange", 12.49, 0.19, 1.09, steel)
	local cap = disc("BrassCap", 12.66, 0.2, 0.86, brass)
	local filler = Instance.new("Attachment")
	filler.Name = "FuelFiller"
	filler.Position = V(-0.12, 0, 0)
	filler.Parent = cap
	for _ in pickup.slots do
		part("RackBracket", F(), V(0.88, 0.82, 0.49), steel)
	end

	local old = vehicle.Bodywork
	old.WorldPivot = frame
	old.Name, old.Parent = "SalvageBody", storage
	body.Parent = vehicle
	vehicle:SetAttribute("PickupV01", true)
end

local function mountPickup(vehicle)
	if not vehicle:GetAttribute("PickupV01") then
		assemble(vehicle)
	end
	local frame, body = vehicle:GetPivot(), vehicle.Bodywork
	local ratio = pickup.ratio
	body:ScaleTo(ratio)
	body:PivotTo(frame * F(0, pickup.height(0), 0))
	local index = 0
	for _, bracket in body:GetChildren() do
		if bracket.Name == "RackBracket" then
			index += 1
			bracket.Size = V(0.88, 0.82, 0.49)
			bracket.CFrame = frame * pickup.slots[index] * F(0, -0.37, -0.38)
		end
	end
	local chassis = vehicle.Chassis
	chassis.Size = V(9.86, 3.65, 24.5) * ratio
	chassis.PivotOffset = F(0, -pickup.height(1.78), 0)
	chassis.CFrame = frame * chassis.PivotOffset:Inverse()
	for i, seat in {vehicle.DriverSeat, vehicle.PassengerSeat} do
		local weld = seat.WeldConstraint
		weld.Part1 = nil
		seat.Size = V(2, 0.32, 1.84)
		seat.CanCollide, seat.CanTouch = false, false
		-- Espaço para dois torsos R6 e folga sob o teto.
		local x = math.max(2.02, 2.06 * ratio)
		seat.CFrame = frame * F(if i == 1 then -x else x, pickup.height(4.73) - 0.15, -0.82 * ratio)
		weld.Part1 = seat
	end
	vehicle:SetAttribute("PickupScale", ratio)
end

-- Superfícies externas da v01, em unidades do modelo. O interior fica livre para os R6.
local function mountPanels(vehicle)
	local cabin = require(game.ReplicatedStorage.TheEyeShared.Cabin)
	local function panel(name, x, y, forward, width, height, depth, pitch)
		local part = Instance.new("Part")
		part.Name = name
		part.Anchored, part.CanTouch, part.CastShadow = true, false, false
		part.Transparency = 1
		part.Size = V(width,height,depth)*cabin.unit
		part.CFrame = vehicle:GetPivot()*F(cabin.point(1,x,y,forward))*R(pitch or 0,0,0)
		part.Parent = vehicle
	end
	panel("Roof",0,2.238,0.261,2.107,0.12,0.748)
	panel("Hood",0,1.34,1.665,2.12,0.74,1.57)
	panel("Windshield",0,1.935,0.724,2.02,0.65,0.06,math.rad(29))
	panel("CabBack",0,1.56,-0.118,1.98,1.29,0.08)
	for _, side in {-1,1} do
		panel("CabSide",side*1.04,1.29,0.35,0.1,0.78,1.04)
	end
end

return { mountPickup = mountPickup, mountPanels = mountPanels }
