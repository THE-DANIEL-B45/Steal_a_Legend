--!strict
-- Guardiões com modelo 3D da artista (GuardianConfig.models). O servidor só move um ponto invisível e
-- guarda o que o guardião faz nos atributos Mood e AttackedAt; o corpo é deste cliente: segue o ponto e
-- escolhe a animação. É só visual: quem decide os golpes é o servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local RootSlam = require(script.Parent:WaitForChild("AttackEffects"):WaitForChild("RootSlam"))

local MAX_DISTANCE = 350 -- studs da câmera; mais longe, sai do mapa
local FOLLOW_RATE = 25 -- por segundo: suaviza os passos do servidor
local SNAP_DISTANCE = 40 -- a noite o devolve ao ninho: vai direto
local MOVING_SPEED = 3 -- studs/s
local BLEND_SECONDS = { idle = 0.7, attack = 0.12 }
local DEFAULT_BLEND_SECONDS = 0.2
local STRIDE_SPEED = 28 -- studs/s em que as passadas da artista combinam com o chão [TESTAR]
local MIN_STRIDE, MAX_STRIDE = 0.8, 1.7
-- O golpe já valeu quando o aviso chega: a animação começa com o braço no alto.
local ATTACK_FROM = 0.4 -- segundos
-- Altura do nome, em studs: dormindo, ele fica encolhido; correndo, curvado.
local NAME_HEIGHTS = { idle = 13.5, move = 15 }
local NAME_STANDING = 17.2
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
	effect: RootSlam.Effect?,
	name: BillboardGui,
	nameHeight: number,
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
		RootSlam.destroy(state.effect)
		state.effect = nil
	end
end

local function hide(state: State)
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
	state.pose = pose
	CreatureRig.apply(state.rig, state.model, pose)

	if state.animation == "attack" then
		local effect = state.effect or RootSlam.create()
		state.effect = effect
		RootSlam.update(effect, state.rig, state.model, state.time)
	else
		removeEffect(state)
	end
	local nameGoal = NAME_HEIGHTS[state.animation] or NAME_STANDING
	state.nameHeight += (nameGoal - state.nameHeight) * (1 - math.exp(-NAME_RATE * dt))
	state.name.StudsOffsetWorldSpace = Vector3.yAxis * state.nameHeight
	local rate = if state.animation == "move" then math.clamp(state.speed / STRIDE_SPEED, MIN_STRIDE, MAX_STRIDE) else 1
	state.time += dt * rate
	state.blended += dt
end

local function add(guardian: Model)
	local id = guardian:GetAttribute("Rig")
	if type(id) ~= "string" then
		return -- os de blocos aparecem como vêm do servidor
	end
	local rig = CreatureRig.get(id) :: CreatureRig.Rig
	local model = (ReplicatedStorage:WaitForChild("GuardianModels"):WaitForChild(id) :: Model):Clone()
	local lantern = model:FindFirstChild("Lantern")
	if lantern then
		local light = Instance.new("PointLight")
		light.Color = LIGHT_COLOR
		light.Brightness = 1.2
		light.Range = 16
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
		effect = nil,
		name = name,
		nameHeight = NAME_HEIGHTS.idle,
	}
	table.insert(states, state)
	guardian:GetAttributeChangedSignal("AttackedAt"):Connect(function()
		play(state, "attack", ATTACK_FROM)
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
				update(state, camera.CFrame.Position, dt)
			end
		end
	end)
end

return GuardianView
