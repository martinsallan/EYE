local palette = require(script.Parent.SkyEyePalette)
local RADIUS = 265
local DILATED, FOCUSED = 151, 99
local SCLERA_BLEED = 1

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

local function halfChord(canvas, dx, height, side)
	local stops = {}
	for i = 0, 16 do
		local t = i / 16
		local y = if side < 0 then (t - 1) * height else t * height
		stops[i + 1] = ColorSequenceKeypoint.new(t, pigment(dx / RADIUS, y / RADIUS))
	end
	local band = Instance.new("Frame")
	band.Name = "RadialFibers"
	band.Visible = false
	band.BackgroundColor3 = Color3.new(1, 1, 1)
	band.BorderSizePixel = 0
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(stops)
	gradient.Parent = band
	band.Parent = canvas
	return band
end

-- At sky distance, coplanar fills can fight for depth even with distinct
-- ZIndexes. Partition each column, preserving the original gradient coordinates.
local function paint(part, left, width, top, bottom, sourceTop, sourceBottom)
	local height = bottom - top
	if height <= 0 then
		part.Visible = false
		return
	end
	part.Position = UDim2.fromOffset(left, top)
	part.Size = UDim2.fromOffset(width, height)
	if sourceTop then
		local gradient = part.UIGradient
		gradient.Scale = (sourceBottom - sourceTop) / height
		gradient.Offset = Vector2.new(0, (sourceTop + sourceBottom - top - bottom) / (2 * height))
	end
	part.Visible = true
end

local function drawColumn(canvas, col, step, slice, y, radius, extendLeft)
	local top, bottom, left = col.top, col.bottom, col.left
	-- Unequal column heights can leave pinholes after projection without MSAA.
	-- Extend only the white, one canvas pixel away from the moving iris.
	local whiteLeft = if extendLeft then left - SCLERA_BLEED else left
	local whiteWidth = step + SCLERA_BLEED
	if not slice then
		paint(col.sclera, whiteLeft, whiteWidth, top, bottom, top, bottom)
		if col.lowerWhite then
			col.lowerWhite.Visible = false
		end
		return
	end

	local outer = slice.height
	local inner = math.round(math.sqrt(math.max(0, radius ^ 2 - slice.dx ^ 2)))
	local irisTop = math.clamp(y - outer, top, bottom)
	local pupilTop = math.clamp(y - inner, top, bottom)
	local pupilBottom = math.clamp(y + inner, top, bottom)
	local irisBottom = math.clamp(y + outer, top, bottom)

	paint(col.sclera, whiteLeft, whiteWidth, top, irisTop, top, bottom)
	paint(slice.upper, left, step, irisTop, pupilTop, y - outer, y)
	paint(slice.pupil, left, step, pupilTop, pupilBottom)
	paint(slice.lower, left, step, pupilBottom, irisBottom, y, y + outer)
	if irisBottom < bottom and not col.lowerWhite then
		col.lowerWhite = col.sclera:Clone()
		col.lowerWhite.Parent = canvas
	end
	if col.lowerWhite then
		paint(col.lowerWhite, whiteLeft, whiteWidth, irisBottom, bottom, top, bottom)
	end
end

return function(canvas, columns, step)
	local slices = {}
	local span = math.floor(RADIUS / step)
	for i = -span, span - 1 do
		local dx = (i + 0.5) * step
		local height = math.round(math.sqrt(RADIUS ^ 2 - dx ^ 2))
		local pupil = Instance.new("Frame")
		pupil.Name = "Pupil"
		pupil.BackgroundColor3 = palette.Pupil
		pupil.BorderSizePixel = 0
		pupil.Visible = false
		pupil.Parent = canvas
		slices[#slices + 1] = {
			dx = dx, height = height,
			upper = halfChord(canvas, dx, height, -1),
			lower = halfChord(canvas, dx, height, 1),
			pupil = pupil,
		}
	end

	local lastY, lastRadius
	return function(offset, focus, time, tension)
		local limit = #columns / 2 - span
		local shift = math.clamp(math.round(offset.X / step), -limit, limit)
		local center = columns[#columns / 2 + shift + 1]
		local gap = center.bottom - center.top
		local aim = (center.top + center.bottom) / 2 - offset.Y * math.min(1, gap / 160)
		local y = math.round(math.lerp(aim, canvas.CanvasSize.Y / 2 - 6, focus))
		local tremor = (1 - focus) * tension * 6 * math.sin(time * 7.4)
		local radius = math.round(math.lerp(DILATED, FOCUSED, focus) + tremor)
		local start = limit + shift
		for index, col in columns do
			local slice = slices[index - start]
			local extendLeft = index <= start + span
			if col.changed or col.slice ~= slice or col.extendLeft ~= extendLeft
				or (slice and (y ~= lastY or radius ~= lastRadius)) then
				drawColumn(canvas, col, step, slice, y, radius, extendLeft)
				col.slice, col.extendLeft = slice, extendLeft
			end
		end
		lastY, lastRadius = y, radius
	end
end
