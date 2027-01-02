--!strict
-- Guardiões com modelo 3D da artista (GuardianConfig.models). O servidor só move um ponto invisível e
-- guarda o que o guardião faz nos atributos Mood, AttackedAt, ThrewAt e Charge; o corpo é deste cliente: segue o ponto e
-- escolhe a animação. É só visual: quem decide os golpes é o servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local GuardianConfig = require(ReplicatedStorage.Shared:WaitForChild("Config"):WaitForChild("GuardianConfig"))

local FallingRocks = require(script.Parent:WaitForChild("FallingRocks"))

local AttackEffects = script.Parent:WaitForChild("AttackEffects")
local HornGore = require(AttackEffects:WaitForChild("HornGore"))
local RootSlam = require(AttackEffects:WaitForChild("RootSlam"))
local Strikes = require(AttackEffects:WaitForChild("Strikes")) :: any

local MAX_DISTANCE = 350 -- studs da câmera; mais longe, sai do mapa
local REST_DISTANCE = 110 -- studs da câmera
local REST_SECONDS = 1 / 12
local REST_AFTER = 1 -- segundos dormindo
local FOLLOW_RATE = 25 -- por segundo: suaviza os passos do servidor
local SNAP_DISTANCE = 40 -- a noite o devolve ao ninho: vai direto
local MOVING_SPEED = 3 -- studs/s
local BLEND_SECONDS = { idle = 0.7, attack = 0.12 }
local DEFAULT_BLEND_SECONDS = 0.2
local MIN_STRIDE, MAX_STRIDE = 0.8, 1.7
-- O arremesso do Ciclope é só do tronco para cima, por cima da corrida: as pernas não param.
local THROW_BODY = "Torso" -- esta peça e todas as presas nela
local THROW_HAND = "HandR"
local THROW_GRAB = 0.26 -- segundos: a mão toca o chão (marca RockGrab no .blend)
local THROW_IN, THROW_OUT = 0.1, 0.22 -- segundos para entrar e sair da animação
local THROW_PALM = Vector3.new(0, -0.85, 0) -- do meio da mão ao meio do punhado de pedras, na unidade do Blender
type Look = {
	effect: any, -- módulo do golpe
	attackFrom: number, -- segundos: o golpe já valeu quando o aviso chega, então a animação começa quase nele
	strides: { [string]: number }, -- studs/s em que as passadas da artista combinam com o chão [TESTAR]
	nameHeights: { [string]: number }, -- studs, nas animações em que ele fica mais baixo
	nameStanding: number,
	dust: { string }?, -- cascos que levantam poeira na investida; o último é o que raspa o chão antes dela
}

-- Pelo id em CreatureMeshConfig: um guardião novo precisa do seu.
local LOOKS: { [string]: Look } = {
	ent_ancestral = {
		effect = RootSlam,
		attackFrom = 0.4,
		strides = { move = 37.3 },
		nameHeights = { idle = 18, move = 20 },
		nameStanding = 22.9,
	},
	minotauro = {
		effect = HornGore,
		attackFrom = 0.29,
		strides = { move = 32, charge = 40 },
		nameHeights = { move = 22, windup = 18.7, charge = 18.7 },
		nameStanding = 22.9,
		dust = { "LeftHoof", "RightHoof" },
	},
	ciclope = {
		effect = Strikes.ClubSlam,
		attackFrom = 0.25,
		strides = { move = 22.5 },
		nameHeights = { idle = 25.8 },
		nameStanding = 26.5,
	},
	kraken = {
		effect = Strikes.KrakenSlam,
		attackFrom = 0.28,
		strides = { move = 20 },
		nameHeights = { idle = 28.4 },
		nameStanding = 32,
	},
	jormungandr = {
		effect = Strikes.SerpentBite,
		attackFrom = 0.24,
		strides = { move = 37.6 },
		nameHeights = { idle = 19.4, move = 30 },
		nameStanding = 34.4,
	},
	esfinge = {
		effect = Strikes.SphinxPaw,
		attackFrom = 0.24,
		strides = { move = 38 },
		nameHeights = { idle = 29.4 },
		nameStanding = 34,
	},
	oni = {
		effect = Strikes.KanaboSlam,
		attackFrom = 0.24,
		strides = { move = 38 },
		nameHeights = { idle = 32.6, move = 35.6 },
		nameStanding = 36.6,
	},
}
local SCRAPE = NumberRange.new(0.75, 1.5) -- segundos de "windup" em que o casco raspa o chão
local DUST_COLOR = Color3.fromRGB(215, 190, 145)
local DUST_RATE = 45 -- por segundo, em cada casco
local NAME_RATE = 5 -- por segundo
local LIGHT_COLOR = Color3.fromRGB(255, 190, 90)

