--!strict
-- Anima as criaturas com modelo 3D da artista: as dos slots ficam paradas ("idle"), e as seguidoras
-- fazem o que Followers mandar. É só visual.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local MagicOrb = require(script.Parent:WaitForChild("MagicOrb"))

local BLEND_SECONDS = 0.2
local ATTACK_PERIOD = 1 -- um golpe por segundo, como o dano
local MAX_DISTANCE = 150 -- mais longe que isso da câmera, fica parada

type State = {
	model: Model,
	rig: CreatureRig.Rig,
	animation: string,
	startedAt: number,
	pose: CreatureRig.Pose?, -- a última mostrada
	blendFrom: CreatureRig.Pose?,
	orb: MagicOrb.Orb?,
}

local CreatureAnimator = {}

local states: { [Model]: State } = {}

local function removeOrb(state: State)
	if state.orb then
		MagicOrb.destroy(state.orb)
		state.orb = nil
	end
end

local function watch(folder: Instance)
	local function add(model: Instance)
		local id = model:GetAttribute("Rig")
		local rig = if type(id) == "string" then CreatureRig.get(id) else nil
		if rig and model:IsA("Model") then
			states[model] = {
				model = model,
				rig = rig,
				animation = "idle",
				-- Para as da mesma base não girarem juntas.
				startedAt = os.clock() - math.random() * rig.animations.idle.seconds,
			}
		end
	end
	folder.ChildAdded:Connect(add)
	folder.ChildRemoved:Connect(function(model: Instance)
		local state = states[model :: Model]
		if state then
			removeOrb(state)
			states[model :: Model] = nil
		end
	end)
	for _, model in folder:GetChildren() do
		add(model)
	end
end

local function update(state: State, cameraPosition: Vector3)
	local model = state.model
	if not model.PrimaryPart or (model:GetPivot().Position - cameraPosition).Magnitude > MAX_DISTANCE then
		removeOrb(state)
		return
	end
	local elapsed = os.clock() - state.startedAt
	local attacking = state.animation == "attack"
	local time = if attacking then elapsed % ATTACK_PERIOD else elapsed
	local pose = CreatureRig.pose(state.rig, state.animation, time)
	if state.blendFrom and elapsed < BLEND_SECONDS then
		pose = CreatureRig.blend(state.blendFrom, pose, elapsed / BLEND_SECONDS)
	end
	state.pose = pose
	CreatureRig.apply(state.rig, model, pose)

	if attacking then
		local orb = state.orb or MagicOrb.create()
		state.orb = orb
		MagicOrb.update(orb, state.rig, model, time)
	else
		removeOrb(state)
	end
end

-- "idle", "move" ou "attack". Não faz nada em criaturas de blocos.
function CreatureAnimator.play(model: Model, animation: string)
	local state = states[model]
	if state and state.animation ~= animation then
		state.animation = animation
		state.startedAt = os.clock()
		state.blendFrom = state.pose
	end
end

function CreatureAnimator.start()
	watch(Workspace:WaitForChild("Followers"))
	watch(Workspace:WaitForChild("TempleItems"))
	RunService.RenderStepped:Connect(function()
		local camera = Workspace.CurrentCamera
		if camera then
			for _, state in states do
				update(state, camera.CFrame.Position)
			end
		end
	end)
end

return CreatureAnimator
