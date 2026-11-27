local RGB = Color3.fromRGB
local SAMPLE_WIDTH = 5

local function tint(u)
	local corner = math.clamp((math.abs(u) - 0.12) / 0.88, 0, 1)
	corner = corner * corner * (3 - 2 * corner)
	local folds = math.noise(u * 2.6, 0.32, 0.7)
	local mottling = math.noise(u * 5.8, 1.7, 0.15)
	local color = RGB(187, 150, 147):Lerp(RGB(94, 53, 74), corner)
	color = color:Lerp(RGB(169, 105, 115), math.clamp(0.19 + folds * 0.30 + mottling * 0.14, 0, 0.42))
	local lightY = 0.46 + 0.10 * folds + 0.04 * u
	local sheen = color:Lerp(RGB(222, 171, 154), 0.30 * (1 - corner))
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, color:Lerp(RGB(80, 40, 64), 0.60)),
		ColorSequenceKeypoint.new(0.16, color:Lerp(RGB(119, 67, 82), 0.38)),
		ColorSequenceKeypoint.new(lightY, sheen),
		ColorSequenceKeypoint.new(0.74, color:Lerp(RGB(137, 80, 98), 0.23 + 0.13 * mottling)),
		ColorSequenceKeypoint.new(1, color:Lerp(RGB(83, 38, 65), 0.57)),
	})
end

return function(surface, canvasSize, halfWidth, scale, boundsAt)
	local canvas = Instance.new("SurfaceGui")
	canvas.Name = "ScleraColor"
	canvas.Face = Enum.NormalId.Back
	canvas.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	canvas.CanvasSize = canvasSize
	canvas.LightInfluence = 0.03
	canvas.Brightness = 1.72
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
