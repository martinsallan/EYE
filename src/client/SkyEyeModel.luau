local RGB = Color3.fromRGB
local NEON = Enum.Material.Neon
local makeCloudLids = require(script.Parent.SkyEyeLids)
local HALF_WIDTH = 920
local SCALE = 0.36
local CORNER = RGB(56, 39, 61)
local RESTING_CAPILLARY = RGB(87, 43, 55)
local LIT_CAPILLARY = RGB(197, 93, 101)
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
	first.LocalTransparencyModifier = 1
	second.LocalTransparencyModifier = 1
	return {
		first,
		second,
		visible = false,
	}
end

local function showTriangle(pair, visible)
	if pair.visible ~= visible then
		pair[1].LocalTransparencyModifier = if visible then 0 else 1
		pair[2].LocalTransparencyModifier = if visible then 0 else 1
		pair.visible = visible
	end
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

local function apertureBounds(camera, x, z, apertureAt)
	local depth = LID_DEPTH * SCALE
	local ratio = if camera.Z > depth + 1 then (camera.Z - depth) / (camera.Z - z) else 1
	local top, bottom = apertureAt(math.lerp(camera.X, x, ratio) / SCALE)
	return camera.Y + (top * SCALE - camera.Y) / ratio, camera.Y + (bottom * SCALE - camera.Y) / ratio
end

local function fitIris(camera, offset, apertureAt)
	local x = offset.X * SCALE
	local top, bottom = apertureBounds(camera, x, 19 * SCALE, apertureAt)
	local inset = math.max(0, top - bottom) * 0.30
	local y = math.clamp(offset.Y * SCALE, math.min(bottom + inset, (top + bottom) / 2),
		math.max(top - inset, (top + bottom) / 2))
	local radius = math.min(top - y, y - bottom)
	for _, side in { -1, 1 } do
		local upper, lower = apertureBounds(camera, x + side * 100 * SCALE, 19 * SCALE, apertureAt)
		radius = math.min(radius, (upper - y) / 0.77, (y - lower) / 0.77)
	end
	return Vector3.new(offset.X, y / SCALE, 0), math.clamp((radius - 0.55) / (156 * SCALE), 0, 1)
end

local function clipRange(first, last, start, finish)
	if first < 0 and last < 0 then
		return 1, 0
	elseif first < 0 then
		start = math.max(start, first / (first - last))
	elseif last < 0 then
		finish = math.min(finish, first / (first - last))
	end
	return start, finish
end

