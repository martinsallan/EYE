local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local front, back = -Vector3.zAxis, Vector3.zAxis
local outer, inner = Vector3.xAxis, -Vector3.xAxis
local shins, thighs, waist, shoulders, face = 1, 2, 3, 4, 5
local onsetBands = {
	{ 0.004, 0.13 },
	{ 0.15, 0.29 },
	{ 0.33, 0.49 },
	{ 0.53, 0.69 },
	{ 0.75, 0.90 },
}

-- Exposure band, surface, position across/up the surface, and two size ratios.
local legSites = {
	{ shins, front, 0.20, -0.57, 0.74, 0.49 },
	{ shins, outer, -0.07, -0.67, 0.81, 0.44 },
	{ shins, back, -0.15, -0.49, 0.75, 0.48 },
	{ thighs, front, -0.14, 0.33, 0.77, 0.52 },
	{ thighs, outer, 0.13, 0.36, 0.75, 0.49 },
	{ thighs, back, 0.18, 0.45, 0.72, 0.47 },
}
local armSites = {
	{ waist, outer, -0.12, -0.53, 0.78, 0.47 },
	{ waist, front, 0.11, -0.42, 0.73, 0.53 },
	{ waist, back, -0.10, -0.27, 0.74, 0.49 },
	{ shoulders, front, -0.16, 0.45, 0.75, 0.53 },
	{ shoulders, outer, 0.08, 0.49, 0.79, 0.50 },
	{ shoulders, back, 0.13, 0.53, 0.76, 0.46 },
}
local torsoSites = {
	{ waist, front, -0.50, -0.49, 0.46, 0.48 },
	{ waist, front, 0.47, -0.37, 0.48, 0.53 },
	{ waist, back, -0.44, -0.40, 0.47, 0.50 },
	{ waist, back, 0.53, -0.51, 0.44, 0.48 },
	{ shoulders, front, -0.45, 0.43, 0.48, 0.48 },
	{ shoulders, front, 0.47, 0.49, 0.45, 0.46 },
	{ shoulders, back, -0.48, 0.48, 0.46, 0.46 },
	{ shoulders, back, 0.45, 0.38, 0.48, 0.49 },
}
local headSites = {
	{ face, front, -0.39, 0.49, 0.44, 0.32 },
	{ face, front, 0.47, -0.45, 0.36, 0.34 },
	{ face, outer, -0.06, 0.22, 0.66, 0.52 },
	{ face, inner, 0.12, -0.15, 0.65, 0.50 },
	{ face, back, -0.38, -0.25, 0.49, 0.52 },
	{ face, back, 0.36, 0.29, 0.50, 0.51 },
}
local layout = {
	{ "Left Leg", "Leg", legSites, -1 },
	{ "Right Leg", "Leg", legSites, 1 },
	{ "Left Arm", "Arm", armSites, -1 },
	{ "Right Arm", "Arm", armSites, 1 },
	{ "Torso", "Torso", torsoSites, 1 },
	{ "Head", "Head", headSites, 1 },
}
-- The visual bounds of rounded R6 meshes are typically smaller than their collision blocks.
local roundProfiles = {
	Leg = { Vector2.new(0.82, 0.93), Vector2.new(0.86, 0.89) },
	Arm = { Vector2.new(0.73, 0.79), Vector2.new(0.87, 0.90) },
	Torso = { Vector2.new(0.76, 0.80), Vector2.new(0.95, 0.93) },
	Head = { Vector2.new(0.60, 0.91), Vector2.new(0.64, 0.93) },
}
local darkStone = Color3.fromRGB(117, 115, 124)
local lightStone = Color3.fromRGB(178, 168, 157)

local root = Instance.new("Folder")
root.Name = "EyePetrificationEffects"
root.Parent = workspace
local effects = {}

local function makeStone(random, site, profile, mirror)
	local band, normal, u, v, width, height = table.unpack(site)
	normal *= Vector3.new(mirror, 1, 1)
	local tangent = Vector3.yAxis:Cross(normal)
	u = u * mirror + random:NextNumber(-0.13, 0.13)
	width *= random:NextNumber(0.88, 1.16)
	height *= random:NextNumber(0.89, 1.15)
	local verticalLimit = 1 - height * 0.88
	v = math.clamp(v + random:NextNumber(-0.12, 0.12), -verticalLimit, verticalLimit)
	local fit = if profile then profile[1]:Lerp(profile[2], (v + 1) * 0.5) else Vector2.one
	local edge = if profile then u * u * 0.30 else 0
	local direction = normal + tangent * (if profile then u * 0.38 else 0)
	local shape = random:NextNumber()
	return {
		anchor = tangent * u + Vector3.yAxis * v + normal * (1 - edge),
		normal = normal,
		fit = Vector3.new(fit.X, 1, fit.Y),
		acrossWidth = normal.Z ~= 0,
		rotation = CFrame.lookAlong(Vector3.zero, direction) * CFrame.Angles(
			random:NextNumber(-0.09, 0.09),
			random:NextNumber(-0.11, 0.11),
			random:NextNumber(-0.43, 0.43)
		),
		width = width,
		height = height,
		depth = if band == face then random:NextNumber(0.22, 0.35) else random:NextNumber(0.28, 0.43),
		shape = if shape < 0.52 then "Part" elseif shape < 0.88 then "WedgePart" else "CornerWedgePart",
		color = darkStone:Lerp(lightStone, random:NextNumber()),
		material = if random:NextNumber() < 0.75 then Enum.Material.Slate else Enum.Material.Rock,
	}
