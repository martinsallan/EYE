local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local WHITE = Color3.new(1, 1, 1)
local DIM = Color3.fromRGB(231, 155, 112)
local WATCH_SECONDS = 0.12

return function(scene, vehicle, config)
	local route = scene:WaitForChild("Route")
	local model = route:WaitForChild("ColossalEye", 15)
	if not model then
		warn("[THE EYE] Monte ColossalEye com src/studio/BuildColossalEye.luau.")
		return
	end

	local origin = model.EyeOrigin.CFrame
	local upper, lower = model.UpperLid, model.LowerLid
	local seam = model.UpperSeam
	local seamRest = origin:ToObjectSpace(seam.CFrame)
	local upperRest = origin:ToObjectSpace(upper.CFrame)
	local lowerRest = origin:ToObjectSpace(lower.CFrame)
	local iris = model.Iris
	local gazeParts = { iris, model.Pupil, model.CornealGlint }
	local gazeRest = {}
	for index, part in gazeParts do
		gazeRest[index] = origin:ToObjectSpace(part.CFrame)
	end

	local direction = -origin.LookVector
	local opening = 0
	local round = vehicle:GetAttribute("Round")
	local connection
	connection = RunService.PreRender:Connect(function(dt)
		if not model:IsDescendantOf(workspace) or not vehicle:IsDescendantOf(workspace) then
			connection:Disconnect()
			return
		end

		local now = workspace:GetServerTimeNow()
		local phase = vehicle:GetAttribute("EyeState")
		local remaining = (vehicle:GetAttribute("PhaseEnd") or now) - now
		local warning = phase == "Despertando"
		local progress = math.clamp(1 - remaining / config.WarningSeconds, 0, 1)
		local goal = if phase == "Acordado" then 1 elseif warning then 0.06 + 0.64 * progress ^ 1.35 else 0
		local newRound = vehicle:GetAttribute("Round")
		if round ~= newRound or vehicle:GetAttribute("MatchState") == "Resetting" then
			opening = 0
			round = newRound
		else
			opening += (goal - opening) * (1 - math.exp(-dt / WATCH_SECONDS))
		end

		local upperPose = origin * CFrame.Angles(-0.164 * opening, 0, 0)
		upper.CFrame = upperPose * upperRest
		seam.CFrame = upperPose * seamRest
		lower.CFrame = origin * CFrame.Angles(0.127 * opening, 0, 0) * lowerRest

		local character = Players.LocalPlayer.Character
		local head = character and character:FindFirstChild("Head")
		local offset = head and (head.Position - origin.Position)
		if offset and offset.Magnitude > 1 then
			direction = direction:Lerp(offset.Unit, 1 - math.exp(-dt / WATCH_SECONDS)).Unit
		end
		local gaze = CFrame.lookAlong(origin.Position, -direction, origin.UpVector)
		for index, part in gazeParts do
			part.CFrame = gaze * gazeRest[index]
		end

		local pulse = if warning and remaining <= 2 then 0.65 + 0.35 * math.sin(now * 9) else 0
		iris.Color = if phase == "Acordado" then WHITE else DIM:Lerp(WHITE, pulse)
	end)
end
