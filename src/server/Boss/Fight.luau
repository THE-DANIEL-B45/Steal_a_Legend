--!strict
-- Uma luta com o chefe, do teleporte até sobrar só o resultado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local BossConfig = require(Shared.Config.BossConfig)
local Formulas = require(Shared.Formulas)
local PlayerConfig = require(Shared.Config.PlayerConfig)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)
local Arena = require(script.Parent.Arena)
local FightState = require(script.Parent.FightState)
local Gaze = require(script.Parent.Gaze)
local Snakes = require(script.Parent.Snakes)
local Tail = require(script.Parent.Tail)
local createSlingshot = require(script.Parent.createSlingshot)
local getLiving = require(script.Parent.Parent.Chase.getLiving)

local STATE_SECONDS = 0.25 -- entre envios da vida aos jogadores
local SHOT_TOLERANCE = 0.1 -- atraso de rede entre dois tiros
local SHOT_RADIUS = 1.2 -- folga para acertar as serpentes, que se movem
local ATTACKS = { Tail, Gaze, Snakes.run }

local Fight = {}

local function getIncome(creature: Types.Creature): number
	return Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
end

local function newFolder(name: string, parent: Instance): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function removeSlingshot(player: Player)
	for _, container in { player.Character, player:FindFirstChildOfClass("Backpack") } :: { Instance? } do
		local tool = container and container:FindFirstChild("Estilingue")
		if tool then
			tool:Destroy()
		end
	end
end

local function enter(services: Contracts.Services, arena: Arena.Arena, player: Player, spawn: CFrame): FightState.Fighter?
	local creature = services.TempleService.getBestCreature(player)
	if not creature then
		return nil
	end
	if not getLiving(player) then
		-- Morto bem na hora: nasce agora, em vez de perder a luta.
		pcall(player.LoadCharacterAsync, player)
	end
	local living = getLiving(player)
	if not living then
		return nil
	end
	-- Antes de sair do lugar: a arena conta como zona segura e entregaria o ovo.
	if services.EggService.getEggState(player) then
		services.EggService.returnEgg(player)
	end
	living.humanoid:UnequipTools()
	living.humanoid.Health = living.humanoid.MaxHealth
	services.SpeedService.setFixedWalkSpeed(player, PlayerConfig.baseWalkSpeed)
	services.TempleService.setFighter(player, creature)
	living.character:PivotTo(spawn * CFrame.new(0, 3.5, 0))
	local slingshot = createSlingshot()
	slingshot.Parent = player:FindFirstChildOfClass("Backpack")
	living.humanoid:EquipTool(slingshot)

	local income = getIncome(creature)
	local pet, shots = Formulas.bossDamage(income)
	return {
		player = player,
		character = living.character,
		spawn = spawn,
		income = income,
		petDamage = pet,
		shotDamage = shots * BossConfig.shotSeconds,
		alive = true,
		petHitsAt = nil,
		nextShotAt = 0,
		bittenAt = 0,
	}
end

