-- Marcos da v03 no espaço do GLB, em studs. Cada matriz leva um ponto
-- da malha em repouso para a pose, independente dos eixos locais do importador.
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local Rig = {}
local spine = V(0, 14.5, 1)
local neck = V(0, 15, -1.4)
local face = V(-0.14, 17.39, -2.53)
Rig.limbs = {}
for i, name in { "FR", "FL", "BL", "BR" } do
	local s = if i == 1 or i == 4 then 1 else -1
	local front = i <= 2
	local a = if front then V(1.8 * s, 14.74, -0.96) else V(0.94 * s, 14.74, 4.49)
	local b = if front then V(4.4 * s, 16.42, -2.54) else V(4.6 * s, 16.78, 6.36)
	local c = if front then V(6.85 * s, 12, -6.2) else V(5.56 * s, 13, 10.73)
	local d = if front then V(6.08 * s, 1.04, if s > 0 then -9.55 else -8.62) else V(4.64 * s, 1.05, 12.42)
	Rig.limbs[i] =
		{ name = name, s = s, a = a, b = b, c = c, d = d, upper = (c - b).Magnitude, lower = (d - c).Magnitude }
end

local function pivot(p, r)
	return C(p) * r * C(-p)
end
local function segment(a, b, p, q, frame)
	local rotation = CFrame.fromRotationBetweenVectors(frame:VectorToWorldSpace((b - a).Unit), (q - p).Unit)
	return C(p) * rotation * frame.Rotation * C(-a)
end

-- IK de dois segmentos. O polo segue o cotovelo original e abre para
-- fora ao agachar. Limitar a distância evita esticar a pedra.
function Rig.solve(base, look, bend, roll, feet, only)
	local chest = base * pivot(spine, R(bend, 0, roll))
	local localAim = chest:PointToObjectSpace(look) - face
	local yaw = math.clamp(math.atan2(-localAim.X, -localAim.Z), -1.16, 1.16)
	local pitch = math.clamp(
		math.atan2(localAim.Y, math.max(1, Vector2.new(localAim.X, localAim.Z).Magnitude)) - 0.13,
		-1.1,
		0.82
	)
	local throat = chest * pivot(neck, R(pitch * 0.34, yaw * 0.38, -roll * 0.5))
	local pose = {
		Pelvis = base,
		Chest = chest,
		Neck = throat,
		Face = throat * pivot(face, R(pitch * 0.66, yaw * 0.62, -roll * 0.55)),
	}
	local joints = {}
	for i, l in Rig.limbs do
		if only and i ~= only then
			continue
		end
		local parent = if i <= 2 then chest else base
		local goal = feet[i]
		local reach = math.clamp(((parent * l.b - goal.Position).Magnitude - l.upper - l.lower + 1.6) / 3, 0, 1)
		local shoulder = parent * pivot(l.a, R(0, 0, -l.s * reach * 0.55))
		local start = shoulder * l.b
		local delta = goal.Position - start
		local dir = if delta.Magnitude > 0.01 then delta.Unit else -Vector3.yAxis
		local length = math.clamp(delta.Magnitude, l.lower - l.upper + 0.04, l.lower + l.upper - 0.025)
		local along = (l.upper ^ 2 - l.lower ^ 2 + length ^ 2) / (2 * length)
		local pole = shoulder:VectorToWorldSpace(l.c - l.b)
		local side = pole - dir * pole:Dot(dir)
		local lateral = parent.RightVector * l.s
		side += (lateral - dir * lateral:Dot(dir)) * math.clamp((16 - length) * 0.47, 0, 4)
		if side.Magnitude < 0.01 then
			side = dir:Cross(parent.LookVector)
		end
		local elbow = start + dir * along + side.Unit * math.sqrt(math.max(0, l.upper ^ 2 - along ^ 2))
		local endPoint = start + dir * length
		local n = l.name
		pose[n .. "0"] = shoulder
		pose[n .. "1"] = segment(l.b, l.c, start, elbow, shoulder)
		pose[n .. "2"] = segment(l.c, l.d, elbow, endPoint, shoulder)
		pose[n .. "3"] = C(endPoint) * goal.Rotation * C(-l.d)
		joints[i] = { start, elbow, endPoint, endPoint + goal:VectorToWorldSpace(V(0, -0.66, -2.65)) }
	end
	return pose, joints
end
return Rig
