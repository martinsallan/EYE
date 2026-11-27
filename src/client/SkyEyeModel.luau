local RGB = Color3.fromRGB
local NEON = Enum.Material.Neon
local makeCloudLids = require(script.Parent.SkyEyeLids)
local makeScleraColor = require(script.Parent.SkyEyeSclera)
local palette = require(script.Parent.SkyEyePalette)
local HALF_WIDTH = 920
local SCALE = 0.36
local CORNER = RGB(56, 39, 61)
local DILATED_PUPIL = Vector3.new(161, 189, 18)
local FOCUSED_PUPIL = Vector3.new(59, 115, 18)

local SkyEyeModel = {}
SkyEyeModel.Position = Vector3.new(1400, 950, -2640)

local function piece(parent, name, color, material)
	local part = Instance.new("Part")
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

local function contour(u)
	local x = u * HALF_WIDTH
	local arch = (1 - u * u) ^ 0.76
	local seam = (-9 + 32 * u + 27 * math.noise(u * 4.3, 1.8, 1.4)
		+ 9 * math.noise(u * 13.8, 2, 1.1)) * arch
	return x, arch, seam
end

local LID_DEPTH = 49
local SCLERA_PAINT_DEPTH = -11
local function lidRatio(camera, z)
	local depth = LID_DEPTH * SCALE
	return if camera.Z > depth + 1 then (camera.Z - depth) / (camera.Z - z) else 1
end

local function apertureBounds(camera, x, z, apertureAt)
	local ratio = lidRatio(camera, z)
	local top, bottom = apertureAt(math.lerp(camera.X, x, ratio) / SCALE)
	return camera.Y + (top * SCALE - camera.Y) / ratio, camera.Y + (bottom * SCALE - camera.Y) / ratio
end

local function apertureOverlaps(camera, a, b, c, d)
	local closest = math.max(a.Z, b.Z, c.Z, d.Z)
	if camera.Z > LID_DEPTH * SCALE + 1 and closest >= camera.Z then
		return true
	end
	-- Behind the camera plane, the projected curve stays within its projected control hull.
	local ax = math.lerp(camera.X, a.X, lidRatio(camera, a.Z))
	local bx = math.lerp(camera.X, b.X, lidRatio(camera, b.Z))
	local cx = math.lerp(camera.X, c.X, lidRatio(camera, c.Z))
	local dx = math.lerp(camera.X, d.X, lidRatio(camera, d.Z))
	local edge = HALF_WIDTH * SCALE
	return math.min(ax, bx, cx, dx) < edge and math.max(ax, bx, cx, dx) > -edge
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

	local limbus = oval("Limbus", palette.DeepShadow, Vector3.new(316, 303, 35), Vector3.new(0, 0, 1), -0.035)
	local stroma = oval("Stroma", palette.LowerCopper:Lerp(palette.UpperShade, 0.65),
		Vector3.new(302, 293, 42), Vector3.new(0, 0, 7), 0, NEON)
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
		beam.LightEmission = 0.23
		beam.LightInfluence = 0.08
		beam.Parent = stroma
		fibers[#fibers + 1] = beam
	end
	for index = 1, 132 do
		local angle = 2 * math.pi * (index + random:NextNumber(-0.54, 0.54)) / 132
		local fold = math.noise(math.cos(angle) * 2.3, math.sin(angle) * 2.3, 0.6)
		local bend = fold * 0.21 + random:NextNumber(-0.09, 0.09)
		local width = random:NextNumber(1.0, 6.9)
		local bright = math.clamp(0.38 + fold * 0.9 + random:NextNumber() ^ 1.6 * 0.58, 0, 1)
		local color = palette.DeepShadow:Lerp(palette.Ember, bright)
		local inner = color:Lerp(palette.Copper, 0.42)
		local edge = color:Lerp(palette.LowerShade, 0.76)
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

	local collar = oval("PupilCollar", palette.LowerShade, DILATED_PUPIL * 1.13, Vector3.new(0, 0, 26), -0.09)
	local pupil = oval("Pupil", RGB(4, 11, 18), DILATED_PUPIL, Vector3.new(0, 0, 32), -0.09)
	local pupilMesh = pupil:FindFirstChildOfClass("SpecialMesh")
	local collarMesh = collar:FindFirstChildOfClass("SpecialMesh")
	local reflections = {
		oval("CornealReflection", palette.Ember, Vector3.new(28, 9, 3), Vector3.new(-37, 53, 44), 0.26, NEON),
		oval("CornealReflection", palette.Copper, Vector3.new(12, 5, 2), Vector3.new(-59, 44, 40), 0.43, NEON),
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

	local surface = piece(model, "LidMist", CORNER)
	surface.Transparency = 1
	surface.CFrame = frame * CFrame.new(0, 0, LID_DEPTH * SCALE)
	local moveLids, canvasSize, apertureAt, makeRipple = makeCloudLids(surface, HALF_WIDTH, contour)
	surface.Size = Vector3.new(canvasSize.X * SCALE, canvasSize.Y * SCALE, 0.2)
	local sclera = Instance.new("Folder")
	sclera.Name = "Sclera"
	sclera.Parent = model
	local globe = piece(sclera, "ScleraSurface", CORNER)
	globe.Transparency = 1
	globe.Size = surface.Size
	globe.CFrame = frame * CFrame.new(0, 0, SCLERA_PAINT_DEPTH)
	local drawSclera = makeScleraColor(globe, canvasSize, HALF_WIDTH, SCALE, function(camera, x)
		return apertureBounds(camera, x, SCLERA_PAINT_DEPTH, apertureAt)
	end)
	local function lidBounds(camera, x, z)
		return apertureBounds(camera, x, z, apertureAt)
	end
	local function makeLidRipple(root)
		local ripple = makeRipple(root.X / SCALE, if root.Y >= 0 then 1 else -1)
		return function(delay)
			return ripple(delay) * SCALE
		end
	end
	local iris, dilatePupil, fibers, flexIris, reflect = makeIris(model, frame)
	local irisParts = iris:GetChildren()
	local lastOffset, lastFocus, wasVisible, wasIrisVisible
	local lastFlex
	local function pose(drawFrame, camera, opening, offset, focus, motionTime, tension)
		moveLids(opening, motionTime, tension)
		if focus ~= lastFocus then
			dilatePupil(focus)
			lastFocus = focus
		end
		local visible = opening > 0.025
		if visible or visible ~= wasVisible then
			drawSclera(camera, visible)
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
	pose(frame, Vector3.zero, 0, Vector3.zero, 0, 0, 0)
	return model, pose, { bounds = lidBounds, overlaps = apertureOverlaps, ripple = makeLidRipple }
end

return SkyEyeModel