type State = {
	guardian: Model,
	model: Model,
	rig: CreatureRig.Rig,
	shown: CFrame?, -- nil enquanto está fora do mapa
	speed: number,
	animation: string,
	time: number, -- segundos dentro da animação
	pose: CreatureRig.Pose?,
	blendFrom: CreatureRig.Pose?,
	blended: number,
	waited: number, -- desde a última pose
	look: Look,
	effect: any,
	dust: { ParticleEmitter },
	name: BillboardGui,
	nameHeight: number,
	thrower: { string }, -- peças que o arremesso move; vazia em quem não arremessa
	throwTime: number?, -- segundos dentro da animação do arremesso
	throwWeight: number, -- 0 = só a corrida, 1 = só o arremesso
}

local GuardianView = {}

local states: { State } = {}

local function play(state: State, animation: string, from: number?)
	state.animation = animation
	state.time = from or 0
	state.blendFrom = state.pose
	state.blended = 0
end

local function removeEffect(state: State)
	if state.effect then
		state.look.effect.destroy(state.effect)
		state.effect = nil
	end
end

local function stopThrow(state: State)
	if state.throwTime then
		state.throwTime = nil
		state.throwWeight = 0
		FallingRocks.drop()
	end
end

local function hide(state: State)
	stopThrow(state)
	if state.shown then
		state.shown = nil
		state.speed = 0
		state.model.Parent = nil
		removeEffect(state)
	end
end

local function choose(state: State)
	local current = state.animation
	local finished = state.time >= state.rig.animations[current].seconds
	local goal
	if state.guardian:GetAttribute("Mood") == "asleep" then
		goal = "idle"
	elseif current == "attack" and not finished then
		return
	elseif state.rig.animations.windup and state.guardian:GetAttribute("Charge") then
		goal = if state.guardian:GetAttribute("Charge") == "warning" then "windup" else "charge"
	elseif state.speed > MOVING_SPEED then
		goal = "move"
	elseif current == "idle" then
		goal = "wake"
	elseif current == "wake" and not finished then
		return
	else
		goal = "look"
	end
	if goal ~= current then
		play(state, goal)
	end
end

-- Dormindo longe da câmera, basta uma pose de vez em quando: as peças dele são o que mais pesa entre os scripts.
local function canRest(state: State, cameraPosition: Vector3): boolean
	local shown = state.shown
	return shown ~= nil
		and state.animation == "idle"
		and state.guardian:GetAttribute("Mood") == "asleep"
		and state.speed < 0.1
		and state.blended > REST_AFTER
		and (shown.Position - cameraPosition).Magnitude > REST_DISTANCE
end

-- As peças de `THROW_BODY` para cima; vazia sem a animação.
local function getThrower(rig: CreatureRig.Rig): { string }
	local thrower, isIn = {}, {}
	for _, piece in if rig.animations.throw then rig.pieces else {} do
		if piece.name == THROW_BODY or piece.parent and isIn[piece.parent] then
			isIn[piece.name] = true
			table.insert(thrower, piece.name)
		end
	end
	return thrower
end

-- Mistura o arremesso na pose. Um golpe ou o fim da perseguição o interrompe, e as pedras somem da mão.
local function addThrow(state: State, pose: CreatureRig.Pose, time: number, dt: number)
	local cut = state.animation == "attack" or state.guardian:GetAttribute("Mood") ~= "chasing"
	if cut then
		FallingRocks.drop()
	end
	local leaving = cut or time > state.rig.animations.throw.seconds - THROW_OUT
	local weight = state.throwWeight + (if leaving then -dt / THROW_OUT else dt / THROW_IN)
	state.throwWeight = math.clamp(weight, 0, 1)
	if leaving and weight <= 0 then
		stopThrow(state)
		return
	end
	local throw = CreatureRig.pose(state.rig, "throw", time)
	for _, piece in state.thrower do
		pose[piece] = pose[piece]:Lerp(throw[piece], state.throwWeight)
	end
	state.throwTime = time + dt
end

