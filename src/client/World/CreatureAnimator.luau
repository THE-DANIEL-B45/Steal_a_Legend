--!strict
-- Anima as criaturas com modelo 3D da artista: as dos slots ficam paradas ("idle"), e as seguidoras
-- fazem o que Followers mandar ("look" é a de quem segue e está parada).
-- Quem tem "stop" a toca uma vez entre "move" e a parada. É só visual.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CreatureMeshConfig = require(Shared:WaitForChild("Config"):WaitForChild("CreatureMeshConfig"))
local CreatureRig = require(Shared:WaitForChild("CreatureRig"))

local CreatureAura = require(script.Parent:WaitForChild("CreatureAura"))

local AttackEffects = script.Parent:WaitForChild("AttackEffects")

-- Um módulo com create, update e destroy para cada attackEffect de CreatureMeshConfig.
local EFFECTS: { [string]: any } = {
	HoofStomp = require(AttackEffects:WaitForChild("HoofStomp")),
	DarkOrb = require(AttackEffects:WaitForChild("DarkOrb")),
	HornMagic = require(AttackEffects:WaitForChild("HornMagic")),
	MagicOrb = require(AttackEffects:WaitForChild("MagicOrb")),
	ClawSlash = require(AttackEffects:WaitForChild("ClawSlash")),
	SkyCharge = require(AttackEffects:WaitForChild("SkyCharge")),
	TalonStrike = require(AttackEffects:WaitForChild("TalonStrike")),
	VenomBite = require(AttackEffects:WaitForChild("VenomBite")),
	ChimeraSlash = require(AttackEffects:WaitForChild("ChimeraSlash")),
	AntlerCharge = require(AttackEffects:WaitForChild("AntlerCharge")),
	EarthStomp = require(AttackEffects:WaitForChild("EarthStomp")),
	TalonRake = require(AttackEffects:WaitForChild("TalonRake")),
	HoundClaws = require(AttackEffects:WaitForChild("HoundClaws")),
	TripleBite = require(AttackEffects:WaitForChild("TripleBite")),
	CompanionBite = require(AttackEffects:WaitForChild("CompanionBite")),
}
for name, strike in require(AttackEffects:WaitForChild("Strikes")) :: { [string]: any } do
	EFFECTS[name] = strike
end

local BLEND_SECONDS = 0.2
local ATTACK_PERIOD = 1 -- um golpe por segundo, como o dano
local MAX_DISTANCE = 150 -- mais longe que isso da câmera, fica parada

type State = {
	model: Model,
	rig: CreatureRig.Rig,
	animation: string,
	after: string?, -- a que vem quando "stop" terminar
	startedAt: number,
	pose: CreatureRig.Pose?, -- a última mostrada
	blendFrom: CreatureRig.Pose?,
	effects: any, -- módulo em AttackEffects
	effect: any?, -- o que ele criou, só durante o ataque
	aura: CreatureAura.Aura?,
}

local CreatureAnimator = {}

local states: { [Model]: State } = {}

local function removeEffect(state: State)
	if state.effect then
		state.effects.destroy(state.effect)
		state.effect = nil
	end
end

-- Anima também um modelo solto, como os do spawn (World/OfferSpots). `remove` precisa vir depois.
function CreatureAnimator.add(model: Instance)
	local id = model:GetAttribute("Rig")
	local rig = if type(id) == "string" then CreatureRig.get(id) else nil
	if rig and model:IsA("Model") then
		local config = CreatureMeshConfig[id :: string]
		states[model] = {
			model = model,
			rig = rig,
			animation = "idle",
			effects = EFFECTS[config.attackEffect],
			aura = if config.aura then CreatureAura.create(model) else nil,
			-- Para as da mesma base não girarem juntas.
			startedAt = os.clock() - math.random() * rig.animations.idle.seconds,
		}
	end
end

function CreatureAnimator.remove(model: Instance)
	local state = states[model :: Model]
	if state then
		removeEffect(state)
		if state.aura then
			CreatureAura.destroy(state.aura)
		end
		states[model :: Model] = nil
	end
end

local function watch(folder: Instance)
	folder.ChildAdded:Connect(CreatureAnimator.add)
	folder.ChildRemoved:Connect(CreatureAnimator.remove)
	for _, model in folder:GetChildren() do
		CreatureAnimator.add(model)
	end
end

local function start(state: State, animation: string)
	state.animation = animation
	state.after = nil
	state.startedAt = os.clock()
	state.blendFrom = state.pose
end

local function update(state: State, cameraPosition: Vector3)
	local model = state.model
	if state.aura then
		CreatureAura.update(state.aura, cameraPosition)
	end
	if not model.PrimaryPart or (model:GetPivot().Position - cameraPosition).Magnitude > MAX_DISTANCE then
		removeEffect(state)
		return
	end
	if state.after and os.clock() - state.startedAt >= state.rig.animations.stop.seconds then
		start(state, state.after)
	end
	local elapsed = os.clock() - state.startedAt
	local attacking = state.animation == "attack"
	local time = if attacking then elapsed % ATTACK_PERIOD else elapsed
	local pose = CreatureRig.pose(state.rig, state.animation, time)
	if state.blendFrom and elapsed < BLEND_SECONDS then
		pose = CreatureRig.blend(state.blendFrom, pose, elapsed / BLEND_SECONDS)
	end
	state.pose = pose
	CreatureRig.apply(state.rig, model, pose, CreatureRig.sizes(state.rig, state.animation, time))
	local halo = model:FindFirstChild("Halo")
	local head = halo and model:FindFirstChild(halo:GetAttribute("Piece") :: string)
	if halo and head then
		local offset = halo:GetAttribute("Offset") :: CFrame
		local at = (head :: BasePart).CFrame * (offset.Rotation + offset.Position * model:GetScale());
		(halo :: BasePart).CFrame = at
	end

	if attacking then
		local effect = state.effect or state.effects.create()
		state.effect = effect
		state.effects.update(effect, state.rig, model, time)
	else
		removeEffect(state)
	end
end

-- "idle", "move", "attack" ou "look", que vira "idle" em quem não a tem. Não faz nada em criaturas de blocos.
function CreatureAnimator.play(model: Model, animation: string)
	local state = states[model]
	if state and not state.rig.animations[animation] then
		animation = "idle"
	end
	if not state or state.animation == animation or state.after == animation then
		return
	end
	if state.animation == "move" and animation ~= "attack" and state.rig.animations.stop then
		start(state, "stop")
		state.after = animation
	else
		start(state, animation)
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
