--!strict
-- Desenha os vampiros do Eclipse: andam, perseguem, se assustam com a luz e batem em quem ficou sem óleo.
-- O servidor manda os trechos do caminho e decide tudo (server/Event/Vampires).
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EventConfig = require(Shared:WaitForChild("Config"):WaitForChild("EventConfig"))
local SoundConfig = require(Shared:WaitForChild("Config"):WaitForChild("SoundConfig"))
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local VampireMath = require(Shared:WaitForChild("VampireMath"))

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))
local VampireModel = require(script.Parent:WaitForChild("VampireModel"))

local VIEW_DISTANCE = 260 -- mais longe que isto não é movido
local FOLLOW_RATE = 14 -- suaviza a troca de trecho
local POSE_RATE = 11
local SHOUT_SECONDS = 0.9
local SHOUTS = { "AAAH!", "THE LIGHT!", "ARGH!" }
local SMOKE = Color3.fromRGB(110, 70, 150)
local IMPACT = Color3.fromRGB(255, 240, 190)
local HIT_RAISE = 0.12 -- da pancada, até o braço começar a descer
local HIT_POSE_RATE = 30 -- mais rápido que as outras poses

type Vampire = {
	id: number,
	model: VampireModel.Vampire,
	leg: VampireMath.Leg,
	mood: VampireMath.Mood,
	moodAt: number,
	position: Vector3,
	facing: Vector3,
	stride: number,
	pose: VampireModel.Pose,
}

local VampireView = {}

local vampires: { [number]: Vampire } = {}
local connections: { RBXScriptConnection } = {}
local random = Random.new()
local v3 = Vector3.new

local POSES: { [string]: (time: number, stride: number) -> (VampireModel.Pose, number) } = {
	walk = function(time, stride)
		local swing = math.sin(stride)
		return {
			Chest = v3(-4, swing * 4, 0),
			Head = v3(3, math.sin(time * 0.9) * 22, 0),
			LeftArm = v3(-swing * 20, 0, -8),
			RightArm = v3(swing * 20, 0, 8),
			LeftHand = v3(14, 0, 0),
			RightHand = v3(14, 0, 0),
			LeftLeg = v3(swing * 24, 0, 0),
			RightLeg = v3(-swing * 24, 0, 0),
			Cape1 = v3(-10, 0, swing * 2),
			Cape2 = v3(-6 + math.sin(time * 2) * 3, 0, 0),
			Cape3 = v3(-6 + math.sin(time * 2 - 1) * 4, 0, 0),
		}, math.abs(math.cos(stride)) * 0.08
	end,
	-- Garras para a frente e a capa voando.
	chase = function(time, stride)
		local swing = math.sin(stride)
		return {
			Chest = v3(-18, swing * 6, 0),
			Head = v3(16, 0, 0),
			LeftArm = v3(96 + swing * 7, 0, 10),
			RightArm = v3(96 - swing * 7, 0, -10),
			LeftHand = v3(22, 0, 0),
			RightHand = v3(22, 0, 0),
			LeftLeg = v3(swing * 46, 0, 0),
			RightLeg = v3(-swing * 46, 0, 0),
			Cape1 = v3(-34 + math.sin(time * 9) * 4, 0, swing * 3),
			Cape2 = v3(-18 + math.sin(time * 9 - 1) * 8, 0, 0),
			Cape3 = v3(-14 + math.sin(time * 9 - 2) * 12, 0, 0),
		}, math.abs(math.cos(stride)) * 0.22
	end,
	-- Salta para trás e se esconde atrás do braço, tremendo.
	scared = function(time, stride)
		local shake = math.sin(time * 38) * 3
		return {
			Chest = v3(18, 14, shake),
			Head = v3(16, -28, shake),
			LeftArm = v3(118 + shake, 0, 42),
			RightArm = v3(128 - shake, 0, -48),
			LeftHand = v3(74, 0, 0),
			RightHand = v3(82, 0, 0),
			LeftLeg = v3(math.sin(stride) * 30 + 12, 0, 0),
			RightLeg = v3(-math.sin(stride) * 30 + 12, 0, 0),
			Cape1 = v3(-4 + shake, 0, 0),
			Cape2 = v3(18, 0, 0),
			Cape3 = v3(26 + shake * 2, 0, 0),
		}, math.max(0, math.sin(math.min(time / 0.35, 1) * math.pi)) * 1.8
	end,
	-- Ergue o braço e dá uma patada.
	hit = function(time)
		local down = math.clamp((time - HIT_RAISE) / (EventConfig.eclipse.hitDelay - HIT_RAISE), 0, 1)
		return {
			Chest = v3(12 - 40 * down, 26 - 58 * down, 0),
			Head = v3(6 + 8 * down, 0, 0),
			LeftArm = v3(60, 0, 14),
			RightArm = v3(172 - 128 * down, 0, -14 + 30 * down),
			LeftHand = v3(30, 0, 0),
			RightHand = v3(26 - 10 * down, 0, 0),
			LeftLeg = v3(24, 0, 0),
			RightLeg = v3(-26, 0, 0),
			Cape1 = v3(-10 - 24 * down, 0, 0),
			Cape2 = v3(-10 - 14 * down, 0, 0),
			Cape3 = v3(-8 - 14 * down, 0, 0),
		},
			0
	end,
}

