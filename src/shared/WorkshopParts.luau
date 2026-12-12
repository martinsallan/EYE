-- Mesmos encaixes na parada, na mão e no veículo. Frente do carro em -Z.
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local iron = Color3.fromHex("343238")
local brass = Color3.fromHex("DFAC58")
local oxide = Color3.fromHex("A54633")
local teal = Color3.fromHex("49736C")
local cylinder = Enum.PartType.Cylinder

local function assembly(name, pivot)
	local group = Instance.new("Model")
	group.Name = name
	group.WorldPivot = pivot
	local function part(label, frame, size, color, shape, material)
		local item = Instance.new("Part")
		item.Name = label
		item.Shape = shape or Enum.PartType.Block
		item.Size = size
		item.CFrame = pivot * frame
		item.Color = color
		item.Material = material or Enum.Material.Metal
		item.Anchored = true
		item.CanCollide = false
		item.CanTouch = false
		item.CanQuery = false
		item.CastShadow = size.Magnitude > 1.5
		item.Parent = group
		return item
	end
	return group, part
end

local function can(pivot)
	local group, part = assembly("Jerrycan", pivot)
	part("PressedSteel", F(0,-0.43,0), V(1.85,1.65,0.93), oxide)
	part("Shoulder", F(0,0.41,0), V(1.5,0.35,0.92), oxide)
	part("Fold", F(0,-1.29,0), V(1.89,0.12,0.98), Color3.fromHex("76392E"))
	for _, s in {-1,1} do
		part("Chamfer", F(s*0.74,0.39,0)*R(0,0,-s*0.785), V(0.26,0.26,0.92), oxide)
		part("GripPost", F(-0.19+s*0.46,0.78,0)*R(0,0,s*0.38), V(0.16,0.6,0.3), iron)
		for _, angle in {-0.79,0.79} do
			part("StampedRib", F(0,-0.43,s*0.47)*R(0,0,angle), V(0.13,1.72,0.11), Color3.fromHex("BE5840"))
		end
		part("Seam", F(s*0.93,-0.45,0), V(0.04,1.6,0.09), oxide)
	end
	part("Handle", F(-0.19,1.03,0), V(0.96,0.18,0.31), iron)
	local neck = F(0.66,0.59,0)*R(0,0,1.09)
	part("Neck", neck, V(0.25,0.48,0.48), iron, cylinder)
	part("Cap", neck*F(0.16,0,0), V(0.22,0.62,0.62), brass, cylinder)
	part("Key", neck*F(0.28,0,0), V(0.06,0.49,0.11), brass)
	return group
end

local function coil(pivot)
	local group, part = assembly("InductionCoil", pivot)
	part("Core", F(), V(2.12,0.63,0.63), iron, cylinder)
	for i = -3,3 do
		part("Copper", F(i*0.19,0,0), V(0.15,1.05,1.05), Color3.fromHex("D17740"), cylinder)
	end
	for _, s in {-1,1} do
		part("Flange", F(s*0.77,0,0), V(0.17,1.28,1.28), teal, cylinder)
		part("Contact", F(s*1.01,0,0), V(0.28,0.42,0.42), brass, cylinder)
		part("Foot", F(s*0.78,-0.46,0), V(0.24,0.52,0.89), iron)
	end
	return group
end

return { assembly = assembly, can = can, coil = coil }
