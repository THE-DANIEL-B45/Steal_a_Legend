--!strict
-- Move as criaturas seguidoras de todos os jogadores, no chão ou voando, e soltas do dono: elas
-- demoram um instante para reagir, passeiam em volta dele e correm até o que atacam.
-- É só visual: cada cliente move a própria cópia, e nenhuma regra depende da posição.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local CreatureMeshConfig =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("CreatureMeshConfig"))

local CreatureAnimator = require(script.Parent:WaitForChild("CreatureAnimator"))
local EffectParts = require(script.Parent.EffectParts)

-- Distâncias em studs, velocidades em studs/s. [TESTAR]
local FOLLOW_START = 9 -- mais longe que isso do dono, começa a segui-lo
local FOLLOW_STOP = 5
local REACT_SECONDS = 0.35
local SNAP_DISTANCE = 70 -- dono teleportado: reaparece ao lado dele
local CATCH_UP = 2 -- velocidade extra para cada stud de atraso
local WANDER_SPEED = 5
local WANDER_MIN, WANDER_MAX = 3.5, 7.5
local WANDER_WAIT_MIN, WANDER_WAIT_MAX = 1.5, 4.5
local ATTACK_SPEED = 45
local LUNGE = 1.5
local TURN_SPEED = 9
local HOP_HEIGHT = 0.35
local HOP_LENGTH = 3
-- Quem tem o atributo Flies
local FLY_HEIGHT = 3 -- CreatureMeshConfig.flyHeight muda a de uma criatura
local FLY_BOB = 0.4
local FLY_BOB_SECONDS = 1.8
local FLY_CLIMB_RATE = 6 -- suaviza degraus e caixotes no caminho
-- Fogo de quem tem o atributo FireTrail
local FLAME_SPACING = 1.1
local FLAME_COLORS = { Color3.fromRGB(195, 140, 85), Color3.fromRGB(195, 110, 45), Color3.fromRGB(195, 85, 30) }
local FLAME_TWEEN = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

type Follower = {
	model: Model,
	position: Vector3?, -- no chão, mesmo para quem voa; nil até o dono aparecer
	flies: boolean,
	flyHeight: number,
	attackGap: number, -- studs a mais entre ela e o que ataca
	flightY: number?, -- altura atual de quem voa, sem o balanço
	phase: number, -- para elas não balançarem juntas
	yaw: number,
	following: boolean,
	reactAt: number?,
	wanderGoal: Vector3?,
	wanderAt: number,
	walked: number,
	flameAt: Vector3?, -- onde caiu a última chama
}

local Followers = {}

local followers: { [Model]: Follower } = {}
local random = Random.new()
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true

local function flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

local function getRoot(model: Model): BasePart?
	local userId = model:GetAttribute("OwnerUserId")
	local owner = if type(userId) == "number" then Players:GetPlayerByUserId(userId) else nil
	local character = owner and owner.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function groundHeight(position: Vector3): number
	local hit = Workspace:Raycast(position + Vector3.yAxis * 4, -Vector3.yAxis * 60, rayParams)
	return if hit then hit.Position.Y else position.Y
end

