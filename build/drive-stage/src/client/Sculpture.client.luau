local playback = require(script.Parent.RidePlayback)
local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
local rig = require(storage.TheEyeShared.SculptureRig)
local makeAudio = require(script.Parent.SculptureAudio)
local hud = require(script.Parent.ChaseHud)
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
local carModel
local function vehicle()
	if not carModel or not carModel.Parent then
		local scene = workspace:FindFirstChild("TheEyeChapter01")
		carModel = scene and scene:FindFirstChild("Vehicle")
	end
	return carModel
end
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
	local look = a.look:Lerp(b.look, t)
	-- Compensa a diferença entre a replicação do chassi e a das poses.
	-- Ao congelar, a amostra absoluta volta a ser a única referência.
	if awake and a.car and b.car and b.mode ~= "Slip" and vehicle() then
		local ref = a.car:Lerp(b.car, t)
		local car = playback.frame(carModel)
		if (car.Position - ref.Position).Magnitude < 8 and (frame.Position - ref.Position).Magnitude < 28 then
			local weight = math.clamp((28 - (frame.Position - ref.Position).Magnitude) / 6, 0, 1)
			local shift = ref:Lerp(car, weight) * ref:Inverse()
			frame, look = shift * frame, shift * look
			for i = 1, 4 do
				feet[i] = shift * feet[i]
			end
		end
	end
	local pose = rig.solve(frame, look, a.bend + (b.bend - a.bend) * t, a.roll + (b.roll - a.roll) * t, feet)
	model:PivotTo(frame * rotation)
	pose.Origin = frame
	for name, j in bind do
		-- Delta local a partir dos dois espaços de repouso. Não depende da ordem da árvore.
		j.bone.Transform = j.rest:Inverse() * pose[j.parent]:ToObjectSpace(pose[name]) * j.rest
	end
	if not model.Parent then
		if not awake or (b.mode ~= "Wake" and not b.first) then
			reveal = 1
		end
		for _, mesh in meshes do
			mesh.LocalTransparencyModifier = 1 - reveal
		end
		model.Parent = workspace
	end
	-- Evita que a malha tape a estrada ao passar entre a câmera livre e o banco.
	local camera = workspace.CurrentCamera
	local opacity = reveal * reveal * (3 - 2 * reveal)
	if awake and camera and vehicle() then
		local v = playback.frame(carModel).Position
		local offset = camera.CFrame.Position - v
		local body = frame.Position + Vector3.yAxis * 11
		local u = math.clamp((body - v):Dot(offset) / math.max(1, offset:Dot(offset)), 0, 1)
		if u > 0.1 and offset.Magnitude < 55 then
			opacity *= math.clamp(((body - v - offset * u).Magnitude - 2) / 6, 0.2, 1)
		end
	end
	for _, mesh in meshes do
		mesh.LocalTransparencyModifier = 1 - opacity
	end
end

local function distance(pose)
	local camera = workspace.CurrentCamera
	return if camera then (camera.CFrame.Position - pose.base.Position).Magnitude else math.huge
end

remote.OnClientEvent:Connect(function(pose, moving)
	hud.observe(pose, moving)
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
	if not awake then
		reveal = 1
	end
	if not awake or previous == current then
		draw(pose, pose, 1)
	end
	audio(pose, previous, awake, distance(pose))
end)
remote:FireServer()
run:BindToRenderStep("EyeRideGrip", Enum.RenderPriority.Camera.Value+3, function(dt)
	if not awake or not current then
		return
	end
	if reveal < 1 then
		reveal = math.min(1, reveal + dt * 0.78)
	end
	elapsed += dt
	local d = distance(current)
	if d > 260 and elapsed < 0.32 or d > 100 and elapsed < 1 / 24 then
		return
	end
	elapsed = 0
	draw(previous, current, math.min(1, (os.clock() - received) * 16))
end)
