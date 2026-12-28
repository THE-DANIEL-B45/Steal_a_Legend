--!strict
-- As juntas de um personagem, para posá-lo por código: mudar `object.Transform` em PreSimulation, depois da animação.
-- Avatares novos têm AnimationConstraint no lugar de Motor6D.
export type Joint = { object: any, from: string, to: string, c0: CFrame, c1: CFrame }

local ROOT = "HumanoidRootPart"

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

return BodyJoints
