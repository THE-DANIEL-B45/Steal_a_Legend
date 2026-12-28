--!strict
-- As juntas de um personagem, para posá-lo por código: mudar `object.Transform` em PreSimulation, depois da animação.
-- Avatares novos têm AnimationConstraint no lugar de Motor6D.
export type Joint = { object: any, from: string, to: string, c0: CFrame, c1: CFrame }
export type Pose = { [string]: CFrame } -- pela peça que a junta move

local ROOT = "HumanoidRootPart"
local ARMS = { RightUpperArm = true, LeftUpperArm = true }

local BodyJoints = {}

-- Em ordem, da raiz para as pontas.
function BodyJoints.get(character: Model): { Joint }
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
function BodyJoints.place(joints: { Joint }, pose: Pose): Pose
	local result: Pose = { [ROOT] = CFrame.identity }
	for _, joint in joints do
		result[joint.to] = result[joint.from] * joint.c0 * (pose[joint.to] or CFrame.identity) * joint.c1:Inverse()
	end
	return result
end

-- Altura do ponto mais baixo das peças `names`, em relação à raiz.
function BodyJoints.lowest(character: Model, placed: Pose, names: { string }): number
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

-- Ângulos de AnimationConfig.
function BodyJoints.toCFrame(name: string, angles: { number }): CFrame
	local x, y, z = math.rad(angles[1]), math.rad(angles[2]), math.rad(angles[3])
	if ARMS[name] then
		return CFrame.Angles(0, y, 0) * CFrame.Angles(x, 0, 0) * CFrame.Angles(0, z, 0)
	end
	return CFrame.Angles(0, y, 0) * CFrame.Angles(x, 0, z)
end

return BodyJoints
