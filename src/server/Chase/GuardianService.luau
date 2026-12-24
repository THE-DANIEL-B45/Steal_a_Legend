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
local WorldConfig = require(Shared.Config.WorldConfig)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local Contracts = require(script.Parent.Parent.Contracts)
local getLiving = require(script.Parent.getLiving)

type Run = { player: Player, hits: number }

type Guardian = {
	regionId: number,
	model: Model,
	home: CFrame,
	position: Vector3,
	state: "asleep" | "waking" | "awake",
	wakesAt: number, -- os.clock()
	queue: { Run },
	current: Run?,
	rushing: boolean, -- avançando até ficar recoverDistance atrás do alvo
	eggPosition: Vector3, -- último lugar em que o alvo estava com o ovo
}

local GuardianService = {}

local services: Contracts.Services
local guardians: { Guardian } = {}

local function flatten(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

local function clampToCorridor(position: Vector3): Vector3
	local halfWidth = WorldConfig.corridorWidth / 2 - GuardianConfig.corridorMargin
	local length = #RegionConfig * WorldConfig.regionLength
	return Vector3.new(
		math.clamp(position.X, -halfWidth, halfWidth),
		0,
		math.clamp(position.Z, -length + GuardianConfig.corridorMargin, -GuardianConfig.corridorMargin)
	)
end

-- Anda até `stopDistance` do destino. Devolve true quando chega.
local function moveTowards(guardian: Guardian, goal: Vector3, maxStep: number, stopDistance: number): boolean
	local offset = flatten(goal - guardian.position)
	local remaining = offset.Magnitude - stopDistance
	if remaining <= 0 then
		return true
	end
	local direction = offset.Unit
	guardian.position = clampToCorridor(guardian.position + direction * math.min(maxStep, remaining))
	local position = guardian.position + Vector3.yAxis * guardian.home.Y
	guardian.model:PivotTo(CFrame.lookAt(position, position + direction))
	return maxStep >= remaining
end

local function goToSleep(guardian: Guardian)
	guardian.state = "asleep"
	guardian.position = flatten(guardian.home.Position)
	guardian.model:PivotTo(guardian.home)
end

local function clearCurrent(guardian: Guardian)
	local run = guardian.current
	if run then
		guardian.current = nil
		Remotes.event("ChaseChanged"):FireClient(run.player, nil)
	end
end

-- Quem está com o ovo no chão espera na fila até pegá-lo de novo.
local function chooseNext(guardian: Guardian, rushIfFar: boolean)
	for index, run in guardian.queue do
		local living = services.EggService.isCarrying(run.player) and getLiving(run.player)
		if living then
			table.remove(guardian.queue, index)
			local distance = flatten(living.root.Position - guardian.position).Magnitude
			guardian.current = run
			guardian.rushing = rushIfFar and distance > GuardianConfig.recoverDistance
			guardian.eggPosition = living.root.Position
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
		services.CombatService.knockDown(run.player, direction)
	end
end

local function chase(guardian: Guardian, run: Run, dt: number)
	local player = run.player
	if not services.EggService.isCarrying(player) then
		moveTowards(guardian, guardian.eggPosition, GuardianConfig.rushSpeed * dt, GuardianConfig.hitDistance)
		return
	end
	local living = getLiving(player)
	-- Nestes casos EggService encerra a fuga no mesmo quadro ou no próximo.
	if not living or services.WorldService.isInSafeZone(living.root.Position) then
		return
	end
	local target = living.root.Position
	guardian.eggPosition = target

	if guardian.rushing then
		-- Atrás é para o fundo do corredor, longe da zona segura.
		local behind = clampToCorridor(target - Vector3.zAxis * GuardianConfig.recoverDistance)
		guardian.rushing = not moveTowards(guardian, behind, GuardianConfig.rushSpeed * dt, 0)
		return
	end

	local velocidade = services.SpeedService.getVelocidade(player)
	local requirement = RegionConfig[guardian.regionId].requirement
	local canHit = velocidade < requirement
	local offset = flatten(target - guardian.position)
	local distance = offset.Magnitude
	if canHit and distance <= GuardianConfig.hitDistance then
		hit(run, offset)
		return
	end
	local speed =
		Formulas.guardianSpeed(services.SpeedService.getWalkSpeed(player), velocidade, requirement, distance)
	moveTowards(guardian, target, speed * dt, if canHit then 0 else GuardianConfig.pressureDistance)
end

local function update(guardian: Guardian, dt: number)
	if guardian.state == "asleep" then
		return
	end
	if guardian.state == "waking" then
		if os.clock() < guardian.wakesAt then
			return
		end
		guardian.state = "awake"
		chooseNext(guardian, false)
	elseif not guardian.current then
		chooseNext(guardian, true)
	end

	local run = guardian.current
	if run then
		chase(guardian, run, dt)
	elseif moveTowards(guardian, guardian.home.Position, GuardianConfig.rushSpeed * dt, 0) and #guardian.queue == 0 then
		goToSleep(guardian)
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
			wakesAt = 0,
			queue = {},
			current = nil,
			rushing = false,
			eggPosition = home.Position,
		}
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
	local run: Run = { player = player, hits = 0 }
	if guardian.state == "awake" and not guardian.current then
		-- Se o ovo perseguido acabou de mudar de dono, o guardião segue atrás do mesmo ovo,
		-- na frente de quem já esperava na fila.
		table.insert(guardian.queue, 1, run)
	else
		table.insert(guardian.queue, run)
	end
	if guardian.state == "asleep" then
		guardian.state = "waking"
		guardian.wakesAt = os.clock() + GuardianConfig.wakeSeconds
	end
end

function GuardianService.eggRecovered(player: Player, regionId: number)
	local guardian = guardians[regionId]
	local run = guardian.current
	if run and run.player == player then
		guardian.rushing = true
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

function GuardianService.resetAll()
	for _, guardian in guardians do
		clearCurrent(guardian)
		table.clear(guardian.queue)
		goToSleep(guardian)
	end
end

return GuardianService
