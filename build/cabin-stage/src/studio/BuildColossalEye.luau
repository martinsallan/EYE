-- Autoria do Olho de THE EYE. Execute no Studio em Edit, após confirmar o place.
local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")
assert(game.PlaceId == 76527856800261 and not RunService:IsRunning(), "Abra o EYE no Studio em Edit.")

local chapter = workspace.TheEyeChapter01
local route = chapter.Route
local model = Instance.new("Model")
model.Name = "ColossalEye"
model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

local RGB = Color3.fromRGB
local radius = 1300
local lidRadius = radius + 44
local center = Vector3.new(0, 0, -radius)
local facing = Vector3.new(-45, -550, 2300)
local position = route.EyeMarker.Position + Vector3.new(-290, 320, -1080)
local anchor = CFrame.lookAlong(position, -facing)
local origin = Instance.new("Part")
origin.Name = "EyeOrigin"
origin.Size = Vector3.one
origin.CFrame = anchor * CFrame.new(center)
origin.Anchored = true
origin.Transparency = 1
origin.CanCollide = false
origin.CanQuery = false
origin.CanTouch = false
origin.Parent = model
model.PrimaryPart = origin

local function sphere(x, y, r)
	return Vector3.new(x, y, math.sqrt(r * r - x * x - y * y) - radius)
end

-- A malha é escrita em coordenadas de autoria e o MeshPart usa o centro de sua caixa.
local function bake(name, material, rows, columns, sample)
	local mesh = assert(AssetService:CreateEditableMesh())
	local points = {}
	for row = 0, rows do
		points[row] = {}
		for column = 0, columns do
			local point, color = sample(row / rows, column / columns)
			points[row][column] = {
				position = point,
				vertex = mesh:AddVertex(point),
				color = mesh:AddColor(color, 1),
			}
		end
	end
	local function triangle(a, b, c)
		local normal = (b.position - a.position):Cross(c.position - a.position)
		if normal.Magnitude < 0.0001 then
			return
		end
		if normal.Z < 0 then
			b, c = c, b
		end
		local face = mesh:AddTriangle(a.vertex, b.vertex, c.vertex)
		mesh:SetFaceColors(face, { a.color, b.color, c.color })
	end
	for row = 1, rows do
		for column = 1, columns do
			local a, b = points[row - 1][column - 1], points[row - 1][column]
			local c, d = points[row][column - 1], points[row][column]
			triangle(a, b, c)
			triangle(b, d, c)
		end
	end

	local offset = mesh:GetCenter()
	for _, vertex in mesh:GetVertices() do
		mesh:SetPosition(vertex, mesh:GetPosition(vertex) - offset)
	end
	local result, content = AssetService:CreateDataModelContentAsync(Content.fromObject(mesh))
	assert(result == Enum.CreateContentResult.Success, tostring(result))
	local part = AssetService:CreateMeshPartAsync(content, {
		CollisionFidelity = Enum.CollisionFidelity.Box,
		RenderFidelity = Enum.RenderFidelity.Precise,
	})
	mesh:Destroy()
	part.Name = name
	part.CFrame = anchor * CFrame.new(offset)
	part.Material = material
	part.Color = Color3.new(1, 1, 1)
	part.Anchored = true
	part.CastShadow = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Parent = model
	return part
end

local stone = Enum.Material.SmoothPlastic
local glow = Enum.Material.Neon
local dark = RGB(19, 12, 22)
local ridge = RGB(113, 62, 63)
local ember = RGB(200, 83, 45)
local ash = RGB(249, 196, 161)

local function eyelid(sign, u, t)
	local x = u * 920
	local seam = -35 * (1 - u * u) + 14 * u
	local angle = math.asin(seam / math.sqrt(lidRadius ^ 2 - x * x)) + sign * 0.213 * t
	local profile = lidRadius + 12 * math.sin(t * 36 + 0.8 * math.sin(u * 21)) * math.sin(math.pi * t)
	local band = math.sqrt(profile * profile - x * x)
	local color = dark:Lerp(ridge, math.clamp(0.29 + 0.22 * math.sin(t * 37 + u * 2)
		+ 0.6 * math.noise(u * 14, t * 8, sign * 0.37), 0, 1))
	local rim = math.exp(-t * 37) * (0.58 + 0.20 * math.noise(u * 11, sign * 0.43))
	return Vector3.new(x, band * math.sin(angle), band * math.cos(angle) - radius), color:Lerp(ember, rim)
end

