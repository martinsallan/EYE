-- Run in Edit after importing eye-salvage-car.glb with its scene-origin pivot.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")
local vehicle = workspace.TheEyeChapter01.Vehicle
assert(not vehicle:FindFirstChild("Bodywork"), "O veículo já tem uma carroceria.")
local body = assert(workspace:FindFirstChild("THE EYE · Veículo"), "Importe eye-salvage-car.glb.")
assert(body:IsA("Model"), "Importe a hierarquia do GLB como um modelo.")

local nose = assert(body:FindFirstChild("Capô e frente em cunha_Node"))
local cap = assert(body:FindFirstChild("Tampa de abastecimento_Node"))
local wheels = {}
for _, axle in { { "dianteira", -2.82 }, { "traseira", 2.82 } } do
	for _, side in { { "esquerda", -3.67 }, { "direita", 3.67 } } do
		local wheel = assert(body:FindFirstChild("Roda " .. axle[1] .. " " .. side[1] .. "_Node"))
		wheels[wheel] = CFrame.new(side[2], 0.69, axle[2])
	end
end

local _, size = body:GetBoundingBox()
assert((size - Vector3.new(8.7, 4.23, 9.49)).Magnitude < 0.2, "Importe o modelo na escala Stud.")
local importedPivot = body:GetPivot()
local noseOffset = importedPivot:PointToObjectSpace(nose:GetBoundingBox().Position)
assert(math.abs(noseOffset.X) < 0.25 and math.abs(noseOffset.Z) > 2, "Confira a orientação do GLB.")
local vehiclePivot = vehicle:GetPivot()
local alignment = if noseOffset.Z > 0 then CFrame.Angles(0, math.pi, 0) else CFrame.identity
body:PivotTo(vehiclePivot * alignment)
for _, part in body:GetDescendants() do
	if part:IsA("BasePart") then
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
	end
end
for wheel, offset in wheels do
	wheel.WorldPivot = vehiclePivot * offset
	wheel:SetAttribute("Wheel", true)
end

local refuel = Instance.new("Attachment")
refuel.Name = "FuelFiller"
refuel.Parent = cap:FindFirstChildWhichIsA("MeshPart", true)
refuel.WorldPosition = vehiclePivot:PointToWorldSpace(Vector3.new(1.32, 2.38, 3.28))
body.Name = "Bodywork"
body.Parent = vehicle
for _, part in { vehicle.Chassis, vehicle.DriverSeat, vehicle.PassengerSeat } do
	part.Transparency = 1
end
