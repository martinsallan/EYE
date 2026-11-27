local RGB = Color3.fromRGB
local NEON = Enum.Material.Neon
local makeCloudLids = require(script.Parent.SkyEyeLids)
local HALF_WIDTH = 920
local SCALE = 0.36
local CORNER = RGB(56, 39, 61)

local SkyEyeModel = {}
SkyEyeModel.Position = Vector3.new(1400, 950, -2640)

local function piece(parent, name, color, material, class)
	local part = Instance.new(class or "Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color = color
	part.Parent = parent
	return part
end

local function triangle(parent, name, color)
	local first = piece(parent, name, color, NEON, "WedgePart")
	local second = piece(parent, name, color, NEON, "WedgePart")
	return {
		first,
		second,
	}
end

-- The altitude to the longest edge divides a triangle into two native wedges.
local function poseTriangle(pair, a, b, c)
	local ab, ac, bc = b - a, c - a, c - b
	local abLength, acLength, bcLength = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abLength > acLength and abLength > bcLength then
		a, c = c, a
	elseif acLength > bcLength then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local back = bc.Unit
	local up = back:Cross(right)
	local height = math.abs(ab:Dot(up))
	pair[1].Size = Vector3.new(0.24, height, math.abs(ab:Dot(back)))
	pair[1].CFrame = CFrame.fromMatrix((a + b) / 2, right, up, back)
	pair[2].Size = Vector3.new(0.24, height, math.abs(ac:Dot(back)))
	pair[2].CFrame = CFrame.fromMatrix((a + c) / 2, -right, up, -back)
end

local function line(part, a, b, width, depth, normal)
	part.Size = Vector3.new(width, depth, (b - a).Magnitude + width * 0.6)
	part.CFrame = CFrame.lookAt((a + b) / 2, b, normal)
end

local function smoothstep(first, last, value)
	local t = math.clamp((value - first) / (last - first), 0, 1)
	return t * t * (3 - 2 * t)
end

local function contour(u)
	local x = u * HALF_WIDTH
	local arch = (1 - u * u) ^ 0.76
	local seam = (-9 + 32 * u + 27 * math.noise(u * 4.3, 1.8, 1.4)
		+ 9 * math.noise(u * 13.8, 2, 1.1)) * arch
	return x, arch, seam
end

-- Recess the middle behind the iris, but bring the corners up to the lid
-- plane so parallax cannot open gaps at the tips when seen from the road.
local LID_DEPTH = 49
local function scleraDepth(u)
	return math.lerp(-10, LID_DEPTH - 2, smoothstep(0.28, 0.80, math.abs(u)))
end

local function makeSclera(parent, frame)
	local sclera = Instance.new("Folder")
	sclera.Name = "Sclera"
	sclera.Parent = parent

	local function edges(u)
		local x, arch, seam = contour(u)
		local z = scleraDepth(u)
		return frame:PointToWorldSpace(SCALE * Vector3.new(x, seam + 175 * arch, z)),
			frame:PointToWorldSpace(SCALE * Vector3.new(x, seam - 138 * arch, z))
	end

	local panels = 44
	local previous = -1
	local top, bottom = edges(-1)
	for index = 1, panels do
		-- Sample more densely near the pointed tear ducts.
		local t = -math.cos(math.pi * index / panels)
		local nextTop, nextBottom = edges(t)
		local mid = (previous + t) / 2
		local corner = smoothstep(0.27, 1, math.abs(mid))
		local grain = 0.5 + 0.5 * math.noise(mid * 4, 1.7, 3.2)
		local color = RGB(131, 90, 84):Lerp(RGB(172, 133, 110), grain):Lerp(RGB(89, 53, 63), corner)
		if index > 1 then
			poseTriangle(triangle(sclera, "ScleraSurface", color), top, nextTop, bottom)
		end
		if index < panels then
			poseTriangle(triangle(sclera, "ScleraSurface", color), nextTop, nextBottom, bottom)
		end
		top, bottom = nextTop, nextBottom
		previous = t
	end

	-- Trace tributaries on the globe itself so the lids uncover them with the iris.
	local random = Random.new(1127)
	local function vesselPoint(x, y)
		local u = x / HALF_WIDTH
		local _, _, seam = contour(u)
		return frame:PointToWorldSpace(SCALE * Vector3.new(x, seam + y, scleraDepth(u) + 1.5))
	end
	for _, side in { -1, 1 } do
		for root = 1, 5 do
			local x = side * random:NextNumber(530, 670)
			local y = (root - 3) * 21 + random:NextNumber(-12, 12)
			local a = vesselPoint(x, y)
			for limb = 1, 5 do
				x -= side * random:NextNumber(58, 86)
				y += random:NextNumber(-19, 21)
				local b = vesselPoint(x, y)
				local width = SCALE * (6 - limb * 0.86)
				local vein = piece(sclera, "Capillary", RGB(96, 55, 59), NEON)
				line(vein, a, b, width, 0.22, frame.ZVector)
				if limb == 2 or limb == 4 then
					local tip = vesselPoint(x - side * 66, y + random:NextNumber(-42, 42))
					line(piece(sclera, "Capillary", vein.Color, NEON), b, tip, width * 0.53, 0.18, frame.ZVector)
				end
				a = b
			end
		end
	end
	return sclera:GetChildren()
end

local function makeIris(parent, frame)
	local iris = Instance.new("Model")
	iris.Name = "Iris"
	iris.WorldPivot = frame

	local function oval(name, color, size, center, tilt, material)
		local part = piece(iris, name, color, material)
		part.Size = SCALE * size
		part.CFrame = frame * CFrame.new(center * SCALE) * CFrame.Angles(0, 0, tilt)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
		return part
	end

	oval("Limbus", RGB(54, 38, 45), Vector3.new(309, 302, 25), Vector3.new(0, 0, 5), 0)
	oval("Copper", RGB(183, 104, 56), Vector3.new(290, 290, 36), Vector3.new(0, 0, 11), 0, NEON)
	local random = Random.new(803)
	local function fiberPoint(radius, angle)
		local z = 13 + 18 * math.sqrt(1 - (radius / 145) ^ 2)
		return frame:PointToWorldSpace(SCALE * Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius, z))
	end
	for index = 1, 46 do
		local angle = 2 * math.pi * (index + random:NextNumber(-0.28, 0.28)) / 46
		local bend = random:NextNumber(-0.14, 0.19)
		local a = fiberPoint(random:NextNumber(28, 73), angle)
		local b = fiberPoint(random:NextNumber(94, 114), angle + bend)
		local c = fiberPoint(random:NextNumber(118, 139), angle + 1.45 * bend)
		local width = SCALE * random:NextNumber(1.6, 5.3)
		local light = random:NextNumber()
		local color = RGB(125, 66, 47):Lerp(RGB(206, 138, 83), light ^ 1.4)
		line(piece(iris, "IrisFiber", color, NEON), a, b, width, 0.36, frame.ZVector)
		line(piece(iris, "IrisFiber", color:Lerp(RGB(137, 77, 54), 0.48), NEON),
			b, c, width * 0.67, 0.36, frame.ZVector)
	end

	local pupil = oval("Pupil", RGB(17, 14, 24), Vector3.new(124, 246, 11), Vector3.new(-3, 0, 34), -0.09)
	oval("CornealReflection", RGB(185, 157, 153), Vector3.new(26, 8, 2), Vector3.new(-28, 42, 41), 0.24)
	oval("CornealReflection", RGB(134, 116, 124), Vector3.new(7, 5, 2), Vector3.new(-48, 37, 40), 0.16)

	iris.Parent = parent
	return iris, pupil
