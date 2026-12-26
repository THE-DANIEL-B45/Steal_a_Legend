--!strict
-- Move as criaturas seguidoras de todos os jogadores, sempre no chão e soltas do dono: elas
-- demoram um instante para reagir, passeiam em volta dele e correm até o que atacam.
-- É só visual: cada cliente move a própria cópia, e nenhuma regra depende da posição.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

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

type Follower = {
	model: Model,
	position: Vector3?, -- nil até o dono aparecer
	yaw: number,
	following: boolean,
	reactAt: number?,
	wanderGoal: Vector3?,
	wanderAt: number,
	walked: number,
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

local function place(follower: Follower, position: Vector3, hop: number)
	local grounded = Vector3.new(position.X, groundHeight(position), position.Z)
	follower.position = grounded
	follower.model:PivotTo(CFrame.new(grounded + Vector3.yAxis * hop) * CFrame.Angles(0, follower.yaw, 0))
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
		place(follower, position, 0)
		return true
	end
	turnTo(follower, offset, dt)
	follower.walked += step
	local hop = math.abs(math.sin(follower.walked / HOP_LENGTH * math.pi)) * HOP_HEIGHT
	place(follower, position + offset.Unit * step, hop)
	return false
end

local function attack(follower: Follower, position: Vector3, from: CFrame, dt: number)
	follower.following = true -- ao terminar, volta direto para o dono
	follower.wanderGoal = nil
	if (flat(from.Position - position)).Magnitude > 0.1 then
		walk(follower, position, from.Position, ATTACK_SPEED, dt)
		return
	end
	turnTo(follower, flat(from.LookVector), dt)
	local lunge = math.max(0, math.sin(os.clock() * 2 * math.pi)) * LUNGE
	follower.model:PivotTo(
		CFrame.new(position + flat(from.LookVector) * lunge) * CFrame.Angles(0, follower.yaw, 0)
	)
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
	if follower.following then
		follower.reactAt = nil
		follower.wanderGoal = nil
		if distance > FOLLOW_STOP then
			local goal = root.Position - offset.Unit * (FOLLOW_STOP - 0.1)
			walk(follower, position, goal, ownerSpeed + (distance - FOLLOW_STOP) * CATCH_UP + 2, dt)
			return
		elseif ownerSpeed > 1 then
			place(follower, position, 0)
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
	place(follower, position, 0)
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
		place(follower, (root.CFrame * CFrame.new(3, 0, 3)).Position, 0)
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
			followers[model] = {
				model = model,
				position = nil,
				yaw = 0,
				following = false,
				reactAt = nil,
				wanderGoal = nil,
				wanderAt = 0,
				walked = 0,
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
