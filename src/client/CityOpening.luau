local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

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

	local streetStart = city:GetAttribute("StreetStart")
	local streetEnd = city:GetAttribute("StreetEnd")
	local carStart = city:GetAttribute("CarStart")
	local carEnd = city:GetAttribute("CarEnd")
	if typeof(streetStart) ~= "CFrame" or typeof(streetEnd) ~= "CFrame"
		or typeof(carStart) ~= "CFrame" or typeof(carEnd) ~= "CFrame"
		or humanoid.Health <= 0 or humanoid.SeatPart or humanoid.MoveDirection.Magnitude > 0 then
		return
	end
	local character = player.Character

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
	caption.Text = "A cidade foi evacuada."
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
		camera.CameraType = Enum.CameraType.Custom
		overlay:Destroy()
		panel.Visible = true
	end

	panel.Visible = false
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = streetStart
	camera.Focus = streetStart * CFrame.new(0, 0, -40)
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
		elseif elapsed < 2.5 then
			camera.CFrame = streetStart:Lerp(streetEnd, elapsed / 2.5)
		else
			caption.Text = "Pegue o carro e siga para o Posto do Viaduto."
			camera.CFrame = carStart:Lerp(carEnd, (elapsed - 2.5) / 2.5)
		end
		if not finished then
			camera.Focus = camera.CFrame * CFrame.new(0, 0, -40)
		end
	end))
end
