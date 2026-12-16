local V, C = Vector3.new, CFrame.new
local up = Vector3.yAxis
local function flat(v)
	return V(v.X, 0, v.Z)
end

-- Uma leitura da envoltória de cada abrigo. Os raios curtos atravessam
-- somente a faixa da parede. O mobiliário interno não define as janelas.
local function survey(interior, cast)
	local floor = interior.CFrame * C(0, -interior.Size.Y / 2, 0)
	local half = interior.Size / 2
	local site = { volume = interior, ports = {}, corners = {} }
	local function opening(center, out, side, width)
		local window = workspace:Raycast(center + up * 1.8 + out * 1.1, -out * 2.2, cast) ~= nil
		local at = center + up * (if window then 4.85 else 3.1)
		-- Projeta a largura do corpo em direção à fachada. Desloca o apoio
		-- lateralmente diante de colunas, barrancos ou outras construções.
		for _, shift in { 0, 4.6, -4.6, 9.2, -9.2, 13.8, -13.8 } do
			local base = center + side * shift
			local cf = CFrame.lookAlong(base + out * 22 + up * 11, -out)
			local h = workspace:Blockcast(cf, V(15.8, 18, 0.2), -out * 22, cast)
			local edge = if h then 21.9 - h.Distance else 0
			local distance = math.max(10.6, edge + 8.3)
			if distance > 16.8 or distance ^ 2 + shift ^ 2 > 19 ^ 2 then
				continue
			end
			local stand = base + out * distance
			local ground = workspace:Raycast(stand + up * 3, -up * 7, cast)
			if not ground or ground.Normal.Y < 0.72 then
				continue
			end
			local roof = workspace:Raycast(center + out * (edge - 0.45) + up * 18, -up * 12, cast)
			table.insert(site.ports, {
				at = at,
				out = out,
				stand = ground.Position,
				window = window,
				width = width,
				ledge = if roof then roof.Position + out * 3.4 + up * 1.9 else nil,
			})
			break
		end
	end
	for _, axis in { V(0, 0, -1), V(1, 0, 0), V(0, 0, 1), V(-1, 0, 0) } do
		local out = floor:VectorToWorldSpace(axis)
		local side = out:Cross(up)
		local center = floor * (axis * half)
		local span = if axis.X == 0 then half.X else half.Z
		local steps = math.ceil(span * 4)
		local stride = 2 * span / steps
		local start = nil
		for i = 0, steps do
			local x = i * stride - span
			local point = center + side * (x + 0.5 * stride) + up * 5
			if i < steps and not workspace:Raycast(point + out * 1.1, -out * 2.2, cast) then
				start = start or x
			elseif start then
				if x - start >= 3.5 then
					opening(center + side * ((start + x) * 0.5), out, side, x - start)
				end
				start = nil
			end
		end
	end
	for _, v in { V(-1, 0, -1), V(1, 0, -1), V(1, 0, 1), V(-1, 0, 1) } do
		table.insert(site.corners, floor * (v * (half + V(11, 0, 11))))
	end
	return site
end

