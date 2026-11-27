local RGB = Color3.fromRGB
local WIDTH, HEIGHT = 2048, 960
local STRIP = 8
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local BILLOW = "rbxasset://textures/particles/explosion01_smoke_main.dds"

-- The inner edge masks the globe. The outward gradient turns the same fold
-- into a cloud shadow and lets the actual sky show through its wispy edge.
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

	local strips, wisps = {}, {}
	local random = Random.new(347)
	for _, side in { 1, -1 } do
		for left = 0, WIDTH - STRIP, STRIP do
			local u = (left + STRIP / 2 - WIDTH / 2) / halfWidth
			local _, arch, seam = contour(math.clamp(u, -1, 1))
			local grain = math.noise(u * 5.3, side * 0.73, 0.4)
			local ripple = math.noise(u * 13.5, side, 2.8)
			local flank = math.clamp((1.07 - math.abs(u)) / 0.34, 0, 1)
			local height = (240 + 114 * arch + 104 * grain + 55 * ripple) * (0.4 + 0.6 * flank)
			local travel = side * arch * (if side > 0 then 151 + 35 * grain else 118 + 29 * grain)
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
			local bank = RGB(54, 43, 63):Lerp(RGB(105, 83, 102), mottling)
			local crease = 0.24 + grain * 0.12
			gradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, rim),
				ColorSequenceKeypoint.new(0.023, rim:Lerp(RGB(79, 47, 56), 0.24)),
				ColorSequenceKeypoint.new(0.052, RGB(34, 25, 37)),
				ColorSequenceKeypoint.new(crease, bank),
				ColorSequenceKeypoint.new(crease + 0.11, bank:Lerp(RGB(39, 34, 53), 0.66)),
				ColorSequenceKeypoint.new(0.69, bank),
				ColorSequenceKeypoint.new(1, RGB(136, 103, 123)),
			})
			gradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.36, 0),
				NumberSequenceKeypoint.new(0.65 + grain * 0.13, 0.32),
				NumberSequenceKeypoint.new(0.88, 0.83), NumberSequenceKeypoint.new(1, 1),
			})
			gradient.Parent = fold
			-- The upper lip overlaps the lower lip by four pixels in the sleeping pose.
			fold.ZIndex = if side > 0 then 2 else 1
			fold.Parent = canvas
			table.insert(strips, { part = fold, x = left, y = HEIGHT / 2 - seam + side * 2, travel = travel, side = side })
		end

		-- Fixed smoke texture gives the fold an irregular silhouette even before
		-- the particle banks have filled in. Wisps lift with their patch of lid.
		for index = 1, 22 do
			local u = 2 * (index - 0.5 + random:NextNumber(-0.3, 0.3)) / 22 - 1
			local _, arch, seam = contour(u)
			local wisp = Instance.new("ImageLabel")
			wisp.Name = "CloudFold"
			wisp.BackgroundTransparency = 1
			wisp.Image = if index % 3 == 0 then SMOKE else BILLOW
			wisp.ImageColor3 = RGB(58, 44, 64):Lerp(RGB(131, 100, 112), random:NextNumber())
			wisp.ImageTransparency = random:NextNumber(0.32, 0.62) + 0.2 * (1 - arch)
			wisp.AnchorPoint = Vector2.new(0.5, 0.5)
			wisp.Size = UDim2.fromOffset(random:NextNumber(214, 466), random:NextNumber(81, 182))
			wisp.Rotation = random:NextNumber(-16, 17) + 12 * side * u
			wisp.ZIndex = 3
			wisp.Parent = canvas
			table.insert(wisps, { part = wisp, x = WIDTH / 2 + u * halfWidth,
				y = HEIGHT / 2 - seam - side * random:NextNumber(22, 192) * arch,
				travel = side * arch * random:NextNumber(31, 75), side = side })
		end
	end

	return function(opening)
		local upper, lower = opening ^ 0.84, opening ^ 1.38
		for _, layers in { strips, wisps } do
			for _, layer in layers do
				local travel = layer.travel * (if layer.side > 0 then upper else lower)
				layer.part.Position = UDim2.fromOffset(layer.x, layer.y - travel)
			end
		end
	end, Vector2.new(WIDTH, HEIGHT)
end
