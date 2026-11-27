local art = require(script.Parent.SkyEyeArt)

local SKY_COLUMNS = 128
local CRACK_COLUMNS = 64
local IRIS_COLUMNS = 360
local CORNER_COLUMNS = 80
local CRACK_FADE = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.32, 0.75),
	NumberSequenceKeypoint.new(0.49, 0),
	NumberSequenceKeypoint.new(0.68, 0.68),
	NumberSequenceKeypoint.new(1, 1),
})

local function addStop(colors, transparency, time, color, opacity)
	local previous = colors[#colors]
	if previous and time - previous.Time < 0.00001 then
		if time < 1 then
			return
		end
		colors[#colors] = nil
		transparency[#transparency] = nil
	end
	colors[#colors + 1] = ColorSequenceKeypoint.new(time, color)
	transparency[#transparency + 1] = NumberSequenceKeypoint.new(time, 1 - opacity)
end

local function makeStrip(surface, layer, baseColor, opacity, colors)
	local strip = Instance.new("Frame")
	strip.BackgroundColor3 = baseColor
	strip.BackgroundTransparency = 1
	strip.BorderSizePixel = 0
	strip.Visible = false
	strip.ZIndex = layer

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Transparency = opacity
	if colors then
		gradient.Color = ColorSequence.new(colors)
	end
	gradient.Parent = strip
	strip.Parent = surface
	return strip
end

local function makePaintedStrip(surface, layer, colors, transparency)
	local red, green, blue = 0.001, 0.001, 0.001
	for _, key in colors do
		red = math.max(red, key.Value.R)
		green = math.max(green, key.Value.G)
		blue = math.max(blue, key.Value.B)
	end
	-- The frame keeps its local hue if the client drops the gradient.
	for index, key in colors do
		local color = key.Value
		local tint = Color3.new(color.R / red, color.G / green, color.B / blue)
		colors[index] = ColorSequenceKeypoint.new(key.Time, tint)
	end
	return makeStrip(surface, layer, Color3.new(red, green, blue), NumberSequence.new(transparency), colors)
end

return function(surface, halfHeight, horizonRow, horizonFade)
	local spanY = 2 * halfHeight
	local apertureStrips, cracks = {}, {}

	local function place(strip, left, right, top, bottom)
		strip.Position = UDim2.fromScale((left + 1) / 2, (top + halfHeight) / spanY)
		strip.Size = UDim2.fromScale((right - left) / 2, (bottom - top) / spanY)
	end

	for column = 0, SKY_COLUMNS - 1 do
		local left = 2 * column / SKY_COLUMNS - 1
		local right = 2 * (column + 1) / SKY_COLUMNS - 1
		local x = (left + right) / 2
		local seam, span = art.silhouette(x)
		local colors, transparency = {}, {}
		for step = 0, 19 do
			local t = step / 19
			local y = t * spanY - halfHeight
			local color, opacity = art.sky(x, y, seam, span)
			addStop(colors, transparency, t, color, opacity * horizonFade(y))
		end
		local cloud = makePaintedStrip(surface, 1, colors, transparency)
		place(cloud, left, right, -halfHeight, halfHeight)
		cloud.BackgroundTransparency = 0
		cloud.Visible = true

		if column % 64 == 63 then
			task.wait()
		end
	end

	for column = 0, CRACK_COLUMNS - 1 do
		local left = -0.96 + 1.92 * column / CRACK_COLUMNS
		local right = -0.96 + 1.92 * (column + 1) / CRACK_COLUMNS
		local x = (left + right) / 2
		local seam, span, fray = art.silhouette(x)
		local color, gap = art.crack(x, fray)
		local strip = makeStrip(surface, 4, color, CRACK_FADE)
		local top, bottom = art.aperture(seam, span, fray, 0)
		place(strip, left, right, top, bottom)
		cracks[#cracks + 1] = {
			strip = strip,
			strength = math.min(1, span * 1.7) * (0.10 + gap * 0.82),
		}
	end

	local function makeApertureStrip(x, low, high, top, bottom, fray)
		local colors, transparency = {}, {}
		for _, y in art.eyeRows(x, low, high, top, bottom) do
			local opacity = art.apertureOpacity(x, y, top, bottom, fray) * horizonFade(y)
			addStop(colors, transparency, (y - low) / (high - low), art.eye(x, y), opacity)
		end
		return makePaintedStrip(surface, 3, colors, transparency)
	end

	local function addBand(startX, endX, columns)
		for column = 0, columns - 1 do
			local left = startX + (endX - startX) * column / columns
			local right = startX + (endX - startX) * (column + 1) / columns
			local x = (left + right) / 2
			local seam, span, fray = art.silhouette(x)
			local top, bottom, middle = art.pose(seam, span, fray, 1, 0, horizonRow)
			local split = math.abs(x) < art.PupilDetailRadius
			apertureStrips[#apertureStrips + 1] = {
				upper = makeApertureStrip(x, top, if split then middle else bottom, top, bottom, fray),
				lower = if split then makeApertureStrip(x, middle, bottom, top, bottom, fray) else nil,
				left = left, right = right,
				leftWeight = art.gazeWeight(left), rightWeight = art.gazeWeight(right),
				verticalWeight = art.verticalGazeWeight(x), seam = seam, span = span, fray = fray,
			}
			if column % 64 == 63 then
				task.wait()
			end
		end
	end

	-- Keep the densest horizontal sampling in the iris and reserve two gradients for the pupil.
	addBand(-0.96, -0.36, CORNER_COLUMNS)
	addBand(-0.36, 0.36, IRIS_COLUMNS)
	addBand(0.36, 0.96, CORNER_COLUMNS)

	local showingBody, lastReveal
	return function(opening, gazeX, gazeY)
		local t = math.clamp((opening - 0.030) / 0.13, 0, 1)
		local reveal = t * t * (3 - 2 * t)
		local body = reveal > 0
		if lastReveal ~= reveal then
			for _, crack in cracks do
				crack.strip.BackgroundTransparency = 1 - (1 - reveal) * crack.strength
				crack.strip.Visible = reveal < 1
			end
		end
		if body then
			for _, slice in apertureStrips do
				local left = slice.left + gazeX * slice.leftWeight
				local right = slice.right + gazeX * slice.rightWeight
				local top, bottom, middle = art.pose(slice.seam, slice.span, slice.fray, opening,
					gazeY * slice.verticalWeight, horizonRow)
				local lower = slice.lower
				if lower then
					place(slice.upper, left, right, top, middle)
					place(lower, left, right, middle, bottom)
				else
					place(slice.upper, left, right, top, bottom)
				end
				if lastReveal ~= reveal then
					slice.upper.BackgroundTransparency = 1 - reveal
					if lower then
						lower.BackgroundTransparency = 1 - reveal
					end
				end
				if not showingBody then
					slice.upper.Visible = true
					if lower then
						lower.Visible = true
					end
				end
			end
		elseif showingBody then
			for _, slice in apertureStrips do
				slice.upper.Visible = false
				if slice.lower then
					slice.lower.Visible = false
				end
			end
		end
		showingBody, lastReveal = body, reveal
	end
end
