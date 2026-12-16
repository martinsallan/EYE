local cabin={enter=1.78,leave=1.48,door=function()return 1 end,point=function()return 1 end}
local Vector3={new=function()return 0 end}
local CFrame={new=function()return 1 end}
local game={Players={GetPlayerFromCharacter=function(_,c)return c.player end}}
local function params()return {} end
local OverlapParams,RaycastParams={new=params},{new=params}
local blocked=false
local workspace={GetPartBoundsInBox=function()return blocked and {1} or {} end,GetServerTimeNow=function()return 0 end}
local frame=setmetatable({ToObjectSpace=function()return 1 end,PointToObjectSpace=function()return {X=-6} end},{__mul=function()return 1 end})
local function object(t)
 t=t or {}
 function t:GetAttribute(k)return self[k] end
 function t:SetAttribute(k,v) self[k]=v end
 function t:FindFirstChild()return nil end
 return t
end
local function avatar()
 local p=object()
 local c=object({player=p})
 p.Character=c
 local pos=setmetatable({Y=0},{__sub=function()return {Magnitude=0} end})
 return {Health=100,Parent=c,RootPart={Parent=c,Position=pos}}
end
local function seat()
 return object({Position=0,Sit=function(self,h)self.Occupant=h end})
end
local vehicle={DriverSeat=seat(),PassengerSeat=seat(),GetPivot=function()return frame end}
local survival={canAct=function()return true end,exitPose=function()return {Position=setmetatable({},{__sub=function()return {Magnitude=0,Y=0} end})},true end}
local factory=(function()
local V, F = Vector3.new, CFrame.new

return function(vehicle, survival, refresh)
	local bySeat, byPlayer = {}, {}
	local api = {}

	local function finish(job, aborted)
		local player, root = job.player, job.root
		bySeat[job.seat], byPlayer[player] = nil, nil
		for _, key in {"CabinStart", "CabinGround", "CabinExit", "CabinFrom", "CabinSide"} do
			job.character:SetAttribute(key, nil)
		end
		job.seat:SetAttribute("Reserved", nil)
		if root.Parent and job.locked then
			if not player:GetAttribute("DownCause") and not player:GetAttribute("Struggle") then
				if aborted then root.CFrame = survival.exitPose(job.seat, job.character) end
				root.Anchored = false
			end
		end
		refresh()
	end

	function api.cancel(player)
		local job = byPlayer[player]
		if job then finish(job, true) end
	end

	function api.reset()
		for _, job in bySeat do finish(job, true) end
	end

	local function clear(frame, side, character)
		local box = OverlapParams.new()
		box.RespectCanCollide = true
		box.FilterDescendantsInstances = {vehicle, character}
		for i = 0, 8 do
			local door = cabin.door(side, 0.24+i*0.0275)
			local pose = frame*door*F(cabin.point(side,1.02,1.49,0.35))
			if #workspace:GetPartBoundsInBox(pose,V(0.93,5.28,3.92),box) > 0 then return false end
		end
		return true
	end

	function api.begin(seat, humanoid, leaving)
		local character, root = humanoid.Parent, humanoid.RootPart
		local player = character and game.Players:GetPlayerFromCharacter(character)
		if not root or not player or player.Character ~= character or root.Anchored
			or (root.Position-seat.Position).Magnitude > 9 or humanoid.Health <= 0 or humanoid.SeatPart or seat.Occupant or byPlayer[player]
			or bySeat[seat] or not survival.canAct(player) then return false end
		local side = if seat == vehicle.DriverSeat then -1 else 1
		local frame = vehicle:GetPivot()
		local ground, nearby = survival.exitPose(seat, character)
		if not nearby or not clear(frame, side, character) then return false end
		if leaving and seat:FindFirstChild("SeatWeld") then return false end
		if not leaving then
			local delta = ground.Position-root.Position
			local cast = RaycastParams.new()
			cast.RespectCanCollide = true
			cast.FilterDescendantsInstances = {character,vehicle}
			if frame:PointToObjectSpace(root.Position).X*side < 3.8 or math.abs(delta.Y) > 2
				or (delta.Magnitude > 0.1 and workspace:Blockcast(root.CFrame, V(1.6,3.6,1.4),delta,cast)) then
				return false
			end
		end
		local start = workspace:GetServerTimeNow()
		local job = {player=player, character=character, seat=seat, root=root, humanoid=humanoid,
			start=start, leaving=leaving, ground=ground, locked=true}
		byPlayer[player], bySeat[seat] = job, job
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = V(), V()
		root.Anchored = true
		seat:SetAttribute("Reserved", true)
		character:SetAttribute("CabinSide", side)
		character:SetAttribute("CabinFrom", frame:ToObjectSpace(root.CFrame))
		character:SetAttribute("CabinGround", frame:ToObjectSpace(ground))
		character:SetAttribute("CabinExit", leaving)
		character:SetAttribute("CabinStart", start)
		refresh()
		return true
	end

	function api.step(now, moving)
		for seat, job in bySeat do
			local h, root = job.humanoid, job.root
			local t = (now-job.start)/(if job.leaving then cabin.leave else cabin.enter)
			if moving or not root.Parent or job.player.Character ~= job.character or h.Health <= 0
				or job.player:GetAttribute("Struggle") or job.player:GetAttribute("DownCause")
				or (seat.Occupant and seat.Occupant ~= h) then
				finish(job, true)
			elseif job.locked and not job.leaving and t >= 0.74 then
				job.locked = false
				root.Anchored = false
				h.Jump = false
				seat:Sit(h)
			elseif not job.locked and t >= 0.82 and seat.Occupant ~= h then
				if not h.SeatPart then root.CFrame = survival.exitPose(seat, job.character) end
				finish(job, true)
			elseif t >= 1 then
				if job.leaving then root.CFrame = survival.exitPose(seat, job.character) end
				finish(job, false)
			elseif job.locked and not job.placed and t >= (if job.leaving then 0.49 else 0.22) then
				root.CFrame = job.ground
				job.placed = true
			end
		end
	end
	return api
end
end)()
local a=factory(vehicle,survival,function()end)
local d,p=vehicle.DriverSeat,vehicle.PassengerSeat
local h,j=avatar(),avatar()
assert(a.begin(d,h,false))
assert(not a.begin(d,j,false) and not a.begin(p,h,true))
assert(a.begin(p,j,true))
a.step(1,false)
assert(h.RootPart.Anchored and j.RootPart.Anchored)
a.step(1.4,false)
assert(d.Occupant==h and not h.RootPart.Anchored and d.Reserved)
a.step(1.85,false)
assert(not d.Reserved and not p.Reserved and not j.RootPart.Anchored)
d.Occupant=nil
blocked=true
assert(not a.begin(d,h,false))
blocked=false
assert(a.begin(d,h,false))
a.step(.2,true)
assert(not d.Reserved and not h.RootPart.Anchored)
assert(a.begin(d,h,false))
h.Parent.player.DownCause="Stone"
a.cancel(h.Parent.player)
assert(not d.Reserved and h.RootPart.Anchored)
h=avatar()
assert(a.begin(d,h,false))
h.Health=0
a.step(.2,false)
assert(not d.Reserved and not h.RootPart.Anchored)
assert(a.begin(p,j,true))
a.reset()
assert(not p.Reserved and not j.RootPart.Anchored)
print("OK")
