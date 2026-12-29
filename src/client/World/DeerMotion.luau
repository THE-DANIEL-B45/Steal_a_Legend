--!strict
-- As poses do Cervo Celestial nas cenas (DeerBody). No céu, o galope da artista; no chão, os movimentos que ela não fez:
-- o passo, abaixar a cabeça e se curvar para comer. No chão, os cascos ficam onde pisam, e as pernas dobram para alcançá-los.
-- Tudo na unidade do Blender, como em CreatureRig. Ângulos em torno de X: positivo é para a frente e para cima.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

type Leg = {
	names: { string }, -- perna, canela e casco
	hip: Vector3, -- em relação ao corpo
	thigh: Vector3,
	shin: Vector3,
	foot: Vector3, -- onde a junta do casco fica, com ele parado
	bend: number, -- 1 = o joelho dobra para a frente
	offset: number, -- quando pisa, em partes do ciclo do passo
}
export type Motion = {
	idle: number, -- segundos da animação parada
	gallop: number, -- segundos do galope
	walk: number, -- ciclos do passo
	walking: number, -- 0 = parado, 1 = andando
	galloping: number, -- 0 a 1
	reach: number, -- metade do passo
	head: number, -- graus; negativo abaixa
	headYaw: number, -- graus; positivo olha para a esquerda dele
}

local GROUNDED = 0.62 -- parte do ciclo com o casco no chão
local LIFT = 0.16 -- altura do casco no ar
local STRETCH = 0.995 -- a perna nunca estica até o fim
local BOW_FROM, BOW_TO = 45, 90 -- graus da cabeça em que o corpo começa e acaba de se curvar
local BOW_DEGREES = 26
local NECK_SHARE, NECK_SHARE_BOWED = 0.75, 0.98 -- quanto do movimento é do pescoço; o resto é da cabeça
local HANG = 0.85 -- quanto o que está pendurado na cabeça continua na vertical
local STILL = { "Neck", "Head" } -- a parada da artista os vira para os lados, e a cena precisa deles
local HANGING = { "BraidLeft", "BraidRight", "PendantLeft", "PendantRight", "BirdLeft", "BirdRight" }

local DeerMotion = {}

local legs: { Leg } = {}

local function angleOf(v: Vector3): number
	return math.atan2(v.Z, v.Y)
end

local function getLegs(rest: CreatureRig.Pose): { Leg }
	if #legs == 0 then
		for name, offset in { RearLeft = 0, FrontLeft = 0.25, RearRight = 0.5, FrontRight = 0.75 } do
			local names = { "Leg" .. name, "Shin" .. name, "Hoof" .. name }
			local hip, thigh, shin = rest[names[1]].Position, rest[names[2]].Position, rest[names[3]].Position
			table.insert(legs, {
				names = names,
				hip = hip,
				thigh = thigh,
				shin = shin,
				foot = rest.Body.Position + hip + thigh + shin,
				bend = if string.find(name, "Front") then 1 else -1,
				offset = offset,
			})
		end
	end
	return legs
end

-- Quanto o casco está longe do lugar de repouso, neste ponto do ciclo.
local function getStep(cycle: number, reach: number): Vector3
	if cycle < GROUNDED then
		return Vector3.new(0, 0, reach * (2 * cycle / GROUNDED - 1))
	end
	local air = (cycle - GROUNDED) / (1 - GROUNDED)
	return Vector3.new(0, LIFT * math.sin(air * math.pi), reach * math.cos(air * math.pi))
end

-- Dobra a perna para o casco chegar em `foot`, sem o inclinar.
local function placeLeg(pose: CreatureRig.Pose, leg: Leg, foot: Vector3, bodyPitch: number)
	local target = pose.Body:PointToObjectSpace(foot) - leg.hip
	target = Vector3.new(0, target.Y, target.Z)
	local a, b = Vector2.new(leg.thigh.Y, leg.thigh.Z).Magnitude, Vector2.new(leg.shin.Y, leg.shin.Z).Magnitude
	local distance = math.clamp(target.Magnitude, math.abs(a - b) + 0.01, (a + b) * STRETCH)
	local open = math.acos(math.clamp((a * a + distance * distance - b * b) / (2 * a * distance), -1, 1))
	local direction = angleOf(target)
	local thighAngle = direction + leg.bend * open
	local knee = Vector3.new(0, math.cos(thighAngle), math.sin(thighAngle)) * a
	local ankle = Vector3.new(0, math.cos(direction), math.sin(direction)) * distance
	local hipTurn = thighAngle - angleOf(leg.thigh)
	local shinTurn = angleOf(ankle - knee) - angleOf(leg.shin) - hipTurn
	pose[leg.names[1]] = CFrame.new(leg.hip) * CFrame.Angles(hipTurn, 0, 0)
	pose[leg.names[2]] = CFrame.new(leg.thigh) * CFrame.Angles(shinTurn, 0, 0)
	pose[leg.names[3]] = CFrame.new(leg.shin) * CFrame.Angles(-hipTurn - shinTurn - bodyPitch, 0, 0)
end

-- Quanto o chão anda, na unidade do Blender, em um ciclo do passo.
function DeerMotion.getCycleLength(reach: number): number
	return 2 * reach / GROUNDED
end

function DeerMotion.getPose(rig: CreatureRig.Rig, motion: Motion): CreatureRig.Pose
	local rest = CreatureRig.pose(rig, "idle", 0)
	local pose = CreatureRig.pose(rig, "idle", motion.idle)
	for _, name in STILL do
		pose[name] = rest[name]
	end

	local lowered = -motion.head
	local bowed = math.clamp((lowered - BOW_FROM) / (BOW_TO - BOW_FROM), 0, 1)
	bowed = bowed * bowed * (3 - 2 * bowed) * (1 - motion.galloping)
	local pitch = -math.rad(BOW_DEGREES) * bowed
	local reach = motion.reach * motion.walking
	-- Com as pernas abertas, o corpo desce um pouco.
	local drop = reach * reach * 0.5 + reach * 0.09
	local all = getLegs(rest)
	-- O corpo se curva em torno do quadril de trás.
	local hinge = Vector3.zero
	for _, leg in all do
		if leg.bend < 0 then
			hinge = Vector3.new(0, leg.hip.Y, leg.hip.Z)
		end
	end
	pose.Body = CFrame.new(pose.Body.Position + hinge - Vector3.yAxis * drop) * CFrame.Angles(pitch, 0, 0) * CFrame.new(-hinge)
	for _, leg in all do
		placeLeg(pose, leg, leg.foot + getStep((motion.walk + leg.offset) % 1, reach) * Vector3.new(1, motion.walking, 1), pitch)
	end
	if motion.galloping > 0.001 then
		pose = CreatureRig.blend(pose, CreatureRig.pose(rig, "move", motion.gallop), motion.galloping)
	end

	local share = NECK_SHARE + (NECK_SHARE_BOWED - NECK_SHARE) * bowed
	local neck = math.rad(motion.head * share)
	local head = math.rad(motion.head) - neck - pitch
	local yaw = math.rad(motion.headYaw) / 2
	pose.Neck *= CFrame.Angles(neck, yaw, 0)
	pose.Head *= CFrame.Angles(head, yaw, 0)
	local upright = CFrame.Angles(-math.rad(motion.head) * HANG, 0, 0)
	for _, name in HANGING do
		pose[name] *= upright
	end
	return pose
end

return DeerMotion