end

local function createEffect(character, seed)
	local random = Random.new(seed)
	local folder = Instance.new("Folder")
	folder.Name = character.Name
	folder.Parent = root
	local effect = { character = character, folder = folder, progress = 0, bodyStones = {} }
	local meshed = { Head = true }
	for _, child in character:GetChildren() do
		if child:IsA("CharacterMesh") then
			meshed[child.BodyPart.Name] = true
		end
	end
	local stonesByBand = {}
	for band in ipairs(onsetBands) do
		stonesByBand[band] = {}
	end
	for _, group in layout do
		local bodyName, profileName, sites, mirror = table.unpack(group)
		local profile = if meshed[bodyName:gsub(" ", "")] then roundProfiles[profileName] else nil
		local stones = {}
		for _, site in sites do
			local stone = makeStone(random, site, profile, mirror)
			table.insert(stones, stone)
			table.insert(stonesByBand[site[1]], stone)
		end
		effect.bodyStones[bodyName] = stones
	end
	for band, interval in ipairs(onsetBands) do
		local stones = stonesByBand[band]
		for index = #stones, 2, -1 do
			local other = random:NextInteger(1, index)
			stones[index], stones[other] = stones[other], stones[index]
		end
		-- Give each stone its own onset interval while keeping the bands ordered.
		local step = (interval[2] - interval[1]) / #stones
		for index, stone in ipairs(stones) do
			stone.start = interval[1] + step * (index - 1 + random:NextNumber(0, 0.45))
			stone.span = math.min(1 - stone.start, random:NextNumber(0.18, 0.32))
		end
	end
	return effect
end

local function drawStone(folder, stone, body, halfSize, growth)
	local rock = stone.part
	if not rock then
		rock = Instance.new(stone.shape)
		rock.Name = body.Name .. " Stone"
		rock.Anchored = true
		rock.CanCollide = false
		rock.CanTouch = false
		rock.CanQuery = false
		rock.CastShadow = false
		rock.Material = stone.material
		rock.Color = stone.color
		stone.part = rock
	end
	if growth ~= stone.growth or halfSize ~= stone.lastHalfSize then
		local fittedHalf = halfSize * stone.fit
		local eased = growth * growth * (3 - 2 * growth)
		local width = if stone.acrossWidth then fittedHalf.X else fittedHalf.Z
		local spread = 0.13 + 0.87 * eased
		local depth = math.min(halfSize.X, halfSize.Z) * stone.depth
		rock.Size = Vector3.new(
			2 * width * stone.width * spread,
			2 * fittedHalf.Y * stone.height * spread,
			depth * (0.40 + 0.60 * eased)
		)
		rock.Transparency = 1 - math.min(growth * 8, 1)
		-- Bury each plate's base so most of its growth spreads across the skin.
		local surface = stone.anchor * fittedHalf - stone.normal * (0.22 * rock.Size.Z)
		stone.localFrame = CFrame.new(surface) * stone.rotation
		stone.growth = growth
		stone.lastHalfSize = halfSize
	end
	rock.CFrame = body.CFrame * stone.localFrame
	rock.LocalTransparencyModifier = body.LocalTransparencyModifier
	if not rock.Parent then
		rock.Parent = folder
	end
end

RunService.PreRender:Connect(function(dt)
	local easing = 1 - math.exp(-dt / 0.075)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local amount = character and character:GetAttribute("Petrification") or 0
		local effect = effects[player]
		if effect and (effect.character ~= character or amount <= 0 or not character:IsDescendantOf(workspace)) then
			effect.folder:Destroy()
			effects[player] = nil
			effect = nil
		end
		if not effect and amount > 0 and character:IsDescendantOf(workspace) then
			local seed = character:GetAttribute("PetrificationSeed")
			if seed then
				effect = createEffect(character, seed)
				effects[player] = effect
			end
		end
		if not effect then
			continue
		end
		local difference = amount - effect.progress
		effect.progress = if math.abs(difference) < 0.001 then amount else effect.progress + difference * easing
		for bodyName, stones in effect.bodyStones do
			local body = character:FindFirstChild(bodyName)
			local halfSize = if body and body:IsA("BasePart") then body.Size / 2 else nil
			for _, stone in stones do
				if halfSize and effect.progress > stone.start then
					local growth = math.min((effect.progress - stone.start) / stone.span, 1)
					drawStone(effect.folder, stone, body, halfSize, growth)
				elseif stone.part then
					stone.part:Destroy()
					stone.part, stone.growth = nil, nil
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local effect = effects[player]
	if effect then
		effect.folder:Destroy()
		effects[player] = nil
	end
end)