local function makeSclera(parent)
	local sclera = Instance.new("Folder")
	sclera.Name = "Sclera"
	sclera.Parent = parent

	local panels = 44
	local columns, wedges = {}, {}
	for index = 0, panels do
		-- Sample more densely near the pointed tear ducts.
		local t = -math.cos(math.pi * index / panels)
		columns[index + 1] = { point = SCALE * Vector3.new(t * HALF_WIDTH, 0, scleraDepth(t)), u = t }
	end
	for index = 1, panels do
		local mid = (columns[index].u + columns[index + 1].u) / 2
		local corner = smoothstep(0.32, 0.99, math.abs(mid))
		local color = RGB(139, 100, 106):Lerp(RGB(86, 51, 69), corner)
		wedges[index] = {
			top = triangle(sclera, "ScleraSurface", color),
			bottom = triangle(sclera, "ScleraSurface", color),
		}
	end

	-- Trace tributaries on the globe itself so the lids uncover them with the iris.
	local random = Random.new(1127)
	local capillaries = {}
	local function capillary(a, b, width, flow)
		local vein = piece(sclera, "Capillary", RESTING_CAPILLARY, NEON)
		vein.LocalTransparencyModifier = 1
		capillaries[#capillaries + 1] = { part = vein, flow = flow, a = a, b = b, width = width }
	end
	local function vesselPoint(x, y)
		local u = x / HALF_WIDTH
		local _, arch, seam = contour(u)
		return SCALE * Vector3.new(x, seam + math.clamp(y, -159 * arch, 185 * arch), scleraDepth(u) + 1.5)
	end
	for _, side in { -1, 1 } do
		for root = 1, 5 do
			local x = side * random:NextNumber(470, 690)
			local y = (root - 3) * 29 + random:NextNumber(-16, 16)
			local tilt = random:NextNumber(-16, 12)
			local a = vesselPoint(x, y)
			for limb = 1, 5 do
				x -= side * random:NextNumber(35, 94)
				y = math.clamp(y + tilt + random:NextNumber(-34, 34), -105, 113)
				local b = vesselPoint(x, y)
				local width = SCALE * (4.3 - limb * 0.64)
				capillary(a, b, width, (5 - limb) * 0.10)
				if limb == 2 or limb == 4 then
					local rise = random:NextNumber(26, 61) * (if random:NextNumber() < 0.5 then -1 else 1)
					local joint = vesselPoint(x - side * 29, y + rise * 0.38)
					local tip = vesselPoint(x - side * 66, y + rise)
					capillary(b, joint, width * 0.57, (5 - limb) * 0.10 + 0.08)
					capillary(joint, tip, width * 0.27, (5 - limb) * 0.10 + 0.18)
				end
				a = b
			end
		end
	end
	local function flex(drawFrame, camera, apertureAt, time, tension, visible)
		if not visible then
			for _, pair in wedges do
				showTriangle(pair.top, false)
				showTriangle(pair.bottom, false)
			end
			for _, vein in capillaries do
				vein.part.LocalTransparencyModifier = 1
			end
			return
		end

		-- Trace the lid opening back from its plane to the globe along the camera rays.
		local function bounds(point)
			return apertureBounds(camera, point.X, point.Z, apertureAt)
		end
		local function displaced(point)
			local u = point.X / (HALF_WIDTH * SCALE)
			local envelope = (1 - math.abs(u)) * (0.47 + tension)
			local wave = time * 2.15 - u * 8
			local y = 3.1 * envelope * math.sin(wave)
			local z = -0.75 * envelope * (1 + math.sin(wave * 0.66 + 1.4))
			return point + Vector3.new(0, y, z)
		end
		for _, column in columns do
			local point = displaced(column.point)
			local top, bottom = bounds(point)
			local mid = (top + bottom) * 0.5
			column.open = top - bottom > 0.08
			column.topAt = drawFrame:PointToWorldSpace(Vector3.new(point.X, if column.open then top else mid, point.Z))
			column.bottomAt = drawFrame:PointToWorldSpace(Vector3.new(point.X, if column.open then bottom else mid, point.Z))
		end
		for index, pair in wedges do
			local a, b = columns[index], columns[index + 1]
			if a.open then
				poseTriangle(pair.top, a.topAt, b.topAt, a.bottomAt)
			end
			if b.open then
				poseTriangle(pair.bottom, b.topAt, b.bottomAt, a.bottomAt)
			end
			showTriangle(pair.top, a.open)
			showTriangle(pair.bottom, b.open)
		end
		for _, vein in capillaries do
			local width = vein.width * (1 + (0.09 + 0.14 * tension) * math.sin(time * 4.6 - vein.flow * 7))
			local a, b = displaced(vein.a), displaced(vein.b)
			local topA, bottomA = bounds(a)
			local topB, bottomB = bounds(b)
			local margin = width * 0.7 + 0.35
			local first, last = clipRange(topA - a.Y - margin, topB - b.Y - margin, 0, 1)
			first, last = clipRange(a.Y - bottomA - margin, b.Y - bottomB - margin, first, last)
			local revealed = (last - first) * (b - a).Magnitude > 0.08
			if revealed then
				line(vein.part, drawFrame:PointToWorldSpace(a:Lerp(b, first)),
					drawFrame:PointToWorldSpace(a:Lerp(b, last)), width, 0.20, drawFrame.ZVector)
			end
			vein.part.LocalTransparencyModifier = if revealed then 0 else 1
		end
	end
	return capillaries, flex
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

	local limbus = oval("Limbus", RGB(54, 32, 43), Vector3.new(316, 303, 35), Vector3.new(0, 0, 1), -0.035)
	local stroma = oval("Stroma", RGB(109, 62, 44), Vector3.new(302, 293, 42), Vector3.new(0, 0, 7), 0, NEON)
	local limbusSize, stromaSize = limbus.Size, stroma.Size
	local random = Random.new(803)
	local fibers, nodes = {}, {}
	local function fiberNode(radius, angle)
		local z = 4 + 23 * math.sqrt(1 - (radius / 156) ^ 2)
		local node = Instance.new("Attachment")
		node.Position = SCALE * Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius * 0.97, z)
		node.Parent = stroma
		nodes[#nodes + 1] = {
			attachment = node, rest = node.Position, angle = angle,
			radial = Vector3.new(math.cos(angle), math.sin(angle) * 0.97, 0),
			tangent = Vector3.new(-math.sin(angle), math.cos(angle) * 0.97, 0),
			mobility = (1 - radius / 156) ^ 0.78,
		}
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
	local pupilMesh = pupil:FindFirstChildOfClass("SpecialMesh")
	local collarMesh = collar:FindFirstChildOfClass("SpecialMesh")
	local reflections = {
		oval("CornealReflection", RGB(182, 145, 133), Vector3.new(28, 9, 3), Vector3.new(-37, 53, 44), 0.26),
		oval("CornealReflection", RGB(124, 99, 109), Vector3.new(12, 5, 2), Vector3.new(-59, 44, 40), 0.43),
	}
	local glints = {}
	for index, part in reflections do
		glints[index] = { part = part, pose = frame:ToObjectSpace(part.CFrame), size = part.Size }
	end

	iris.Parent = parent
	local function dilatePupil(focus)
		local size = SCALE * DILATED_PUPIL:Lerp(FOCUSED_PUPIL, focus)
		pupil.Size, collar.Size = size, size * 1.13
	end
	local function flex(time, tension, focus, height)
		local swell = (0.009 + 0.015 * tension) * math.sin(time * 1.85)
		limbus.Size = limbusSize * Vector3.new(1 + swell, height * (1 - swell * 0.45), 1)
		stroma.Size = stromaSize * Vector3.new(1 + swell, height * (1 - swell * 0.45), 1 + swell * 4)
		local tremor = tension * (1 - focus) * 0.045 * math.sin(time * 7.4)
		local pupilShape = Vector3.new(1 + tremor, height * (1 - tremor * 0.48), 1)
		pupilMesh.Scale, collarMesh.Scale = pupilShape, pupilShape
		for _, node in nodes do
			local wave = time * 3.3 - node.angle * 3
			local reach = (1 - focus) * 7 + (4 + tension * 7) * math.sin(wave)
			local twist = (1.2 + tension * 5) * math.sin(time * 2.3 + node.angle * 2)
			local position = node.rest + SCALE * node.mobility * (node.radial * reach + node.tangent * twist)
			node.attachment.Position = position * Vector3.new(1, height, 1)
		end
	end
	local function reflect(time, offset, height)
		local pivot = iris:GetPivot()
		for index, glint in glints do
			local phase = time * (1.45 + 0.32 * index) + index
			local shimmer = math.sin(time * 2.3 + index * 0.7)
			local drift = Vector3.new(2.9 * math.sin(phase), 1.6 * math.cos(phase) + shimmer, 0) - offset * (0.07 * SCALE)
			local position = (drift + glint.pose.Position) * Vector3.new(1, height, 1)
			glint.part.CFrame = pivot * CFrame.new(position) * glint.pose.Rotation * CFrame.Angles(0, 0, 0.18 * shimmer)
			glint.part.Size = glint.size * Vector3.new(1 + 0.16 * shimmer, height * (1 - shimmer * 0.08), 1)
			glint.part.Transparency = 0.10 + 0.08 * shimmer
		end
	end
	return iris, dilatePupil, fibers, flex, reflect
