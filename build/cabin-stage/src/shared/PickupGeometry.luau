-- Medidas da montagem v01 são relativas ao pivô, 0,55 stud acima do chão.
local ratio = 0.85
local function height(y: number)
	return (y + 0.55) * ratio - 0.55
end

local function pose(frame: CFrame)
	return frame.Rotation + Vector3.new(frame.X * ratio, height(frame.Y), frame.Z * ratio)
end

-- Os galões mantêm largura e profundidade mesmo quando a caçamba muda.
local function slot(x: number)
	return CFrame.new(x, height(4.98), 12.4 * ratio + 0.62)
end

return table.freeze({
	ratio = ratio,
	height = height,
	pose = pose,
	slots = table.freeze({slot(-2.5), slot(-1.16)}),
})
