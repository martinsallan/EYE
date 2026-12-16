local makeCloudLids = require(script.Parent.SkyEyeLids)
local makeIris = require(script.Parent.SkyEyeIris)
local HALF_WIDTH = 920
local SCALE = 0.36
local LID_DEPTH = 49 * SCALE

local SkyEyeModel = {}
SkyEyeModel.Position = Vector3.new(-711, 950, -3300)

-- Project the storm behind the aperture onto the same plane as the painted eye.
local function lidRatio(camera, z)
	return if camera.Z > LID_DEPTH + 1 then (camera.Z - LID_DEPTH) / (camera.Z - z) else 1
end

local function apertureOverlaps(camera, a, b, c, d)
	local closest = math.max(a.Z, b.Z, c.Z, d.Z)
	if camera.Z > LID_DEPTH + 1 and closest >= camera.Z then
		return true
	end
	local ax = math.lerp(camera.X, a.X, lidRatio(camera, a.Z))
	local bx = math.lerp(camera.X, b.X, lidRatio(camera, b.Z))
	local cx = math.lerp(camera.X, c.X, lidRatio(camera, c.Z))
	local dx = math.lerp(camera.X, d.X, lidRatio(camera, d.Z))
	local edge = HALF_WIDTH * SCALE
	return math.min(ax, bx, cx, dx) < edge and math.max(ax, bx, cx, dx) > -edge
end

function SkyEyeModel.create(frame)
	local model = Instance.new("Model")
	model.Name = "ChapterSkyEye"
	model.WorldPivot = frame

	local surface = Instance.new("Part")
	surface.Name = "LidMist"
	surface.Anchored = true
	surface.CanCollide = false
	surface.CanTouch = false
	surface.CanQuery = false
	surface.CastShadow = false
	surface.Transparency = 1
	surface.CFrame = frame * CFrame.new(0, 0, LID_DEPTH)
	surface.Parent = model
	local moveLids, canvas, columns, step, apertureAt, makeRipple = makeCloudLids(surface, HALF_WIDTH)
	surface.Size = Vector3.new(canvas.CanvasSize.X * SCALE, canvas.CanvasSize.Y * SCALE, 0.2)
	local drawIris = makeIris(canvas, columns, step)

	local function lidBounds(camera, x, z)
		local ratio = lidRatio(camera, z)
		local top, bottom = apertureAt(math.lerp(camera.X, x, ratio) / SCALE)
		return camera.Y + (top * SCALE - camera.Y) / ratio, camera.Y + (bottom * SCALE - camera.Y) / ratio
	end
	-- Read the painted strip under the root, including parallax and pixel rounding.
	local function lidSeam(camera, point)
		local ratio = lidRatio(camera, point.Z)
		local x = math.lerp(camera.X, point.X, ratio) / SCALE
		local index = math.floor((x + HALF_WIDTH) / step) + 1
		local col = columns[math.clamp(index, 1, #columns)]
		local center = (canvas.CanvasSize.Y - col.top - col.bottom) * 0.5 * SCALE
		return camera.Y + (center - camera.Y) / ratio, col.glow
	end
	local function makeLidRipple(root)
		local ripple = makeRipple(root.X / SCALE, if root.Y >= 0 then 1 else -1)
		return function(delay)
			return ripple(delay) * SCALE
		end
	end
	local function pose(opening, offset, focus, motionTime, tension)
		moveLids(opening, motionTime, tension)
		drawIris(offset, focus, motionTime, tension)
	end
	pose(0, Vector3.zero, 0, 0, 0)
	return model, pose, { bounds = lidBounds, seam = lidSeam, overlaps = apertureOverlaps, ripple = makeLidRipple }
end

return SkyEyeModel
