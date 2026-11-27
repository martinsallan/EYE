local RGB = Color3.fromRGB
local clamp = math.clamp

local stormDark = RGB(37, 20, 46)
local stormLight = RGB(160, 98, 116)
local lidShadow = RGB(49, 23, 45)
local lidLight = RGB(191, 87, 89)
local ash = RGB(232, 164, 146)
local coal = RGB(74, 19, 32)
local copper = RGB(184, 48, 35)
local ember = RGB(255, 161, 70)
local pupil = RGB(19, 10, 23)
local glint = RGB(255, 220, 151)
local IRIS_RADIUS = 0.296
local PUPIL_WIDTH, PUPIL_HEIGHT = 0.060, 0.235

local function smooth(low, high, value)
	local t = clamp((value - low) / (high - low), 0, 1)
	return t * t * (3 - 2 * t)
end

local function cloud(x, y)
	return math.noise(x, y, 3)
		+ 0.49 * math.noise(x * 2.13 + 3, y * 2.1, 1)
		+ 0.19 * math.noise(x * 4.7, y * 4.3 + 5, 8)
end

local art = {
	Direction = Vector3.new(0.62, 0.325, -1).Unit,
	IrisRadius = IRIS_RADIUS,
	PupilDetailRadius = 0.09,
}

function art.silhouette(x)
	local across = math.abs(x)
	local seam = 0.033 * (1 - across ^ 1.9) - 0.025 * x + 0.009 * math.sin(x * 7.3)
	local span = math.max(0, 1 - (across / 0.96) ^ 1.7) ^ 0.70
	local fray = cloud(x * 7, 2.8)
	return seam, span, fray
end

function art.sky(x, y, seam, span)
	local across = math.abs(x)
	local distance = math.abs(y - seam)
	local curl = y + across ^ 1.75 * (if y < seam then 0.22 else -0.09)
	local warp = math.noise(4.3 * x, curl * 8.5, 5.4)
	local rolling = cloud(x * 3.1 + warp * 0.65, curl * 11.3 + warp * 1.45)
	local eddies = math.noise(x * 12.6 + warp, curl * 25.2, 2)
	local radius = math.sqrt((across * 0.82) ^ 2 + (distance * 1.69) ^ 2)
	local edge = smooth(0.015, 0.27, 1 - across)
		* (1 - smooth(0.36, 1.02, radius + rolling * 0.17))
		* smooth(0.045, 0.16, 0.643 - math.abs(y))
	local banks = smooth(-0.33, 0.49, rolling + eddies * 0.34)
	local clouds = stormDark:Lerp(stormLight, banks * 0.83)
	local folds = 0.5 + 0.5 * math.sin((distance + across ^ 1.65 * 0.19 + rolling * 0.083) * 52)
	local nearSeam = (1 - smooth(0.07, 0.39 + span * 0.12, distance)) * edge
	local firelight = nearSeam * smooth(0.27, 0.86, folds * 0.50 + banks * 0.52) * 0.55
	local opacity = clamp(edge * (0.71 + rolling * 0.62 + eddies * 0.19), 0, 1)
	return clouds:Lerp(lidLight, firelight), opacity
end

function art.aperture(seam, span, fray, opening)
	local top = seam - span * (0.012 + (0.279 + fray * 0.053) * opening)
	local bottom = seam + span * (0.012 + (0.237 + fray * 0.039) * opening)
	return top, bottom
end

function art.crack(x, fray)
	local gap = smooth(-0.24, 0.28, fray + 0.14 * math.sin(x * 32.8))
	return copper:Lerp(glint, gap * 0.66), gap
end

function art.eye(x, y)
	local across = math.abs(x)
	local haze = cloud(x * 4.8, y * 15 + x * x * 3)
	local wisps = math.noise(7.4 * x, 29 * y + haze * 1.7, 6)
	local diffuse = smooth(-0.11, 0.61, 0.48 - across * 0.67 + y * 0.24 + haze * 0.32 + wisps * 0.16)
	local sclera = lidShadow:Lerp(ash, diffuse)
	local radius = math.sqrt(x * x + y * y) / IRIS_RADIUS
	if radius >= 1 then
		return sclera
	end
	local angle = math.atan2(y, x)
	local fibers = math.noise(math.cos(angle) * 4, math.sin(angle) * 4, radius * 1.7 + 3)
	local flow = angle + 0.22 * radius + 0.042 * math.sin(angle * 7 - radius * 5)
	local rays = (0.5 + 0.5 * math.sin(flow * 17 + 1.3 * fibers)) ^ 2
	local hotRing = smooth(0.27, 0.49, radius) * (1 - smooth(0.78, 0.97, radius))
	local fire = clamp((rays * 0.44 + fibers * 0.54) * hotRing, 0, 1)
	local color = coal:Lerp(copper, 0.45 + hotRing * 0.42):Lerp(ember, fire)
	color = color:Lerp(glint, smooth(0.59, 0.94, fire) * 0.55)
	color = color:Lerp(stormDark, smooth(0.84, 0.98, radius) * 0.92)
	local slit = math.sqrt((x / PUPIL_WIDTH) ^ 2 + (y / PUPIL_HEIGHT) ^ 2)
	color = pupil:Lerp(color, smooth(0.9, 1.18, slit))
	local reflection = ((x + 0.105) / 0.044) ^ 2 + ((y + 0.135 + x * 0.18) / 0.023) ^ 2
	color = color:Lerp(glint, 0.92 * (1 - smooth(0.24, 1.48, reflection)))
	return color:Lerp(sclera, smooth(0.95, 1, radius))
