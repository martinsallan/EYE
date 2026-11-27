local RGB = Color3.fromRGB
local clamp = math.clamp

local stormDark = RGB(52, 35, 66)
local stormLight = RGB(152, 108, 133)
local lidShadow = RGB(57, 31, 47)
local lidLight = RGB(158, 84, 90)
local ash = RGB(250, 193, 161)
local copper = RGB(145, 43, 47)
local ember = RGB(255, 170, 83)
local pupil = RGB(27, 16, 31)
local glint = RGB(255, 224, 169)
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

local art = { Direction = Vector3.new(0.12, 0.77, -1).Unit }

function art.silhouette(x)
	local across = math.abs(x)
	local seam = 0.071 * (1 - across ^ 1.9) - 0.028 * x + 0.006 * math.sin(x * 7.3)
	local span = math.max(0, 1 - (across / 0.95) ^ 1.65) ^ 0.68
	return seam, span
end

function art.sky(x, y, seam, span)
	local across = math.abs(x)
	local distance = math.abs(y - seam)
	local curl = y + across ^ 1.65 * (if y < seam then 0.19 else -0.15)
	local noise = cloud(x * 2.2 + y * 1.6, curl * 9.5 + 3)
	local radius = math.sqrt((across * 0.8) ^ 2 + (distance * 1.75) ^ 2)
	local edge = smooth(0.025, 0.29, 1 - across)
		* (1 - smooth(0.39, 1.01, radius + noise * 0.14))
		* smooth(0.055, 0.19, 0.643 - math.abs(y))
	local clouds = stormDark:Lerp(stormLight, smooth(-0.36, 0.46, noise + y * 0.48))
	local socket = (1 - smooth(0.075, 0.44 + span * 0.13, distance)) * edge
	local folds = math.sin((distance + across ^ 1.7 * 0.16 + noise * 0.064) * 35)
	local lid = lidShadow:Lerp(lidLight, smooth(-0.58, 0.94, folds * 0.37 + noise))
	local opacity = clamp(edge * (0.57 + socket * 0.57 + noise * 0.58), 0, 1)
	return clouds:Lerp(lid, socket), opacity
end

function art.eye(x, y, gazeX, gazeY)
	local across = math.abs(x)
	local haze = math.noise(x * 4.3, y * 9.6 + x * x * 2, 6)
	local diffuse = smooth(-0.04, 0.56, 0.47 - across * 0.54 + y * 0.39 + haze * 0.17)
	local sclera = lidShadow:Lerp(ash, diffuse)
	x -= gazeX
	y -= gazeY
	local radius = math.sqrt(x * x + y * y) / IRIS_RADIUS
	if radius >= 1 then
		return sclera
	end
	local angle = math.atan2(y, x)
	local fibers = math.noise(math.cos(angle) * 5, math.sin(angle) * 5, radius * 0.66 + 3)
	local spokes = (0.5 + 0.5 * math.sin(angle * 23 + math.sin(angle * 7) + radius * 3)) ^ 2
	local fire = clamp(0.52 + fibers * 0.69 + spokes * 0.35, 0, 1)
	local color = copper:Lerp(ember, fire * (1 - smooth(0.67, 0.98, radius) * 0.7))
	color = color:Lerp(lidShadow, smooth(0.78, 0.98, radius) * 0.92)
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

function art.eyeRows(x, gazeX, gazeY, top, bottom)
	local offset = x - gazeX
	if math.abs(offset) >= IRIS_RADIUS then
		local third = (bottom - top) / 3
		return { top, top + third, bottom - third, bottom }
	end
	local rows = { top, bottom }
	-- Follow the contours in every strip so the iris and pupil stay round while the lids move.
	addIntersection(rows, offset, gazeY, IRIS_RADIUS, IRIS_RADIUS)
	addIntersection(rows, offset, gazeY, 0.272, 0.272)
	addIntersection(rows, offset, gazeY, PUPIL_WIDTH * 1.18, PUPIL_HEIGHT * 1.18)
	addIntersection(rows, offset, gazeY, PUPIL_WIDTH * 0.9, PUPIL_HEIGHT * 0.9)
	local reflectionY = gazeY - 0.135 - offset * 0.18
	addIntersection(rows, offset + 0.105, reflectionY, 0.049, 0.026)
	if math.abs(offset + 0.105) < 0.044 and reflectionY > top and reflectionY < bottom then
		rows[#rows + 1] = reflectionY
	end
	table.sort(rows)
	while #rows < 14 do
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

art.RimShadow = lidShadow
art.RimLight = RGB(219, 124, 88)
art.RimBright = glint

return art
