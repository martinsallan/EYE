-- Rode em Edit depois de FixCitySurfaceOverlaps.luau.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")

local TARGET_SCALE = 1.3
local FULL_WIDTH_DISTANCE = 225
local NARROW_WIDTH_DISTANCE = 320

local scene = workspace.TheEyeChapter01
local workshop = scene.Workshop
local city = workshop.CityOpening
assert(city:GetAttribute("SurfaceOverlapsFixed"), "Corrija primeiro as junções do bairro.")
if city:GetAttribute("OpeningCityScale") == TARGET_SCALE then
	return "O bairro já está na escala de 130%."
end

local route = scene.Route
local origin = route.Waypoints["001"].Position
local direction = (route.Waypoints["002"].Position - origin).Unit
local factor = TARGET_SCALE / city:GetScale()
local spawn = scene.WorkshopSpawn
local homeFloor = city["Casa do jogador"]["Paredes e assoalho"].Assoalho
local floorPosition = homeFloor.CFrame:PointToWorldSpace(Vector3.new(0, homeFloor.Size.Y / 2, 0))
local windowStart = city:GetAttribute("WindowStart")
local windowEnd = city:GetAttribute("WindowEnd")
assert(typeof(windowStart) == "CFrame" and typeof(windowEnd) == "CFrame", "Pontos da câmera ausentes.")

local eyeModel = route:FindFirstChild("ColossalEye")
local seam = eyeModel and eyeModel:FindFirstChild("UpperSeam")
local eye = if seam and seam:IsA("BasePart") then seam.Position else route.EyeMarker.Position

local apron
local nearestApronDistance = 60
for _, item in workshop:GetChildren() do
	if item:IsA("BasePart") and item.Name == "Apron" then
		local distance = (item.Position - origin).Magnitude
		if distance < nearestApronDistance then
			nearestApronDistance = distance
			apron = item
		end
	end
end
assert(apron, "Pátio da oficina inicial ausente.")
local garage, sign = workshop.Garage, workshop.WorkshopSign

local function scaledPosition(position)
	return origin + (position - origin) * factor
end

local function scaledPose(pose)
	return pose.Rotation + scaledPosition(pose.Position)
end

local function scaleAroundRoad(model)
	local destination = scaledPose(model:GetPivot())
	model:ScaleTo(model:GetScale() * factor)
	model:PivotTo(destination)
end

scaleAroundRoad(city)

-- O modelo temporário aplica a escala em conjunto e preserva os pais originais.
local workshopGroup = Instance.new("Model")
workshopGroup.WorldPivot = CFrame.new(origin)
for _, item in { garage, apron, sign } do
	item.Parent = workshopGroup
end
scaleAroundRoad(workshopGroup)
for _, item in workshopGroup:GetChildren() do
	item.Parent = workshop
end
workshopGroup:Destroy()

for _, part in scene.Road:GetChildren() do
	if part:IsA("BasePart") and (part.Name == "Pavement" or part.Name == "Undercut" or part.Name == "CenterStripe") then
		local distance = (part.Position - origin):Dot(direction)
		if distance >= 0 and distance < NARROW_WIDTH_DISTANCE then
			local progress = math.clamp((distance - FULL_WIDTH_DISTANCE) / (NARROW_WIDTH_DISTANCE - FULL_WIDTH_DISTANCE), 0, 1)
			local widthScale = 1 + (factor - 1) * (1 - progress)
			part.Size = Vector3.new(part.Size.X * widthScale, part.Size.Y, part.Size.Z)
		end
	end
end

local function eyeHeightPosition(position)
	local newPosition = scaledPosition(position)
	local newFloor = scaledPosition(floorPosition)
	return Vector3.new(newPosition.X, newFloor.Y + position.Y - floorPosition.Y, newPosition.Z)
end

spawn.CFrame = scaledPose(spawn.CFrame)
city:SetAttribute("WindowStart", CFrame.lookAt(eyeHeightPosition(windowStart.Position), eye - Vector3.yAxis * 65))
city:SetAttribute("WindowEnd", CFrame.lookAt(eyeHeightPosition(windowEnd.Position), eye))
city:SetAttribute("OpeningCityScale", TARGET_SCALE)

return { scale = TARGET_SCALE, roadTransition = NARROW_WIDTH_DISTANCE }
