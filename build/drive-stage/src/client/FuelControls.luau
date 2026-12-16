local input = game:GetService("UserInputService")
local player = game.Players.LocalPlayer
local points = require(game.ReplicatedStorage.TheEyeShared.FuelPoints)
local ui = require(script.Parent.Enamel)
local function panel(row, name, order)
	local button = ui.button(row, name, "")
	button.BackgroundColor3 = ui.ink
	button.LayoutOrder = order
	button.Size = UDim2.fromOffset(174, 52)
	button.Selectable = false
	local title = ui.label(button, "Caption", 4, 2, 166, 25, 19)
	local info = ui.label(button, "Detail", 4, 27, 166, 21, 15)
	info.TextColor3 = ui.amber
	button.Visible = false
	return { button = button, title = title, info = info }
end

return function(stack, vehicle, config)
	local cfg = config.FuelSystem
	local network = vehicle:WaitForChild("FuelNetwork")
	local remote = network:WaitForChild("Action")
	require(script.Parent.FuelEffects)(vehicle, network, cfg)
	local row = ui.block(stack, "Fuel", UDim2.new(), UDim2.fromOffset(216, 52), ui.ink)
	row.BackgroundTransparency = 1
	row.LayoutOrder = 1
	local flow = Instance.new("UIListLayout")
	flow.FillDirection = Enum.FillDirection.Horizontal
	flow.HorizontalAlignment = Enum.HorizontalAlignment.Center
	flow.Padding = UDim.new(0, 8)
	flow.SortOrder = Enum.SortOrder.LayoutOrder
	flow.Parent = row
	local grab, use, drop = panel(row, "Take", 1), panel(row, "Transfer", 2), panel(row, "Drop", 3)
	local bar = ui.block(use.button, "Progress", UDim2.fromOffset(3, 48), UDim2.new(), ui.brass)
	local held, pressed, pulse, notice, untilTime, started
	local function finish()
		if held then
			held, pressed = nil, nil
			remote:FireServer("End")
		end
	end
	remote.OnClientEvent:Connect(function(text)
		notice, untilTime = text, os.clock() + 1.25
		held, pressed = nil, nil
	end)
	local function begin(control, key)
		if
			not stack.Parent.Enabled
			or not control.button.Visible
			or not control.enabled
			or (held and control ~= drop)
		then
			return
		end
		if control == drop then
			finish()
			remote:FireServer("Drop")
		else
			if control == use then
				held, pressed, pulse, started = control.node, key, os.clock(), os.clock()
			end
			remote:FireServer("Begin", control.node)
		end
	end
	for _, control in { grab, use, drop } do
		control.button.InputBegan:Connect(function(key)
			if
				key.UserInputType == Enum.UserInputType.Touch
				or key.UserInputType == Enum.UserInputType.MouseButton1
			then
				begin(control, key)
			end
		end)
	end
	input.InputBegan:Connect(function(key, processed)
		if processed then
			return
		end
		local code = key.KeyCode
		if code == Enum.KeyCode.Q or code == Enum.KeyCode.ButtonY then
			begin(grab, key)
		elseif code == Enum.KeyCode.R or code == Enum.KeyCode.ButtonL2 then
			begin(use, key)
		elseif code == Enum.KeyCode.Z or code == Enum.KeyCode.DPadDown then
			begin(drop, key)
		elseif
			code == Enum.KeyCode.G
			or code == Enum.KeyCode.ButtonR1
			or code == Enum.KeyCode.F
			or code == Enum.KeyCode.ButtonL1
		then
			finish()
		end
	end)
	input.InputEnded:Connect(function(key)
		if
			pressed
			and (
				key == pressed
				or (pressed.KeyCode ~= Enum.KeyCode.Unknown and pressed.KeyCode == key.KeyCode)
				or (
					pressed.UserInputType == Enum.UserInputType.MouseButton1
					and key.UserInputType == pressed.UserInputType
				)
			)
		then
			finish()
		end
	end)
	input.WindowFocusReleased:Connect(finish)

	local function describe(node, carrying, amount)
		local kind = node:GetAttribute("Kind")
		local left = node:GetAttribute("Amount") or 0
		if kind == "Can" then
			return "Pegar galão", ("%.1f / %d"):format(left, cfg.Capacity), true
		elseif kind == "Rack" then
			local id = node:GetAttribute("Stored")
			local can = id and network:FindFirstChild(id)
			return if can then "Retirar" else "Guardar",
				("Encaixe %s · %s"):format(
					node.Name:sub(5),
					if can then ("%.1f"):format(can:GetAttribute("Amount")) else "livre"
				),
				(can ~= nil) ~= carrying
		end
		local busy = node:GetAttribute("Busy")
		if busy and busy ~= player.UserId then
			return "Em uso", "Aguarde", false
		end
		if kind == "Switch" then
			local pump = network:FindFirstChild(node:GetAttribute("Link"))
			if pump and pump:GetAttribute("Online") then
				return "Bomba ligada", "Pátio", false
			end
			local start = node:GetAttribute("Started")
			local progress = if start then (workspace:GetServerTimeNow() - start) / cfg.PrimeSeconds else 0
			return "Religar bomba", "Segure a alavanca", true, progress
		elseif kind == "Tank" then
			local fuel = vehicle:GetAttribute("Fuel") or 0
			if fuel >= config.TankCapacity then
				return "Tanque cheio", "Tampa dourada", false
			end
			if amount == 0 then
				return "Galão vazio", "Procure uma fonte", false
			end
			return "Abastecer", ("Tanque %.1f / %d"):format(fuel, config.TankCapacity), true, fuel / config.TankCapacity
		end
		local source = if kind == "Pump" then "Bomba" else "Sucata"
		if not node:GetAttribute("Online") then
			return "Bomba desligada", "Alavanca atrás do balcão", false
		end
		if left == 0 then
			return source, "Esgotada", false
		end
		if not carrying then
			return source, "Traga um galão", false
		end
		if amount >= cfg.Capacity then
			return "Galão cheio", source, false
		end
		return if kind == "Pump" then "Encher" else "Extrair",
			("%s · %.1f"):format(source, left),
			true,
			amount / cfg.Capacity
	end

	return function(root)
		local t = os.clock()
		local carrying = player:GetAttribute("CarryingFuel") == true
		local amount = player:GetAttribute("CanAmount") or 0
		local touch = input.PreferredInput == Enum.PreferredInput.Touch
		local pad = input.PreferredInput == Enum.PreferredInput.Gamepad
		local function show(control, node, title, detail, enabled, ratio)
			local badge = if control == grab
				then (if pad then "Y" else "Q")
				elseif control == use then (if pad then "LT" else "R")
				else (if pad then "↓" else "Z")
			local prefix = if not enabled
				then ""
				elseif touch then (if control == use then "Segure · " else "")
				else (if control == use then "Segure " else "") .. badge .. " · "
			control.node, control.enabled = node, enabled
			control.title.Text, control.info.Text = prefix .. title, detail
			control.button.Visible = true
			if control == use then
				bar.Size = UDim2.fromOffset(168 * math.clamp(ratio or 0, 0, 1), 2)
			end
		end
		for _, button in { grab, use, drop } do
			button.button.Visible = false
			button.enabled = false
		end
		if not root or vehicle:GetAttribute("MatchState") ~= "Active" then
			finish()
			row.Visible = false
			notice = nil
			return
		end
		local best = {}
		for _, node in network:GetChildren() do
			local kind = node:GetAttribute("Kind")
			if
				not kind
				or (kind == "Can" and carrying)
				or (kind == "Tank" and not carrying)
				or (node:GetAttribute("Mount") and vehicle:GetAttribute("Motion") ~= "Stopped")
			then
				continue
			end
			local frame = points.frame(node, vehicle)
			if not frame or not points.reachable(root, node, vehicle, cfg.Reach) then
				continue
			end
			local control = if kind == "Can" or kind == "Rack" then grab else use
			local title, detail, enabled, ratio = describe(node, carrying, amount)
			local delta = frame.Position - root.Position
			local score = delta.Magnitude - 0.55 * root.CFrame.LookVector:Dot(delta / math.max(delta.Magnitude, 0.01))
			if not enabled then
				score += 6
			end
			if held == node then
				score -= 20
			end
			if not best[control] or score < best[control] then
				best[control] = score
				show(control, node, title, detail, enabled, ratio)
			end
		end
		if held then
			if
				not use.button.Visible
				or held ~= use.node
				or not use.enabled
				or (t - started > 1.2 and held:GetAttribute("Busy") ~= player.UserId)
			then
				finish()
			elseif t - pulse > 0.22 then
				pulse = t
				remote:FireServer("Hold", held)
			end
		end
		if carrying then
			show(drop, nil, "Pôr no chão", ("%.1f / %d"):format(amount, cfg.Capacity), true)
		end
		if notice and t < untilTime and not held then
			if carrying then
				drop.info.Text = notice
			else
				show(use, nil, notice, "", false)
			end
		end
		local count = 0
		for _, control in { grab, use, drop } do
			if control.button.Visible then
				count += 1
			end
		end
		row.Visible = count > 0
		local width = math.min(174, math.floor((stack.Parent.AbsoluteSize.X - 32) / math.max(1, count)) - 8)
		for _, control in { grab, use, drop } do
			control.button.Size = UDim2.fromOffset(width, 52)
			control.title.Size = UDim2.fromOffset(width - 8, 25)
			control.info.Size = UDim2.fromOffset(width - 8, 21)
		end
		bar.Size = UDim2.fromOffset((width - 6) * bar.Size.X.Offset / 168, 2)
	end
end
