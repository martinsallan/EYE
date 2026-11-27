local RGB = Color3.fromRGB
local NEON = Enum.Material.Neon
local SEGMENTS = 36
local HALF_WIDTH = 920
local SCALE = 0.36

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

local function triangle(parent, color)
	return {
		piece(parent, "LidSurface", color, nil, "WedgePart"),
		piece(parent, "LidSurface", color, nil, "WedgePart"),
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

local function makeLid(parent, side)
	local lid = Instance.new("Folder")
	lid.Name = if side > 0 then "UpperLid" else "LowerLid"
	lid.Parent = parent

	local points, panels = {}, {}
	for index = 0, SEGMENTS do
		local u = 2 * index / SEGMENTS - 1
		local x = u * HALF_WIDTH
		local arch = (1 - u * u) ^ 0.76
		local grain = math.noise(u * 7.8, side * 0.59, 1.4)
		local seam = (-9 + 15 * u + 12 * math.noise(u * 7.8, 1.8, 1.4)) * arch
		local depth = 52 - 0.00014 * x * x
		local spread = (if side > 0 then 206 else 171) + 35 * grain
		points[index + 1] = {
			inner = SCALE * Vector3.new(x, seam - side * 1.1 * arch, depth),
			outer = SCALE * Vector3.new(x, seam + side * spread * arch, depth + 24 * arch),
			travel = SCALE * Vector3.new(0, side * (if side > 0 then 150 else 124) * arch, -10 * arch),
		}
		if index > 0 then
			local brown = math.clamp(0.28 + grain * 0.63 + 0.16 * math.sin(u * 20), 0, 1)
			local color = RGB(46, 34, 53):Lerp(RGB(104, 66, 75), brown)
			local edge = RGB(95, 44, 54):Lerp(RGB(208, 107, 71), math.clamp(0.46 + grain, 0, 1) * arch)
			panels[index] = {
				first = if index > 1 then triangle(lid, color) else nil,
				second = if index < SEGMENTS then triangle(lid, color) else nil,
				rim = piece(lid, "EmberRim", edge, if side > 0 then NEON else nil),
				width = SCALE * (1.3 + arch * (3.2 + 2.8 * grain)),
			}
		end
	end

	return function(frame, opening)
		local first = points[1]
		local a = frame:PointToWorldSpace(first.inner + first.travel * opening)
		local outer = frame:PointToWorldSpace(first.outer)
		local lip = frame.ZVector * (0.85 * SCALE)
		for index, panel in panels do
			local second = points[index + 1]
			local b = frame:PointToWorldSpace(second.inner + second.travel * opening)
			local nextOuter = frame:PointToWorldSpace(second.outer)
			if panel.first then
				poseTriangle(panel.first, a, b, outer)
			end
			if panel.second then
				poseTriangle(panel.second, b, nextOuter, outer)
			end
			line(panel.rim, a + lip, b + lip, panel.width, panel.width, frame.ZVector)
			a, outer = b, nextOuter
		end
	end
end

local function makeIris(parent, frame)
	local iris = Instance.new("Model")
	iris.Name = "Iris"
	iris.WorldPivot = frame

	local function disc(name, color, radius, depth, thickness, material)
		local part = piece(iris, name, color, material)
		part.Shape = Enum.PartType.Cylinder
		part.Size = SCALE * Vector3.new(thickness, 2 * radius, 2 * radius)
		part.CFrame = frame * CFrame.new(0, 0, depth * SCALE) * CFrame.Angles(0, math.pi / 2, 0)
	end

	disc("Limbus", RGB(77, 31, 48), 151, 10, 13)
	disc("Copper", RGB(119, 43, 32), 143, 17, 8, NEON)
	disc("InnerHalo", RGB(153, 63, 36), 99, 21, 4, NEON)
	local random = Random.new(803)
	local function fiberPoint(radius, angle)
		return frame:PointToWorldSpace(SCALE * Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius, 24))
	end
	for index = 1, 46 do
		local angle = 2 * math.pi * (index + random:NextNumber(-0.28, 0.28)) / 46
		local bend = random:NextNumber(-0.14, 0.19)
		local a = fiberPoint(random:NextNumber(48, 86), angle)
		local b = fiberPoint(random:NextNumber(94, 114), angle + bend)
		local c = fiberPoint(random:NextNumber(118, 139), angle + 1.45 * bend)
		local width = SCALE * random:NextNumber(1.6, 5.3)
		local color = RGB(103, 35, 39):Lerp(RGB(246, 163, 83), random:NextNumber() ^ 1.2)
		line(piece(iris, "IrisFiber", color, NEON), a, b, width, 0.36, frame.ZVector)
		line(piece(iris, "IrisFiber", color:Lerp(RGB(122, 45, 37), 0.33), NEON),
			b, c, width * 0.67, 0.36, frame.ZVector)
	end

	local pupil = RGB(25, 14, 29)
	for _, side in { -1, 1 } do
		local top = frame:PointToWorldSpace(SCALE * Vector3.new(12, 132, 29))
		local bottom = frame:PointToWorldSpace(SCALE * Vector3.new(-15, -132, 29))
		local previous = top
		for index = 1, 8 do
			local t = index / 9
			local center = top:Lerp(bottom, t)
			local edge = center + frame.XVector * (SCALE * side * 37 * math.sin(math.pi * t) ^ 1.12)
			poseTriangle(triangle(iris, pupil), previous, edge, bottom)
			previous = edge
		end
	end

	iris.Parent = parent
	return iris
