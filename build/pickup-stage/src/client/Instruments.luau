local ui = require(script.Parent.Enamel)
local offset = UDim2.fromOffset
local center = Vector2.new(0.5, 0)
local function segments(plate, y, count, width)
	local cells = {}
	for i = 1, count do
		local x = 16 + (i-1)*width
		local slot = ui.block(plate, "Slot", offset(x, y), offset(width-3, 7), Color3.fromHex("544942"))
		cells[i] = ui.block(slot, "Fill", offset(0, 0), offset(0, 7), ui.amber)
	end
	return function(level, color)
		for i, cell in cells do
			cell.Size = UDim2.fromScale(math.clamp(level*count-i+1, 0, 1), 1)
			cell.BackgroundColor3 = color
		end
	end
end

return function(gui)
	local panel = ui.block(gui, "Instruments", offset(0, 0), UDim2.fromScale(1, 1), ui.ink)
	panel.BackgroundTransparency = 1
	local clock = ui.plate(panel, "Cycle", UDim2.new(0.5, 0, 0, 8), offset(222, 58))
	clock.AnchorPoint = center
	local eye = ui.label(clock, "Phase", 45, 1, 93, 39, 21)
	local lids = {}
	for _, side in {-1, 1} do
		for _, half in {-1, 1} do
			local line = ui.block(clock, "Lid", offset(21+half*7, 19+side*4), offset(17, 3), ui.amber)
			line.Rotation = -side*half*29
			table.insert(lids, line)
		end
	end
	local iris = ui.block(clock, "Iris", offset(25, 16), offset(9, 9), ui.amber)
	Instance.new("UICorner", iris).CornerRadius = UDim.new(1, 0)
	local time = ui.label(clock, "Countdown", 145, 1, 64, 52, 31)
	ui.block(clock, "Divider", offset(142, 9), offset(1, 40), ui.brass)
	local ticks = segments(clock, 41, 8, 14)
	local function phase(level, color)
		ticks(level, color)
		iris.BackgroundColor3 = color
		for _, lid in lids do
			lid.BackgroundColor3 = color
		end
	end

	local machine = ui.plate(panel, "Vehicle", offset(12, 0), offset(202, 50))
	local tank = ui.label(machine, "Fuel", 14, 2, 174, 27, 20)
	local reserve = segments(machine, 32, 10, 17)
	local personal = ui.plate(panel, "Personal", offset(0, 0), offset(186, 72))
	local exposure = ui.label(personal, "Protection", 13, 2, 160, 30, 20)
	local stone = ui.label(personal, "Stone", 13, 30, 160, 26, 17)
	local crust = segments(personal, 57, 10, 16)

	local sign = ui.plate(panel, "Objective", offset(0, 0), offset(420, 60))
	local cue = ui.label(sign, "Instruction", 14, 4, 0, 31, 16)
	cue.Font = Enum.Font.GothamMedium
	cue.Size = UDim2.new(1, -28, 0, 31)
	cue.TextWrapped = true
	local cargo = ui.label(sign, "Journey", 12, 35, 0, 21, 15)
	cargo.Size = UDim2.new(1, -24, 0, 21)
	cargo.TextColor3 = ui.amber

	local lastMatch, lastSize, lastTouch, lastVehicle, lastReading, lastCargo
	local function layout(match, touch, showVehicle, reading, carrying)
		local size = gui.AbsoluteSize
		if size.X < 1 or size.Y < 1 then
			return
		end
		if lastMatch == match and size == lastSize and lastTouch == touch
			and showVehicle == lastVehicle and reading == lastReading and carrying == lastCargo then
			return
		end
		lastSize, lastTouch, lastVehicle, lastReading, lastCargo = size, touch, showVehicle, reading, carrying
		local compact = touch or size.X < 900 or size.Y < 480
		local narrow = size.X < 540 and size.Y > size.X
		local active = match == "Active"
		clock.Visible = active
		machine.Visible = showVehicle
		personal.Visible = active
		sign.Visible = not reading
		lastMatch = match
		local scale = if narrow then math.min(0.9, (size.X-24)/388)
			elseif compact then math.min(0.86, (size.X-36)/626) else 1
		for _, plate in {clock, machine, personal} do
			local scaler = plate:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
			scaler.Scale = if narrow and plate == clock then 0.9 else scale
			scaler.Parent = plate
		end
		local y = if narrow and active then 68 else 8
		local edge = if compact then 0 else 1
		machine.AnchorPoint = Vector2.new(0, edge)
		personal.AnchorPoint = Vector2.new(1, edge)
		machine.Position = UDim2.new(0, 9, edge, if compact then y else -12)
		personal.Position = UDim2.new(1, -9, edge, if compact then y else -12)
		local room = if compact and not narrow and showVehicle then size.X-404*scale-36 else size.X-32
		local short = compact and size.Y < 420 and active and not narrow and not carrying
		sign.Size = offset(math.min(420, room), if short then 40 else 60)
		cargo.Visible = not short
		sign.AnchorPoint = Vector2.new(0.5, edge)
		local top = if narrow and showVehicle then y+72*scale+8 elseif active then 14+58*scale else 8
		sign.Position = UDim2.new(0.5, 0, edge, if compact then top else -12)
	end
	return {
		panel = panel, eye = eye, time = time, phase = phase, tank = tank, reserve = reserve,
		exposure = exposure, stone = stone, crust = crust,
		cue = cue, cargo = cargo, layout = layout,
	}
end
