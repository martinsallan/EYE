local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "CityRecords"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.fromScale(0.5, 0.76)
panel.Size = UDim2.new(0.9, 0, 0, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.BackgroundColor3 = Color3.fromRGB(38, 34, 30)
panel.Parent = gui

local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(480, math.huge)
limit.Parent = panel

local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(166, 137, 92)
border.Parent = panel

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 14)
padding.PaddingBottom = UDim.new(0, 14)
padding.PaddingLeft = UDim.new(0, 16)
padding.PaddingRight = UDim.new(0, 16)
padding.Parent = panel

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 8)
layout.Parent = panel

local function label(order, size, color, font)
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 0)
	text.AutomaticSize = Enum.AutomaticSize.Y
	text.TextWrapped = true
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Font = font
	text.TextSize = size
	text.TextColor3 = color
	text.LayoutOrder = order
	text.Parent = panel
	return text
end

local title = label(1, 19, Color3.fromRGB(255, 216, 156), Enum.Font.GothamBold)
local body = label(2, 16, Color3.fromRGB(238, 232, 222), Enum.Font.Gotham)

local close = Instance.new("TextButton")
close.LayoutOrder = 3
close.Size = UDim2.fromOffset(100, 44)
close.BackgroundColor3 = Color3.fromRGB(88, 69, 49)
close.Font = Enum.Font.GothamMedium
close.TextSize = 15
close.TextColor3 = body.TextColor3
close.Text = "Fechar"
close.Parent = panel

local activePrompt
local function dismiss()
	activePrompt = nil
	gui.Enabled = false
end

ProximityPromptService.PromptTriggered:Connect(function(prompt, reader)
	local record = prompt:GetAttribute("CityRecord")
	if reader ~= player or type(record) ~= "string" then
		return
	end
	activePrompt = prompt
	title.Text = prompt.ObjectText
	body.Text = record
	gui.Enabled = true
end)

ProximityPromptService.PromptHidden:Connect(function(prompt)
	if prompt == activePrompt then
		dismiss()
	end
end)

close.Activated:Connect(dismiss)
player.CharacterRemoving:Connect(dismiss)
UserInputService.InputBegan:Connect(function(input, processed)
	if activePrompt and not processed
		and (input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.ButtonB) then
		dismiss()
	end
end)
