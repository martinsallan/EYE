local RGB = Color3.fromRGB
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
	return side * arch * (if side > 0 then 151 + 35 * grain else 118 + 29 * grain), grain
end

-- The inner edge masks the globe. The outward gradient softens the outer edge of the fold.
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
			local height = (132 + 82 * arch + 36 * grain + 18 * ripple) * (0.4 + 0.6 * flank)
			local fold = Instance.new("Frame")
			fold.Name = if side > 0 then "UpperFold" else "LowerFold"
			fold.BorderSizePixel = 0
			fold.BackgroundColor3 = Color3.new(1, 1, 1)
			fold.BackgroundTransparency = 1 - flank
			fold.AnchorPoint = Vector2.new(0, if side > 0 then 1 else 0)
			fold.Size = UDim2.fromOffset(STRIP, height)
			local gradient = Instance.new("UIGradient")
			gradient.Rotation = -side * 90
			local mottling = math.clamp(0.42 + 0.86 * grain + 0.42 * ripple, 0, 1)
			-- Broken warm patches on the meeting edge keep the sleeping seam readable.
			local glint = arch * math.clamp(0.55 + 1.25 * grain + 0.7 * ripple, 0, 1)
			local rim = if side > 0 then RGB(127, 76, 78):Lerp(RGB(250, 160, 117), glint)
				else RGB(75, 46, 56):Lerp(RGB(167, 103, 85), glint)
			local foldColor = RGB(74, 42, 58):Lerp(RGB(111, 70, 85), mottling)
			local crease = 0.24 + grain * 0.12
			gradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, rim),
				ColorSequenceKeypoint.new(0.023, rim:Lerp(RGB(79, 47, 56), 0.24)),
				ColorSequenceKeypoint.new(0.052, RGB(34, 25, 37)),
				ColorSequenceKeypoint.new(crease, foldColor),
				ColorSequenceKeypoint.new(crease + 0.11, foldColor:Lerp(RGB(58, 37, 58), 0.54)),
				ColorSequenceKeypoint.new(0.69, foldColor),
				ColorSequenceKeypoint.new(1, RGB(136, 103, 123)),
			})
			gradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.58, 0),
				NumberSequenceKeypoint.new(0.73 + grain * 0.09, 0.58),
				NumberSequenceKeypoint.new(0.91, 0.94), NumberSequenceKeypoint.new(1, 1),
			})
			gradient.Parent = fold
			-- The upper lip overlaps the lower lip by four pixels in the sleeping pose.
			fold.ZIndex = if side > 0 then 2 else 1
			fold.Parent = canvas
			table.insert(strips, { part = fold, x = left, y = HEIGHT / 2 - seam + side * 2,
				travel = travel, side = side, u = u, arch = arch })
		end
	end

	local opening, motionTime, tension = 0, 0, 0
	local upper, lower = 0, 0
	local function edgeMotion(u, arch, side, travel)
		return travel * (if side > 0 then upper else lower) + edgeOffset(u, arch, side, opening, motionTime, tension)
	end
	local function move(aperture, time, strain)
		opening, motionTime, tension = aperture, time, strain
		upper, lower = opening ^ 0.84, opening ^ 1.38
		for _, strip in strips do
			local y = math.round(strip.y - edgeMotion(strip.u, strip.arch, strip.side, strip.travel))
			if y ~= strip.lastY then
				strip.part.Position = UDim2.fromOffset(strip.x, y)
				strip.lastY = y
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
	return move, Vector2.new(WIDTH, HEIGHT), apertureAt
end
