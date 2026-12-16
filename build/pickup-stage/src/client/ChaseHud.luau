local input = game:GetService("UserInputService")
local ui = require(script.Parent.Enamel)
local api = {}
local sample
function api.observe(pose, awake)
	sample = if awake and pose and pose.car then pose else nil
end

function api.attach(gui, hud, vehicle, remote)
	local buttons = {}
	local primary, secondary
	local function pry(i)
		if i and buttons[i].Visible then
			remote:FireServer("Pry", i)
		end
	end
	for i = 1, 2 do
		local button = ui.button(gui, if i == 1 then "RightGrip" else "LeftGrip", "")
		button.AnchorPoint = Vector2.new(if i == 1 then 1 else 0, 0.5)
		button.Position = UDim2.new(if i == 1 then 1 else 0, if i == 1 then -13 else 13, 0.52, 0)
		button.Size = UDim2.fromOffset(148, 56)
		button.Visible = false
		button.Activated:Connect(function()
			pry(i)
		end)
		buttons[i] = button
	end
	input.InputBegan:Connect(function(key, processed)
		if processed then
			return
		end
		if key.KeyCode == Enum.KeyCode.G or key.KeyCode == Enum.KeyCode.ButtonR1 then
			pry(primary)
		elseif key.KeyCode == Enum.KeyCode.H or key.KeyCode == Enum.KeyCode.ButtonY then
			pry(secondary)
		end
	end)
	return function(seat)
		for _, b in buttons do
			b.Visible = false
		end
		local p = sample
		if not p or not seat or vehicle:GetAttribute("EyeState") ~= "Acordado" then
			return false
		end
		local delta = p.car:PointToObjectSpace(p.base.Position)
		local gap = math.floor(delta.Magnitude)
		if gap > 150 then
			return false
		end
		local mode = p.mode
		local right = vehicle:GetAttribute("GripRight") or 0
		local left = vehicle:GetAttribute("GripLeft") or 0
		local passenger = seat == vehicle.PassengerSeat
		local attack = mode == "Hook" or mode == "Swipe"
		local side = if p.side > 0 then "DIREITA" else "ESQUERDA"
		local approach = if math.abs(delta.X) > math.abs(delta.Z) * 0.55
			then (if delta.X > 0 then "À DIREITA" else "À ESQUERDA")
			elseif delta.Z > 0 then "ATRÁS"
			else "À FRENTE"
		primary = if right > 0 then 1 else 2
		secondary = 3 - primary
		if passenger then
			local gamepad = input.PreferredInput == Enum.PreferredInput.Gamepad
			local touch = input.PreferredInput == Enum.PreferredInput.Touch
			for i, n in { right, left } do
				local button = buttons[i]
				button.Visible = n > 0
				local key = if touch
					then "Toque"
					elseif i == primary then (if gamepad then "RB" else "G")
					else (if gamepad then "Y" else "H")
				button.Text = ("Soltar %s\n%s  × %d"):format(if i == 1 then "direita" else "esquerda", key, n)
				button.BackgroundColor3 = if attack or n == 1
					then Color3.fromHex("944737")
					else Color3.fromHex("30544F")
			end
		end
		local held = right + left > 0
		local cue = hud.cue
		cue.TextColor3 = if held or mode == "Reach" then ui.danger else ui.amber
		if mode == "Catch" then
			cue.Text = "CAPTURA · " .. side
		elseif mode == "Slip" then
			cue.Text = "Perdeu o apoio · Vá para a loja!"
		elseif attack then
			cue.Text = "ATAQUE À " .. side .. (if passenger then " · Solte a mão!" else " · Desvie!")
		elseif held then
			local hand = if right > 0 and left > 0
				then "DUAS MÃOS"
				elseif right > 0 then "MÃO DIREITA"
				else "MÃO ESQUERDA"
			cue.Text = hand .. (if passenger then " · Solte o apoio!" else " · Freie ou desvie!")
		elseif mode == "Reach" then
			cue.Text = "BOTE NA TRASEIRA · Desvie!"
		else
			cue.Text = ("ESCULTURA %s  /  %d studs"):format(approach, gap)
		end
		hud.cargo.Text = "EXPOSIÇÃO  /  PROCURE ABRIGO"
		return true
	end
end
return api
