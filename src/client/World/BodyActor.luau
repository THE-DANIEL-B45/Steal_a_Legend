--!strict
-- Faz o personagem local representar em uma cena: cada pose chega e sai aos poucos, por cima da animação do Roblox.
-- Só R15: um R6 fica parado, porque não tem cotovelos.
local RunService = game:GetService("RunService")

local BodyJoints = require(script.Parent:WaitForChild("BodyJoints"))

export type Pose = { [string]: { number } } -- ângulos como em AnimationConfig
export type Actor = {
	set: (pose: Pose?) -> (), -- nil = a animação normal
	getHand: () -> Vector3?,
	stop: () -> (),
}

local BodyActor = {}

function BodyActor.start(character: Model): Actor
	local joints = BodyJoints.get(character)
	local bends = character:FindFirstChild("RightLowerArm") ~= nil
	local wanted: Pose = {}
	local shown: { [string]: CFrame } = {}
	local weights: { [string]: number } = {}
	local connection = RunService.PreSimulation:Connect(function(dt: number)
		if not bends then
			return
		end
		local ease = 1 - math.exp(-11 * dt)
		for _, joint in joints do
			local name = joint.to
			local angles = wanted[name]
			local weight = weights[name] or 0
			weight += ((if angles then 1 else 0) - weight) * ease
			weights[name] = weight
			if angles then
				local goal = BodyJoints.toCFrame(name, angles)
				shown[name] = (shown[name] or goal):Lerp(goal, ease)
			end
			if shown[name] and weight > 0.01 then
				joint.object.Transform = joint.object.Transform:Lerp(shown[name], weight)
			end
		end
	end)
	return {
		set = function(pose)
			wanted = pose or {}
		end,
		getHand = function()
			local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
			return if hand and hand:IsA("BasePart") then hand.Position else nil
		end,
		stop = function()
			connection:Disconnect()
		end,
	}
end

return BodyActor
