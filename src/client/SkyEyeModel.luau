local RGB = Color3.fromRGB
local NEON = Enum.Material.Neon
local makeCloudLids = require(script.Parent.SkyEyeLids)
local HALF_WIDTH = 920
local SCALE = 0.36
local CORNER = RGB(56, 39, 61)
local RESTING_CAPILLARY = RGB(91, 44, 56)
local LIT_CAPILLARY = RGB(219, 112, 109)
local DILATED_PUPIL = Vector3.new(161, 189, 18)
local FOCUSED_PUPIL = Vector3.new(59, 115, 18)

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
		local grain = math.clamp(0.47 + 0.62 * math.noise(mid * 4, 1.7, 3.2), 0, 1)
		local color = RGB(100, 78, 85):Lerp(RGB(192, 154, 132), grain):Lerp(RGB(81, 43, 58), corner)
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
	local capillaries = {}
	local function capillary(a, b, width, flow)
		local vein = piece(sclera, "Capillary", RESTING_CAPILLARY, NEON)
		line(vein, a, b, width, 0.20, frame.ZVector)
		capillaries[#capillaries + 1] = { part = vein, flow = flow }
	end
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
				local width = SCALE * (5.8 - limb * 0.9)
				capillary(a, b, width, (5 - limb) * 0.10)
				if limb == 2 or limb == 4 then
					local rise = random:NextNumber(-42, 42)
					local joint = vesselPoint(x - side * 29, y + rise * 0.38)
					local tip = vesselPoint(x - side * 66, y + rise)
					capillary(b, joint, width * 0.57, (5 - limb) * 0.10 + 0.08)
					capillary(joint, tip, width * 0.27, (5 - limb) * 0.10 + 0.18)
				end
				a = b
			end
		end
	end
	return sclera:GetChildren(), capillaries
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

	oval("Limbus", RGB(54, 32, 43), Vector3.new(316, 303, 35), Vector3.new(0, 0, 1), -0.035)
	local stroma = oval("Stroma", RGB(111, 64, 39), Vector3.new(302, 293, 42), Vector3.new(0, 0, 7), 0)
	local random = Random.new(803)
	local fibers = {}
	local function fiberNode(radius, angle)
		local z = 4 + 23 * math.sqrt(1 - (radius / 156) ^ 2)
		local node = Instance.new("Attachment")
		node.Position = SCALE * Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius * 0.97, z)
		node.Parent = stroma
		return node
	end
	local function fiber(first, last, width0, width1, color0, color1)
		local beam = Instance.new("Beam")
		beam.Name = "IrisFiber"
		beam.Attachment0, beam.Attachment1 = first, last
		beam.FaceCamera = true
		beam.Segments = 2
		beam.Width0, beam.Width1 = width0 * SCALE, width1 * SCALE
		beam.Color = ColorSequence.new(color0, color1)
		beam.Transparency = NumberSequence.new(0.13)
		beam.LightInfluence = 0.13
		beam.Parent = stroma
		fibers[#fibers + 1] = beam
	end
	for index = 1, 132 do
		local angle = 2 * math.pi * (index + random:NextNumber(-0.54, 0.54)) / 132
		local fold = math.noise(math.cos(angle) * 2.3, math.sin(angle) * 2.3, 0.6)
		local bend = fold * 0.21 + random:NextNumber(-0.09, 0.09)
		local width = random:NextNumber(1.0, 6.9)
		local color = RGB(86, 41, 37):Lerp(RGB(219, 154, 84), random:NextNumber() ^ 1.1)
		local inner = color:Lerp(RGB(96, 45, 32), 0.30)
		local edge = color:Lerp(RGB(60, 43, 46), 0.72)
		local a = fiberNode(random:NextNumber(22, 76), angle)
		local b = fiberNode(79 + 35 * fold + random:NextNumber(-18, 20), angle + bend)
		local c = fiberNode(random:NextNumber(139, 154), angle + bend * 1.41)
		fiber(a, b, width * 0.25, width, inner, color)
		fiber(b, c, width, width * 0.10, color, edge)
		if index % 3 == 0 then
			local tip = fiberNode(random:NextNumber(103, 135), angle + bend * 0.6 + 0.045)
			fiber(b, tip, width * 0.55, width * 0.12, color, edge)
		end
	end

	local collar = oval("PupilCollar", RGB(65, 33, 34), DILATED_PUPIL * 1.13, Vector3.new(0, 0, 26), -0.09)
	local pupil = oval("Pupil", RGB(15, 12, 22), DILATED_PUPIL, Vector3.new(0, 0, 32), -0.09)
	oval("CornealReflection", RGB(182, 145, 133), Vector3.new(28, 9, 3), Vector3.new(-37, 53, 44), 0.26)
	oval("CornealReflection", RGB(124, 99, 109), Vector3.new(12, 5, 2), Vector3.new(-59, 44, 40), 0.43)

	iris.Parent = parent
	local function dilatePupil(focus)
		local size = SCALE * DILATED_PUPIL:Lerp(FOCUSED_PUPIL, focus)
		pupil.Size, collar.Size = size, size * 1.13
	end
	return iris, dilatePupil, fibers
end

function SkyEyeModel.create(frame)
	local model = Instance.new("Model")
	model.Name = "ChapterSkyEye"
	model.WorldPivot = frame

	local scleraParts, capillaries = makeSclera(model, frame)
	local surface = piece(model, "LidMist", CORNER)
	surface.Transparency = 1
	surface.CFrame = frame * CFrame.new(0, 0, LID_DEPTH * SCALE)
	local moveLids, canvasSize = makeCloudLids(surface, HALF_WIDTH, contour)
	surface.Size = Vector3.new(canvasSize.X * SCALE, canvasSize.Y * SCALE, 0.2)
	local iris, dilatePupil, fibers = makeIris(model, frame)
	local irisParts = iris:GetChildren()
	local lastOpening, lastOffset, lastFocus, lastPulse, wasClosing, wasVisible
	local function pose(drawFrame, opening, offset, focus, pulse, closing)
		if opening ~= lastOpening then
			moveLids(opening)
			if not lastOpening or math.min(opening, lastOpening) < 0.32 then
				local haze = 1 - smoothstep(0, 0.32, opening)
				for _, part in scleraParts do
					part.LocalTransparencyModifier = haze
				end
			end
			lastOpening = opening
		end
		if focus ~= lastFocus then
			dilatePupil(focus)
			lastFocus = focus
		end
		if pulse ~= lastPulse or closing ~= wasClosing then
			for _, vein in capillaries do
				local glow = if closing then pulse else smoothstep(vein.flow, vein.flow + 0.18, pulse)
				vein.part.Color = RESTING_CAPILLARY:Lerp(LIT_CAPILLARY, glow)
			end
			lastPulse, wasClosing = pulse, closing
		end
		local visible = opening > 0.025
		if visible ~= wasVisible then
			for _, part in irisParts do
				part.LocalTransparencyModifier = if visible then 0 else 1
			end
			for _, beam in fibers do
				beam.Enabled = visible
			end
			wasVisible = visible
		end
		if visible and offset ~= lastOffset then
			iris:PivotTo(drawFrame * CFrame.new(offset * SCALE))
			lastOffset = offset
		end
	end
	pose(frame, 0, Vector3.zero, 0, 0, true)
	return model, pose
end

return SkyEyeModel
