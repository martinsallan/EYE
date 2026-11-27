local art = require(script.Parent.SkyEyeArt)

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local BILLOW = "rbxasset://textures/particles/explosion01_smoke_main.dds"
local SHADOW = Color3.fromRGB(68, 32, 57)
local LIT = Color3.fromRGB(228, 120, 105)
local COPPER = Color3.fromRGB(232, 77, 39)
local GOLD = Color3.fromRGB(255, 204, 111)

local function makeFilaments(surface, halfHeight, random)
	local filaments = {}
	local fade = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.18, 0.16),
		NumberSequenceKeypoint.new(0.65, 0),
		NumberSequenceKeypoint.new(1, 0.90),
	})
	local function segment(first, last, vivid)
		local piece = Instance.new("Frame")
		piece.Name = "IrisFilament"
		piece.AnchorPoint = Vector2.new(0.5, 0.5)
		piece.BackgroundColor3 = COPPER:Lerp(GOLD, vivid)
		piece.BackgroundTransparency = 1
		piece.BorderSizePixel = 0
		piece.ZIndex = 4
		local delta = last - first
		piece.Rotation = math.deg(math.atan2(delta.Y, delta.X))
		local width = random:NextNumber(0.0014, 0.0052)
		piece.Size = UDim2.fromScale(delta.Magnitude * 0.56, width / (2 * halfHeight))
		piece.Parent = surface
		local gradient = Instance.new("UIGradient")
		gradient.Transparency = fade
		gradient.Parent = piece
		filaments[#filaments + 1] = {
			piece = piece,
			first = first,
			last = last,
			middle = (first + last) / 2,
			seed = random:NextNumber(0, 8),
			gain = random:NextNumber(0.23, 0.74),
			baseColor = piece.BackgroundColor3,
		}
	end
	for index = 0, 46 do
		local angle = (index + random:NextNumber(-0.29, 0.29)) * math.pi * 2 / 47
		local inner = random:NextNumber(0.31, 0.61)
		local outer = random:NextNumber(math.max(inner + 0.12, 0.67), 0.98)
		local bend = random:NextNumber(-0.23, 0.39)
		local function point(radius, branch)
			local direction = angle + bend * radius + branch
			return Vector2.new(math.cos(direction), math.sin(direction)) * radius * art.IrisRadius
		end
		local join = point((inner + outer) * 0.48, 0)
		local vivid = random:NextNumber(0.08, 1)
		segment(point(inner, 0), join, vivid)
		segment(join, point(outer, 0), vivid * 0.67)
		if index % 3 == 1 then
			segment(join, point(outer * 0.93, -0.074), vivid * 0.56)
		end
	end
	return filaments
end

