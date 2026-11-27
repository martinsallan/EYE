local palette = require(script.Parent.SkyEyePalette)
local WIDTH, HEIGHT = 2048, 960
local STRIP = 8

local function edgeOffset(u, arch, side, opening, motionTime, tension)
	-- Both lids share the same seam motion. Their rolls separate only as the gap opens.
	local seam = 4.8 * math.sin(motionTime * 1.3 + u * 3.6)
		+ 2.3 * math.sin(motionTime * 2.2 - u * 7.8)
	local roll = (9 + 24 * tension) * math.sin(motionTime * 2.45 - u * 5.8 + side * 0.9)
		+ 5 * math.sin(motionTime * 4.1 + u * 10.7 - side)
	return arch * (seam + opening * roll)
end

local function lidTravel(u, arch, side)
	local grain = math.noise(u * 5.3, side * 0.73, 0.4)
	return side * arch * (if side > 0 then 228 + 41 * grain else 182 + 34 * grain), grain
end

-- Draw only the lip of each eyelid along the aperture.
return function(surface, halfWidth, contour)
	local canvas = Instance.new("SurfaceGui")
	canvas.Name = "CloudLids"
	canvas.Face = Enum.NormalId.Back
	canvas.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	canvas.CanvasSize = Vector2.new(WIDTH, HEIGHT)
	canvas.AlwaysOnTop = false
	canvas.LightInfluence = 0.28
	canvas.MaxDistance = 0
	canvas.Parent = surface

	local strips = {}
	for _, side in { 1, -1 } do
		for left = 0, WIDTH - STRIP, STRIP do
			local u = (left + STRIP / 2 - WIDTH / 2) / halfWidth
			local _, arch, seam = contour(math.clamp(u, -1, 1))
			local travel, grain = lidTravel(u, arch, side)
			local ripple = math.noise(u * 13.5, side, 2.8)
			local flank = math.clamp((1.07 - math.abs(u)) / 0.34, 0, 1)
			local height = 3 + 4 * arch
			local fold = Instance.new("Frame")
			fold.Name = if side > 0 then "UpperFold" else "LowerFold"
			fold.BorderSizePixel = 0
			local glint = arch * math.clamp(0.55 + 1.25 * grain + 0.7 * ripple, 0, 1)
			local rim = if side > 0 then palette.UpperShade:Lerp(palette.Copper, glint)
				else palette.LowerShade:Lerp(palette.LowerCopper, glint)
			fold.BackgroundColor3 = rim
			fold.BackgroundTransparency = 1 - flank
			fold.AnchorPoint = Vector2.new(0, if side > 0 then 1 else 0)
			fold.Size = UDim2.fromOffset(STRIP, height)
			-- The upper lip overlaps the lower lip by four pixels in the sleeping pose.
			fold.ZIndex = if side > 0 then 2 else 1
			fold.Parent = canvas
			table.insert(strips, { part = fold, x = left, y = HEIGHT / 2 - seam + side * 2,
				travel = travel, side = side, u = u, arch = arch, height = height, rim = rim, glow = 0 })
		end
	end

	local opening, motionTime, tension = 0, 0, 0
	local upper, lower = 0, 0
	local lastResting
	local function edgeMotion(u, arch, side, travel)
		return travel * (if side > 0 then upper else lower) + edgeOffset(u, arch, side, opening, motionTime, tension)
	end
	local function move(aperture, time, strain)
		opening, motionTime, tension = aperture, time, strain
		upper, lower = opening ^ 0.84, opening ^ 1.38
		local resting = (1 - math.clamp(opening / 0.20, 0, 1)) ^ 2
		if resting ~= lastResting then
			canvas.LightInfluence = math.lerp(0.28, 0.02, resting)
			canvas.Brightness = 1 + 1.8 * resting
			lastResting = resting
		end
		local travel = (time / 7.5) % 1
		local ember = math.lerp(-0.83, 0.83, travel)
		local echo = 0.70 * math.sin(time * 0.46 + 1.1)
		local strength = math.sin(math.pi * travel) ^ 0.7
		for _, strip in strips do
			local y = math.round(strip.y - edgeMotion(strip.u, strip.arch, strip.side, strip.travel))
			if y ~= strip.lastY then
				strip.part.Position = UDim2.fromOffset(strip.x, y)
				strip.lastY = y
			end
			if strip.side > 0 then
				local core = math.max(0, 1 - math.abs(strip.u - ember) / 0.34) ^ 2 * strength
				local secondary = math.max(0, 1 - math.abs(strip.u - echo) / 0.25) ^ 2 * 0.62
				local glow = math.round(24 * resting * strip.arch * (0.15 + 0.85 * math.max(core, secondary)))
				if glow ~= strip.glow then
					local amount = glow / 24
					strip.part.BackgroundColor3 = strip.rim:Lerp(palette.Ember, amount)
					strip.part.Size = UDim2.fromOffset(STRIP, strip.height + 11 * amount)
					strip.glow = glow
				end
			end
		end
	end
	local function apertureAt(x)
		local u = math.clamp(x / halfWidth, -1, 1)
		local _, arch, seam = contour(u)
		local top = seam - 2 + edgeMotion(u, arch, 1, lidTravel(u, arch, 1))
		local bottom = seam + 2 + edgeMotion(u, arch, -1, lidTravel(u, arch, -1))
		return top, bottom
	end
	local function makeRipple(x, side)
		local u = math.clamp(x / halfWidth, -1, 1)
		local _, arch = contour(u)
		return function(delay)
			return edgeOffset(u, arch, side, opening, motionTime - delay, tension)
		end
	end
	return move, Vector2.new(WIDTH, HEIGHT), apertureAt, makeRipple
end
