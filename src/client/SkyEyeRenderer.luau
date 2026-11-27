local art = require(script.Parent.SkyEyeArt)

local SKY_COLUMNS = 320
local IRIS_COLUMNS = 360
local CORNER_COLUMNS = 80
local BASE = Color3.fromRGB(232, 199, 174)

local function addStop(colors, transparency, time, color, opacity)
	local previous = colors[#colors]
	if previous and time - previous.Time < 0.00001 then
		if time < 1 then
			return
		end
		colors[#colors] = nil
		transparency[#transparency] = nil
	end
	local tint = Color3.new(
		math.min(1, color.R / BASE.R),
		math.min(1, color.G / BASE.G),
		math.min(1, color.B / BASE.B)
	)
	colors[#colors + 1] = ColorSequenceKeypoint.new(time, tint)
	transparency[#transparency + 1] = NumberSequenceKeypoint.new(time, 1 - opacity)
end

local function makeStrip(surface, layer, colors, transparency)
	local strip = Instance.new("Frame")
	strip.BackgroundColor3 = BASE
	strip.BackgroundTransparency = 1
	strip.BorderSizePixel = 0
	strip.Visible = false
	strip.ZIndex = layer

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(colors)
	gradient.Transparency = NumberSequence.new(transparency)
	gradient.Parent = strip
	strip.Parent = surface
	return strip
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
		local seam, span, fray = art.silhouette(x)
		local colors, transparency = {}, {}
		for step = 0, 19 do
			local t = step / 19
			local y = t * spanY - halfHeight
			local color, opacity = art.sky(x, y, seam, span)
			addStop(colors, transparency, t, color, opacity * horizonFade(y))
		end
		local cloud = makeStrip(surface, 1, colors, transparency)
		place(cloud, left, right, -halfHeight, halfHeight)
		cloud.BackgroundTransparency = 0
		cloud.Visible = true

		if span > 0 then
			local color, gap = art.crack(x, fray)
			local strength = math.min(1, span * 1.7) * (0.10 + gap * 0.82)
			local crackColors, crackTransparency = {}, {}
			addStop(crackColors, crackTransparency, 0, color, 0)
			addStop(crackColors, crackTransparency, 0.32, color, strength * 0.25)
			addStop(crackColors, crackTransparency, 0.49, color, strength)
			addStop(crackColors, crackTransparency, 0.68, color, strength * 0.32)
			addStop(crackColors, crackTransparency, 1, color, 0)
			local crack = makeStrip(surface, 4, crackColors, crackTransparency)
			local top, bottom = art.aperture(seam, span, fray, 0)
			place(crack, left, right, top, bottom)
			cracks[#cracks + 1] = crack
		end
		if column % 64 == 63 then
			task.wait()
		end
	end

	local function makeHalf(x, low, high, top, bottom, fray)
		local colors, transparency = {}, {}
		for _, y in art.eyeRows(x, low, high, top, bottom) do
			local opacity = art.apertureOpacity(x, y, top, bottom, fray) * horizonFade(y)
			addStop(colors, transparency, (y - low) / (high - low), art.eye(x, y), opacity)
		end
		return makeStrip(surface, 3, colors, transparency)
	end

	local function addBand(startX, endX, columns)
		for column = 0, columns - 1 do
			local left = startX + (endX - startX) * column / columns
			local right = startX + (endX - startX) * (column + 1) / columns
			local x = (left + right) / 2
			local seam, span, fray = art.silhouette(x)
			local top, bottom, middle = art.pose(seam, span, fray, 1, 0, horizonRow)
			apertureStrips[#apertureStrips + 1] = {
				upper = makeHalf(x, top, middle, top, bottom, fray),
				lower = makeHalf(x, middle, bottom, top, bottom, fray),
				left = left, right = right,
				leftWeight = art.gazeWeight(left), rightWeight = art.gazeWeight(right),
				centerWeight = art.gazeWeight(x), seam = seam, span = span, fray = fray,
			}
			if column % 64 == 63 then
				task.wait()
			end
		end
	end

	-- Give the pupil and iris about three times the horizontal sample density of the sky.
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
				crack.BackgroundTransparency = reveal
				crack.Visible = reveal < 1
			end
		end
		if body then
			for _, slice in apertureStrips do
				local left = slice.left + gazeX * slice.leftWeight
				local right = slice.right + gazeX * slice.rightWeight
				local top, bottom, middle = art.pose(slice.seam, slice.span, slice.fray,
					opening, gazeY * slice.centerWeight, horizonRow)
				place(slice.upper, left, right, top, middle)
				place(slice.lower, left, right, middle, bottom)
				if lastReveal ~= reveal then
					slice.upper.BackgroundTransparency = 1 - reveal
					slice.lower.BackgroundTransparency = 1 - reveal
				end
				if not showingBody then
					slice.upper.Visible = true
					slice.lower.Visible = true
				end
			end
		elseif showingBody then
			for _, slice in apertureStrips do
				slice.upper.Visible = false
				slice.lower.Visible = false
			end
		end
		showingBody, lastReveal = body, reveal
	end
end