end

local function makeVeils(parent, frame)
	local anchors = {
		Vector3.new(-620, 90, 680), Vector3.new(-240, 127, 600), Vector3.new(325, 177, 720),
		Vector3.new(560, -59, 970), Vector3.new(-80, -95, 935), Vector3.new(-830, -58, 805),
	}
	for index, position in anchors do
		local layer = piece(parent, "DriftingCloud", RGB(124, 87, 111))
		layer.Size = SCALE * Vector3.new(205, 28, 22)
		layer.CFrame = frame * CFrame.new(position * SCALE) * CFrame.Angles(0, math.pi / 2, 0)
		layer.Transparency = 1
		local mist = Instance.new("ParticleEmitter")
		mist.Texture = "rbxasset://textures/particles/smoke_main.dds"
		mist.EmissionDirection = Enum.NormalId.Front
		mist.Orientation = Enum.ParticleOrientation.FacingCamera
		mist.Lifetime = NumberRange.new(22, 32)
		mist.Speed = NumberRange.new(7 * SCALE, 13 * SCALE)
		mist.Rate = 0.42
		mist.LightInfluence = 0
		mist.LockedToPart = true
		mist.Color = ColorSequence.new(RGB(92, 69, 102), RGB(121, 85, 111))
		mist.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, SCALE * (235 + index * 13)),
			NumberSequenceKeypoint.new(1, SCALE * (330 + index * 21)),
		})
		mist.Squash = NumberSequence.new(-0.59)
		mist.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.26, 0.56),
			NumberSequenceKeypoint.new(0.72, 0.64),
			NumberSequenceKeypoint.new(1, 1),
		})
		mist.Parent = layer
	end
end

function SkyEyeModel.create(frame)
	local model = Instance.new("Model")
	model.Name = "ChapterSkyEye"
	model.WorldPivot = frame
	local sclera = piece(model, "Sclera", RGB(157, 113, 112))
	sclera.Size = Vector3.one
	local shape = Instance.new("SpecialMesh")
	shape.MeshType = Enum.MeshType.Sphere
	shape.Scale = SCALE * Vector3.new(1740, 286, 39)
	shape.Parent = sclera
	sclera.CFrame = frame * CFrame.new(0, -10 * SCALE, -15 * SCALE)

	local upper = makeLid(model, 1)
	local lower = makeLid(model, -1)
	local iris = makeIris(model, frame)
	local irisParts = iris:GetChildren()
	makeVeils(model, frame)
	local lastOpening, lastOffset, wasVisible
	local function pose(drawFrame, opening, offset)
		if opening ~= lastOpening then
			upper(drawFrame, opening)
			lower(drawFrame, opening)
			lastOpening = opening
		end
		local visible = opening > 0.025
		if visible ~= wasVisible then
			for _, part in irisParts do
				part.LocalTransparencyModifier = if visible then 0 else 1
			end
			sclera.LocalTransparencyModifier = if visible then 0 else 1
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
