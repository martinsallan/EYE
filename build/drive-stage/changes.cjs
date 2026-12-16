const fs=require("fs")
function change(f,fn){
 const p="src/"+f+".luau",s=fs.readFileSync(p,"utf8").replaceAll("\r","")
 const out=fn(s); if(out===s)throw Error(p)
 fs.writeFileSync(p,out)
}
change("shared/Cabin",s=>s.replace("unit = unit, point", "outside = function(frame, position, side)\n\t\treturn frame:PointToObjectSpace(position).X*side >= 3.8\n\tend,\n\tunit = unit, point"))
change("server/CabinAccess",s=>s.replace("frame:PointToObjectSpace(root.Position).X*side < 3.8","not cabin.outside(frame, root.Position, side)"))
change("client/ChapterPrompts.client",s=>s.replace('button.LayoutOrder = 2','button.LayoutOrder = 2\n\tbutton.Visible = prompt.Name ~= "Board"').replace('local configs =','local cabin = require(game.ReplicatedStorage.TheEyeShared.Cabin)\nlocal configs =').replace('button.Visible = not player:GetAttribute("CarryingFuel")','local side = if prompt.Parent.Parent == vehicle.DriverSeat then -1 else 1\n\t\t\tbutton.Visible = humanoid ~= nil and humanoid.RootPart ~= nil and not player:GetAttribute("CarryingFuel")\n\t\t\t\tand cabin.outside(vehicle:GetPivot(), humanoid.RootPart.Position, side)'))
change("server/Survival",s=>s.replace('elseif action == "Pry"', 'elseif action == "LeaveSeat" and not data.cause and player.Character then\n\t\t\tlocal h = player.Character:FindFirstChildOfClass("Humanoid")\n\t\t\tif h and (vehicle.DriverSeat.Occupant == h or vehicle.PassengerSeat.Occupant == h) then\n\t\t\t\th.Jump = false\n\t\t\t\tdetach(player.Character)\n\t\t\tend\n\t\telseif action == "Pry"'))
change("client/ChapterDrive.client",s=>s.replace(/-- O salto[\s\S]*?local function attach/, `-- Consumir o comando antes da física. O servidor solta a solda e conduz a saída.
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

local function attach`))
change("server/ChapterIdentity",s=>s.replace('return { mountPickup = mountPickup }',`-- Superfícies externas da v01, em unidades do modelo. O interior fica livre para os R6.
local function mountPanels(vehicle)
	local cabin = require(game.ReplicatedStorage.TheEyeShared.Cabin)
	local function panel(name, x, y, forward, width, height, depth, pitch)
		local part = Instance.new("Part")
		part.Name = name
		part.Anchored, part.CanTouch, part.CastShadow = true, false, false
		part.Transparency = 1
		part.Size = V(width,height,depth)*cabin.unit
		part.CFrame = vehicle:GetPivot()*F(cabin.point(1,x,y,forward))*R(pitch or 0,0,0)
		part.Parent = vehicle
	end
	panel("Roof",0,2.238,0.261,2.107,0.12,0.748)
	panel("Hood",0,1.34,1.665,2.12,0.74,1.57)
	panel("Windshield",0,1.935,0.724,2.02,0.65,0.06,math.rad(29))
	panel("CabBack",0,1.56,-0.118,1.98,1.29,0.08)
	for _, side in {-1,1} do
		panel("CabSide",side*1.04,1.29,0.35,0.1,0.78,1.04)
	end
end

return { mountPickup = mountPickup, mountPanels = mountPanels }`))
change("server/Transport.server",s=>s.replace('freeStep, stopFreeDrive = require','identity.mountPanels(vehicle)\n\tfreeStep, stopFreeDrive = require'))