-- nil quando ninguém pôde entrar.
function Fight.create(services: Contracts.Services, arena: Arena.Arena, players: { Player }): FightState.Fight?
	local fighters: { [Player]: FightState.Fighter } = {}
	local incomes: { number } = {}
	for index, player in players do
		local fighter = enter(services, arena, player, arena.spawns[(index - 1) % #arena.spawns + 1])
		if fighter then
			fighters[player] = fighter
			table.insert(incomes, fighter.income)
		end
	end
	if not next(fighters) then
		return nil
	end
	Arena.showBoss(arena, services.ModelService.createBoss())
	local health = Formulas.bossHealth(incomes)
	return {
		services = services,
		arena = arena,
		fighters = fighters,
		health = health,
		maxHealth = health,
		endsAt = Workspace:GetServerTimeNow() + BossConfig.fightSeconds,
		over = false,
		rocks = newFolder("Rocks", arena.model),
		snakesFolder = newFolder("Snakes", arena.model),
		snakes = {},
		restores = {},
	}
end

local function damage(fight: FightState.Fight, amount: number)
	fight.health = math.max(0, fight.health - amount)
	-- Folga para a soma de frações não deixar um resto invisível.
	if fight.health <= fight.maxHealth * 1e-9 then
		fight.health = 0
		fight.over = true
	end
end

local function stepPet(fight: FightState.Fight, fighter: FightState.Fighter, position: Vector3)
	local now = os.clock()
	local hitsAt = fighter.petHitsAt
	if not hitsAt then
		local offset = (position - fighter.spawn.Position) * Vector3.new(1, 0, 1)
		if offset.Magnitude >= BossConfig.petLeaveDistance then
			local center = fight.arena.center
			local side = (fighter.spawn.Position - center).Unit
			fight.services.TempleService.sendFollower(
				fighter.player,
				CFrame.lookAt(center + side * BossConfig.petRadius, center)
			)
			fighter.petHitsAt = now + BossConfig.petTravelSeconds
		end
	elseif now >= hitsAt then
		fighter.petHitsAt = hitsAt + BossConfig.petHitSeconds
		damage(fight, fighter.petDamage * BossConfig.petHitSeconds)
	end
end

local function die(fight: FightState.Fight, fighter: FightState.Fighter)
	fighter.alive = false
	fight.services.TempleService.setFighter(fighter.player, nil)
	FightState.sendState(fight)
end

-- Roda até a Medusa cair, o tempo acabar ou não sobrar ninguém.
function Fight.run(fight: FightState.Fight)
	FightState.sendState(fight)
	local attacks = task.spawn(function()
		task.wait(BossConfig.firstAttackSeconds)
		while true do
			for _, attack in ATTACKS do
				attack(fight)
			end
		end
	end)

	local sentAt, sentHealth = os.clock(), fight.health
	while not fight.over do
		local dt = task.wait()
		local alive: { [FightState.Fighter]: boolean } = {}
		for _, entry in FightState.getAlive(fight) do
			alive[entry.fighter] = true
			stepPet(fight, entry.fighter, entry.living.root.Position)
		end
		for _, fighter in fight.fighters do
			if fighter.alive and not alive[fighter] then
				die(fight, fighter)
			end
		end
		Snakes.step(fight, dt)
		if not next(alive) or Workspace:GetServerTimeNow() >= fight.endsAt then
			fight.over = true
		end
		if fight.health ~= sentHealth and (fight.over or os.clock() - sentAt >= STATE_SECONDS) then
			sentAt, sentHealth = os.clock(), fight.health
			FightState.sendState(fight)
		end
	end

	-- Pode já ter parado por um erro; ele não pode impedir os prêmios.
	pcall(task.cancel, attacks)
	fight.rocks:Destroy()
	fight.snakesFolder:Destroy()
	table.clear(fight.snakes)
end

function Fight.shoot(fight: FightState.Fight, player: Player, target: any): Types.Result
	local fighter = fight.fighters[player]
	local living = getLiving(player)
	if
		fight.over
		or not fighter
		or not fighter.alive
		or not living
		or fight.services.CombatService.isDown(player)
		or not living.character:FindFirstChild("Estilingue")
		or typeof(target) ~= "Vector3"
		or target ~= target -- NaN
	then
		return { ok = false }
	end
	local now = os.clock()
	if now < fighter.nextShotAt - SHOT_TOLERANCE then
		return { ok = false }
	end
	-- Conta do horário previsto: a tolerância não acumula tiros a mais.
	fighter.nextShotAt = math.max(fighter.nextShotAt, now - SHOT_TOLERANCE) + BossConfig.shotSeconds

	local from = living.root.Position + Vector3.yAxis * 1.5
	local offset = target - from
	if offset.Magnitude < 0.1 or offset.Magnitude > 1e5 then
		return { ok = false }
	end
	local ray = offset.Unit * BossConfig.shotRange
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { fight.arena.model }
	local hit = Workspace:Raycast(from, ray, params)
	if not hit or not (hit.Instance.Parent == fight.arena.hitboxes or hit.Instance.Parent == fight.snakesFolder) then
		params.FilterDescendantsInstances = { fight.snakesFolder }
		local reach = if hit then offset.Unit * hit.Distance else ray
		hit = Workspace:Spherecast(from, SHOT_RADIUS, reach, params) or hit
	end

	if hit and hit.Instance.Parent == fight.arena.hitboxes then
		damage(fight, fighter.shotDamage)
	elseif hit then
		Snakes.shoot(fight, hit.Instance)
	end
	local to = if hit then hit.Position else from + ray
	for other in fight.fighters do
		if other ~= player then
			Remotes.event("BossShot"):FireClient(other, from, to)
		end
	end
	return { ok = true }
end

-- Devolve o jogador ao jogo normal.
function Fight.leave(fight: FightState.Fight, player: Player)
	local services = fight.services
	if fight.restores[player] then
		fight.restores[player]()
	end
	removeSlingshot(player)
	player.ReplicationFocus = nil
	services.TempleService.setFighter(player, nil)
	services.SpeedService.setFixedWalkSpeed(player, nil)
	Remotes.event("BossFight"):FireClient(player, nil)
	local living = getLiving(player)
	if living then
		living.root.Anchored = false
		living.humanoid.Health = living.humanoid.MaxHealth
		services.WorldService.sendToBase(player)
	end
end

return Fight
