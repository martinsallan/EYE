local TweenService = game:GetService("TweenService")

local Enamel = {
	ink = Color3.fromHex("27252B"),
	ivory = Color3.fromHex("F4DCAA"),
	brass = Color3.fromHex("BE944D"),
	amber = Color3.fromHex("FFB849"),
	mint = Color3.fromHex("67E5BF"),
	danger = Color3.fromHex("FF7865"),
}

function Enamel.block(parent, name, position, size, color)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	frame.Position = position
	frame.Size = size
	frame.Parent = parent
	return frame
end

function Enamel.finish(object)
	object.BorderSizePixel = 0
	object.BackgroundColor3 = Enamel.ink
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 7)
	corner.Parent = object
	local rim = Instance.new("UIStroke")
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Thickness = 2
	rim.Color = Color3.new(1, 1, 1)
	rim.Parent = object
	local metal = Instance.new("UIGradient")
	metal.Rotation = 23
	metal.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Enamel.brass),
		ColorSequenceKeypoint.new(0.22, Enamel.ivory),
		ColorSequenceKeypoint.new(0.25, Color3.fromHex("88644A")),
		ColorSequenceKeypoint.new(0.8, Enamel.brass),
		ColorSequenceKeypoint.new(1, Enamel.ivory),
	})
	metal.Parent = rim
	return object
end

function Enamel.plate(parent, name, position, size)
	local plate = Enamel.finish(Enamel.block(parent, name, position, size, Enamel.ink))
	for _, side in {0, 1} do
		local stud = Enamel.block(plate, "Rivet", UDim2.new(side, 5-13*side, 0.5, -2),
			UDim2.fromOffset(3, 4), Enamel.brass)
		stud.Rotation = 45
	end
	return plate
end

function Enamel.label(parent, name, x, y, width, height, size)
	local text = Instance.new("TextLabel")
	text.Name = name
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromOffset(x, y)
	text.Size = UDim2.fromOffset(width, height)
	text.Font = Enum.Font.Oswald
	text.TextColor3 = Enamel.ivory
	text.Text = ""
	text.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = size
	limit.Parent = text
	text.Parent = parent
	return text
end

function Enamel.button(parent, name, caption)
	local button = Enamel.finish(Instance.new("TextButton"))
	button.Name = name
	button.Font = Enum.Font.GothamBold
	button.TextSize = 15
	button.TextColor3 = Enamel.ivory
	button.BackgroundColor3 = Color3.fromHex("30544F")
	button.Text = caption
	button.Parent = parent
	return button
end

function Enamel.reveal(frame, target)
	target = target or 1
	local scale = frame:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Scale = target*0.93
	scale.Parent = frame
	TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {Scale = target}):Play()
end

return Enamel