end

function SkyEyeModel.create(frame)
	local model = Instance.new("Model")
	model.Name = "ChapterSkyEye"
	model.WorldPivot = frame

	local capillaries, flexSclera = makeSclera(model)
	local surface = piece(model, "LidMist", CORNER)
	surface.Transparency = 1
	surface.CFrame = frame * CFrame.new(0, 0, LID_DEPTH * SCALE)
	local moveLids, canvasSize, apertureAt = makeCloudLids(surface, HALF_WIDTH, contour)
	surface.Size = Vector3.new(canvasSize.X * SCALE, canvasSize.Y * SCALE, 0.2)
	local iris, dilatePupil, fibers, flexIris, reflect = makeIris(model, frame)
	local irisParts = iris:GetChildren()
	local lastOffset, lastFocus, lastPulse, wasClosing, wasVisible, wasIrisVisible
	local lastFlex
	local function pose(drawFrame, camera, opening, offset, focus, pulse, closing, motionTime, tension)
		moveLids(opening, motionTime, tension)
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
		if visible or visible ~= wasVisible then
			flexSclera(drawFrame, camera, apertureAt, motionTime, tension, visible)
			wasVisible = visible
		end
		local fittedOffset, height = offset, 0
		if visible then
			fittedOffset, height = fitIris(camera, offset, apertureAt)
		end
		local irisVisible = visible and height > 0.025
		if irisVisible ~= wasIrisVisible then
			for _, part in irisParts do
				part.LocalTransparencyModifier = if irisVisible then 0 else 1
			end
			for _, beam in fibers do
				beam.Enabled = irisVisible
			end
			wasIrisVisible = irisVisible
		end
		if irisVisible and fittedOffset ~= lastOffset then
			iris:PivotTo(drawFrame * CFrame.new(fittedOffset * SCALE))
			lastOffset = fittedOffset
		end
		if irisVisible then
			reflect(motionTime, fittedOffset, height)
			local flexIndex = math.floor(motionTime * 15)
			if flexIndex ~= lastFlex or height < 1 then
				flexIris(motionTime, tension, focus, height)
				lastFlex = flexIndex
			end
		else
			lastFlex = nil
		end
	end
	pose(frame, Vector3.zero, 0, Vector3.zero, 0, 0, true, 0, 0)
	return model, pose
end

return SkyEyeModel
