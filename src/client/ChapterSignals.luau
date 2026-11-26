local function fieldAppearance(volume)
	local boundary = Instance.new("SelectionBox")
	boundary.Name = "ChapterField"
	boundary.Adornee = volume
	boundary.LineThickness = 0.055
	boundary.Visible = false
	boundary.Parent = volume

	local half = volume.Size / 2
	local corners = {}
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			-- A base lógica do campo fica abaixo da estrada junto ao veículo.
			local corner = Vector3.new(x * half.X, -half.Y + 0.65, z * half.Z)
			for _, axis in { Vector3.new(x, 0, 0), Vector3.new(0, 0, z) } do
				local plate = Instance.new("BoxHandleAdornment")
				plate.Name = "FieldCorner"
				plate.Adornee = volume
				plate.Size = if axis.X ~= 0 then Vector3.new(1.35, 0.11, 0.18) else Vector3.new(0.18, 0.11, 1.35)
				plate.CFrame = CFrame.new(corner - axis * 0.675)
				plate.Visible = false
				plate.Parent = volume
				table.insert(corners, plate)
			end
		end
	end

	return function(visible, energized, color)
		boundary.Visible = visible
		boundary.Color3 = color
		boundary.SurfaceColor3 = color
		boundary.SurfaceTransparency = if energized then 0.96 else 1
		for _, corner in corners do
			corner.Visible = visible
			corner.Color3 = color
		end
	end
end

return {
	fieldAppearance = fieldAppearance,
}
