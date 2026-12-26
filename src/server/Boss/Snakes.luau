--!strict
-- Ataque 3: serpentes que perseguem os jogadores até morrerem.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local BossConfig = require(ReplicatedStorage.Shared.Config.BossConfig)
local FightState = require(script.Parent.FightState)

local SIZE = Vector3.new(3, 2.6, 6) -- área que recebe os tiros, maior que o desenho
local random = Random.new()

local Snakes = {}

local function weld(root: BasePart, size: Vector3, offset: CFrame, color: Color3)
	local part = Instance.new("Part")
	part.Size = size
	part.CFrame = root.CFrame * offset
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	local constraint = Instance.new("WeldConstraint")
	constraint.Part0 = root
	constraint.Part1 = part
	constraint.Parent = part
	part.Parent = root
end

-- Só a raiz é ancorada e movida: o resto vai junto, preso nela.
local function create(position: Vector3): Part
	local root = Instance.new("Part")
	root.Name = "Snake"
	root.Anchored = true
	root.CanCollide = false
	root.CanTouch = false
	root.Transparency = 1
	root.Size = SIZE
	root.CFrame = CFrame.new(position)
	local green = Color3.fromRGB(70, 160, 80)
	weld(root, Vector3.new(1.3, 1.1, 5), CFrame.new(0, -0.7, 0.4), green)
	weld(root, Vector3.new(1.7, 1.4, 1.6), CFrame.new(0, 0.3, -2.1), green)
	weld(root, Vector3.new(1.8, 0.3, 0.3), CFrame.new(0, 0.6, -2.85), Color3.fromRGB(230, 40, 40))
	return root
end

-- Completa até 4 por jogador vivo.
function Snakes.run(fight: FightState.Fight)
	FightState.sendAttack(fight, { kind = "snakes", startsAt = Workspace:GetServerTimeNow() })
	for _, entry in FightState.getAlive(fight) do
		local count = 0
		for _, snake in fight.snakes do
			if snake.target == entry.fighter then
				count += 1
			end
		end
		local toPlayer = entry.living.root.Position - fight.arena.center
		for index = count + 1, BossConfig.snakesPerPlayer do
			-- Em leque, do lado da Medusa em que o jogador está.
			local angle = math.atan2(toPlayer.X, toPlayer.Z)
				+ (index - (BossConfig.snakesPerPlayer + 1) / 2) * 0.35
				+ random:NextNumber(-0.05, 0.05)
			local offset = Vector3.new(math.sin(angle), 0, math.cos(angle)) * (BossConfig.bossRadius + 4)
			local root = create(fight.arena.center + offset + Vector3.yAxis * SIZE.Y / 2)
			root.Parent = fight.snakesFolder
			table.insert(fight.snakes, { root = root, health = BossConfig.snakeHealth, target = entry.fighter })
		end
	end
	task.wait(BossConfig.snakesRestSeconds)
end

function Snakes.remove(fight: FightState.Fight, snake: FightState.Snake)
	local index = table.find(fight.snakes, snake)
	if index then
		table.remove(fight.snakes, index)
		snake.root:Destroy()
	end
end

-- Devolve true quando a serpente existe e levou o tiro.
function Snakes.shoot(fight: FightState.Fight, part: Instance): boolean
	for _, snake in fight.snakes do
		if snake.root == part then
			snake.health -= 1
			if snake.health <= 0 then
				Snakes.remove(fight, snake)
			end
			return true
		end
	end
	return false
end

function Snakes.step(fight: FightState.Fight, dt: number)
	local alive = FightState.getAlive(fight)
	if #alive == 0 then
		return
	end
	local positions: { [FightState.Fighter]: Vector3 } = {}
	for _, entry in alive do
		positions[entry.fighter] = entry.living.root.Position
	end
	local now = os.clock()
	for index, snake in fight.snakes do
		local target = snake.target
		if not positions[target] then
			-- O alvo morreu ou saiu: passa para outro.
			target = alive[random:NextInteger(1, #alive)].fighter
			snake.target = target
		end
		local position = snake.root.Position
		local offset = (positions[target] - position) * Vector3.new(1, 0, 1)
		local distance = offset.Magnitude
		if distance <= BossConfig.snakeBiteDistance then
			if now - target.bittenAt >= BossConfig.snakeBiteSeconds then
				target.bittenAt = now
				-- Sem derrubar: várias mordidas seguidas não deixariam o jogador reagir.
				FightState.damage(target.player)
			end
		else
			-- Balança para os lados e se afasta das vizinhas, para não virarem uma só.
			local direction = offset.Unit
			local side = Vector3.new(-direction.Z, 0, direction.X) * math.sin(now * 4 + index * 1.7) * 0.5
			local move = (direction + side).Unit * BossConfig.snakeSpeed * dt
			snake.root.CFrame = CFrame.lookAt(position + move, position + move + direction)
		end
	end
end

return Snakes