return function(surface, halfHeight, horizonFade)
	local random = Random.new(803)
	local billows = {}
	local function addBillow(x, side, foreground)
		local seam, span, fray = art.silhouette(x)
		local sprite = Instance.new("ImageLabel")
		sprite.Name = if foreground then "DriftingVeil" else "CloudBank"
		sprite.BackgroundTransparency = 1
		sprite.Image = if foreground then SMOKE else BILLOW
		sprite.AnchorPoint = Vector2.new(0.5, 0.5)
		sprite.Size = UDim2.fromScale(random:NextNumber(0.12, 0.23) * (1 - math.abs(x) * 0.43),
			random:NextNumber(0.15, 0.25))
		sprite.Rotation = random:NextNumber(-20, 20) + side * x * 18
		sprite.ZIndex = if foreground then 5 else 2
		sprite.Parent = surface

		-- The bottom of each soft texture dissolves into the same distant haze as the sky.
		local gradient = Instance.new("UIGradient")
		gradient.Rotation = 90
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.28, 0.10),
			NumberSequenceKeypoint.new(0.64, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		gradient.Parent = sprite
		billows[#billows + 1] = {
			sprite = sprite,
			x = x,
			side = side,
			foreground = foreground,
			seam = seam,
			span = span,
			fray = fray,
			seed = random:NextNumber(0, 8),
			shift = random:NextNumber(-0.052, 0.042),
			opacity = random:NextNumber(0.44, 0.78),
		}
	end

	for index = 0, 8 do
		local x = (index - 4) * 0.199
		addBillow(x + random:NextNumber(-0.036, 0.036), -1, false)
		addBillow(x + random:NextNumber(-0.049, 0.049), 1, false)
	end
	for _, x in { -0.82, -0.65, -0.47, -0.31, -0.12, 0.17, 0.36, 0.53, 0.71, 0.84 } do
		addBillow(x, if x < -0.52 or x > 0.36 then 1 else -1, true)
	end

	local halo = Instance.new("Frame")
	halo.Name = "IrisScatteredLight"
	halo.BorderSizePixel = 0
	halo.AnchorPoint = Vector2.new(0.5, 0.5)
	halo.BackgroundColor3 = Color3.fromRGB(255, 120, 65)
	halo.ZIndex = 2
	halo.Parent = surface
	local glow = Instance.new("UIGradient")
	glow.Type = Enum.GradientType.Elliptical
	glow.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(0.34, 0.60),
		NumberSequenceKeypoint.new(0.7, 0.89),
		NumberSequenceKeypoint.new(1, 1),
	})
	glow.Parent = halo
	local filaments = makeFilaments(surface, halfHeight, random)
	local lastAperture, lastGaze

	return function(now, opening, pulse, gazeX, gazeY)
		local light = (0.3 + 0.7 * opening) * (0.92 + 0.08 * math.sin(now * 1.7))
		local flare = math.min(1, light + 0.22 * pulse)
		halo.Size = UDim2.fromScale(0.46 + flare * 0.19, 0.28 + 0.24 * opening)
		halo.Position = UDim2.fromScale(0.5 + gazeX / 2, 0.48)
		halo.BackgroundTransparency = 1 - flare * 0.35
		local gaze = Vector2.new(gazeX, gazeY)
		if opening ~= lastAperture or gaze ~= lastGaze then
			for _, filament in filaments do
				local point = filament.middle + gaze
				local visibility = if opening < 0.045 then 0 else math.min(
					art.filamentVisibility(filament.first + gaze, gaze, opening),
					art.filamentVisibility(filament.last + gaze, gaze, opening), horizonFade(point.Y)
				)
				filament.visibility = visibility
				filament.piece.Visible = visibility > 0.025
				if filament.piece.Visible then
					filament.piece.Position = UDim2.fromScale((point.X + 1) * 0.5,
						(point.Y + halfHeight) / (2 * halfHeight))
				end
			end
			lastAperture, lastGaze = opening, gaze
		end
		for _, filament in filaments do
			if filament.visibility > 0.025 then
				local flicker = 0.77 + 0.23 * math.sin(now * 2.1 + filament.seed)
				filament.piece.BackgroundColor3 = filament.baseColor:Lerp(GOLD, pulse * 0.45)
				filament.piece.BackgroundTransparency = 1 - filament.visibility * filament.gain * flicker * flare
			end
		end

		for _, billow in billows do
			local x, side = billow.x, billow.side
			local top, bottom = art.aperture(billow.seam, billow.span, billow.fray, opening)
			local edge = if side < 0 then top else bottom
			local drift = now * 0.17 + billow.seed
			local y = edge + side * (if billow.foreground then -0.028 else 0.09) + billow.shift
				+ math.sin(drift * 1.34) * 0.036
			local shade = (0.3 + math.abs(x) * 0.14) * flare
			if billow.foreground then
				shade *= 0.55
			end
			billow.sprite.Position = UDim2.fromScale((x + 1) * 0.5 + math.sin(drift) * 0.022,
				(y + halfHeight) / (2 * halfHeight))
			billow.sprite.ImageColor3 = SHADOW:Lerp(LIT, shade)
			billow.sprite.ImageTransparency = 1 - billow.opacity * horizonFade(y - 0.06)
		end
	end
end