end

local function addIntersection(rows, x, centerY, radiusX, radiusY)
	local ratio = x / radiusX
	if math.abs(ratio) < 1 then
		local halfChord = radiusY * math.sqrt(1 - ratio * ratio)
		for _, y in { centerY - halfChord, centerY + halfChord } do
			if y > rows[1] and y < rows[2] then
				rows[#rows + 1] = y
			end
		end
	end
end

function art.eyeRows(x, low, high, top, bottom)
	local iris = math.abs(x) < IRIS_RADIUS
	local rows = { low, high }
	local feather = math.min((bottom - top) * 0.34, 0.083)
	for _, y in { top + feather * 0.42, top + feather, bottom - feather, bottom - feather * 0.42 } do
		if y > low and y < high then
			rows[#rows + 1] = y
		end
	end
	if iris then
		-- Sample the pupil and the new luminous bands on both halves of the iris.
		addIntersection(rows, x, 0, IRIS_RADIUS, IRIS_RADIUS)
		addIntersection(rows, x, 0, 0.270, 0.270)
		addIntersection(rows, x, 0, PUPIL_WIDTH * 1.18, PUPIL_HEIGHT * 1.18)
		addIntersection(rows, x, 0, PUPIL_WIDTH * 0.9, PUPIL_HEIGHT * 0.9)
		local reflectionY = -0.135 - x * 0.18
		addIntersection(rows, x + 0.105, reflectionY, 0.049, 0.026)
		if math.abs(x + 0.105) < 0.044 and reflectionY > low and reflectionY < high then
			rows[#rows + 1] = reflectionY
		end
	end
	table.sort(rows)
	local budget = if iris then 19 else 10
	while #rows < budget do
		local widest, after = 0, 1
		for index = 1, #rows - 1 do
			local gap = rows[index + 1] - rows[index]
			if gap > widest then
				widest, after = gap, index
			end
		end
		table.insert(rows, after + 1, rows[after] + widest / 2)
	end
	return rows
end

function art.apertureOpacity(x, y, top, bottom, fray)
	local gap = math.min(y - top, bottom - y)
	local feather = math.min((bottom - top) * 0.34, 0.083 + fray * 0.04)
	local tornEdge = smooth(0, feather, gap)
	local corner = 1 - smooth(0.64, 0.96, math.abs(x))
	local mist = math.noise(x * 8, y * 27, 4.2)
	return tornEdge * corner * clamp(0.97 + mist * 0.35, 0.72, 1)
end

function art.filamentVisibility(point, horizonRow)
	if (point.X / PUPIL_WIDTH) ^ 2 + (point.Y / PUPIL_HEIGHT) ^ 2 < 1.36 then
		return 0
	end
	local seam, span, fray = art.silhouette(point.X)
	local top, bottom = art.pose(seam, span, fray, 1, 0, horizonRow)
	return smooth(0.014, 0.084, math.min(point.Y - top, bottom - point.Y))
end

function art.gazeWeight(x)
	return 1 - smooth(0.31, 0.94, math.abs(x))
end

function art.verticalGazeWeight(x)
	return 1 - smooth(PUPIL_WIDTH * 0.67, art.PupilDetailRadius, math.abs(x))
end

function art.pose(seam, span, fray, opening, gazeY, horizonRow)
	local top, bottom = art.aperture(seam, span, fray, opening)
	local openTop, openBottom = art.aperture(seam, span, fray, 1)
	bottom = math.min(bottom, horizonRow)
	openBottom = math.min(openBottom, horizonRow)
	local neutral = clamp(-openTop / (openBottom - openTop), 0.065, 0.935)
	local height = bottom - top
	local middle = top + height * clamp(neutral + gazeY / height, 0.065, 0.935)
	return top, bottom, middle
end

return art
