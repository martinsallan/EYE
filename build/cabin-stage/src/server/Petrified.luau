local routes = require(script.Parent.StoneRoutes)
local V = Vector3.new
local function flat(v)
	return V(v.X, 0, v.Z)
end
local function face(p, d)
	return CFrame.lookAt(p, p + d)
end

return function(vehicle, config, body, interrupt, releaseFuel, inside)
	local actors, grabbed, requests = {}, {}, setmetatable({}, { __mode = "k" })
	local awake = false
	local api = {}
	local function state(a, mode, now, duration)
		a.mode, a.untilTime = mode, now + (duration or 0)
		a.part:SetAttribute("Started", now)
		a.part:SetAttribute("Mode", mode)
	end
	local function resetActor(a)
		a.part.CFrame = a.home
		a.part:SetAttribute("Resting", true)
		a.target, a.nextPlan, a.path, a.knock = nil, 0, nil, nil
		state(a, "Frozen", 0)
	end
	local sites = routes.sites()
	for _, site in sites do
		site.nav = routes.navigation(site)
		site.actors = {}
		for _, description in site.people do
			local part = Instance.new("Part")
			part.Name = "Petrificado"
			part.Size = V(1, 1, 1)
			part.Anchored = true
			part.CanTouch, part.CanQuery, part.CanCollide = false, false, false
			part.Transparency = 1
			part:SetAttribute("Pose", description[3])
			local a = { site = site, part = part, home = CFrame.lookAt(description[1], description[2]) }
			resetActor(a)
			part:AddTag("StoneResident")
			part.Parent = workspace
			table.insert(actors, a)
			table.insert(site.actors, a)
		end
	end

	function api.release(player)
		local a = grabbed[player]
		if not a then
			return
		end
		local now = workspace:GetServerTimeNow()
		grabbed[player] = nil
		player:SetAttribute("Struggle", nil)
		player:SetAttribute("GrabGrace", now + 3)
		if a.root.Parent then
			a.root.Anchored = false
			a.root.AssemblyLinearVelocity = V()
			a.root.AssemblyAngularVelocity = V()
			a.root.CFrame = CFrame.new(a.root.Position) * CFrame.Angles(0, select(2, a.root.CFrame:ToOrientation()), 0)
		end
		a.root, a.victim, a.path, a.target = nil, nil, nil, nil
		a.nextPlan = 0
		state(a, "Stunned", now, 2.4)
	end

	function api.reset()
		for p in grabbed do
			api.release(p)
		end
		for _, a in actors do
			resetActor(a)
		end
		table.clear(requests)
		awake = false
	end

	local function eligible(player, now)
		local root, h = body(player)
		if
			root
			and not h.Sit
			and not h.SeatPart
			and (not root.Anchored or root.Parent:GetAttribute("CabinStart"))
			and not player:GetAttribute("DownCause")
			and (player:GetAttribute("GraceEnd") or 0) <= now
			and (player:GetAttribute("GrabGrace") or 0) <= now
		then
			return root
		end
		return nil
	end

	function api.action(player, canAct)
		local now = workspace:GetServerTimeNow()
		if not awake or now >= (vehicle:GetAttribute("PhaseEnd") or math.huge) or now < (requests[player] or 0) then
			return
		end
		requests[player] = now + 0.14
		local held = grabbed[player]
		if held then
			local count = player:GetAttribute("Struggle") + 1
			if count >= config.EscapePresses then
				api.release(player)
			else
				player:SetAttribute("Struggle", count)
			end
			return
		end
		local root, h = body(player)
		if not canAct or not root or h.Sit or h.SeatPart then
			return
		end
		local best, range = nil, config.PushRange
		for _, a in actors do
			if a.mode == "Frozen" or a.mode == "Stunned" then
				continue
			end
			local pos = if a.root then a.root.Position else a.part.Position
			local gap = (pos - root.Position).Magnitude
			if gap <= (if a.victim then config.PushRange else range) and a.site.nav.clear(root.Position, pos) then
				if a.victim then
					api.release(a.victim)
					return
				end
				best, range = a, gap
			end
		end
		if best and now >= (player:GetAttribute("PushEnd") or 0) then
			player:SetAttribute("PushEnd", now + 3.5)
			local away = flat(best.part.Position - root.Position)
			best.knock = if away.Magnitude > 0.01 then away.Unit else -best.part.CFrame.LookVector
			best.target, best.nextPlan = nil, 0
			state(best, "Stunned", now, 2.4)
		end
	end

	local function move(a, goal, step)
		local p = a.part.Position
		local delta = flat(goal - p)
		if delta.Magnitude < 0.01 then
			return true
		end
		local dest = p + delta.Unit * math.min(step, delta.Magnitude)
		local nav = a.site.nav
		if not nav.clear(p, dest) or not nav.free(dest) then
			return false
		end
		for _, other in a.site.actors do
			if
				other ~= a
				and other.mode ~= "Frozen"
				and not a.victim
				and (dest - other.part.Position).Magnitude < 2.5
				and (dest - other.part.Position).Magnitude < (p - other.part.Position).Magnitude
			then
				return false
			end
		end
		a.part.CFrame = face(dest, if a.mode == "Stunned" then -delta.Unit else delta.Unit)
		return true
	end

	local function grab(a, player, root, now)
		local nav = a.site.nav
		local start = a.site.center + flat(root.Position - a.site.center)
		if not nav.free(start) or not nav.clear(root.Position, start) then
			return false
		end
		local path = nav.route(start, a.site.exits)
		if not path then
			return false
		end
		-- Se o agressor já está do lado da saída, ele recua puxando a vítima.
		a.leads = (path[1] - start):Dot(a.part.Position - start) > 0
		if a.leads then
			path = nav.route(a.part.Position, a.site.exits)
			if not path then
				return false
			end
		end
		a.trail = { if a.leads then a.part.Position else start }
		interrupt(player)
		releaseFuel(player, nil)
		grabbed[player] = a
		player:SetAttribute("Struggle", 0)
		root.Anchored = true
		a.victim, a.root, a.path = player, root, path
		a.knock = nil
		state(a, "Drag", now, 9)
		return true
	end

	-- O segundo corpo refaz o traçado do primeiro sem cortar as quinas.
	local function drag(a, now, dt)
		local root, player, nav = a.root, a.victim, a.site.nav
		if body(player) ~= root or now >= a.untilTime then
			api.release(player)
			return
		end
		local p = if a.leads then a.part.Position else root.Position
		local goal = a.path[1]
		local delta = goal - p
		if delta.Magnitude < 0.08 then
			table.remove(a.path, 1)
			if #a.path == 0 then
				if inside(root.Position) then
					a.leads = false
					a.trail = { root.Position }
					a.path = nav.route(root.Position, a.site.exits)
					if not a.path then
						api.release(player)
					end
				else
					api.release(player)
				end
			end
			return
		end
		local dest = p + delta.Unit * math.min(dt * 6, delta.Magnitude)
		if not nav.clear(p, dest) or not nav.free(dest) then
			a.path = nav.route(p, a.site.exits)
			if not a.path then
				api.release(player)
			end
			return
		end
		local follower = if a.leads then root.Position else a.part.Position
		if (dest - a.trail[#a.trail]).Magnitude > 0.18 then
			table.insert(a.trail, dest)
		end
		local length = (dest - a.trail[#a.trail]).Magnitude
		for i = 2, #a.trail do
			length += (a.trail[i] - a.trail[i - 1]).Magnitude
		end
		local tail = a.trail[1] - follower
		local budget = math.min(tail.Magnitude + length - 1.85, dt * 9)
		while budget > 0.001 and #a.trail > 0 do
			tail = a.trail[1] - follower
			local advance = math.min(tail.Magnitude, budget)
			if advance > 0 then
				local nextPoint = follower + tail.Unit * advance
				if not nav.clear(follower, nextPoint) or not nav.free(nextPoint) then
					api.release(player)
					return
				end
				follower = nextPoint
				budget -= advance
			end
			if advance >= tail.Magnitude then
				table.remove(a.trail, 1)
			end
		end
		local npc = if a.leads then dest else follower
		local victim = if a.leads then follower else dest
		local facing = flat(victim - npc)
		if facing.Magnitude > 0.01 then
			a.part.CFrame = face(npc, facing.Unit)
		end
		root.CFrame = face(victim, a.part.CFrame.LookVector) * CFrame.Angles(-0.19, 0, 0)
	end

	local function update(a, now, dt)
		local mode = a.mode
		if mode == "Frozen" then
			return
		end
		if mode == "Drag" then
			drag(a, now, dt)
			return
		end
		local nav, p = a.site.nav, a.part.Position
		if mode == "Stunned" and a.knock then
			local speed = math.max(0, a.untilTime - now - 2.1) * 60
			if speed > 0 then
				move(a, p + a.knock, dt * speed)
			else
				a.knock = nil
			end
		end
		if mode == "Windup" then
			if now < a.untilTime then
				return
			end
			state(a, "Rush", now, 0.44)
			mode = "Rush"
		end
		if mode == "Rush" then
			local root = a.target and eligible(a.target, now)
			local ok = move(a, p + a.part.CFrame.LookVector * 3, dt * 32)
			local position = a.part.Position
			if
				root
				and (root.Position - position).Magnitude <= 2.7
				and nav.clear(position, root.Position)
				and grab(a, a.target, root, now)
			then
				return
			end
			if not ok or now >= a.untilTime then
				state(a, "Miss", now, 1.55)
			end
			return
		end
		if now < a.untilTime then
			return
		end
		if mode ~= "Hunt" then
			a.part:SetAttribute("Resting", false)
			state(a, "Hunt", now)
			a.nextPlan = 0
		end
		if now >= a.nextPlan then
			a.nextPlan = now + 0.38
			a.target, a.path = nil, nil
			local distance = 55
			for _, player in game.Players:GetPlayers() do
				local root = eligible(player, now)
				if
					not root
					or math.abs(root.Position.Y - p.Y) > 3
					or flat(root.Position - a.site.center).Magnitude > 42
				then
					continue
				end
				local gap = (root.Position - p).Magnitude
				if gap >= distance then
					continue
				end
				local reserved = false
				for _, other in a.site.actors do
					if other ~= a and other.mode ~= "Frozen" and other.target == player then
						reserved = true
					end
				end
				if not reserved then
					a.target, distance = player, gap
				end
			end
			local root = a.target and body(a.target)
			if root then
				local goal = p + flat(root.Position - p)
				if distance <= 12 and nav.clear(p, goal) then
					if (goal - p).Magnitude > 0.01 then
						a.part.CFrame = CFrame.lookAt(p, goal)
					end
					state(a, "Windup", now, 1.05)
					return
				end
				if not nav.free(goal) then
					local candidates = {}
					for k = 0, 7 do
						local angle = k * math.pi / 4
						local near = goal + V(math.sin(angle), 0, math.cos(angle)) * 2
						if nav.free(near) and nav.clear(near, goal) then
							table.insert(candidates, near)
						end
					end
					a.path = if #candidates > 0 then nav.route(p, candidates) else nil
				else
					a.path = nav.route(p, { goal })
				end
			end
		end
		if a.path and a.path[1] then
			if (a.path[1] - p).Magnitude < 0.1 then
				table.remove(a.path, 1)
			else
				move(a, a.path[1], dt * 4.6)
			end
		end
	end

	function api.step(now, dt, open)
		if open ~= awake then
			awake = open
			if open then
				for _, site in sites do
					local pool = table.clone(site.actors)
					for _ = 1, math.min(site.limit, #pool, #game.Players:GetPlayers()) do
						local a = table.remove(pool, math.random(#pool))
						state(a, "Rise", now, 1.3)
					end
				end
			else
				for player in grabbed do
					api.release(player)
				end
				for _, a in actors do
					if a.mode ~= "Frozen" then
						a.target, a.knock = nil, nil
						state(a, "Frozen", now)
					end
				end
			end
		end
		if awake then
			for _, site in sites do
				site.nav.refresh()
			end
			for _, a in actors do
				update(a, now, math.min(dt, 0.06))
			end
		end
	end
	return api
end
