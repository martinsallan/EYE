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

local ui = require(script.Parent.Enamel)
gui.DisplayOrder = 5
local panel = ui.plate(gui, "Record", UDim2.fromScale(0.5, 0.54), UDim2.new(0.9, 0, 0.8, 0))
panel.AnchorPoint = Vector2.new(0.5, 0.5)
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(470, 266)
limit.Parent = panel
local title = ui.label(panel, "Title", 20, 6, 0, 36, 23)
title.Size = UDim2.new(1, -40, 0, 36)
title.TextColor3 = ui.amber
local body = Instance.new("ScrollingFrame")
body.Position = UDim2.fromOffset(18, 48)
body.Size = UDim2.new(1, -36, 1, -112)
body.BackgroundTransparency = 1
body.BorderSizePixel = 0
body.ScrollBarThickness = 4
body.ScrollBarImageColor3 = ui.brass
body.CanvasSize = UDim2.new()
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.Parent = panel
local copy = Instance.new("TextLabel")
copy.Size = UDim2.new(1, -10, 0, 0)
copy.AutomaticSize = Enum.AutomaticSize.Y
copy.TextWrapped = true
copy.BackgroundTransparency = 1
copy.TextXAlignment = Enum.TextXAlignment.Left
copy.TextColor3 = Color3.fromHex("FFF0D7")
copy.Font = Enum.Font.Gotham
copy.TextSize = 16
copy.LineHeight = 1.2
copy.Parent = body
local close = ui.button(panel, "Close", "Fechar")
close.Position = UDim2.new(0.5, -64, 1, -55)
close.Size = UDim2.fromOffset(128, 44)

local activePrompt
local function dismiss()
	activePrompt = nil
	gui.Enabled = false
end

ProximityPromptService.PromptTriggered:Connect(function(prompt, reader)
	local record = prompt:GetAttribute("CityRecord")
	if reader ~= player or type(record) ~= "string" or player:GetAttribute("DownCause")
		or player:GetAttribute("RescueEnd") then
		return
	end
	activePrompt = prompt
	title.Text = prompt.ObjectText
	copy.Text = record
	body.CanvasPosition = Vector2.zero
	ui.reveal(panel)
	gui.Enabled = true
end)

ProximityPromptService.PromptHidden:Connect(function(prompt)
	if prompt == activePrompt then
		dismiss()
	end
end)

close.Activated:Connect(dismiss)
task.spawn(function()
	while not workspace:GetAttribute("JourneyScene") do
		workspace:GetAttributeChangedSignal("JourneyScene"):Wait()
	end
	local scene = workspace:WaitForChild(workspace:GetAttribute("JourneyScene"))
	local vehicle = scene:WaitForChild("Vehicle")
	vehicle:GetAttributeChangedSignal("MatchState"):Connect(dismiss)
	vehicle:GetAttributeChangedSignal("EyeState"):Connect(dismiss)
end)
player.CharacterRemoving:Connect(dismiss)
player:GetAttributeChangedSignal("DownCause"):Connect(dismiss)
player:GetAttributeChangedSignal("RescueEnd"):Connect(dismiss)
UserInputService.InputBegan:Connect(function(input, processed)
	if activePrompt and not processed
		and (input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.ButtonB) then
		dismiss()
	end
end)
