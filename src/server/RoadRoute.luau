return function(route, origin)
	local waypoints = route.Waypoints:GetChildren()
	table.sort(waypoints, function(a, b)
		return a.Name < b.Name
	end)
	assert(#waypoints >= 1, "A estrada precisa de pontos ordenados.")
	table.insert(waypoints, route.Arrival)

	local distances = { 0 }
	for index = 2, #waypoints do
		local span = (waypoints[index].Position - waypoints[index - 1].Position).Magnitude
		assert(span > 0, "Pontos consecutivos da estrada precisam ter posições distintas.")
		distances[index] = distances[index - 1] + span
	end
	local length = distances[#distances]

	local function positionAt(distance)
		distance = math.clamp(distance, 0, length)
		local low, high = 2, #distances
		while low < high do
			local middle = math.floor((low + high) / 2)
			if distances[middle] < distance then
				low = middle + 1
			else
				high = middle
			end
		end
		local start = distances[low - 1]
		return waypoints[low - 1].Position:Lerp(waypoints[low].Position, (distance - start) / (distances[low] - start))
	end

	local function frameAt(distance)
		local position = positionAt(distance)
		local tangent = positionAt(distance + 8) - positionAt(distance - 8)
		return CFrame.lookAlong(position, tangent)
	end

	local vehicleOffset = frameAt(0):ToObjectSpace(origin)
	return length, function(distance)
		return frameAt(distance) * vehicleOffset
	end
end
