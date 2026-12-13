local palette = require(script.Parent.SkyEyePalette)
local RADIUS = 265
local DILATED, FOCUSED = 151, 99

-- Bake two half-chords per sample. Noise in angular coordinates keeps the
-- striations radial and continuous across the seam at +/- pi.
local function pigment(x, y)
	local r = math.sqrt(x * x + y * y)
	local angle = math.atan2(y, x) + 0.065 * r + 0.026 * math.noise(x * 4, y * 4, 0.4)
	local a, b = math.cos(angle), math.sin(angle)
	local folds = math.noise(8 * a, 8 * b, r * 2)
	local fibers = math.noise(21 * a, 21 * b, r * 3.5)
	local heat = math.clamp(0.63 + 0.88 * folds + 0.68 * fibers + 0.12 * y, 0, 1)
	local red = palette.Crimson:Lerp(palette.Scarlet, heat)
	local sparks = math.clamp((heat - 0.74) * 3.8, 0, 1) * (1 - math.abs(r - 0.55))
	red = red:Lerp(palette.Fire, sparks)
	local rim = math.clamp((r - 0.74 + 0.05 * folds) / 0.26, 0, 1)
	local inner = math.clamp((0.48 - r + 0.06 * fibers) * 7, 0, 1)
	return red:Lerp(palette.Limbus, math.max(rim ^ 1.45, 0.67 * inner, math.max(0, -y) ^ 3 * 0.55))
end

local function halfChord(parent, dx, height, side)
	local stops = {}
	for i = 0, 16 do
		local t = i / 16
		local y = if side < 0 then (t - 1) * height else t * height
		stops[i + 1] = ColorSequenceKeypoint.new(t, pigment(dx / RADIUS, y / RADIUS))
	end
	local band = Instance.new("Frame")
	band.Name = "RadialFibers"
	band.AnchorPoint = Vector2.new(0, if side < 0 then 1 else 0)
	band.BackgroundColor3 = Color3.new(1, 1, 1)
	band.BorderSizePixel = 0
	band.Size = UDim2.new(1, 0, 0, height)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(stops)
	gradient.Parent = band
	band.Parent = parent
	return band
end

return function(canvas, columns, step)
	local slices = {}
	local span = math.floor(RADIUS / step)
	for i = -span, span - 1 do
		local dx = (i + 0.5) * step
		local height = math.round(math.sqrt(RADIUS ^ 2 - dx ^ 2))
		local mask = Instance.new("Frame")
		mask.Name = "Iris"
		mask.BackgroundTransparency = 1
		mask.ClipsDescendants = true
		mask.Visible = false
		mask.ZIndex = 2
		mask.Parent = canvas

		local pupil = Instance.new("Frame")
		pupil.Name = "Pupil"
		pupil.AnchorPoint = Vector2.new(0, 0.5)
		pupil.BackgroundColor3 = palette.Pupil
		pupil.BorderSizePixel = 0
		pupil.ZIndex = 2
		pupil.Parent = mask
		slices[#slices + 1] = {
			mask = mask, dx = dx, index = #columns / 2 + i + 1,
			upper = halfChord(mask, dx, height, -1),
			lower = halfChord(mask, dx, height, 1),
			pupil = pupil,
		}
	end

	local shown, lastRadius = false, nil
	return function(visible, offset, focus, time, tension)
		if not visible then
			if shown then
				for _, slice in slices do
					slice.mask.Visible = false
					slice.col = nil
				end
				shown = false
			end
			return
		end
		shown = true
		local limit = #columns / 2 - span
		local shift = math.clamp(math.round(offset.X / step), -limit, limit)
		local center = columns[#columns / 2 + shift + 1]
		local gap = center.bottom - center.top
		local aim = (center.top + center.bottom) / 2 - offset.Y * math.min(1, gap / 160)
		local y = math.round(math.lerp(aim, canvas.CanvasSize.Y / 2 - 6, focus))
		local tremor = (1 - focus) * tension * 6 * math.sin(time * 7.4)
		local radius = math.round(math.lerp(DILATED, FOCUSED, focus) + tremor)
		for _, slice in slices do
			-- Only the mask follows the lids. Neither the iris nor the pupil
			-- changes aspect ratio when the eye narrows or glances sideways.
			local col = columns[slice.index + shift]
			local mask = slice.mask
			if slice.col ~= col or slice.top ~= col.top or slice.bottom ~= col.bottom then
				slice.col, slice.top, slice.bottom = col, col.top, col.bottom
				mask.Visible = col.bottom > col.top
				mask.Position = UDim2.fromOffset(col.left, col.top)
				mask.Size = UDim2.fromOffset(step, col.bottom - col.top)
			end
			if slice.origin ~= y - col.top then
				slice.origin = y - col.top
				local origin = UDim2.fromOffset(0, slice.origin)
				slice.upper.Position = origin
				slice.lower.Position = origin
				slice.pupil.Position = origin
			end
			if radius ~= lastRadius then
				local half = math.sqrt(math.max(0, radius ^ 2 - slice.dx ^ 2))
				slice.pupil.Size = UDim2.fromOffset(step, 2 * math.round(half))
			end
		end
		lastRadius = radius
	end
end
