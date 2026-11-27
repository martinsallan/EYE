local RGB = Color3.fromRGB
local SAMPLE_WIDTH = 5
local COLOR_STOPS = 16
local ASH = RGB(154, 168, 156)
local PEARL = RGB(227, 237, 217)
local BRUISE = RGB(93, 77, 113)
local MARBLING = RGB(60, 55, 79)
local SHADOW = RGB(57, 33, 55)

local function tint(u)
	local corner = math.clamp((math.abs(u) - 0.34) / 0.66, 0, 1)
	local stops = table.create(COLOR_STOPS + 1)
	for index = 0, COLOR_STOPS do
		local y = index / COLOR_STOPS
		local warp = math.noise(u * 2.8, y * 1.9, 4.7)
		-- The pattern lives in aperture coordinates so it folds into the seam when the eye closes.
		local pooling = math.noise(u * 3.2 + warp * 0.6, y * 2.9, 2.6)
		local fold = math.noise(u * 6.4 + y * 1.8 + warp * 1.7, y * 2.7 + warp, 6.3)
		local pale = math.clamp(0.48 + 1.40 * pooling + 0.45 * fold, 0, 1)
		local stain = math.clamp(0.18 - 1.8 * pooling + 0.48 * fold, 0, 0.92)
		local ridge = math.clamp(1 - math.abs(fold + 0.17) / 0.20, 0, 1) ^ 2
		local rim = math.abs(2 * y - 1) ^ 2.1
		local shade = 1 - (1 - 0.79 * rim) * (1 - 0.94 * corner ^ 1.3)
		local color = ASH:Lerp(PEARL, pale):Lerp(BRUISE, stain):Lerp(MARBLING, 0.43 * ridge)
		stops[index + 1] = ColorSequenceKeypoint.new(y, color:Lerp(SHADOW, shade))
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
	canvas.Brightness = 1.68
	canvas.Enabled = false
	canvas.Parent = surface

	local halfCanvas = canvasSize / 2
	local columns = {}
	for left = 0, canvasSize.X - 1, SAMPLE_WIDTH do
		local x = (left + SAMPLE_WIDTH / 2 - halfCanvas.X) * scale
		local frame = Instance.new("Frame")
		frame.Name = "ScleraSample"
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = Color3.new(1, 1, 1)
		frame.Visible = false
		frame.Parent = canvas
		local shade = Instance.new("UIGradient")
		shade.Rotation = 90
		shade.Color = tint(x / (halfWidth * scale))
		shade.Parent = frame
		columns[#columns + 1] = { frame = frame, x = x, left = left }
	end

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
				-- Samples sit below a screen pixel at road distance. A fractional overlap closes raster gaps.
				column.frame.Size = UDim2.fromOffset(SAMPLE_WIDTH + 0.25, height)
			end
		end
	end
end
