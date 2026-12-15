local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
local rig = require(storage.TheEyeShared.SculptureRig)
local makeAudio = require(script.Parent.SculptureAudio)
local remote = storage:WaitForChild("SculpturePose")
local source = storage:WaitForChild("Escultura")
task.spawn(function()
	game:GetService("ContentProvider"):PreloadAsync({ source })
end)
local R = CFrame.Angles
local reveal, meshes = 0, {}
local model, bind, rotation, audio
local current, previous, received, awake
local elapsed = 0
local function create()
	model = source:Clone()
	table.clear(meshes)
	reveal = 0
	local origin = model:FindFirstChild("Origin", true)
	local face = model:FindFirstChild("Face", true)
	-- O importador gira o conjunto em torno do eixo vertical.
	local front = face.WorldPosition - origin.WorldPosition
	local reference = CFrame.lookAlong(origin.WorldPosition, Vector3.new(front.X, 0, front.Z).Unit)
		* R(0, -math.atan2(0.14, 2.53), 0)
	rotation = reference:ToObjectSpace(model:GetPivot())
	bind = {}
	for _, item in model:GetDescendants() do
		if item:IsA("Bone") and item ~= origin then
			local rest = reference:ToObjectSpace(item.WorldCFrame)
			bind[item.Name] = { bone = item, parent = item.Parent.Name, rest = rest }
		elseif item:IsA("BasePart") then
			item.CanCollide, item.CanTouch, item.CanQuery = false, false, false
			item.Anchored = item == model.RootPart
			item.Massless = true
			if item:IsA("MeshPart") then
				table.insert(meshes, item)
			end
		end
	end
	audio = makeAudio(model.RootPart)
end

local function draw(a, b, t)
	local frame = a.base:Lerp(b.base, t)
	local feet = {}
	for i = 1, 4 do
		feet[i] = a.feet[i]:Lerp(b.feet[i], t)
	end
	local pose =
		rig.solve(frame, a.look:Lerp(b.look, t), a.bend + (b.bend - a.bend) * t, a.roll + (b.roll - a.roll) * t, feet)
	model:PivotTo(frame * rotation)
	pose.Origin = frame
	for name, j in bind do
		-- Delta local a partir dos dois espaços de repouso. Não depende da ordem da árvore.
		j.bone.Transform = j.rest:Inverse() * pose[j.parent]:ToObjectSpace(pose[name]) * j.rest
	end
	if not model.Parent then
		if not awake or b.mode ~= "Wake" then
			reveal = 1
		end
		for _, mesh in meshes do
			mesh.LocalTransparencyModifier = 1 - reveal
		end
		model.Parent = workspace
	end
end

local function distance(pose)
	local camera = workspace.CurrentCamera
	return if camera then (camera.CFrame.Position - pose.base.Position).Magnitude else math.huge
end

remote.OnClientEvent:Connect(function(pose, moving)
	if not pose then
		if model then
			model:Destroy()
		end
		table.clear(meshes)
		model, current, previous, audio, bind, awake = nil, nil, nil, nil, nil, false
		return
	end
	if not model then
		create()
	end
	previous, current, received, awake = current or pose, pose, os.clock(), moving
	if not awake or previous == current then
		draw(pose, pose, 1)
	end
	audio(pose, previous, awake, distance(pose))
end)
remote:FireServer()
run.PreSimulation:Connect(function(dt)
	if not awake or not current then
		return
	end
	if reveal < 1 then
		reveal = math.min(1, reveal + dt * 0.78)
		for _, mesh in meshes do
			mesh.LocalTransparencyModifier = 1 - reveal * reveal * (3 - 2 * reveal)
		end
	end
	elapsed += dt
	local d = distance(current)
	if d > 260 and elapsed < 0.32 or d > 100 and elapsed < 1 / 24 then
		return
	end
	elapsed = 0
	draw(previous, current, math.min(1, (os.clock() - received) * 16))
end)
