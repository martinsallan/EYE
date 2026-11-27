local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- Body part, profile, rows, front/back columns, and first exposure band.
local layout = {
	{ "Left Leg", "Leg", 4, 2, 0 },
	{ "Right Leg", "Leg", 4, 2, 0 },
	{ "Left Arm", "Arm", 3, 2, 0.15 },
	{ "Right Arm", "Arm", 3, 2, 0.15 },
	{ "Torso", "Torso", 3, 4, 0.18 },
	{ "Head", "Head", 3, 3, 0.44 },
}
local faces = { -Vector3.zAxis, Vector3.zAxis, -Vector3.xAxis, Vector3.xAxis }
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

local function scatterStones(random, rows, frontColumns, onset, profile, isHead)
	local stones = {}
	for _, normal in faces do
		local tangent = Vector3.yAxis:Cross(normal)
		local acrossWidth = normal.Z ~= 0
		local columns = if acrossWidth then frontColumns else 1
		for row = 1, rows do
			for column = 1, columns do
				-- Keep the center of the face legible as plates form around it.
				if isHead and normal.Z < 0 and row == 2 and column == 2 then
					continue
				end
				local v = (row - 0.5 + random:NextNumber(-0.21, 0.21)) / rows
				local u = (column - 0.5 + random:NextNumber(-0.23, 0.23)) * 2 / columns - 1
				local fit = if profile then profile[1]:Lerp(profile[2], v) else Vector2.one
				local edge = if profile then u * u * 0.30 else 0
				local direction = normal + tangent * (if profile then u * 0.38 else 0)
				local start = math.max(0.004, onset + v * 0.20 + random:NextNumber(-0.075, 0.25))
				local shape = random:NextNumber()
				table.insert(stones, {
					anchor = tangent * u + Vector3.yAxis * (v * 2 - 1) + normal * (1 - edge),
					normal = normal,
					fit = Vector3.new(fit.X, 1, fit.Y),
					acrossWidth = acrossWidth,
					rotation = CFrame.lookAlong(Vector3.zero, direction) * CFrame.Angles(
						random:NextNumber(-0.09, 0.09),
						random:NextNumber(-0.11, 0.11),
						random:NextNumber(-0.38, 0.38)
					),
					width = random:NextNumber(0.91, 1.27) / columns,
					height = random:NextNumber(0.91, 1.24) / rows,
					depth = if isHead then random:NextNumber(0.22, 0.35) else random:NextNumber(0.28, 0.43),
					start = start,
					span = math.min(1 - start, random:NextNumber(0.31, 0.60)),
					shape = if shape < 0.52 then "Part" elseif shape < 0.88 then "WedgePart" else "CornerWedgePart",
					color = darkStone:Lerp(lightStone, random:NextNumber()),
					material = if random:NextNumber() < 0.75 then Enum.Material.Slate else Enum.Material.Rock,
				})
			end
		end
	end
	return stones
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
	for _, group in layout do
		local bodyName, profileName, rows, columns, onset = table.unpack(group)
		local profile = if meshed[bodyName:gsub(" ", "")] then roundProfiles[profileName] else nil
		effect.bodyStones[bodyName] = scatterStones(random, rows, columns, onset, profile, bodyName == "Head")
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
