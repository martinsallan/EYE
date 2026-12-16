local cabin = require(game.ReplicatedStorage.TheEyeShared.Cabin)
local F, R = CFrame.new, CFrame.Angles

-- A v01 persistida continua disponível se o pacote não carregar.
return function(vehicle)
	local body = vehicle.Bodywork
	local source = game:GetService("AssetService"):LoadAssetAsync(129212631379590)
	local model = Instance.new("Model")
	model.Name = "Cabin"
	local scale = cabin.unit
	local base = vehicle:GetPivot()*F(0,-0.55,0.08*scale)*R(0,-math.pi/2,0)
	local function mount(part, frame)
		part.Anchored = true
		part.CanTouch, part.CanCollide, part.CanQuery = false, false, false
		part.CFrame = frame
		part.Parent = model
	end
	for _, name in {"Shell", "DoorL", "DoorR", "Steering"} do
		local mesh = source:FindFirstChild(name, true)
		assert(mesh and mesh:IsA("MeshPart") and mesh.TextureID == body.PickupBody.TextureID, name)
		local offset = mesh.CFrame
		mesh.Color = Color3.new(1,1,1)
		mesh.Size *= scale
		mount(mesh, base*(offset.Rotation + offset.Position*scale))
	end
	source:Destroy()
	assert((model.Shell.Size-body.PickupBody.Size).Magnitude < 0.02)
	for side, name in {[-1]="DoorL", [1]="DoorR"} do
		-- Liga as duas vedações acima do vão, pelo lado externo do teto.
		local rail = Instance.new("Part")
		rail.Name = name.."Rail"
		rail.Color = Color3.fromHex("21212A")
		rail.Material = Enum.Material.SmoothPlastic
		rail.Size = Vector3.new(0.035, 0.036, 0.486)*scale
		mount(rail, vehicle:GetPivot()*F(cabin.point(side,1.068,2.197,0.33)))
	end
	model.Shell:SetAttribute("RideMount", vehicle:GetPivot():ToObjectSpace(model.Shell.CFrame))
	model.Parent = body
	body.PickupBody:Destroy()
end
