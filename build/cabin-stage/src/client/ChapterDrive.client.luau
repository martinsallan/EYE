local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local function waitForAttribute(instance, name)
	while instance:GetAttribute(name) == nil do
		instance:GetAttributeChangedSignal(name):Wait()
	end
	return instance:GetAttribute(name)
end

if waitForAttribute(workspace, "JourneyScene") ~= "TheEyeChapter01" then
	return
end
local player = Players.LocalPlayer
local vehicle = workspace:WaitForChild("TheEyeChapter01"):WaitForChild("Vehicle")
local seat = vehicle:WaitForChild("DriverSeat")
local input = vehicle:WaitForChild("DriveInput")

local controls = {
	{ "Forward", "↑", UDim2.fromOffset(75, -120), Enum.KeyCode.W, Enum.KeyCode.Up, Enum.KeyCode.DPadUp },
	{ "Reverse", "↓", UDim2.fromOffset(75, -42), Enum.KeyCode.S, Enum.KeyCode.Down, Enum.KeyCode.DPadDown },
	{ "Left", "←", UDim2.fromOffset(-6, -42), Enum.KeyCode.A, Enum.KeyCode.Left, Enum.KeyCode.DPadLeft },
	{ "Right", "→", UDim2.fromOffset(156, -42), Enum.KeyCode.D, Enum.KeyCode.Right, Enum.KeyCode.DPadRight },
}
local pressed = {}
local driving = false
local elapsed = 0
local seatChanged
local function down(direction)
	return if pressed[direction] and next(pressed[direction]) then 1 else 0
end

local function sendInput()
	input:FireServer(down("Forward") - down("Reverse"), down("Right") - down("Left"))
end

local function setDriving(active)
	if active == driving then
		return
	end
	driving = active
	table.clear(pressed)
	elapsed = 0
	for _, control in controls do
		local direction, title, position = control[1], control[2], control[3]
		local action = "ChapterDrive" .. direction
		if driving then
			pressed[direction] = {}
			ContextActionService:BindActionAtPriority(action, function(_, state, object)
				local keys = pressed[direction]
				if keys then
					local key = if object.KeyCode == Enum.KeyCode.Unknown then object.UserInputType else object.KeyCode
					if state == Enum.UserInputState.Begin then
						keys[key] = true
					elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
						keys[key] = nil
					end
				end
				return Enum.ContextActionResult.Sink
			end, true, Enum.ContextActionPriority.High.Value, control[4], control[5], control[6])
			ContextActionService:SetTitle(action, title)
			ContextActionService:SetPosition(action, position)
		else
			ContextActionService:UnbindAction(action)
		end
	end
end

local function attach(character)
	if seatChanged then
		seatChanged:Disconnect()
	end
	setDriving(false)
	local humanoid = character:WaitForChild("Humanoid")
	if player.Character ~= character then
		return
	end
	local function update()
		setDriving(humanoid.SeatPart == seat)
	end
	seatChanged = humanoid:GetPropertyChangedSignal("SeatPart"):Connect(update)
	update()
end
player.CharacterAdded:Connect(attach)
player.CharacterRemoving:Connect(function()
	setDriving(false)
end)
if player.Character then
	attach(player.Character)
end
UserInputService.WindowFocusReleased:Connect(function()
	if driving then
		for _, keys in pressed do
			table.clear(keys)
		end
		sendInput()
	end
end)
RunService.Heartbeat:Connect(function(dt)
	if driving then
		elapsed += dt
		if elapsed >= 0.1 then
			elapsed = 0
			sendInput()
		end
	end
end)
