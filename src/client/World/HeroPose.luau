--!strict
-- Pose de herói (um joelho e um punho no chão), a queda e a volta à posição normal, só na tela do jogador local.
-- Gira as juntas depois da animação do Roblox. O personagem não sai do lugar: quem sobe e desce é o corpo
-- desenhado, a partir da junta do quadril. Um avatar R6 cai em pé, porque não tem joelhos nem cotovelos.
local RunService = game:GetService("RunService")

type Joint = { object: any, from: string, to: string, c0: CFrame, c1: CFrame }
type Pose = { [string]: CFrame } -- pela peça que a junta move

export type Hero = {
	offset: Vector3, -- do corpo até o lugar da pose, nos eixos da raiz; some de vista quando é muito longe
	land: number, -- 0 = caindo, 1 = pose no chão
	weight: number, -- 0 = animação normal, 1 = pose
	getCenter: () -> Vector3,
	stop: () -> (),
}

local ROOT = "HumanoidRootPart"
local HAND = "RightHand"
local KNEE = { "RightLowerLeg", "RightFoot" } -- a perna ajoelhada, que marca o chão da pose
local PELVIS = -22 -- graus; negativo inclina para a frente
local LEAN = { -5, -80 } -- da cintura: a conta acha a que encosta o punho no chão
local THIGH = { 110, 35 } -- da perna da frente: a que encosta o pé no chão

local HeroPose = {}

local function turn(x: number, y: number?, z: number?): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end

-- Em ordem, da raiz para as pontas.
local function getJoints(character: Model): { Joint }
	local all: { Joint } = {}
	for _, object: any in character:GetDescendants() do
		local a, b, c0, c1
		if object:IsA("AnimationConstraint") and object.Attachment0 and object.Attachment1 then
			a, b = object.Attachment0.Parent, object.Attachment1.Parent
			c0, c1 = object.Attachment0.CFrame, object.Attachment1.CFrame
		elseif object:IsA("Motor6D") then
			a, b, c0, c1 = object.Part0, object.Part1, object.C0, object.C1
		end
		if a and b and a.Parent == character and b.Parent == character then
			table.insert(all, { object = object, from = a.Name, to = b.Name, c0 = c0, c1 = c1 })
		end
	end
	local sorted: { Joint } = {}
	local reached = { [ROOT] = true }
	local found = true
	while found do
		found = false
		for _, joint in all do
			if reached[joint.from] and not reached[joint.to] then
				reached[joint.to] = true
				found = true
				table.insert(sorted, joint)
			end
		end
	end
	return sorted
end

-- Onde cada peça fica, em relação à raiz.
local function place(joints: { Joint }, pose: Pose): Pose
	local result: Pose = { [ROOT] = CFrame.identity }
	for _, joint in joints do
		result[joint.to] = result[joint.from] * joint.c0 * (pose[joint.to] or CFrame.identity) * joint.c1:Inverse()
	end
	return result
end

local function lowest(character: Model, placed: Pose, names: { string }): number
	local y = math.huge
	for _, name in names do
		local part = character:FindFirstChild(name)
		local cframe = placed[name]
		if part and part:IsA("BasePart") and cframe then
			local half = part.Size / 2
			local reach = math.abs(cframe.RightVector.Y) * half.X
				+ math.abs(cframe.UpVector.Y) * half.Y
				+ math.abs(cframe.LookVector.Y) * half.Z
			y = math.min(y, cframe.Position.Y - reach)
		end
	end
	return y
end

