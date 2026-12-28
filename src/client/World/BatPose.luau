--!strict
-- Corpo de quem está com o bastão, visto por todos: apoiado no ombro e, a cada golpe, uma das sequências de
-- AnimationConfig. Gira as juntas depois da animação do Roblox. Só R15: o R6 usa o golpe padrão (Input/Bat).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AnimationConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("AnimationConfig"))
local BodyJoints = require(script.Parent:WaitForChild("BodyJoints"))

type Body = {
	character: Model,
	humanoid: Humanoid,
	root: BasePart,
	joints: { BodyJoints.Joint },
	carried: number, -- 0 a 1
	swing: AnimationConfig.Swing?,
	time: number,
	pause: number,
	stride: number,
}

local ARMS = { RightUpperArm = true, LeftUpperArm = true }
local LEGS = { LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true, RightUpperLeg = true, RightLowerLeg = true, RightFoot = true }
local ROOT = "HumanoidRootPart"
local ZERO = { 0, 0, 0 }

local BatPose = {}

local bodies: { [Model]: Body } = {}

local function getBody(character: Model): Body?
	local body = bodies[character]
	if body and body.joints[1].object.Parent then
		return body -- senão, o avatar foi remontado
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild(ROOT)
	if not humanoid or humanoid.RigType ~= Enum.HumanoidRigType.R15 or not root or not root:IsA("BasePart") then
		return nil
	end
	local joints = BodyJoints.get(character)
	if #joints < 14 then
		return nil -- ainda chegando
	end
	local new: Body = {
		character = character,
		humanoid = humanoid,
		root = root,
		joints = joints,
		carried = 0,
		swing = nil,
		time = 0,
		pause = 0,
		stride = 0,
	}
	bodies[character] = new
	return new
end

local function toCFrame(name: string, angles: { number }): CFrame
	local x, y, z = math.rad(angles[1]), math.rad(angles[2]), math.rad(angles[3])
	if ARMS[name] then
		return CFrame.Angles(0, y, 0) * CFrame.Angles(x, 0, 0) * CFrame.Angles(0, z, 0)
	end
	return CFrame.Angles(0, y, 0) * CFrame.Angles(x, 0, z)
end

local function eased(progress: number, ease: string?): number
	if ease == "in" then
		return progress ^ 2
	elseif ease == "out" then
		return 1 - (1 - progress) ^ 3
	end
	return progress
end

-- Entre quais poses o golpe está, e quanto já andou de uma para a outra.
local function getMoment(swing: AnimationConfig.Swing, time: number): (AnimationConfig.Key, AnimationConfig.Key, number)
	local keys = swing.keys
	if time <= keys[1].at then
		return keys[1], keys[1], 1
	end
	for index = 2, #keys do
		local from, to = keys[index - 1], keys[index]
		if time <= to.at then
			return from, to, eased((time - from.at) / (to.at - from.at), to.ease)
		end
	end
	return keys[#keys], keys[#keys], 1
end

local function drawSwing(body: Body, swing: AnimationConfig.Swing)
	local last = swing.keys[#swing.keys].at
	local time = body.time
	-- A primeira pose é alcançada junto com a entrada: o preparo é rápido, e o golpe sai logo.
	local weight = if time < swing.keys[1].at
		then eased(time / swing.keys[1].at, "out")
		else 1 - math.clamp((time - last) / AnimationConfig.swingOut, 0, 1) ^ 2
	local from, to, progress = getMoment(swing, time)
	local velocity = body.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	local standing = 1 - math.clamp(velocity.Magnitude / AnimationConfig.legsSpeed, 0, 1)
	for _, joint in body.joints do
		local a, b = from.pose[joint.to], to.pose[joint.to]
		if not a and not b then
			continue
		end
		local first, second = a or ZERO, b or ZERO
		local angles = {}
		for axis = 1, 3 do
			angles[axis] = first[axis] + (second[axis] - first[axis]) * progress
		end
		local pose = toCFrame(joint.to, angles)
		if joint.from == ROOT then
			local hop = (from.hop or 0) + ((to.hop or 0) - (from.hop or 0)) * progress
			-- Correndo, não agacha: os pés entrariam no chão.
			pose += Vector3.yAxis * (if hop > 0 then hop else hop * standing)
		end
		local object = joint.object
		object.Transform = object.Transform:Lerp(pose, if LEGS[joint.to] then weight * standing else weight)
	end
end

local function drawCarry(body: Body)
	local running = math.clamp(body.root.AssemblyLinearVelocity.Magnitude / 16, 0, 1)
	local bob = math.sin(body.stride) * AnimationConfig.carryBob * running
	for _, joint in body.joints do
		local angles = AnimationConfig.carry[joint.to]
		if angles then
			local pose = toCFrame(joint.to, { angles[1] + bob, angles[2], angles[3] })
			joint.object.Transform = joint.object.Transform:Lerp(pose, body.carried)
		end
	end
end

local function holdsBat(character: Model): boolean
	local tool = character:FindFirstChildOfClass("Tool")
	return tool ~= nil and tool:GetAttribute("IsBat") == true
end

local function update(deltaTime: number)
	for character, body in bodies do
		if not character.Parent then
			bodies[character] = nil
			continue
		end
		local holding = holdsBat(character)
		body.carried = math.clamp(body.carried + (if holding then deltaTime else -deltaTime) / AnimationConfig.carrySeconds, 0, 1)
		body.stride += deltaTime * 13
		local swing = body.swing
		if swing then
			-- Trava no instante em que o bastão chega ao alvo.
			if body.pause > 0 and body.time >= swing.keys[2].at * 0.85 then
				body.pause -= deltaTime
			else
				body.time += deltaTime
			end
			if body.time >= swing.keys[#swing.keys].at + AnimationConfig.swingOut or body.humanoid.PlatformStand or not holding then
				body.swing = nil
				swing = nil
			end
		end
		if body.humanoid.Health > 0 and not body.humanoid.PlatformStand then
			if body.carried > 0 then
				drawCarry(body)
			end
			if swing then
				drawSwing(body, swing)
			end
		end
	end
end

-- Pegou o bastão.
function BatPose.hold(character: Model)
	getBody(character)
end

-- false se o avatar não tem as juntas para isso.
function BatPose.swing(character: Model, swing: AnimationConfig.Swing): boolean
	local body = getBody(character)
	if not body then
		return false
	end
	body.swing, body.time, body.pause = swing, 0, 0
	return true
end

function BatPose.hit(character: Model)
	local body = bodies[character]
	if body then
		body.pause = AnimationConfig.hitPause
	end
end

function BatPose.start()
	RunService.PreSimulation:Connect(update)
end

return BatPose
