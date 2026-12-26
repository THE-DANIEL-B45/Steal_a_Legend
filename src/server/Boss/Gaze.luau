--!strict
-- Ataque 2: rochas caem e, em seguida, um raio sai da Medusa para todos os lados. Vira pedra quem
-- não tem nada entre ele e o centro; rochas e outros jogadores protegem.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local BossConfig = require(Shared.Config.BossConfig)
local BossMath = require(Shared.BossMath)
local FightState = require(script.Parent.FightState)
local petrify = require(script.Parent.petrify)

local HIT_MARGIN = 1 -- além das bordas da rocha
local random = Random.new()

-- Espalhadas em volta da Medusa, para sempre haver uma ao alcance de todos.
local function choosePositions(count: number): { BossMath.Point }
	local points = {}
	local start = random:NextNumber(0, 2 * math.pi)
	local step = 2 * math.pi / count
	for index = 1, count do
		local angle = start + step * (index + random:NextNumber(-0.25, 0.25))
		local distance = random:NextNumber(BossConfig.rockMinDistance, BossConfig.rockMaxDistance)
		table.insert(points, BossMath.pointAt(angle, distance))
	end
	return points
end

local function createRock(cframe: CFrame): Part
	local rock = Instance.new("Part")
	rock.Name = "Rock"
	rock.Anchored = true
	rock.CanCollide = false
	rock.Size = Vector3.new(BossConfig.rockWidth, BossConfig.rockHeight, BossConfig.rockDepth)
	rock.Color = Color3.fromRGB(110, 105, 100)
	rock.Material = Enum.Material.Slate
	rock.CFrame = cframe + Vector3.yAxis * BossConfig.rockFallHeight
	return rock
end

local function fall(rock: Part, goal: CFrame)
	local startedAt = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.Heartbeat:Connect(function()
		local progress = math.min((os.clock() - startedAt) / BossConfig.rockFallSeconds, 1)
		if rock.Parent then
			rock.CFrame = goal + Vector3.yAxis * BossConfig.rockFallHeight * (1 - progress ^ 2)
		end
		if progress == 1 or not rock.Parent then
			connection:Disconnect()
		end
	end)
end

local function crush(fight: FightState.Fight, rocks: { Part })
	for _, entry in FightState.getAlive(fight) do
		for _, rock in rocks do
			local offset = rock.CFrame:PointToObjectSpace(entry.living.root.Position)
			if
				math.abs(offset.X) <= rock.Size.X / 2 + HIT_MARGIN
				and math.abs(offset.Z) <= rock.Size.Z / 2 + HIT_MARGIN
			then
				FightState.hurt(fight, entry.fighter.player, entry.living.root.Position - rock.Position)
				break
			end
		end
	end
	for _, rock in rocks do
		rock.CanCollide = true
	end
end

local function fireBeam(fight: FightState.Fight)
	local alive = FightState.getAlive(fight)
	local targets: { Instance } = { fight.rocks }
	for _, entry in alive do
		table.insert(targets, entry.living.character)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = targets

	-- Decide todos antes de derrubar alguém: quem cai ainda protegeu quem estava atrás.
	local exposed = {}
	for _, entry in alive do
		local position = entry.living.root.Position
		local from = Vector3.new(fight.arena.center.X, position.Y, fight.arena.center.Z)
		local hit = Workspace:Raycast(from, position - from, params)
		if not hit or hit.Instance:IsDescendantOf(entry.living.character) then
			table.insert(exposed, { player = entry.fighter.player, direction = position - from })
		end
	end
	for _, target in exposed do
		FightState.hurt(fight, target.player, target.direction, BossConfig.petrifySeconds)
		petrify(fight, target.player, BossConfig.petrifySeconds)
	end
end

local function run(fight: FightState.Fight)
	local center = fight.arena.center
	local count = math.clamp(
		#FightState.getAlive(fight) + 2,
		BossConfig.rockMinCount,
		BossConfig.rockMaxCount
	)
	local positions: { Vector3 } = {}
	for _, point in choosePositions(count) do
		table.insert(positions, center + Vector3.new(point.x, 0, point.z))
	end
	FightState.sendAttack(fight, { kind = "gaze", startsAt = Workspace:GetServerTimeNow(), rocks = positions })

	task.wait(BossConfig.rockLandSeconds - BossConfig.rockFallSeconds)
	local rocks: { Part } = {}
	for _, position in positions do
		local goal = CFrame.lookAt(position, center) + Vector3.yAxis * BossConfig.rockHeight / 2
		local rock = createRock(goal)
		rock.Parent = fight.rocks
		table.insert(rocks, rock)
		fall(rock, goal)
	end
	task.wait(BossConfig.rockFallSeconds)
	crush(fight, rocks)

	task.wait(BossConfig.gazeSeconds - BossConfig.rockLandSeconds)
	fireBeam(fight)
	task.wait(1)
	for _, rock in rocks do
		rock:Destroy()
		task.wait(BossConfig.rockFadeSeconds / #rocks)
	end
	task.wait(BossConfig.gazeRestSeconds)
end

return run
