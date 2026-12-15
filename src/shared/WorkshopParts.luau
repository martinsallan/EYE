-- Mesmos encaixes na parada, na mão e no veículo. Frente do carro em -Z.
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local iron = Color3.fromHex("343238")
local brass = Color3.fromHex("DFAC58")
local oxide = Color3.fromHex("A54633")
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
	part("Handle", F(-0.19,1.03,0), V(1.13,0.21,0.36), iron)
	local neck = F(0.66,0.59,0)*R(0,0,1.09)
	part("Neck", neck, V(0.25,0.48,0.48), iron, cylinder)
	part("Cap", neck*F(0.16,0,0), V(0.22,0.62,0.62), brass, cylinder)
	part("Key", neck*F(0.28,0,0), V(0.06,0.49,0.11), brass)
	local dark = Color3.fromHex("63332D")
	local worn = Color3.fromHex("CF8061")
	for _, side in {-1, 1} do
		part("Ferrule", F(-0.19+side*0.45,1.03,0), V(0.11,0.23,0.38), brass)
		local face = F(0,-0.43,side*0.54)
		part("Stamp", face*R(0,0,math.pi/4), V(0.38,0.38,0.06), dark)
		part("Rivet", face*F(0,0,side*0.05)*R(0,math.pi/2,0), V(0.09,0.17,0.17), brass, cylinder)
		part("Sight", face*F(-0.77,0,0), V(0.21,1.36,0.06), iron)
		for index = 1, 4 do
			part("Level"..index, face*F(-0.77,index*0.3-0.75,side*0.04), V(0.135,0.215,0.035), dark)
		end
		part("Lip", F(0.32,-1.23,side*0.49), V(0.73,0.035,0.035), worn)
		part("Patch", F(-0.54,0.39,side*0.47)*R(0,0,0.06), V(0.39,0.07,0.03), worn)
	end
	for i = 1, 8 do
		part("Grip", neck*F(0.15,0,0)*R(i*math.pi/4,0,0)*F(0,0.31,0), V(0.19,0.055,0.08), iron)
	end
	return group
end

return { assembly = assembly, can = can }