bake("Sclera", stone, 26, 72, function(t, lateral)
	local u = 2 * lateral - 1
	local x = 835 * u
	local y = (2 * t - 1) * 285 * (1 - 0.7 * math.abs(u) ^ 3)
	local warmth = math.clamp(math.abs(u) ^ 1.8 + math.abs(y / 315) ^ 2, 0, 1)
	local fault = math.abs(math.sin(13 * (u + 0.08 * math.noise(u * 7, t * 4, 2.71)) + y / 65))
	local color = ash:Lerp(RGB(141, 57, 50), warmth * 0.86)
	return sphere(x, y, radius), color:Lerp(ember, 0.22 * (1 - fault) ^ 12)
end)

for _, side in { { "UpperLid", 1 }, { "LowerLid", -1 } } do
	local sign = side[2]
	bake(side[1], stone, 25, 76, function(t, lateral)
		return eyelid(sign, 2 * lateral - 1, t)
	end)

	-- O osso da órbita enquadra a abertura e esconde as pontas das pálpebras.
	bake(side[1] .. "Socket", stone, 20, 96, function(t, lateral)
		local u = 2 * lateral - 1
		local x = 1000 * u
		local arch = math.max(0, 1 - u * u) ^ 0.67
		local inner = (if sign == 1 then 184 else 222) * math.max(0, 1 - (x / 870) ^ 2) ^ 0.76
		local outer = (if sign == 1 then 350 else 282) * arch
			+ arch * (25 * math.sin(u * 12 + sign) + 13 * math.sin(u * 39 - sign))
		local y = 14 * u + sign * (inner + (outer - inner) * t)
		local folds = math.sin(41 * t + 1.55 * math.sin(u * 16 + t * 6))
		local r = radius + 71 + 36 * math.sin(math.pi * t) + 9 * folds * math.sin(math.pi * t)
		local mottling = math.clamp(0.38 + 0.21 * folds + math.noise(u * 17, t * 8, sign * 0.56), 0, 1)
		local color = dark:Lerp(ridge, mottling * (1 - 0.48 * t))
		return sphere(x, y, r), color:Lerp(ember, 0.24 * math.exp(-t * 18))
	end)
end

bake("UpperSeam", glow, 4, 88, function(t, lateral)
	local u = 2 * lateral - 1
	local point = eyelid(1, u, (0.004 + 0.020 * t) * (1 - u * u))
	local color = RGB(72, 28, 33):Lerp(RGB(170, 70, 39), math.sin(math.pi * t) * (1 - u * u))
	return sphere(point.X, point.Y, (point - center).Magnitude + 1.6), color
end)

local gold = RGB(255, 191, 64)
local red = RGB(193, 38, 14)
local limbus = RGB(39, 10, 14)
bake("Iris", glow, 18, 112, function(t, turn)
	local angle = turn * 2 * math.pi
	local wave = math.sin(angle * 17 + 0.7) + 0.4 * math.cos(angle * 31)
	local fibers = math.sin(49 * angle + 5 * t + wave) * 0.46
		+ math.sin(73 * angle - 12 * t) * 0.22
	local r = 171 * t * (1 + 0.027 * wave * t)
	local color = red:Lerp(gold, math.clamp(0.50 + fibers + 0.23 * math.cos(t * 22 - wave), 0, 1))
	local rim = math.clamp((t - 0.83) / 0.17, 0, 1)
	local core = math.clamp((0.38 - t) / 0.38, 0, 1)
	return sphere(r * math.cos(angle), r * math.sin(angle), radius + 7), color:Lerp(limbus, math.max(rim, core))
end)

bake("Pupil", stone, 32, 4, function(t, lateral)
	local y = (2 * t - 1) * 155
	local width = 49 * math.sin(math.pi * t) ^ 1.13
	local x = width * (2 * lateral - 1) + y * 0.075 + 2.5 * math.sin(t * 15)
	return sphere(x, y, radius + 12), RGB(9, 4, 13)
end)

bake("CornealGlint", glow, 14, 4, function(t, lateral)
	local width = 13 * math.sin(math.pi * t) ^ 0.72
	local x = -44 - 21 * t + width * (2 * lateral - 1)
	local y = 109 - 44 * t
	return sphere(x, y, radius + 13), RGB(255, 223, 161):Lerp(gold, t)
end)

-- A montagem só substitui uma versão anterior depois de terminada.
local previous = route:FindFirstChild(model.Name)
if previous then
	previous:Destroy()
end
model.Parent = route

-- Reduz a névoa padrão para a silhueta aparecer desde a oficina.
local atmosphere = game:GetService("Lighting"):FindFirstChildOfClass("Atmosphere")
if atmosphere and math.abs(atmosphere.Density - 0.3) < 0.001 then
	atmosphere.Density = 0.19
end

return model:GetFullName()
