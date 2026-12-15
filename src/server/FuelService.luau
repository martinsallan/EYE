local points = require(game.ReplicatedStorage.TheEyeShared.FuelPoints)
local now = function()
	return workspace:GetServerTimeNow()
end

return function(scene, vehicle, filler, config, canAct, tank, addFuel)
	local cfg = config.FuelSystem
	local network, cans, defaults, sources = require(script.Parent.FuelScene)(scene, vehicle, filler, cfg)
	local place = require(script.Parent.CanPlacement)(vehicle, cfg.Scale, cans)
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Action"
	remote.Parent = network
	local carrying, actions, nextRequest, recovery = {}, {}, {}, {}
	local api = {}

	local function amount(can, value)
		can:SetAttribute("Amount", value)
		can:SetAttribute("Level", if value == 0 then "Empty" elseif value == cfg.Capacity then "Full" else "Partial")
		local owner = can:GetAttribute("Owner")
		local player = owner and game.Players:GetPlayerByUserId(owner)
		if player then
			player:SetAttribute("CanAmount", value)
		end
	end

	local function stop(player, message)
		local action = actions[player]
		if not action then
			return
		end
		actions[player] = nil
		action.point:SetAttribute("Busy", nil)
		action.point:SetAttribute("Started", nil)
		player:SetAttribute("FuelAction", nil)
		if message then
			remote:FireClient(player, message)
		end
	end

	local function detach(player, item)
		stop(player)
		carrying[player] = nil
		item:SetAttribute("Owner", nil)
		player:SetAttribute("CarryingFuel", false)
		player:SetAttribute("CanAmount", nil)
	end

	local function take(player, item, root)
		item:SetAttribute("Ground", nil)
		item:SetAttribute("Slot", nil)
		item:SetAttribute("Owner", player.UserId)
		carrying[player] = { item = item, root = root, last = root.CFrame }
		player:SetAttribute("CanAmount", item:GetAttribute("Amount"))
		player:SetAttribute("CarryingFuel", true)
	end

	local function ground(item, pose)
		item:SetAttribute("Ground", pose)
		recovery[item] = nil
	end

	function api.release(player, manual)
		stop(player)
		local held = carrying[player]
		if not held then
			return
		end
		local root = held.root
		local frame = if root.Parent then root.CFrame else held.last
		local pose = place(frame, root.Parent, false, not manual)
		if manual and not pose then
			remote:FireClient(player, "Sem espaço no chão")
			return
		end
		detach(player, held.item)
		if pose then
			ground(held.item, pose)
		else
			-- Sem chão (queda no vazio) ou corpo encurralado. Repetir junto ao último apoio.
			recovery[held.item] = held.last
		end
	end

	function api.leave(player)
		api.release(player)
		nextRequest[player] = nil
	end

	function api.interrupt(player)
		stop(player, "Interrompido")
	end

	function api.moved()
		for player, action in actions do
			if action.point:GetAttribute("Mount") then
				api.interrupt(player)
			end
		end
	end

	function api.cancel()
		for player in actions do
			stop(player)
		end
	end

	function api.reset()
		api.cancel()
		for player, held in carrying do
			detach(player, held.item)
		end
		table.clear(recovery)
		table.clear(nextRequest)
		for _, point in network:GetChildren() do
			point:SetAttribute("Stored", nil)
			if sources[point] then
				point:SetAttribute("Amount", sources[point].Reserve)
				point:SetAttribute("Online", point:GetAttribute("Kind") == "Wreck")
			end
		end
		for _, item in cans do
			item:SetAttribute("Ground", nil)
			item:SetAttribute("Slot", nil)
		end
		for _, item in cans do
			local data = defaults[item]
			amount(item, data.amount)
			local pose = place(data.origin, nil, true, true)
			if pose then
				ground(item, pose)
			else
				recovery[item] = data.origin
			end
		end
	end

	local function actor(player)
		if vehicle:GetAttribute("MatchState") ~= "Active" or not canAct(player) then
			return
		end
		local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid and not humanoid.Sit and not humanoid.SeatPart then
			return humanoid.RootPart
		end
		return nil
	end
	local function valid(root, point)
		return (not point:GetAttribute("Mount") or vehicle:GetAttribute("Motion") == "Stopped")
			and points.reachable(root, point, vehicle, cfg.Reach)
	end
	local function available(point, item)
		local kind = point:GetAttribute("Kind")
		if kind == "Switch" then
			return not network[point:GetAttribute("Link")]:GetAttribute("Online")
		end
		if not item then
			return false
		end
		if kind == "Tank" then
			return item:GetAttribute("Amount") > 0 and tank() < config.TankCapacity
		end
		return sources[point]
			and point:GetAttribute("Online")
			and point:GetAttribute("Amount") > 0
			and item:GetAttribute("Amount") < cfg.Capacity
	end

	remote.OnServerEvent:Connect(function(player, command, point)
		local t = now()
		local action = actions[player]
		if command == "End" then
			if action then
				stop(player, "Interrompido")
			end
			return
		elseif command == "Hold" then
			if action and point == action.point and t - action.pulse >= 0.1 then
				action.pulse = t
			end
			return
		end
		if t < (nextRequest[player] or 0) then
			return
		end
		nextRequest[player] = t + 0.14
		local root = actor(player)
		if not root then
			return
		end
		if command == "Drop" then
			api.release(player, true)
			return
		end
		if
			action
			or command ~= "Begin"
			or typeof(point) ~= "Instance"
			or point.Parent ~= network
			or not point:IsA("Folder")
			or not valid(root, point)
		then
			return
		end
		local kind = point:GetAttribute("Kind")
		local held = carrying[player]
		local item = held and held.item
		if kind == "Can" then
			if not item and point:GetAttribute("Ground") then
				take(player, point, root)
			end
		elseif kind == "Rack" then
			local id = point:GetAttribute("Stored")
			if not id and item then
				detach(player, item)
				item:SetAttribute("Slot", point.Name)
				point:SetAttribute("Stored", item.Name)
			elseif id and not item then
				point:SetAttribute("Stored", nil)
				take(player, network[id], root)
			else
				remote:FireClient(player, "Confira o encaixe")
			end
		elseif point:GetAttribute("Busy") then
			remote:FireClient(player, "Em uso")
		elseif available(point, item) then
			local start = if kind == "Switch" then t else t + cfg.SetupSeconds
			actions[player] = { point = point, root = root, item = item, pulse = t, last = start, start = start }
			point:SetAttribute("Started", t)
			point:SetAttribute("Busy", player.UserId)
			player:SetAttribute("FuelAction", point.Name)
		end
	end)

	-- Seção sem yield. A mesma parcela sai da origem e entra no destino.
	local function advance(player, action, t)
		local point, item = action.point, action.item
		local root = actor(player)
		if
			root ~= action.root
			or t - action.pulse > 0.85
			or not valid(root, point)
			or (item and item:GetAttribute("Owner") ~= player.UserId)
			or not available(point, item)
		then
			stop(player, "Interrompido")
			return
		end
		if point:GetAttribute("Kind") == "Switch" then
			if t - action.start >= cfg.PrimeSeconds then
				network[point:GetAttribute("Link")]:SetAttribute("Online", true)
				stop(player, "Bomba ligada")
			end
			return
		end
		if t <= action.last then
			return
		end
		local dt = math.min(0.2, t - action.last)
		action.last = t
		local current = item:GetAttribute("Amount")
		local source = sources[point]
		if source then
			local left = point:GetAttribute("Amount")
			local delta = math.min(left, cfg.Capacity - current, source.Rate * dt)
			point:SetAttribute("Amount", left - delta)
			amount(item, current + delta)
			if delta == left or delta == cfg.Capacity - current then
				stop(player, if delta == left then "Fonte esgotada" else "Galão cheio")
			end
		else
			local room = config.TankCapacity - tank()
			local delta = math.min(current, room, cfg.PourRate * dt)
			addFuel(delta)
			amount(item, current - delta)
			if delta == room or delta == current then
				stop(player, if delta == room then "Tanque cheio" else "Galão vazio")
			end
		end
	end

	local nextTick, nextSafety = 0, 0
	function api.step(t)
		if t < nextTick then
			return
		end
		nextTick = t + 0.09
		for player, action in actions do
			advance(player, action, t)
		end
		if t < nextSafety then
			return
		end
		nextSafety = t + 0.6
		for _, held in carrying do
			local root = held.root
			if root.Parent and math.abs(root.AssemblyLinearVelocity.Y) < 2 then
				local cast = RaycastParams.new()
				cast.FilterDescendantsInstances = { root.Parent }
				cast.RespectCanCollide = true
				if workspace:Raycast(root.Position, -Vector3.yAxis * 4, cast) then
					held.last = root.CFrame
				end
			end
		end
		for item, frame in recovery do
			local pose = place(frame, nil, true, true)
			if pose then
				ground(item, pose)
			end
		end
	end
	api.reset()
	network.Parent = vehicle
	return api
end
