local palette = require(script.Parent.SkyEyePalette)
local makeSclera = require(script.Parent.SkyEyeSclera)
local WIDTH, HEIGHT = 2048, 960
local STRIP = 5

local function contour(u)
	local arch = (1 - math.abs(u) ^ 1.55) ^ 1.32
	local seam = (-5 + 22 * u + 19 * math.noise(u * 4.3, 1.8, 1.4)
		+ 7 * math.noise(u * 13.8, 2, 1.1)) * arch
	return arch, seam
end

local function edgeOffset(u, arch, side, opening, motionTime, tension)
	local seam = 4.8 * math.sin(motionTime * 1.3 + u * 3.6)
		+ 2.3 * math.sin(motionTime * 2.2 - u * 7.8)
	local roll = (6 + 14 * tension) * math.sin(motionTime * 2.45 - u * 5.8 + side * 0.9)
		+ 3 * math.sin(motionTime * 4.1 + u * 10.7 - side)
	return arch * (seam + opening * roll)
end

local function lidTravel(u, arch, side)
	local grain = math.noise(u * 5.3, side * 0.73, 0.4)
	local torn = math.noise(u * 32, side, 2.8)
	return side * arch * ((if side > 0 then 225 else 201) + 20 * grain + 8 * torn), grain
end

local function lip(canvas, u, arch, side, grain)
	local upper = side > 0
	local ripple = math.noise(u * 13.5, side, 2.8)
	local glint = math.clamp(0.55 + grain + 0.7 * ripple, 0, 1)
	local rim = if upper then palette.UpperShade:Lerp(palette.Copper, glint)
		else palette.LowerShade:Lerp(palette.LowerCopper, glint)
	local height = 3 + arch * (4 + 5 * glint)
	local fold = Instance.new("Frame")
	fold.Name = if upper then "UpperFold" else "LowerFold"
	fold.BorderSizePixel = 0
	fold.BackgroundColor3 = rim
	fold.BackgroundTransparency = math.abs(u) ^ 9
	fold.AnchorPoint = Vector2.new(0, if upper then 1 else 0)
	fold.Size = UDim2.fromOffset(STRIP, height)
	fold.ZIndex = if upper then 4 else 3
	fold.Parent = canvas
	return fold, rim, height
end

return function(surface, halfWidth)
	local canvas = Instance.new("SurfaceGui")
	canvas.Name = "CloudLids"
	canvas.Face = Enum.NormalId.Back
	canvas.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	canvas.CanvasSize = Vector2.new(WIDTH, HEIGHT)
	canvas.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	canvas.LightInfluence = 0.02
	canvas.MaxDistance = 0
	canvas.Parent = surface

	local columns = {}
	for x = -halfWidth, halfWidth - STRIP, STRIP do
		local left = WIDTH / 2 + x
		local u = (x + STRIP / 2) / halfWidth
		local arch, seam = contour(u)
		local rise, grain = lidTravel(u, arch, 1)
		local fall, lowerGrain = lidTravel(u, arch, -1)
		local upper, rim, height = lip(canvas, u, arch, 1, grain)
		columns[#columns + 1] = {
			left = left, u = u, arch = arch, seam = seam, rise = rise, fall = fall,
			upper = upper, lower = lip(canvas, u, arch, -1, lowerGrain),
			rim = rim, height = height, glow = 0, sclera = makeSclera(canvas, u),
		}
	end

	local opening, motionTime, tension = 0, 0, 0
	local upper, lower = 0, 0
	local function bounds(u, arch, seam, rise, fall)
		local top = seam + upper * rise + edgeOffset(u, arch, 1, opening, motionTime, tension)
		local bottom = seam + lower * fall + edgeOffset(u, arch, -1, opening, motionTime, tension)
		return top, bottom
	end

	local function move(aperture, time, strain)
		opening, motionTime, tension = aperture, time, strain
		upper, lower = opening ^ 0.84, opening ^ 1.38
		local resting = (1 - math.clamp(opening / 0.20, 0, 1)) ^ 2
		local pulse = 0.5 + 0.5 * math.sin(5.4 * time)
		canvas.Brightness = 2.18 + 0.62 * resting + 0.54 * strain * pulse
		local travel = (time / 7.5) % 1
		local ember = math.lerp(-0.83, 0.83, travel)
		local echo = 0.70 * math.sin(time * 0.46 + 1.1)
		local strength = math.sin(math.pi * travel) ^ 0.7
		for _, col in columns do
			local top, bottom = bounds(col.u, col.arch, col.seam, col.rise, col.fall)
			local y0 = math.round(HEIGHT / 2 - top)
			local y1 = math.round(HEIGHT / 2 - bottom)
			if col.top ~= y0 or col.bottom ~= y1 then
				col.top, col.bottom = y0, y1
				col.upper.Position = UDim2.fromOffset(col.left, y0 + 2)
				col.lower.Position = UDim2.fromOffset(col.left, y1 - 2)
				col.sclera.Visible = y1 > y0
				if y1 > y0 then
					col.sclera.Position = UDim2.fromOffset(col.left, y0)
					col.sclera.Size = UDim2.fromOffset(STRIP, y1 - y0)
				end
			end
			local core = math.max(0, 1 - math.abs(col.u - ember) / 0.34) ^ 2 * strength
			local secondary = math.max(0, 1 - math.abs(col.u - echo) / 0.25) ^ 2 * 0.62
			local glow = math.round(24 * resting * col.arch * (0.15 + 0.85 * math.max(core, secondary)))
			if glow ~= col.glow then
				local amount = glow / 24
				col.upper.BackgroundColor3 = col.rim:Lerp(palette.Ember, amount)
				col.upper.Size = UDim2.fromOffset(STRIP, col.height + 9 * amount)
				col.glow = glow
			end
		end
	end

	local function apertureAt(x)
		local u = math.clamp(x / halfWidth, -1, 1)
		local arch, seam = contour(u)
		return bounds(u, arch, seam, lidTravel(u, arch, 1), lidTravel(u, arch, -1))
	end
	local function makeRipple(x, side)
		local u = math.clamp(x / halfWidth, -1, 1)
		local arch = contour(u)
		return function(delay)
			return edgeOffset(u, arch, side, opening, motionTime - delay, tension)
		end
	end
	return move, canvas, columns, STRIP, apertureAt, makeRipple
end
