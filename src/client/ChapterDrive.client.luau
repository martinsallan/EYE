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
local tune = require(game.ReplicatedStorage.TheEyeShared.CycleConfig).Chapter.Ride
local stick, elapsed = 0, 0
local dirty = false
local seatChanged
local function down(direction)
	return if pressed[direction] and next(pressed[direction]) then 1 else 0
end

local function sendInput()
	local digital = down("Right") - down("Left")
	input:FireServer(down("Forward") - down("Reverse"), if digital ~= 0 then digital else stick)
	elapsed, dirty = 0, false
end

local function setDriving(active)
	if active == driving then
		return
	end
	driving = active
	table.clear(pressed)
	stick, elapsed, dirty = 0, 1, false
	if driving then
		ContextActionService:BindActionAtPriority("ChapterStick", function(_, state, object)
			local x = if state == Enum.UserInputState.Change or state == Enum.UserInputState.Begin
				then object.Position.X else 0
			local amount = math.clamp((math.abs(x)-tune.StickDeadzone)/(1-tune.StickDeadzone),0,1)
			local value = math.sign(x)*amount*(0.65+0.35*amount)
			if stick ~= value then stick, dirty = value, true end
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Thumbstick1)
	else
		ContextActionService:UnbindAction("ChapterStick")
	end
	for _, control in controls do
		local direction, title, position = control[1], control[2], control[3]
		local action = "ChapterDrive" .. direction
		if driving then
			pressed[direction] = {}
			ContextActionService:BindActionAtPriority(action, function(_, state, object)
				local keys = pressed[direction]
				if keys then
					dirty = true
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
			-- Uma tecla pressionada durante a subida não gera outro Begin ao sentar.
			if not UserInputService:GetFocusedTextBox() then
				for i = 4, 5 do
					local key = control[i]
					if UserInputService:IsKeyDown(key) then pressed[direction][key] = true end
				end
			end
		else
			ContextActionService:UnbindAction(action)
		end
	end
end

-- Consumir o comando antes da física. O servidor solta a solda e conduz a saída.
local action = vehicle:WaitForChild("SurvivalAction")
local passenger = vehicle:WaitForChild("PassengerSeat")
local lastRequest = -math.huge
local function leave()
	local character = player.Character
	local h = character and character:FindFirstChildOfClass("Humanoid")
	if not h then return false end
	local seated = h.SeatPart == seat or h.SeatPart == passenger
	if not seated and not character:GetAttribute("CabinStart") and not character:GetAttribute("CabinSeat") then
		return false
	end
	h.Jump = false
	if seated and os.clock()-lastRequest > 0.35 then
		lastRequest = os.clock()
		action:FireServer("LeaveSeat")
	end
	return true
end
local held = false
ContextActionService:BindActionAtPriority("ChapterLeave", function(_, state)
	if state == Enum.UserInputState.Begin then
		held = leave()
	elseif held and (state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel) then
		held = false
		return Enum.ContextActionResult.Sink
	end
	return if held then Enum.ContextActionResult.Sink else Enum.ContextActionResult.Pass
end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
UserInputService.JumpRequest:Connect(leave)
RunService.PreSimulation:Connect(function()
	local char = player.Character
	local h = char and char:FindFirstChildOfClass("Humanoid")
	if h and h.Jump then
		if held then h.Jump = false else leave() end
	end
end)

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
		stick = 0
		sendInput()
	end
end)
RunService.Heartbeat:Connect(function(dt)
	if driving then
		elapsed += dt
		if elapsed >= 0.15 or (dirty and elapsed >= 1/30) then
			sendInput()
		end
	end
end)