-- Chama facetada que sobe e some.
local function dropFlame(ground: Vector3)
	local flame = EffectParts.new(FLAME_COLORS[random:NextInteger(1, #FLAME_COLORS)], Enum.Material.Neon, Workspace)
	flame.Name = "Flame"
	flame.CastShadow = false
	flame.Size = Vector3.one * random:NextNumber(0.45, 0.75)
	local offset = Vector3.new(random:NextNumber(-0.4, 0.4), 0.35, random:NextNumber(-0.4, 0.4))
	flame.CFrame = CFrame.new(ground + offset)
		* CFrame.Angles(math.rad(45), random:NextNumber(0, math.pi), math.rad(35))
	local tween = TweenService:Create(flame, FLAME_TWEEN, {
		Size = Vector3.one * 0.05,
		CFrame = flame.CFrame + Vector3.yAxis * 1.3,
	})
	tween.Completed:Once(function()
		flame:Destroy()
	end)
	tween:Play()
end

local function leaveTrail(follower: Follower, ground: Vector3)
	if not follower.model:GetAttribute("FireTrail") then
		return
	end
	local last = follower.flameAt
	local distance = if last then flat(ground - last).Magnitude else math.huge
	if distance >= FLAME_SPACING then
		follower.flameAt = ground
		if distance < SNAP_DISTANCE then
			dropFlame(ground)
		end
	end
end

-- `ground` é o ponto no chão; quem voa fica acima dele e não pula.
local function pose(follower: Follower, ground: Vector3, hop: number, dt: number)
	local y = ground.Y + hop
	if follower.flies then
		local goal = ground.Y + follower.flyHeight
		local current = follower.flightY or goal
		-- Teleporte para outro andar: vai direto.
		current = if math.abs(goal - current) > SNAP_DISTANCE
			then goal
			else current + (goal - current) * math.min(1, FLY_CLIMB_RATE * dt)
		follower.flightY = current
		y = current + math.sin(os.clock() / FLY_BOB_SECONDS * 2 * math.pi + follower.phase) * FLY_BOB
	end
	follower.model:PivotTo(CFrame.new(ground.X, y, ground.Z) * CFrame.Angles(0, follower.yaw, 0))
end

local function place(follower: Follower, position: Vector3, hop: number, dt: number)
	local grounded = Vector3.new(position.X, groundHeight(position), position.Z)
	follower.position = grounded
	pose(follower, grounded, hop, dt)
	leaveTrail(follower, follower.model:GetPivot().Position)
end

local function turnTo(follower: Follower, direction: Vector3, dt: number)
	if direction.Magnitude < 0.01 then
		return
	end
	local goal = math.atan2(-direction.X, -direction.Z)
	local difference = (goal - follower.yaw + math.pi) % (2 * math.pi) - math.pi
	follower.yaw += difference * math.min(1, TURN_SPEED * dt)
end

-- Devolve true quando chega.
local function walk(follower: Follower, position: Vector3, goal: Vector3, speed: number, dt: number): boolean
	local offset = flat(goal - position)
	local step = math.min(speed * dt, offset.Magnitude)
	if step < 1e-3 then
		place(follower, position, 0, dt)
		return true
	end
	CreatureAnimator.play(follower.model, "move")
	turnTo(follower, offset, dt)
	follower.walked += step
	-- Quem tem animação de andar não precisa do pulinho.
	local hop = if follower.model:GetAttribute("Rig")
		then 0
		else math.abs(math.sin(follower.walked / HOP_LENGTH * math.pi)) * HOP_HEIGHT
	place(follower, position + offset.Unit * step, hop, dt)
	return false
end

local function attack(follower: Follower, position: Vector3, from: CFrame, dt: number)
	follower.following = true -- ao terminar, volta direto para o dono
	follower.wanderGoal = nil
	local goal = from.Position - flat(from.LookVector) * follower.attackGap
	if (flat(goal - position)).Magnitude > 0.1 then
		walk(follower, position, goal, ATTACK_SPEED, dt)
		return
	end
	CreatureAnimator.play(follower.model, "attack")
	turnTo(follower, flat(from.LookVector), dt)
	-- Quem tem animação de ataque não precisa da investida.
	local lunge = if follower.model:GetAttribute("Rig") then 0 else math.max(0, math.sin(os.clock() * 2 * math.pi)) * LUNGE
	pose(follower, position + flat(from.LookVector) * lunge, 0, dt)
end

local function follow(follower: Follower, position: Vector3, root: BasePart, dt: number)
	local now = os.clock()
	local offset = flat(root.Position - position)
	local distance = offset.Magnitude
	local ownerSpeed = flat(root.AssemblyLinearVelocity).Magnitude

	if not follower.following and distance > FOLLOW_START then
		local reactAt = follower.reactAt or now + REACT_SECONDS
		follower.reactAt = reactAt
		follower.following = now >= reactAt
	end
	-- Quem alcança o dono em movimento continua em "move": só para quando ele para.
	if follower.following then
		follower.reactAt = nil
		follower.wanderGoal = nil
		if distance > FOLLOW_STOP then
			local goal = root.Position - offset.Unit * (FOLLOW_STOP - 0.1)
			walk(follower, position, goal, ownerSpeed + (distance - FOLLOW_STOP) * CATCH_UP + 2, dt)
			return
		elseif ownerSpeed > 1 then
			place(follower, position, 0, dt)
			return
		end
		follower.following = false
		follower.wanderAt = now + random:NextNumber(WANDER_WAIT_MIN, WANDER_WAIT_MAX)
	end

	local goal = follower.wanderGoal
	if goal then
		if walk(follower, position, goal, WANDER_SPEED, dt) then
			follower.wanderGoal = nil
			follower.wanderAt = now + random:NextNumber(WANDER_WAIT_MIN, WANDER_WAIT_MAX)
		end
		return
	elseif now >= follower.wanderAt then
		local angle = random:NextNumber(0, 2 * math.pi)
		local radius = random:NextNumber(WANDER_MIN, WANDER_MAX)
		follower.wanderGoal = root.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * radius
	end
	CreatureAnimator.play(follower.model, "look")
	place(follower, position, 0, dt)
end

local function update(follower: Follower, dt: number)
	local root = getRoot(follower.model)
	if not root then
		return
	end
	local position = follower.position
	local from = follower.model:GetAttribute("AttackFrom")
	local anchor = if typeof(from) == "CFrame" then from.Position else root.Position
	if not position or (flat(anchor - position).Magnitude > SNAP_DISTANCE and typeof(from) ~= "CFrame") then
		follower.following = false
		follower.wanderGoal = nil
		-- Da altura do dono: a anterior pode ser de outro lugar.
		place(follower, (root.CFrame * CFrame.new(3, 0, 3)).Position, 0, dt)
	elseif typeof(from) == "CFrame" then
		attack(follower, position, from, dt)
	else
		follow(follower, position, root, dt)
	end
end

function Followers.start()
	local folder = Workspace:WaitForChild("Followers")
	local function add(model: Instance)
		if model:IsA("Model") then
			local id = model:GetAttribute("Rig")
			local mesh = if type(id) == "string" then CreatureMeshConfig[id] else nil
			followers[model] = {
				model = model,
				position = nil,
				flies = model:GetAttribute("Flies") == true,
				flyHeight = if mesh and mesh.flyHeight then mesh.flyHeight else FLY_HEIGHT,
				attackGap = if mesh and mesh.attackGap then mesh.attackGap else 0,
				flightY = nil,
				phase = random:NextNumber(0, 2 * math.pi),
				yaw = 0,
				following = false,
				reactAt = nil,
				wanderGoal = nil,
				wanderAt = 0,
				walked = 0,
				flameAt = nil,
			}
		end
	end
	folder.ChildAdded:Connect(add)
	folder.ChildRemoved:Connect(function(model: Instance)
		followers[model :: Model] = nil
	end)
	for _, model in folder:GetChildren() do
		add(model)
	end

	RunService.Heartbeat:Connect(function(dt: number)
		local characters = {}
		for _, player in Players:GetPlayers() do
			if player.Character then
				table.insert(characters, player.Character)
			end
		end
		rayParams.FilterDescendantsInstances = characters
		for _, follower in followers do
			update(follower, dt)
		end
	end)
end

return Followers
