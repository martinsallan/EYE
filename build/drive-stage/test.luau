local c=require("./Config")
local D=require("./src/server/DriveDynamics")
local tune=c.Ride
local flat={0,0,0,0}
for _,fps in {30,60,120} do
	local dt=1/fps
	local s=D.new()
	local dist, time=0,0
	while dist<2014 do
		dist+=D.drive(s,c,dt,1,0,0,0)
		time+=dt
	end
	assert(s.speed==32)
	local coast=table.clone(s)
	local stop=0
	for i=1,fps do
		stop+=D.drive(s,c,dt,-1,0,0,0)
		D.drive(coast,c,dt,0,0,0,0)
	end
	assert(math.abs(s.speed)<0.001 and math.abs(stop-16)<0.001 and coast.speed>17)
	local yaw=0
	for i=1,2*fps do
		local _,y=D.drive(s,c,dt,-1,1,0,0)
		yaw+=y
	end
	assert(s.speed==-10 and yaw<0)
	local function steer(seconds,loose,grip)
		local a=D.new()
		a.speed=32*(1-grip)
		local turn,peak=0,0
		local escape
		for i=1,fps do
			local _,y=D.drive(a,c,dt,1,if i<=fps*seconds then 1 else 0,loose,grip)
			turn+=y
			if math.sin(turn)*c.Chase.Follow>c.Chase.Slip and not escape then escape=i*dt end
			peak=math.max(peak,a.steer)
		end
		return math.deg(turn),peak,escape
	end
	local tap,peak=steer(1/15,0,0)
	local full,_,escape=steer(1,0,0.38)
	assert(escape and escape<0.85 and steer(1,1,0)<steer(1,0,0))
	local function ride(g,load,lateral)
		return D.suspend(s,tune,dt,g,1,3.557,5.834,load,lateral,0)
	end
	for wheel=1,4 do
		s=D.new()
		local g=table.clone(flat)
		g[wheel]=0.3
		ride(g,0,0)
		assert(s.travel[wheel]>.20)
		for i=1,fps do ride(g,0,0) end
		assert(math.abs(s.travel[wheel]-.075)<.001)
		g[wheel]=-.30
		ride(g,0,0)
		assert(s.travel[wheel]<-.22)
		for i=1,fps do
			ride(flat,0,0)
			for _,t in s.travel do assert(t>=-tune.Extension and t<=tune.Compression) end
		end
		assert(s.travel[wheel]==0)
	end
	local pitch,bank
	for i=1,fps do _,pitch=ride(flat,-1,0) end
	assert(pitch<0 and s.travel[1]>0)
	for i=1,fps do _,_,bank=ride(flat,0,43) end
	assert(bank>0 and s.travel[1]>0)
	print(fps,time,coast.speed,stop,math.deg(yaw),tap,peak,full,escape,math.deg(pitch),math.deg(bank))
end
