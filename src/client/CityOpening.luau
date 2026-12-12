local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local skyEyePosition = require(script.Parent.SkyEyeModel).Position

local function ease(progress)
	local t = math.clamp(progress, 0, 1)
	return t * t * (3 - 2 * t)
end

return function(player, scene, vehicle, gui, panel)
	local deadline = os.clock() + 2
	local city, humanoid, camera
	repeat
		local match = vehicle:GetAttribute("MatchState")
		if match and match ~= "Ready" then
			return
		end
		local workshop = scene:FindFirstChild("Workshop")
		city = workshop and workshop:FindFirstChild("CityOpening")
		humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		camera = workspace.CurrentCamera
		if match == "Ready" and city and humanoid and camera then
			break
		end
		if os.clock() >= deadline then
			return
		end
		task.wait()
	until false

	local windowStart = city:GetAttribute("WindowStart")
	local windowEnd = city:GetAttribute("WindowEnd")
	local root = humanoid.RootPart
	if typeof(windowStart) ~= "CFrame" or typeof(windowEnd) ~= "CFrame"
		or not root or (root.Position - windowStart.Position).Magnitude > 10
		or humanoid.Health <= 0 or humanoid.SeatPart or humanoid.MoveDirection.Magnitude > 0 then
		return
	end
	local character = player.Character
	local throughWindow = (windowEnd.LookVector * Vector3.new(1, 0, 1)).Unit
	local beyondPorch = windowEnd + throughWindow * 12
	local eyeDirection = skyEyePosition - beyondPorch.Position
	local skyReveal = CFrame.lookAlong(beyondPorch.Position, eyeDirection * Vector3.new(1, 0.69, 1))

	local overlay = Instance.new("Frame")
	overlay.Name = "CityOpening"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundTransparency = 1
	overlay.Parent = gui

	local skip = Instance.new("TextButton")
	skip.Name = "Skip"
	skip.AnchorPoint = Vector2.new(1, 0)
	skip.Position = UDim2.new(1, -12, 0, 56)
	skip.Size = UDim2.fromOffset(104, 44)
	skip.BackgroundColor3 = Color3.fromRGB(21, 27, 32)
	skip.TextColor3 = Color3.new(1, 1, 1)
	skip.Font = Enum.Font.GothamBold
	skip.TextSize = 16
	skip.Text = "Pular"
	skip.Parent = overlay

	local caption = Instance.new("TextLabel")
	caption.Name = "Caption"
	caption.AnchorPoint = Vector2.new(0.5, 1)
	caption.Position = UDim2.fromScale(0.5, 0.8)
	caption.Size = UDim2.new(0.86, 0, 0, 56)
	caption.BackgroundColor3 = skip.BackgroundColor3
	caption.BackgroundTransparency = 0.15
	caption.TextColor3 = skip.TextColor3
	caption.Font = Enum.Font.GothamMedium
	caption.TextSize = 16
	caption.TextWrapped = true
	caption.Text = "O que é aquilo?"
	caption.Visible = false
	caption.Parent = overlay
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(460, 56)
	limit.Parent = caption

	local connections = {}
	local finished = false
	local function finish()
		if finished then
			return
		end
		finished = true
		for _, connection in connections do
			connection:Disconnect()
		end
		local currentHumanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if currentHumanoid then
			camera.CameraSubject = currentHumanoid
		end
		-- Leave the sky's upward pitch behind. Frame the exit above the bed and desk.
		if currentHumanoid == humanoid and root.Parent and humanoid.Health > 0
			and not humanoid.SeatPart and camera == workspace.CurrentCamera then
			local focus = root.Position + Vector3.yAxis * 1.5
			local towardDoor = throughWindow + windowEnd.RightVector * 0.42
			camera.CFrame = CFrame.lookAt(focus - towardDoor * 9 + Vector3.yAxis * 2.8, focus)
			camera.Focus = CFrame.new(focus)
		end
		camera.CameraType = Enum.CameraType.Custom
		overlay:Destroy()
		panel.Visible = true
	end

	panel.Visible = false
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = windowStart
	camera.Focus = windowStart * CFrame.new(0, 0, -40)
	local startedAt = os.clock()

	table.insert(connections, skip.Activated:Connect(finish))
	table.insert(connections, UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonB) then
			finish()
		end
	end))
	table.insert(connections, RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startedAt
		if elapsed >= 5 or vehicle:GetAttribute("MatchState") ~= "Ready" or player.Character ~= character
			or humanoid.Health <= 0 or humanoid.SeatPart or humanoid.MoveDirection.Magnitude > 0
			or workspace.CurrentCamera ~= camera then
			finish()
		else
			-- Keep the camera below the porch roof until it clears the overhang.
			camera.CFrame = if elapsed < 1.8 then windowStart:Lerp(beyondPorch, ease(elapsed / 1.8))
				else beyondPorch:Lerp(skyReveal, ease((elapsed - 1.8) / 1.05))
			camera.Focus = camera.CFrame * CFrame.new(0, 0, -40)
			caption.Visible = elapsed >= 2.25
		end
	end))
end
