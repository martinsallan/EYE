local function fieldAppearance(volume)
	local half = volume.Size / 2
	local marks = {}
	-- A pista fica 0,55 stud abaixo do pivô do chassi.
	local y = -half.Y + 0.56
	for _, alongX in {true, false} do
		local extent = if alongX then half.X else half.Z
		for _, side in {-1, 1} do
			for i = -4, 4 do
				local mark = Instance.new("BoxHandleAdornment")
				mark.Name = "FieldMark"
				mark.Adornee = volume
				mark.Visible = false
				local offset = i * extent * 2 / 9
				mark.CFrame = if alongX then CFrame.new(offset,y,side*half.Z)
					else CFrame.new(side*half.X,y,offset) * CFrame.Angles(0,math.pi/2,0)
				mark.Parent = volume
				table.insert(marks, {part = mark, length = extent*2/9, corner = math.abs(i) == 4})
			end
		end
	end

	local last
	return function(visible, energized, empty)
		local state = if not visible then "off" elseif energized then "active" elseif empty then "failed" else "waiting"
		if last == state then
			return
		end
		last = state
		local failed = state == "failed"
		for _, mark in marks do
			local part = mark.part
			part.Visible = visible and (not failed or mark.corner)
			part.Size = Vector3.new(mark.length * (if energized then 1.01 else 0.63),0.12,if mark.corner then 0.29 else 0.16)
			part.Color3 = if energized then Color3.fromHex("67E5BF")
				elseif failed then Color3.fromHex("ED3024") else Color3.fromHex("FFBC56")
		end
	end
end

return { fieldAppearance = fieldAppearance }
