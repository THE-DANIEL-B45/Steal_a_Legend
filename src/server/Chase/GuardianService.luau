--!strict
-- Um guardião por região, movido pelo servidor.
--
-- EggService avisa quando uma fuga começa, continua ou termina. Esses avisos só mudam o estado;
-- quem move o guardião e escolhe o próximo alvo é sempre o Heartbeat. Assim returnEgg pode
-- chamar eggGone no meio de uma atualização sem formar um ciclo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local GuardianConfig = require(Shared.Config.GuardianConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local Contracts = require(script.Parent.Parent.Contracts)
local getLiving = require(script.Parent.getLiving)
local Charge = require(script.Parent.Charge)
local Parade = require(script.Parent.Parade)
local Portals = require(script.Parent.Portals)
local Rocks = require(script.Parent.Rocks)
local Tentacles = require(script.Parent.Tentacles)
local Venom = require(script.Parent.Venom)
local corridor = require(script.Parent.corridor)

-- Habilidades que acontecem enquanto o guardião continua correndo, pelo número da região.
local RUNNING_ABILITIES: { [number]: { module: any, config: any } } = {
	[GuardianConfig.rocks.regionId] = { module = Rocks, config = GuardianConfig.rocks },
	[GuardianConfig.tentacles.regionId] = { module = Tentacles, config = GuardianConfig.tentacles },
	[GuardianConfig.venom.regionId] = { module = Venom, config = GuardianConfig.venom },
	[GuardianConfig.portals.regionId] = { module = Portals, config = GuardianConfig.portals },
	[GuardianConfig.parade.regionId] = { module = Parade, config = GuardianConfig.parade },
}

type Run = {
	player: Player,
	hits: number,
	chaseAt: number?, -- os.clock(); roubo com o guardião no ninho: ele leva um instante para reagir
}

type Guardian = {
	regionId: number,
	model: Model,
	home: CFrame,
	position: Vector3,
	state: "asleep" | "awake",
	queue: { Run },
	current: Run?,
	rushing: boolean, -- avançando até ficar recoverSeconds atrás do alvo
	pouncing: boolean, -- saltando sobre o alvo: o golpe é certo
	charge: Charge.Charge?,
	volleys: { any }, -- ataques de RUNNING_ABILITIES em andamento
	nextAbilityAt: number, -- os.clock()
	restUntil: number, -- os.clock(); parado enquanto a animação do golpe termina
}

local GuardianService = {}

local services: Contracts.Services
local guardians: { Guardian } = {}

local function flatten(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

-- Anda até `stopDistance` do destino. Devolve true quando chega.
local function moveTowards(guardian: Guardian, goal: Vector3, maxStep: number, stopDistance: number): boolean
	local offset = flatten(goal - guardian.position)
	local remaining = offset.Magnitude - stopDistance
	if remaining <= 0 then
		return true
	end
	local direction = offset.Unit
	guardian.position = corridor.clamp(guardian.position + direction * math.min(maxStep, remaining), GuardianConfig.corridorMargin)
	local position = guardian.position + Vector3.yAxis * guardian.home.Y
	guardian.model:PivotTo(CFrame.lookAt(position, position + direction))
	return maxStep >= remaining
end

-- "asleep", "awake" ou "chasing": os clientes tocam os sons por ele (client/World/GuardianSounds).
local function showMood(guardian: Guardian, mood: string)
	guardian.model:SetAttribute("Mood", mood)
end

local function goToSleep(guardian: Guardian)
	guardian.state = "asleep"
	showMood(guardian, "asleep")
	guardian.position = flatten(guardian.home.Position)
	guardian.model:PivotTo(guardian.home)
end

local function getFirstDelay(regionId: number): number
	local running = RUNNING_ABILITIES[regionId]
	return if running then running.config.firstDelaySeconds else GuardianConfig.charge.firstDelaySeconds
end

-- "warning" ou "running": client/World/GuardianView escolhe a animação por ela.
local function showCharge(guardian: Guardian)
	local charge = guardian.charge
	guardian.model:SetAttribute("Charge", if charge and charge.phase ~= "resting" then charge.phase else nil)
end

local function stopCharge(guardian: Guardian)
	if guardian.charge then
		Charge.stop(guardian.charge)
		guardian.charge = nil
		showCharge(guardian)
	end
end

local function clearCurrent(guardian: Guardian)
	stopCharge(guardian)
	guardian.pouncing = false
	table.clear(guardian.volleys)
	local run = guardian.current
	if run then
		guardian.current = nil
		showMood(guardian, "awake")
		-- A noite e o chefe teleportam o jogador logo depois disto.
		services.CombatService.releaseHold(run.player)
		Remotes.event("ChaseChanged"):FireClient(run.player, nil)
	end
end

local function getRecoverDistance(guardian: Guardian, player: Player): number
	return services.SpeedService.getWalkSpeed(player) * GuardianConfig.recoverSeconds + GuardianConfig.hitDistances[guardian.regionId]
end

-- Quem está com o ovo no chão espera na fila até pegá-lo de novo.
local function chooseNext(guardian: Guardian)
	for index, run in guardian.queue do
		local ready = not run.chaseAt or os.clock() >= run.chaseAt
		local living = ready and services.EggService.isCarrying(run.player) and getLiving(run.player)
		if living then
			table.remove(guardian.queue, index)
			local distance = flatten(living.root.Position - guardian.position).Magnitude
			guardian.current = run
			showMood(guardian, "chasing")
			guardian.nextAbilityAt = os.clock() + getFirstDelay(guardian.regionId)
			-- Quem acabou de roubar no ninho mantém a vantagem que abriu.
			guardian.rushing = not run.chaseAt and distance > getRecoverDistance(guardian, run.player)
			run.chaseAt = nil
			Remotes.event("ChaseChanged"):FireClient(run.player, guardian.regionId)
			return
		end
	end
end

local function hit(run: Run, direction: Vector3)
	run.hits += 1
	if run.hits >= GuardianConfig.hitsToReturnEgg then
		services.EggService.returnEgg(run.player)
	else
		services.EggService.dropEgg(run.player)
	end
	services.CombatService.knockDown(run.player, direction)
end

-- Golpe do próprio guardião ou da habilidade dele, e não de um raio.
local function attack(guardian: Guardian, run: Run, direction: Vector3)
	guardian.model:SetAttribute("AttackedAt", os.clock())
	if GuardianConfig.models[guardian.regionId] then
		guardian.restUntil = os.clock() + GuardianConfig.attackSeconds
	end
	hit(run, direction)
end

local function updateCharge(guardian: Guardian, run: Run, charge: Charge.Charge, target: Vector3, dt: number)
	local over = Charge.advance(charge)
	showCharge(guardian)
	if over then
		guardian.charge = nil
		guardian.nextAbilityAt = os.clock() + GuardianConfig.charge.cooldownSeconds
	elseif charge.phase == "running" then
		local offset = flatten(target - guardian.position)
		local step = services.SpeedService.getWalkSpeed(run.player) * GuardianConfig.charge.speedScale * dt
		if Charge.hits(charge, offset, step) then
			stopCharge(guardian)
			attack(guardian, run, offset)
		else
			moveTowards(guardian, guardian.position + charge.direction * step, step, 0)
		end
	end
end

-- Devolve true quando o perseguido foi golpeado ou vai ser, pelo salto.
local function updateAbility(guardian: Guardian, run: Run, root: BasePart): boolean
	local ability = RUNNING_ABILITIES[guardian.regionId]
	if not ability then
		return false
	end
	local player = run.player
	for index = #guardian.volleys, 1, -1 do
		local outcome, vector = ability.module.update(guardian.volleys[index], player, root, guardian.position)
		if outcome == "hit" then
			table.clear(guardian.volleys)
			attack(guardian, run, vector)
			return true
		elseif outcome == "caught" then
			table.clear(guardian.volleys)
			guardian.pouncing = true
			return true
		elseif outcome == "grab" then
			services.CombatService.hold(player, vector, ability.config.holdSeconds)
		elseif outcome == "over" then
			table.remove(guardian.volleys, index)
		end
	end
	if os.clock() >= guardian.nextAbilityAt and not services.CombatService.isHeld(player) then
		guardian.nextAbilityAt = os.clock() + ability.config.intervalSeconds
		local volley = ability.module.start(player, root, guardian.position, services.SpeedService.getWalkSpeed(player), guardian.model)
		if volley then
			table.insert(guardian.volleys, volley)
		end
	end
	return false
end

local function chase(guardian: Guardian, run: Run, dt: number)
	local player = run.player
	if not services.EggService.isCarrying(player) then
		-- O ovo caiu: a fuga espera na fila, com os golpes já contados, e o guardião fica livre.
		clearCurrent(guardian)
		table.insert(guardian.queue, run)
		return
	end
	local living = getLiving(player)
	-- Nestes casos EggService encerra a fuga no mesmo quadro ou no próximo.
	if not living or services.WorldService.isInSafeZone(living.root.Position) then
		return
	end
	local target = living.root.Position

	if guardian.charge then
		updateCharge(guardian, run, guardian.charge, target, dt)
		return
	end
	if guardian.rushing then
		-- Atrás é para o fundo do corredor, longe da zona segura.
		local behind = corridor.clamp(target - Vector3.zAxis * getRecoverDistance(guardian, player), GuardianConfig.corridorMargin)
		guardian.rushing = not moveTowards(guardian, behind, GuardianConfig.rushSpeed * dt, 0)
		return
	end

	if guardian.pouncing then
		if moveTowards(guardian, target, GuardianConfig.rushSpeed * dt, GuardianConfig.hitDistances[guardian.regionId]) then
			guardian.pouncing = false
			attack(guardian, run, flatten(target - guardian.position))
		end
		return
	end

	if updateAbility(guardian, run, living.root) then
		return
	end

	local velocidade = services.SpeedService.getChaseVelocidade(player)
	local requirement = RegionConfig[guardian.regionId].requirement
	local offset = flatten(target - guardian.position)
	if offset.Magnitude <= GuardianConfig.hitDistances[guardian.regionId] then
		attack(guardian, run, offset)
		return
	end
	local walkSpeed = services.SpeedService.getWalkSpeed(player)
	if
		guardian.regionId == GuardianConfig.charge.regionId
		and os.clock() >= guardian.nextAbilityAt
		and offset.Magnitude <= Charge.reach(walkSpeed)
	then
		guardian.charge = Charge.start(guardian.position, offset.Unit, walkSpeed, guardian.model.Parent :: Instance)
		showCharge(guardian)
		return
	end
	local speed = Formulas.guardianSpeed(walkSpeed, velocidade, requirement)
	moveTowards(guardian, target, speed * dt, 0)
end

local function update(guardian: Guardian, dt: number)
	if guardian.state == "asleep" or os.clock() < guardian.restUntil then
		return
	end
	if not guardian.current then
		chooseNext(guardian)
	end

	local run = guardian.current
	if run then
		chase(guardian, run, dt)
	elseif moveTowards(guardian, guardian.home.Position, GuardianConfig.rushSpeed * dt, 0) then
		if #guardian.queue == 0 then
			goToSleep(guardian)
		else
			guardian.model:PivotTo(guardian.home)
		end
	end
end

function GuardianService.init(allServices: Contracts.Services)
	services = allServices
end

function GuardianService.start()
	local folder = Instance.new("Folder")
	folder.Name = "Guardians"
	folder.Parent = Workspace
	for regionId in RegionConfig do
		local home = services.WorldService.getGuardianCFrame(regionId)
		local guardian: Guardian = {
			regionId = regionId,
			model = services.ModelService.createGuardian(regionId),
			home = home,
			position = flatten(home.Position),
			state = "asleep",
			queue = {},
			current = nil,
			rushing = false,
			pouncing = false,
			charge = nil,
			volleys = {},
			nextAbilityAt = 0,
			restUntil = 0,
		}
		guardian.model:SetAttribute("RegionId", regionId)
		goToSleep(guardian)
		guardian.model.Parent = folder
		guardians[regionId] = guardian
	end

	RunService.Heartbeat:Connect(function(dt: number)
		for _, guardian in guardians do
			update(guardian, dt)
		end
	end)
end

function GuardianService.eggStolen(player: Player, regionId: number)
	local guardian = guardians[regionId]
	local isHome = not guardian.current and (guardian.position - flatten(guardian.home.Position)).Magnitude < 1
	local run: Run = {
		player = player,
		hits = 0,
		chaseAt = if isHome then os.clock() + GuardianConfig.wakeSeconds else nil,
	}
	if not isHome and not guardian.current then
		-- Se o ovo perseguido acabou de mudar de dono, o guardião segue atrás do mesmo ovo,
		-- na frente de quem já esperava na fila.
		table.insert(guardian.queue, 1, run)
	else
		table.insert(guardian.queue, run)
	end
	if guardian.state == "asleep" then
		guardian.state = "awake"
		showMood(guardian, "awake")
	end
end

function GuardianService.eggGone(player: Player, regionId: number)
	local guardian = guardians[regionId]
	local current = guardian.current
	if current and current.player == player then
		clearCurrent(guardian)
		return
	end
	for index, run in guardian.queue do
		if run.player == player then
			table.remove(guardian.queue, index)
			return
		end
	end
end

local function findRun(player: Player): Run?
	for _, guardian in guardians do
		if guardian.current and guardian.current.player == player then
			return guardian.current
		end
		for _, run in guardian.queue do
			if run.player == player then
				return run
			end
		end
	end
	return nil
end

function GuardianService.strike(player: Player, direction: Vector3)
	local run = findRun(player)
	if run and services.EggService.isCarrying(player) then
		hit(run, direction)
	else
		services.CombatService.knockDown(player, direction)
	end
end

function GuardianService.resetAll()
	for _, guardian in guardians do
		clearCurrent(guardian)
		table.clear(guardian.queue)
		goToSleep(guardian)
	end
end

return GuardianService
