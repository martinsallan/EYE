local ink = Color3.fromRGB(37, 27, 36)
local copper = Color3.fromRGB(171, 93, 70)
local gold = Color3.fromRGB(255, 197, 112)
local bone = Color3.fromRGB(255, 232, 188)

local function shape(parent, name, position, size, color, round)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(position.X, position.Y)
	frame.Size = UDim2.fromScale(size.X, size.Y)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent
	if round then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = frame
	end
	return frame
end

local function stroke(parent, a, b, thickness, color)
	local delta = b - a
	local line = shape(parent, "Ridge", (a + b) / 2,
		Vector2.new((Vector2.new(delta.X * 2, delta.Y)).Magnitude / 2 + 0.012, thickness), color, false)
	line.Rotation = math.deg(math.atan2(delta.Y, delta.X * 2))
	return line
end

local function ridge(parent, points, thickness, color)
	for i = 2, #points do
		stroke(parent, Vector2.new(table.unpack(points[i - 1])), Vector2.new(table.unpack(points[i])), thickness, color)
	end
end

local function eyeAppearance(billboard)
	local states = {}
	for _, name in { "Adormecido", "Despertando", "Acordado" } do
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.fromScale(1, 1)
		frame.Visible = false
		frame.Parent = billboard
		states[name] = frame
	end

	local closed = states.Adormecido
	ridge(closed, {{0.08,0.4},{0.24,0.52},{0.39,0.57},{0.61,0.57},{0.76,0.52},{0.92,0.4}}, 0.12, ink)
	ridge(closed, {{0.12,0.39},{0.26,0.48},{0.39,0.52},{0.61,0.52},{0.74,0.48},{0.88,0.39}}, 0.038, copper)
	for _, x in { 0.24, 0.37, 0.5, 0.63, 0.76 } do
		stroke(closed, Vector2.new(x, 0.51), Vector2.new(x + (x - 0.5) * 0.25, 0.69), 0.045, ink)
	end

	local waking = states.Despertando
	ridge(waking, {{0.03,0.61},{0.22,0.37},{0.39,0.28},{0.61,0.28},{0.78,0.37},{0.97,0.61}}, 0.11, ink)
	ridge(waking, {{0.06,0.57},{0.24,0.39},{0.39,0.33},{0.61,0.33},{0.76,0.39},{0.94,0.57}}, 0.032, gold)
	ridge(waking, {{0.16,0.58},{0.34,0.68},{0.66,0.68},{0.84,0.58}}, 0.09, ink)
	local aperture = shape(waking, "Opening", Vector2.new(0.5, 0.55), Vector2.new(0.54, 0.13), gold, true)
	aperture.ClipsDescendants = true
	shape(aperture, "Slit", Vector2.new(0.5, 0.5), Vector2.new(0.18, 1.1), ink, true)

	local open = states.Acordado
	for _, x in { 0.19, 0.34, 0.5, 0.66, 0.81 } do
		local offset = x - 0.5
		stroke(open, Vector2.new(x, 0.4), Vector2.new(x + offset * 0.55, 0.075 + math.abs(offset) * 0.45), 0.047, copper)
		stroke(open, Vector2.new(x, 0.62), Vector2.new(x + offset * 0.55, 0.925 - math.abs(offset) * 0.45), 0.047, copper)
	end
	ridge(open, {{0.015,0.5},{0.22,0.27},{0.5,0.2},{0.78,0.27},{0.985,0.5}}, 0.10, ink)
	ridge(open, {{0.015,0.5},{0.22,0.73},{0.5,0.8},{0.78,0.73},{0.985,0.5}}, 0.10, ink)
	shape(open, "Sclera", Vector2.new(0.5, 0.5), Vector2.new(0.84, 0.56), bone, true)
	shape(open, "IrisRim", Vector2.new(0.5, 0.5), Vector2.new(0.25, 0.52), copper, true)
	shape(open, "Iris", Vector2.new(0.5, 0.5), Vector2.new(0.20, 0.46), gold, true)
	shape(open, "Pupil", Vector2.new(0.5, 0.5), Vector2.new(0.073, 0.43), ink, true)
	shape(open, "Glint", Vector2.new(0.53, 0.36), Vector2.new(0.045, 0.075), bone, true)

	return function(state, progress, pulse, position)
		for name, frame in states do
			frame.Visible = name == state
		end
		aperture.Size = UDim2.fromScale(0.54 + 0.10 * progress, 0.13 + 0.19 * progress)
		aperture.BackgroundColor3 = gold:Lerp(bone, pulse)
		local camera = workspace.CurrentCamera
		if camera and position then
			local distance = (camera.CFrame.Position - position).Magnitude
			local width = math.clamp(200 - distance * 0.045, 128, 192)
			billboard.Size = UDim2.fromOffset(width, width / 2)
		end
	end
end

local function fieldAppearance(volume)
	local boundary = Instance.new("SelectionBox")
	boundary.Name = "ChapterField"
	boundary.Adornee = volume
	boundary.LineThickness = 0.055
	boundary.Visible = false
	boundary.Parent = volume

	local half = volume.Size / 2
	local corners = {}
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			-- A base lógica do campo fica abaixo da estrada junto ao veículo.
			local corner = Vector3.new(x * half.X, -half.Y + 0.65, z * half.Z)
			for _, axis in { Vector3.new(x, 0, 0), Vector3.new(0, 0, z) } do
				local plate = Instance.new("BoxHandleAdornment")
				plate.Name = "FieldCorner"
				plate.Adornee = volume
				plate.Size = if axis.X ~= 0 then Vector3.new(1.35, 0.11, 0.18) else Vector3.new(0.18, 0.11, 1.35)
				plate.CFrame = CFrame.new(corner - axis * 0.675)
				plate.Visible = false
				plate.Parent = volume
				table.insert(corners, plate)
			end
		end
	end

	return function(visible, energized, color)
		boundary.Visible = visible
		boundary.Color3 = color
		boundary.SurfaceColor3 = color
		boundary.SurfaceTransparency = if energized then 0.96 else 1
		for _, corner in corners do
			corner.Visible = visible
			corner.Color3 = color
		end
	end
end

return {
	eyeAppearance = eyeAppearance,
	fieldAppearance = fieldAppearance,
}
