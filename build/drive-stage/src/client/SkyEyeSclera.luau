local palette = require(script.Parent.SkyEyePalette)
local key = ColorSequenceKeypoint.new

-- Contiguous patches of rose in the corners, with a shadow cast by the upper lip.
return function(canvas, u)
	local edge = math.clamp((math.abs(u) - 0.30) / 0.70, 0, 1)
	local grain = math.noise(u * 23, 0.7, 1.9)
	local wash = math.clamp(edge ^ 1.3 + grain * edge * 0.22, 0, 1)
	local center = palette.Ivory:Lerp(palette.Rose, wash):Lerp(palette.UpperShade, edge ^ 4)
	local rim = palette.Rose:Lerp(palette.DeepShadow, 0.33 + 0.62 * edge)
	local strip = Instance.new("Frame")
	strip.Name = "Sclera"
	strip.BorderSizePixel = 0
	strip.BackgroundColor3 = Color3.new(1, 1, 1)
	strip.BackgroundTransparency = edge ^ 6
	strip.Visible = false
	strip.ZIndex = 1

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new({
		key(0, rim),
		key(0.14 + 0.05 * grain, center:Lerp(rim, 0.40)),
		key(0.43, center:Lerp(rim, 0.06)),
		key(0.61, center),
		key(0.90, center:Lerp(rim, 0.27)),
		key(1, rim:Lerp(palette.LowerCopper, 0.26)),
	})
	gradient.Parent = strip
	strip.Parent = canvas
	return strip
end
