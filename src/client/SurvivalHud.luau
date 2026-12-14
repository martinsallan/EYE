local Players = game:GetService("Players")
local input = game:GetService("UserInputService")
local ui = require(script.Parent.Enamel)
local reachable = require(game.ReplicatedStorage.TheEyeShared.RescueReach)
local player = Players.LocalPlayer

local function rootOf(other)
	local avatar = other and other.Character
	local humanoid = avatar and avatar:FindFirstChildOfClass("Humanoid")
	return humanoid and humanoid.Health > 0 and humanoid.RootPart or nil
end

return function(gui, hud, vehicle, config, records)
	local remote = vehicle:WaitForChild("SurvivalAction")
	local action = ui.button(gui, "Rescue", "")
	action.AnchorPoint = Vector2.new(0.5, 0.5)
	action.Position = UDim2.fromScale(0.5, 0.47)
	action.Size = UDim2.fromOffset(246, 48)
	action.Visible = false
	local bar = ui.block(action, "Progress", UDim2.new(0, 5, 1, -6), UDim2.fromOffset(0, 3), ui.amber)
	local candidate, holding, pressed, started, acknowledged, finished
	local following

	local function cancel()
		if holding and not finished then
			remote:FireServer("Cancel")
		end
		holding, pressed, started, acknowledged, finished = nil, nil, nil, nil, nil
	end

	local function begin(key)
		if not action.Visible or holding then
			return
		end
		if vehicle:GetAttribute("MatchState") == "Defeat" then
			remote:FireServer("Restart")
		elseif candidate and not player:GetAttribute("RescueEnd") then
			holding, pressed, started = candidate, key, os.clock()
			remote:FireServer("Begin", candidate)
		end
	end

	action.InputBegan:Connect(function(key)
		if key.UserInputType == Enum.UserInputType.Touch or key.UserInputType == Enum.UserInputType.MouseButton1 then
			begin(key)
		end
	end)
	input.InputBegan:Connect(function(key, processed)
		if not processed and (key.KeyCode == Enum.KeyCode.F or key.KeyCode == Enum.KeyCode.ButtonL1) then
			begin(key)
		end
	end)
	input.InputEnded:Connect(function(key)
		if pressed and (key == pressed or (pressed.KeyCode ~= Enum.KeyCode.Unknown and key.KeyCode == pressed.KeyCode)
			or (pressed.UserInputType == Enum.UserInputType.MouseButton1 and key.UserInputType == pressed.UserInputType)) then
			cancel()
		end
	end)
	input.WindowFocusReleased:Connect(cancel)
	player.CharacterRemoving:Connect(cancel)

	local function cameraTarget(other)
		local camera = workspace.CurrentCamera
		local root = rootOf(other)
		if camera and root then
			camera.CameraSubject = root.Parent:FindFirstChildOfClass("Humanoid")
			following = true
		elseif camera and following and rootOf(player) then
			camera.CameraSubject = player.Character:FindFirstChildOfClass("Humanoid")
			following = false
		end
	end

	local function nearest(root)
		local best, distance
		for _, other in Players:GetPlayers() do
			local cause = other:GetAttribute("DownCause")
			local part = rootOf(other)
			local position = if part then part.Position else other:GetAttribute("DownPosition")
			if cause and other ~= player and position and not other:GetAttribute("AutoEnd")
				and not other:GetAttribute("RescueLocked") and (not holding or holding == other)
				and (not other:GetAttribute("HelpEnd") or holding == other) then
				local gap = (position - root.Position).Magnitude
				if part and reachable(root, part, config.RescueDistance) and (not candidate or gap < distance) then
					candidate = other
					best, distance = other, gap
				end
				if not candidate and (not distance or gap < distance) then
					best, distance = other, gap
				end
			end
		end
		return best, distance
	end

	return function(match, now, seat)
		local down = player:GetAttribute("DownCause")
		local watchId = player:GetAttribute("Watching")
		local other = watchId and Players:GetPlayerByUserId(watchId)
		cameraTarget(if down and match == "Active" then other else nil)
		local key = if input.PreferredInput == Enum.PreferredInput.Gamepad then "LB  ·  "
			elseif input.PreferredInput == Enum.PreferredInput.Touch then "" else "F  ·  "
		if match ~= "Active" or down or seat or records.Enabled then
			action.Visible = false
		end
		bar.Visible = false
		candidate = nil
		local root = rootOf(player)
		if match ~= "Active" or down or seat or not root or records.Enabled then
			cancel()
		end
		if match == "Defeat" then
			action.Text = key .. "Recomeçar na oficina"
			action.Visible = true
			hud.cue.Text = "Derrota · Ninguém conseguiu escapar."
			hud.cue.TextColor3 = ui.danger
			hud.cargo.Text = "FIM DA VIAGEM"
			return
		elseif match ~= "Active" then
			return
		end
		if down then
			local auto = player:GetAttribute("AutoEnd")
			local help = player:GetAttribute("HelpEnd")
			hud.exposure.Text = "IMÓVEL"
			hud.cue.TextColor3 = ui.amber
			if auto or help then
				local left = math.max(0, (auto or help) - now)
				hud.cue.Text = (if auto then "Segunda chance · " else "Resgate · ") .. ("%.1f s"):format(left)
			else
				hud.cue.Text = "Incapacitado · Aguarde um aliado."
			end
			hud.cargo.Text = if other then "ACOMPANHANDO  /  " .. other.DisplayName else "PETRIFICAÇÃO TOTAL"
			return
		end
		local grace = (player:GetAttribute("GraceEnd") or 0) - now
		if grace > 0 then
			hud.cue.Text = ("Recuperado · Proteção por %d s"):format(math.ceil(grace))
			hud.cue.TextColor3 = ui.mint
			hud.exposure.Text = "PROTEGIDO"
		end
		if not root or records.Enabled then
			action.Visible = false
			return
		end
		local target, distance = nearest(root)
		action.Visible = candidate ~= nil and not seat
		if action.Visible then
			action.Text = key .. "Segure para resgatar"
		elseif target and not seat and distance <= config.RescueDistance then
			hud.cue.Text = "Aproxime-se sem obstáculos."
		end
		if holding and holding ~= candidate then
			cancel()
		end
		if target then
			hud.cargo.Text = ("%s  /  SOCORRO A %d STUDS"):format(target.DisplayName, math.ceil(distance))
			if grace <= 0 and not hud.cargo.Visible then
				hud.cue.Text = hud.cargo.Text
			end
		end
		if holding then
			local deadline = player:GetAttribute("RescueEnd")
			if deadline then
				acknowledged = true
				local left = math.max(0, deadline - now)
				bar.Visible = true
				bar.Size = UDim2.fromOffset(236 * math.clamp(1 - left/config.RescueSeconds, 0, 1), 3)
				action.Text = key .. ("Resgatando · %.1f s"):format(left)
				if left == 0 and not finished then
					finished = true
					remote:FireServer("Finish", holding)
				end
			elseif acknowledged or os.clock() - started > 1.5 then
				cancel()
			end
		end
	end
end