local function kneel(lean: number, thigh: number): Pose
	local back = -(PELVIS + lean) -- desfaz a inclinação do tronco
	return {
		LowerTorso = turn(PELVIS),
		UpperTorso = turn(lean, 14, -10),
		Head = turn(back + 22, -10, 6),
		-- Punho direito no chão.
		RightUpperArm = turn(back + 6, 0, 12),
		RightLowerArm = turn(6),
		RightHand = turn(0),
		-- Braço esquerdo aberto para trás.
		LeftUpperArm = turn(back - 100, 0, -52),
		LeftLowerArm = turn(24),
		LeftHand = turn(-10),
		-- Perna esquerda na frente, com o pé inteiro no chão.
		LeftUpperLeg = turn(thigh - PELVIS, 0, -14),
		LeftLowerLeg = turn(-thigh - 4),
		LeftFoot = turn(4),
		-- Joelho direito no chão.
		RightUpperLeg = turn(-6 - PELVIS, 0, 16),
		RightLowerLeg = turn(-68),
		RightFoot = turn(-70),
	}
end

local FALLING: Pose = {
	LowerTorso = turn(-14),
	UpperTorso = turn(-12, 8),
	Head = turn(18),
	RightUpperArm = turn(165, 0, 14),
	RightLowerArm = turn(35),
	LeftUpperArm = turn(-30, 0, -70),
	LeftLowerArm = turn(30),
	LeftUpperLeg = turn(80, 0, -8),
	LeftLowerLeg = turn(-95),
	LeftFoot = turn(-20),
	RightUpperLeg = turn(5, 0, 6),
	RightLowerLeg = turn(-50),
	RightFoot = turn(-30),
}

-- Procura entre os dois ângulos, do mais alto ao mais baixo, o que põe `name` na altura do joelho.
local function search(character: Model, joints: { Joint }, name: string, range: { number }, getPose: (angle: number) -> Pose): number
	local high, low = range[1], range[2]
	for _ = 1, 14 do
		local middle = (high + low) / 2
		local placed = place(joints, getPose(middle))
		if lowest(character, placed, { name }) > lowest(character, placed, KNEE) then
			high = middle
		else
			low = middle
		end
	end
	return (high + low) / 2
end

-- Serve para qualquer tamanho de avatar. Devolve também a altura do chão da pose, em relação à raiz.
local function solve(character: Model, joints: { Joint }): (Pose, number)
	local thigh = search(character, joints, "LeftFoot", THIGH, function(angle)
		return kneel(LEAN[1], angle)
	end)
	local lean = search(character, joints, HAND, LEAN, function(angle)
		return kneel(angle, thigh)
	end)
	local pose = kneel(lean, thigh)
	return pose, lowest(character, place(joints, pose), KNEE)
end

-- `ground`: altura do chão, no mundo.
function HeroPose.start(character: Model, root: BasePart, ground: number): Hero
	local joints = getJoints(character)
	local bends = character:FindFirstChild("RightLowerLeg") ~= nil
	local landed: Pose, feet = {}, 0
	if bends then
		landed, feet = solve(character, joints)
	end
	-- Quanto o corpo desce para a pose encostar no chão.
	local drop = if bends then ground - root.Position.Y - feet else 0

	local hero: any = { offset = Vector3.zero, land = 0, weight = 1 }
	local function draw()
		for _, joint in joints do
			local object = joint.object
			local own = object.Transform
			local pose = own
			if bends then
				pose = (FALLING[joint.to] or CFrame.identity):Lerp(landed[joint.to] or CFrame.identity, hero.land)
			end
			if joint.from == ROOT then
				-- No R6 a junta já vem girada: a distância é aplicada nos eixos da raiz.
				local toJoint = joint.c0.Rotation:Inverse()
				local body = own:Lerp(pose + toJoint * (Vector3.yAxis * drop * hero.land), hero.weight)
				object.Transform = body + toJoint * hero.offset
			else
				object.Transform = own:Lerp(pose, hero.weight)
			end
		end
	end
	-- Depois da animação, que roda antes da simulação.
	local connection = RunService.PreSimulation:Connect(draw)

	hero.getCenter = function(): Vector3
		local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
		return if torso and torso:IsA("BasePart") then torso.Position else root.Position
	end
	hero.stop = function()
		connection:Disconnect()
	end
	return hero
end

return HeroPose
