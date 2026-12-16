local D=require("./src/server/DriveDynamics")
local C=require("./Config")
local play=require("./src/client/RidePlayback")
local function pos(x)
 local obj={Position=setmetatable({X=x},{__sub=function(a,b) return {Magnitude=math.abs(a.X-b.X)} end})}
 function obj:Lerp(other,t) return pos(x+(other.Position.X-x)*t) end
 return obj
end
local function path(x)
 local obj={Z=x}
 function obj:Lerp(other,t) return path(x+(other.Z-x)*t) end
 return obj
end
for _,fps in {30,60,120} do
 local dt=1/fps
 local function trial(v,pedal,target)
  local s=D.new()
  s.speed=v
  local total=0
  for i=1,4*fps do
   local d=D.drive(s,C,dt,pedal,0,0,0)
   total+=d
   if (s.speed-target)*pedal>=0 then return string.format("%.3f (%.3f)",i*dt,total) end
  end
 end
 print(fps,trial(0,1,32),trial(32,-1,0),trial(10,-1,-1),trial(-10,1,1),trial(32,-1,-14))
 local s=D.new() local d=0
 for i=1,fps*72 do d+=D.drive(s,C,dt,1,0,0,0) end
 print("72s",d,"ETA",72-(d-2014)/32)
 local run=play(C.Ride.RenderDelay)
 local last,freeze,peak,lowest=0,0,0,99
 for i=0,fps*5 do
  local time=math.floor(i*20/fps)/20
  local p=run(dt,pos(time*32),path(time),1,true)
  local diff=p.Position.X-last
  if i>fps then
   peak=math.max(peak,diff)
   lowest=math.min(lowest,diff)
   if diff==0 then freeze+=1 end
  end
  last=p.Position.X
 end
 print("20Hz",freeze,lowest,peak)
 assert(freeze==0)
 for i=1,fps do assert(run(dt,pos(160),path(5),1,true).Position.X<=160) end
 assert(run(dt,pos(0),path(0),2,true).Position.X==0)
end

