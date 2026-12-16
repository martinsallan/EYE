-- Grafo de visibilidade em um piso. Cada aresta inclui a largura do corpo.
local V = Vector3.new
local up = Vector3.yAxis
local function station()
	local interior = workspace.TheEyeChapter01.ViaductAscent.ArrivalStation.Interior
	local frame = interior.CFrame * CFrame.new(0, 3 - interior.Size.Y / 2, 0)
	local function point(x, z)
		return frame * V(x, 0, z)
	end
	return {
		center = frame.Position,
		exits = { point(0, -18), point(22, -4) },
		nodes = {
			point(0, -15),
			point(0, -8),
			point(0, -3),
			point(-6, -13),
			point(-6, -18),
			point(-12.8, -4),
			point(-12.8, 6),
			point(-5, 6),
			point(4.8, 6),
			point(4.8, -4),
			point(13.5, 6),
			point(13.5, -4),
			point(18, -4),
			point(19, -13),
			point(10, -14),
			point(10, -19),
		},
		people = {
			{ point(-7, -15.4), point(-10, -15.4), "Standing" }, -- bomba
			{ point(-4, 5.5), point(-4, 2), "Standing" }, -- caixa
			{ point(9.6, 6.25), point(9.6, 1.5), "Seated" }, -- recua do banco ao levantar
			{ point(-11, 7), point(-11, 10), "Crouching" }, -- estoque
			{ point(-10, -18.8), point(-10, -15), "Kneeling" }, -- base da bomba
			{ point(4, 7), point(4, 10), "Kneeling" },
		},
		limit = 2,
	}
end

local function navigation(site)
	local cast = RaycastParams.new()
	local box = OverlapParams.new()
	cast.RespectCanCollide = true
	box.RespectCanCollide = true
	local size = V(2.35, 4.45, 2.35)
	-- As caixas das uniões do terreno invadem a loja. Conferir a forma física.
	local probe = Instance.new("Part")
	probe.Name = "StoneClearance"
	probe.Size = size
	probe.Anchored = true
	probe.Transparency = 1
	probe.CanTouch, probe.CanQuery, probe.CanCollide = false, false, false
	probe.Parent = workspace
	local function refresh()
		local ignore = {}
		for _, p in game.Players:GetPlayers() do
			if p.Character then
				table.insert(ignore, p.Character)
			end
		end
		cast.FilterDescendantsInstances = ignore
		box.FilterDescendantsInstances = ignore
	end
	local function clear(a, b)
		local d = b - a
		return d.Magnitude < 0.001 or not workspace:Blockcast(CFrame.new(a - up * 0.45), size, d, cast)
	end
	local function free(a)
		probe.CFrame = CFrame.new(a - up * 0.45)
		return #workspace:GetPartsInPart(probe, box) == 0 and workspace:Raycast(a, -up * 3.65, cast) ~= nil
	end
	-- Dijkstra até qualquer saída ou até o alvo. Reavalia inclusive o carro.
	local function route(start, goals)
		local dist = { [start] = 0 }
		local previous, done = {}, {}
		local nodes = table.clone(site.nodes)
		for _, goal in goals do
			table.insert(nodes, goal)
		end
		while true do
			local best, cost = nil, math.huge
			for node, value in dist do
				if not done[node] and value < cost then
					best, cost = node, value
				end
			end
			if not best then
				return nil
			end
			if table.find(goals, best) then
				local path = { best }
				while previous[best] and previous[best] ~= start do
					best = previous[best]
					table.insert(path, 1, best)
				end
				return path
			end
			done[best] = true
			for _, node in nodes do
				local total = cost + (best - node).Magnitude
				if not done[node] and total < (dist[node] or math.huge) and clear(best, node) and free(node) then
					previous[node], dist[node] = best, total
				end
			end
		end
	end
	return { refresh = refresh, clear = clear, free = free, route = route }
end
return {
	sites = function()
		return { station() }
	end,
	navigation = navigation,
}