return function(vehicle)
	local scene = vehicle.Parent
	local sites = {}
	local cast = RaycastParams.new()
	cast.RespectCanCollide = true
	cast.FilterDescendantsInstances = { vehicle }
	for _, volume in game:GetService("CollectionService"):GetTagged("EyeShelter") do
		if volume:IsA("BasePart") and volume:IsDescendantOf(scene) then
			table.insert(sites, survey(volume, cast))
		end
	end
	local scenery = RaycastParams.new()
	scenery.RespectCanCollide = true
	scenery.FilterDescendantsInstances = {vehicle}
	local nav = { cast = cast }
	function nav.refresh()
		local ignore = {}
		for _, p in game.Players:GetPlayers() do
			if p.Character then
				table.insert(ignore, p.Character)
			end
		end
		cast.FilterDescendantsInstances = ignore
		table.insert(ignore, vehicle)
		scenery.FilterDescendantsInstances = ignore
	end
	function nav.site(p)
		for _, site in sites do
			local v = site.volume
			local a = v.CFrame:PointToObjectSpace(p)
			if math.abs(a.X) <= v.Size.X / 2 and math.abs(a.Z) <= v.Size.Z / 2 and math.abs(a.Y) <= v.Size.Y / 2 then
				return site
			end
		end
		return nil
	end
	function nav.floor(p)
		local hit = workspace:Raycast(p + up * 3.2, -up * 8, cast)
		if hit and hit.Normal.Y > 0.72 then
			return hit.Position, hit.Normal
		end
		return nil, nil
	end
	function nav.clear(a, b, radius)
		return (a - b).Magnitude < 0.01 or not workspace:Spherecast(a, radius, b - a, cast)
	end
	-- Corredor do tronco e das juntas, com espaço inferior para degraus.
	-- Divide as sondagens longas para acompanhar o desnível da estrada.
	function nav.corridor(a, b)
		local d = flat(b - a)
		if d.Magnitude < 0.02 then
			return true
		end
		local dir = d.Unit
		local segments = math.ceil(d.Magnitude / 12)
		local step = d / segments
		local p = a
		for _ = 1, segments do
			local q = nav.floor(p + step)
			if not q or math.abs(q.Y - p.Y) > math.min(2.6, step.Magnitude * 0.48 + 0.5) then
				return false
			end
			local frame = CFrame.lookAlong(p + up * 11.45, dir)
			-- Na aproximação traseira, só as mãos avançam sobre a caçamba.
			-- Preserve a folga integral contra paredes e o restante do cenário.
			local size = V(15.8, 19, 0.5)
			local stepDir = (q - p).Unit
			local hit = workspace:Blockcast(frame, size, q - p + stepDir * 7.9, cast)
			if hit and hit.Instance:IsDescendantOf(vehicle) then
				local car = vehicle:GetPivot()
				if car:PointToObjectSpace(q).Z < 13.6 or dir:Dot(car.LookVector) < 0.9 then
					return false
				end
				hit = workspace:Blockcast(frame, size, q - p + stepDir * 7.9, scenery)
			end
			if hit then
				return false
			end
			p = q
		end
		return true
	end
	-- Escolhe a menor volta visível pelas quinas, inclusive pela face oposta.
	function nav.waypoint(a, b, site, hand)
		if nav.corridor(a, b) then
			return b
		end
		if site then
			local best, cost = nil, math.huge
			local edges = {}
			local function visible(from, to)
				local row = edges[from]
				if not row then
					row = {}
					edges[from] = row
				end
				if row[to] == nil then
					row[to] = nav.corridor(from, to)
				end
				return row[to]
			end
			for i, p in site.corners do
				if flat(p - a).Magnitude > 2 and nav.corridor(a, p) then
					for _, sign in { 1, -1 } do
						local sum = (a - p).Magnitude
						local last = p
						for k = 0, 3 do
							local q = site.corners[(i - 1 + sign * k) % 4 + 1]
							if k > 0 and not visible(last, q) then
								break
							end
							sum += (q - last).Magnitude
							if sum + (q - b).Magnitude < cost and visible(q, b) then
								best, cost = p, sum + (q - b).Magnitude
								break
							end
							last = q
						end
					end
				end
			end
			if best then
				return best
			end
		end
		local d = flat(b - a)
		if d.Magnitude < 0.1 then
			return a
		end
		for _, angle in { 35, -35, 65, -65, 94, -94, 130, -130, 180 } do
			local p = a + CFrame.Angles(0, math.rad(angle * hand), 0):VectorToWorldSpace(d.Unit) * 14
			if nav.corridor(a, p) then
				return p
			end
		end
		return a
	end
	-- Ponto de partida atrás do grupo, no traçado já existente.
	local road = scene.Route.Waypoints:GetChildren()
	table.sort(road, function(a, b)
		return a.Name < b.Name
	end)
	function nav.roadStep(pos, at)
		local best, cost = nil, math.huge
		for _, p in road do
			local d = flat(p.Position - pos).Magnitude
			local score = math.abs(d - 27) * 2 + (p.Position - at).Magnitude
			if score < cost then
				best, cost = p.Position, score
			end
		end
		return if best then nav.waypoint(pos, best, nil, 1) else nil
	end
	function nav.origin(at, car, gap)
		if car then
			local forward = flat(car.LookVector).Unit
			for _, extra in { 0, 4, -4, 10 } do
				local spot = at - forward * (gap + extra)
				local base = nav.floor(spot)
				if
					base
					and nav.corridor(base - forward * 10, base + forward * 6)
					and nav.corridor(base, at - forward * 15)
				then
					return base
				end
			end
		end
		-- Ordenar por custo antes da física evita sondar cada segmento da viagem.
		local choices = {}
		for i, p in road do
			local distance = (p.Position - at).Magnitude
			if distance <= (if car then gap - 8 else 96) then
				continue
			end
			local tangent = road[math.min(#road, i + 1)].Position - road[math.max(1, i - 1)].Position
			local heading = if car then car.LookVector else tangent
			local score = math.abs(distance - (if car then gap else 126))
				+ (if heading:Dot(p.Position - at) > 0 then 65 else 0)
			if car then
				tangent = at - p.Position
			end
			table.insert(choices, { p = p.Position, dir = flat(tangent), score = score })
		end
		table.sort(choices, function(a, b)
			return a.score < b.score
		end)
		for _, choice in choices do
			if choice.dir.Magnitude < 0.01 then
				continue
			end
			local floor = nav.floor(choice.p)
			local forward = choice.dir.Unit
			if floor and nav.corridor(floor - forward * 9, floor + forward * 6) then
				return floor
			end
		end
		return nil
	end
	return nav
end
