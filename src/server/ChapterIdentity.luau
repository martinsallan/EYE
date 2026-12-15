-- Montagem em Edit a partir do pacote aprovado. A cena guarda o resultado.
local storage = game:GetService("ServerStorage")
local parts = require(game.ReplicatedStorage.TheEyeShared.WorkshopParts)
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local scale = 4.4
local steel = Color3.fromHex("443C3B")
local brass = Color3.fromHex("E4AE56")

local function mountPickup(vehicle)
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
	for _, mount in require(game.ReplicatedStorage.TheEyeShared.CycleConfig).Chapter.FuelSystem.Slots do
		part("RackBracket", mount * F(0, -0.37, -0.38), V(0.88, 0.82, 0.49), steel)
	end

	local old = vehicle.Bodywork
	old.WorldPivot = frame
	old.Name, old.Parent = "SalvageBody", storage
	local chassis = vehicle.Chassis
	chassis.Size = V(9.86, 3.65, 24.5)
	chassis.PivotOffset = F(0, -1.78, 0)
	chassis.CFrame = frame * chassis.PivotOffset:Inverse()
	for i, seat in {vehicle.DriverSeat, vehicle.PassengerSeat} do
		local weld = seat.WeldConstraint
		weld.Part1 = nil
		seat.Size = V(2, 0.32, 1.84)
		seat.CanCollide, seat.CanTouch = false, false
		seat.CFrame = frame * F(if i == 1 then -2.06 else 2.06, 4.73, -0.82)
		weld.Part1 = seat
	end
	body.Parent = vehicle
	vehicle:SetAttribute("PickupV01", true)
end

return { mountPickup = mountPickup }