local function update(state: State, cameraPosition: Vector3, dt: number)
	local root = state.guardian.PrimaryPart
	if not root or (root.Position - cameraPosition).Magnitude > MAX_DISTANCE then
		hide(state)
		return
	end
	local goal = root.CFrame
	local shown = state.shown
	if not shown then
		state.model.Parent = Workspace
		shown = goal
	end
	local before = (shown :: CFrame).Position
	if (goal.Position - before).Magnitude > SNAP_DISTANCE then
		shown = goal
		state.speed = 0
	else
		shown = (shown :: CFrame):Lerp(goal, 1 - math.exp(-FOLLOW_RATE * dt))
		local speed = ((shown :: CFrame).Position - before).Magnitude / math.max(dt, 1e-3)
		state.speed += (speed - state.speed) * math.min(1, 12 * dt)
	end
	state.shown = shown
	state.model:PivotTo(shown :: CFrame)

	choose(state)
	local pose = CreatureRig.pose(state.rig, state.animation, state.time)
	local blendSeconds = BLEND_SECONDS[state.animation] or DEFAULT_BLEND_SECONDS
	if state.blendFrom and state.blended < blendSeconds then
		pose = CreatureRig.blend(state.blendFrom, pose, state.blended / blendSeconds)
	end
	local throwTime = state.throwTime
	if throwTime then
		addThrow(state, pose, throwTime, dt)
	end
	state.pose = pose
	CreatureRig.apply(state.rig, state.model, pose)
	local hand = state.model:FindFirstChild(THROW_HAND)
	if state.throwTime and state.throwTime >= THROW_GRAB and hand and hand:IsA("BasePart") then
		FallingRocks.hold(hand.CFrame * CFrame.new(THROW_PALM * CreatureRig.getScale(state.rig, state.model)))
	end

	if state.animation == "attack" then
		local effect = state.effect or state.look.effect.create()
		state.effect = effect
		state.look.effect.update(effect, state.rig, state.model, state.time)
	else
		removeEffect(state)
	end
	for index, emitter in state.dust do
		local scraping = index == #state.dust
			and state.animation == "windup"
			and state.time >= SCRAPE.Min
			and state.time <= SCRAPE.Max
		emitter.Enabled = state.animation == "charge" or scraping
	end
	local nameGoal = state.look.nameHeights[state.animation] or state.look.nameStanding
	state.nameHeight += (nameGoal - state.nameHeight) * (1 - math.exp(-NAME_RATE * dt))
	state.name.StudsOffsetWorldSpace = Vector3.yAxis * state.nameHeight
	local stride = state.look.strides[state.animation]
	local rate = if stride then math.clamp(state.speed / stride, MIN_STRIDE, MAX_STRIDE) else 1
	if state.animation == "windup" then
		-- Termina junto com o aviso do servidor.
		rate = state.rig.animations.windup.seconds / GuardianConfig.charge.warningSeconds
	end
	state.time += dt * rate
	state.blended += dt
end

-- Poeira que o casco levanta: fica para trás, no lugar.
local function addDust(model: Model, hoof: string): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "Dust"
	emitter.Enabled = false
	emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	emitter.Color = ColorSequence.new(DUST_COLOR)
	emitter.LightInfluence = 1
	emitter.Size = NumberSequence.new(2.4, 9)
	emitter.Transparency = NumberSequence.new(0.35, 1)
	emitter.Lifetime = NumberRange.new(0.4, 0.8)
	emitter.Rate = DUST_RATE
	emitter.Speed = NumberRange.new(4, 12)
	emitter.SpreadAngle = Vector2.new(60, 60)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.Parent = model:FindFirstChild(hoof)
	return emitter
end

local function add(guardian: Model)
	local id = guardian:GetAttribute("Rig")
	if type(id) ~= "string" then
		return -- os de blocos aparecem como vêm do servidor
	end
	local rig = CreatureRig.get(id) :: CreatureRig.Rig
	local model = (ReplicatedStorage:WaitForChild("GuardianModels"):WaitForChild(id) :: Model):Clone()
	local look = LOOKS[id]
	local dust = {}
	for _, hoof in look.dust or {} do
		table.insert(dust, addDust(model, hoof))
	end
	local lantern = model:FindFirstChild("Lantern")
	if lantern then
		local light = Instance.new("PointLight")
		light.Color = LIGHT_COLOR
		light.Brightness = 1.2
		light.Range = 30
		light.Parent = lantern
	end
	local name = (model.PrimaryPart :: BasePart):FindFirstChild("NameTag") :: BillboardGui
	local state: State = {
		guardian = guardian,
		model = model,
		rig = rig,
		shown = nil,
		speed = 0,
		animation = if guardian:GetAttribute("Mood") == "asleep" then "idle" else "look",
		time = 0,
		pose = nil,
		blendFrom = nil,
		blended = 0,
		waited = 0,
		look = look,
		effect = nil,
		dust = dust,
		name = name,
		nameHeight = look.nameHeights.idle or look.nameStanding,
		thrower = getThrower(rig),
		throwTime = nil,
		throwWeight = 0,
	}
	table.insert(states, state)
	guardian:GetAttributeChangedSignal("AttackedAt"):Connect(function()
		play(state, "attack", look.attackFrom)
	end)
	guardian:GetAttributeChangedSignal("ThrewAt"):Connect(function()
		if state.shown and #state.thrower > 0 then
			state.throwTime, state.throwWeight = 0, 0
			FallingRocks.grab()
		end
	end)
end

function GuardianView.start()
	task.spawn(function()
		local folder = Workspace:WaitForChild("Guardians")
		folder.ChildAdded:Connect(function(guardian: Instance)
			add(guardian :: Model)
		end)
		for _, guardian in folder:GetChildren() do
			task.spawn(add, guardian :: Model)
		end
	end)
	RunService.RenderStepped:Connect(function(dt: number)
		local camera = Workspace.CurrentCamera
		if camera then
			for _, state in states do
				state.waited += dt
				if state.waited >= REST_SECONDS or not canRest(state, camera.CFrame.Position) then
					update(state, camera.CFrame.Position, state.waited)
					state.waited = 0
				end
			end
		end
	end)
end

return GuardianView