local function shout(vampire: Vampire)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Shout"
	gui.Size = UDim2.fromScale(5, 1.8)
	gui.StudsOffset = v3(0, 2.6, 0)
	gui.LightInfluence = 0
	gui.MaxDistance = 90
	local label = Instance.new("TextLabel")
	label.TextScaled = true
	label.Text = SHOUTS[random:NextInteger(1, #SHOUTS)]
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.3, 0.3)
	label.Rotation = random:NextNumber(-10, 10)
	TextStyle.apply(label, { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 130, 130) })
	label.Parent = gui
	gui.Parent = vampire.model.getHead()
	TweenService:Create(label, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = UDim2.fromScale(1, 1) }):Play()
	Debris:AddItem(gui, SHOUT_SECONDS)
end

local function puff(position: Vector3)
	EffectParts.burst(position + Vector3.yAxis * 3, SMOKE, 14, 9)
end

local function create(id: number, entry: VampireMath.Vampire): Vampire
	local position = VampireMath.position(entry.leg, Workspace:GetServerTimeNow())
	local vampire: Vampire = {
		id = id,
		model = VampireModel.create(Workspace),
		leg = entry.leg,
		mood = "walk",
		moodAt = os.clock(),
		position = position,
		facing = Vector3.zAxis,
		stride = random:NextNumber(0, 6),
		pose = {},
	}
	vampire.model.pose(CFrame.new(position), {}, 0)
	return vampire
end

local function setMood(vampire: Vampire, mood: VampireMath.Mood)
	if vampire.mood == mood then
		return
	end
	local before = vampire.mood
	vampire.mood = mood
	vampire.moodAt = os.clock()
	if (vampire.position - Workspace.CurrentCamera.CFrame.Position).Magnitude > VIEW_DISTANCE then
		return
	end
	if mood == "scared" then
		shout(vampire)
		EffectParts.worldSound(vampire.position, SoundConfig.world.vampireScared)
	elseif mood == "chase" and before == "walk" then
		EffectParts.worldSound(vampire.position, SoundConfig.world.vampireHiss)
	elseif mood == "hit" then
		-- O servidor derruba o jogador neste mesmo instante.
		task.delay(EventConfig.eclipse.hitDelay, function()
			local spot = vampire.leg.to + Vector3.yAxis * 3
			EffectParts.burst(spot, IMPACT, 10, 4)
			EffectParts.worldSound(spot, SoundConfig.world.vampireHit)
		end)
	end
end

local function draw(dt: number)
	local now, time = Workspace:GetServerTimeNow(), os.clock()
	local eye = Workspace.CurrentCamera.CFrame.Position
	for _, vampire in vampires do
		local goal = VampireMath.position(vampire.leg, now)
		local before = vampire.position
		vampire.position = before:Lerp(goal, 1 - math.exp(-FOLLOW_RATE * dt))
		vampire.stride += (vampire.position - before).Magnitude * 0.62
		if (vampire.position - eye).Magnitude > VIEW_DISTANCE then
			continue
		end
		local direction = (vampire.leg.to - vampire.leg.from) * (if vampire.mood == "scared" then -1 else 1) -- recua sem dar as costas
		if direction.Magnitude > 0.1 then
			vampire.facing = vampire.facing:Lerp(direction.Unit, 1 - math.exp(-FOLLOW_RATE * dt))
		end
		local facing = if vampire.facing.Magnitude > 0.01 then vampire.facing else Vector3.zAxis
		local base = CFrame.lookAlong(vampire.position, facing)

		local mood = vampire.mood
		local wanted, lift = POSES[mood](if mood == "walk" then time + vampire.id else time - vampire.moodAt, vampire.stride)
		local blend = 1 - math.exp(-(if mood == "hit" then HIT_POSE_RATE else POSE_RATE) * dt)
		for name, angles in wanted do
			vampire.pose[name] = (vampire.pose[name] or Vector3.zero):Lerp(angles, blend)
		end
		vampire.model.pose(base, vampire.pose, lift)
	end
end

local function clear()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for _, vampire in vampires do
		if (vampire.position - Workspace.CurrentCamera.CFrame.Position).Magnitude <= VIEW_DISTANCE then
			puff(vampire.position)
		end
		vampire.model.folder:Destroy()
	end
	table.clear(vampires)
end

-- Os que mudaram; vazia = o Eclipse acabou.
function VampireView.update(list: { VampireMath.Vampire })
	if #list == 0 then
		clear()
		return
	end
	for _, entry in list do
		local vampire = vampires[entry.id]
		if not vampire then
			vampire = create(entry.id, entry)
			vampires[entry.id] = vampire
		end
		vampire.leg = entry.leg
		setMood(vampire, entry.mood)
	end
	if #connections == 0 then
		table.insert(connections, RunService.RenderStepped:Connect(draw))
	end
end

return VampireView
