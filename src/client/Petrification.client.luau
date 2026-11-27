local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- Positions on the R6 body surfaces, followed by the exposure at which each stone starts.
local legs = {
	{ 0.38, -0.68, -1, 0.012 },
	{ 1, -0.48, 0.22, 0.08 },
	{ -0.26, -0.35, 1, 0.20 },
	{ 0.16, 0.21, -1, 0.34 },
	{ 1, 0.52, -0.25, 0.49 },
}
local arms = {
	{ 1, -0.57, 0.32, 0.11 },
	{ 0.32, -0.37, -1, 0.24 },
	{ 0.47, 0.19, 1, 0.33 },
	{ 1, 0.61, -0.12, 0.44 },
	{ -0.06, 0.46, -1, 0.58 },
}
local torso = {
	{ -0.45, -0.61, 1, 0.14 },
	{ 0.37, -0.42, -1, 0.19 },
	{ -0.45, 0.02, -1, 0.31 },
	{ 0.53, 0.17, 1, 0.39 },
	{ -0.49, 0.56, 1, 0.52 },
	{ 0.51, 0.59, -1, 0.59 },
	{ 0.13, -0.13, 1, 0.72 },
	{ -0.09, 0.40, -1, 0.76 },
}
local head = {
	{ -0.29, -0.22, 1, 0.57 },
	{ 0.58, 0.37, 1, 0.69 },
	{ -1, 0.29, 0.10, 0.70 },
	{ 1, -0.22, -0.10, 0.82 },
}
local layout = {
	{ "Left Leg", legs, -1, 1 },
	{ "Right Leg", legs, 1, 1 },
	{ "Left Arm", arms, -1, 0.86 },
	{ "Right Arm", arms, 1, 0.86 },
	{ "Torso", torso, 1, 1.17 },
	{ "Head", head, 1, 0.63 },
}
local shapes = { "Part", "WedgePart", "CornerWedgePart" }
local darkStone = Color3.fromRGB(85, 86, 95)
local lightStone = Color3.fromRGB(153, 146, 141)

local root = Instance.new("Folder")
root.Name = "EyePetrificationEffects"
root.Parent = workspace
local effects = {}

local function createEffect(character, seed)
	local random = Random.new(seed)
	local folder = Instance.new("Folder")
	folder.Name = character.Name
	folder.Parent = root
	local effect = { character = character, folder = folder, progress = 0, bodyStones = {} }
	for _, group in layout do
		local bodyName, sites, mirror, scale = table.unpack(group)
		local stones = {}
		effect.bodyStones[bodyName] = stones
		for _, site in sites do
			local x, y, z, onset = table.unpack(site)
			x *= mirror
			local normal = if math.abs(x) == 1 then Vector3.xAxis * x else Vector3.zAxis * z
			local shift = Vector3.yAxis:Cross(normal) * random:NextNumber(-0.16, 0.16)
			local size = random:NextNumber(0.42, 0.72) * scale
			local start = math.max(0.004, onset + random:NextNumber(-0.035, 0.035))
			table.insert(stones, {
				anchor = Vector3.new(x, y + random:NextNumber(-0.15, 0.15), z) + shift,
				normal = normal,
				rotation = CFrame.lookAlong(Vector3.zero, normal) * CFrame.Angles(
					random:NextNumber(-0.38, 0.38),
					random:NextNumber(-0.40, 0.40),
					random:NextNumber(-1, 1)
				),
				size = size * Vector3.new(random:NextNumber(0.72, 1.24), 1, random:NextNumber(0.60, 1.06)),
				start = start,
				span = math.min(1 - start, random:NextNumber(0.29, 0.67)),
				shape = shapes[random:NextInteger(1, #shapes)],
				color = darkStone:Lerp(lightStone, random:NextNumber()),
				material = if random:NextNumber() < 0.65 then Enum.Material.Slate else Enum.Material.Rock,
			})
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
		rock.Material = stone.material
		rock.Color = stone.color
		stone.part = rock
	end
	if growth ~= stone.growth then
		local eased = growth * growth * (3 - 2 * growth)
		rock.Size = stone.size * (0.12 + 0.88 * eased)
		rock.Transparency = 1 - math.min(growth * 8, 1)
		stone.growth = growth
	end
	-- Keep the base in the skin while the stone pushes out along the surface normal.
	local surface = stone.anchor * halfSize
	rock.CFrame = body.CFrame * CFrame.new(surface + stone.normal * (0.14 * rock.Size.Z - 0.025)) * stone.rotation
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
			if halfSize and bodyName == "Head" then
				-- The visible R6 head is narrower than its rectangular bounds.
				halfSize *= Vector3.new(0.72, 1, 0.94)
			end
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