end

function SkyEyeModel.create(frame)
	local model = Instance.new("Model")
	model.Name = "ChapterSkyEye"
	model.WorldPivot = frame

	local scleraParts = makeSclera(model, frame)
	local surface = piece(model, "LidMist", CORNER)
	surface.Transparency = 1
	surface.CFrame = frame * CFrame.new(0, 0, LID_DEPTH * SCALE)
	local moveLids, canvasSize = makeCloudLids(surface, HALF_WIDTH, contour)
	surface.Size = Vector3.new(canvasSize.X * SCALE, canvasSize.Y * SCALE, 0.2)
	local iris, pupil = makeIris(model, frame)
	local irisParts = iris:GetChildren()
	local lastOpening, lastOffset, wasVisible
	local function pose(drawFrame, opening, offset)
		if opening ~= lastOpening then
			moveLids(opening)
			pupil.Size = SCALE * Vector3.new(124 - 61 * smoothstep(0.25, 1, opening), 246, 11)
			if not lastOpening or math.min(opening, lastOpening) < 0.32 then
				local haze = 1 - smoothstep(0, 0.32, opening)
				for _, part in scleraParts do
					part.LocalTransparencyModifier = haze
				end
			end
			lastOpening = opening
		end
		local visible = opening > 0.025
		if visible ~= wasVisible then
			for _, part in irisParts do
				part.LocalTransparencyModifier = if visible then 0 else 1
			end
			wasVisible = visible
		end
		if visible and offset ~= lastOffset then
			iris:PivotTo(drawFrame * CFrame.new(offset * SCALE))
			lastOffset = offset
		end
	end
	pose(frame, 0, Vector3.zero)
	return model, pose
end

return SkyEyeModel
