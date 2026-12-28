--!strict
-- Os avatares do pódio: põe o objeto na mão de cada um e repete a sequência de poses do lugar (PodiumConfig).
-- O servidor monta o avatar parado, e cada cliente o anima, girando as juntas.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local PodiumConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("PodiumConfig"))
local BodyJoints = require(script.Parent:WaitForChild("BodyJoints"))
local PodiumItems = require(script.Parent:WaitForChild("PodiumItems"))

type Avatar = { model: Model, config: PodiumConfig.Place, joints: { BodyJoints.Joint }, ground: number, posed: boolean }

local ROOT = "HumanoidRootPart"
local FEET = { "LeftFoot", "RightFoot" }
local JOINTS = 15 -- de um R15 completo
local ZERO = { 0, 0, 0 }

local PodiumView = {}

local waiting: { [Model]: true } = {} -- ainda chegando
local avatars: { [Model]: Avatar } = {}

-- Entre quais poses a sequência está. A última volta para a primeira.
local function getMoment(config: PodiumConfig.Place, time: number): (PodiumConfig.Key, PodiumConfig.Key, number)
	local keys = config.keys
	local index = #keys
	while index > 1 and time < keys[index].at do
		index -= 1
	end
	local from, to = keys[index], keys[index % #keys + 1]
	local finish = if index == #keys then config.seconds else to.at
	local progress = math.clamp((time - from.at) / (finish - from.at), 0, 1)
	return from, to, (1 - math.cos(progress * math.pi)) / 2
end

local function getPose(config: PodiumConfig.Place, now: number): { [string]: CFrame }
	local from, to, progress = getMoment(config, now % config.seconds)
	local breath = math.sin(now / PodiumConfig.breath.seconds * math.pi * 2) * PodiumConfig.breath.degrees
	local pose = {}
	for name, angles in config.stance do
		pose[name] = BodyJoints.toCFrame(name, angles)
	end
	for name, first in from.pose do
		local second = to.pose[name] or ZERO
		local angles = {}
		for axis = 1, 3 do
			angles[axis] = first[axis] + (second[axis] - first[axis]) * progress
		end
		if name == "UpperTorso" then
			angles[1] += breath
		end
		pose[name] = BodyJoints.toCFrame(name, angles)
	end
	return pose
end

local function draw(avatar: Avatar, now: number)
	local pose = getPose(avatar.config, now)
	-- O corpo desce até o pé mais baixo encostar no pilar.
	local drop = avatar.ground - BodyJoints.lowest(avatar.model, BodyJoints.place(avatar.joints, pose), FEET)
	for _, joint in avatar.joints do
		local turn = pose[joint.to] or CFrame.identity
		joint.object.Transform = if joint.from == ROOT then turn + Vector3.yAxis * drop else turn
	end
end

local function prepare(model: Model): boolean
	local config = PodiumConfig.places[model:GetAttribute("Place") :: number]
	local joints = BodyJoints.get(model)
	if not config or #joints < JOINTS or not model:FindFirstChild("RightHand") then
		return false
	end
	PodiumItems.attach(model, config.item)
	avatars[model] = {
		model = model,
		config = config,
		joints = joints,
		ground = BodyJoints.lowest(model, BodyJoints.place(joints, {}), FEET),
		posed = false,
	}
	return true
end

local function update()
	for model in waiting do
		if prepare(model) then
			waiting[model] = nil
		end
	end
	local eye = Workspace.CurrentCamera.CFrame.Position
	local now = Workspace:GetServerTimeNow() -- todos veem o mesmo momento
	for model, avatar in avatars do
		if avatar.posed and (model:GetPivot().Position - eye).Magnitude > PodiumConfig.animateDistance then
			continue
		end
		avatar.posed = true
		draw(avatar, now)
	end
end

local function watch(instance: Instance)
	if instance:IsA("Model") and instance:IsDescendantOf(Workspace) then
		waiting[instance] = true
	end
end

function PodiumView.start()
	CollectionService:GetInstanceAddedSignal(PodiumConfig.tag):Connect(watch)
	CollectionService:GetInstanceRemovedSignal(PodiumConfig.tag):Connect(function(instance)
		waiting[instance :: Model] = nil
		avatars[instance :: Model] = nil
	end)
	for _, instance in CollectionService:GetTagged(PodiumConfig.tag) do
		watch(instance)
	end
	RunService.PreSimulation:Connect(update)
end

return PodiumView
