local SAMPLE_WIDTH = 4
local WHITE = Color3.fromRGB(255, 240, 246)
local RIM = Color3.fromRGB(163, 77, 86)

local function tint(u)
	local corner = math.clamp((math.abs(u) - 0.34) / 0.66, 0, 1)
	local center = WHITE:Lerp(RIM, 0.86 * corner ^ 1.8)
	local stops = table.create(9)
	for index = 0, 8 do
		local y = index / 8
		local edge = math.abs(2 * y - 1) ^ 3
		stops[index + 1] = ColorSequenceKeypoint.new(y, center:Lerp(RIM, 0.52 * edge))
	end
	return ColorSequence.new(stops)
end

return function(surface, canvasSize, halfWidth, scale, boundsAt)
	local canvas = Instance.new("SurfaceGui")
	canvas.Name = "ScleraColor"
	canvas.Face = Enum.NormalId.Back
	canvas.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	canvas.CanvasSize = canvasSize
	canvas.LightInfluence = 0.03
	canvas.Brightness = 3.65
	canvas.Enabled = false

	local halfCanvas = canvasSize / 2
	local columns = {}
	for left = 0, canvasSize.X - 1, SAMPLE_WIDTH do
		local u = (left + SAMPLE_WIDTH / 2 - halfCanvas.X) / halfWidth
		local column = Instance.new("Frame")
		column.Name = "ScleraSample"
		column.BorderSizePixel = 0
		column.BackgroundColor3 = Color3.new(1, 1, 1)
		column.Visible = false
		local gradient = Instance.new("UIGradient")
		gradient.Rotation = 90
		gradient.Color = tint(u)
		gradient.Parent = column
		column.Parent = canvas
		columns[#columns + 1] = { frame = column, x = u * halfWidth * scale, left = left }
	end
	canvas.Parent = surface

	return function(camera, visible)
		canvas.Enabled = visible
		if not visible then
			return
		end
		for _, column in columns do
			local top, bottom = boundsAt(camera, column.x)
			local height = (top - bottom) / scale
			local open = height > 0.25
			column.frame.Visible = open
			if open then
				column.frame.Position = UDim2.fromOffset(column.left, halfCanvas.Y - top / scale)
				-- A fractional overlap closes raster gaps between columns.
				column.frame.Size = UDim2.fromOffset(SAMPLE_WIDTH + 0.25, height)
			end
		end
	end
end
