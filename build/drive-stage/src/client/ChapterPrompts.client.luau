local Players = game:GetService("Players")
local prompts = game:GetService("ProximityPromptService")
local ui = require(script.Parent.Enamel)
local player = Players.LocalPlayer
local screens = player:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "ChapterPrompts"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.DisplayOrder = 2
gui.Parent = screens

local stack = ui.block(gui, "Actions", UDim2.fromScale(0.5, 0.65), UDim2.fromOffset(216, 0), ui.ink)
stack.AnchorPoint = Vector2.new(0.5, 0.5)
stack.AutomaticSize = Enum.AutomaticSize.Y
stack.BackgroundTransparency = 1
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = stack

local buttons = {}
local function remove(prompt)
	local button = buttons[prompt]
	if button then
		button:Destroy()
		buttons[prompt] = nil
	end
end

prompts.PromptHidden:Connect(remove)
prompts.PromptShown:Connect(function(prompt, input)
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom or not prompt:FindFirstAncestor("TheEyeChapter01") then
		return
	end
	remove(prompt)
	local key = if input == Enum.ProximityPromptInputType.Touch then "TOQUE"
		elseif input == Enum.ProximityPromptInputType.Gamepad then prompt.GamepadKeyCode.Name:gsub("Button", "")
		else prompt.KeyboardKeyCode.Name
	local button = ui.button(stack, prompt.Name, "")
	button.BackgroundColor3 = ui.ink
	button.Size = UDim2.fromOffset(216, 52)
	button.LayoutOrder = 2
	button.Visible = prompt.Name ~= "Board"
	buttons[prompt] = button
	local badge = ui.label(button, "Key", 6, 5, 48, 42, 23)
	badge.Text = key
	badge.TextColor3 = ui.amber
	ui.block(button, "Divider", UDim2.fromOffset(58, 8), UDim2.fromOffset(1, 36), ui.brass)
	local action = ui.label(button, "Action", 63, 0, 146, 28, 19)
	action.Text = prompt.ActionText
	local object = ui.label(button, "Object", 64, 27, 144, 20, 14)
	object.Text = prompt.ObjectText
	object.Font = Enum.Font.GothamMedium
	button.Activated:Connect(function()
		-- Todos os prompts do capítulo são instantâneos.
		if prompt.Enabled and prompt.Parent then
			prompt:InputHoldBegin()
			prompt:InputHoldEnd()
		end
	end)
	ui.reveal(button)
end)

local records = screens:WaitForChild("CityRecords")
local hud = screens:WaitForChild("EyeCycle"):WaitForChild("Instruments")
while not workspace:GetAttribute("JourneyScene") do
	workspace:GetAttributeChangedSignal("JourneyScene"):Wait()
end
if workspace:GetAttribute("JourneyScene") ~= "TheEyeChapter01" then
	gui.Enabled = false
	return
end
local vehicle = workspace:WaitForChild("TheEyeChapter01"):WaitForChild("Vehicle")
local cabin = require(game.ReplicatedStorage.TheEyeShared.Cabin)
local configs = require(game.ReplicatedStorage.TheEyeShared.CycleConfig)
local fuel = require(script.Parent.FuelControls)(stack, vehicle, configs.Chapter)
local function refresh()
	stack.Position = UDim2.fromScale(0.5, if gui.AbsoluteSize.Y < 420 then 0.71 else 0.65)
	local avatar = player.Character
	local humanoid = avatar and avatar:FindFirstChildOfClass("Humanoid")
	local match = vehicle:GetAttribute("MatchState")
	gui.Enabled = hud.Visible and not records.Enabled and humanoid ~= nil and not humanoid.SeatPart and not avatar:GetAttribute("CabinStart")
		and not player:GetAttribute("DownCause") and not player:GetAttribute("RescueEnd") and not player:GetAttribute("Struggle")
		and (match == "Ready" or match == "Active")
	fuel(gui.Enabled and humanoid and humanoid.RootPart)
	for prompt, button in buttons do
		if not prompt.Parent then
			remove(prompt)
		elseif prompt.Name == "Board" then
			local side = if prompt.Parent.Parent == vehicle.DriverSeat then -1 else 1
			button.Visible = humanoid ~= nil and humanoid.RootPart ~= nil and not player:GetAttribute("CarryingFuel")
				and cabin.outside(vehicle:GetPivot(), humanoid.RootPart.Position, side)
		end
	end
end
while gui.Parent do
	refresh()
	task.wait(0.1)
end
