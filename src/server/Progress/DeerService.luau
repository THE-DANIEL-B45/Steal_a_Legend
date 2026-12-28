--!strict
-- Cervo Celestial (DeerConfig). Único dono de deer: em que ponto da história o jogador está.
--   waiting: ainda não viu a primeira cena
--   trial: domou o cervo por alguns minutos, com o dinheiro em dobro
--   ended: o tempo acabou; falta a despedida, na zona segura
--   gone: ele foi embora, e as cenas não voltam
--   kept: tem o passe, e o cervo é dele para sempre
-- As cenas são do cliente (client/World/DeerScene); o servidor diz quando começam e o que muda no fim.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local DeerConfig = require(Shared.Config.DeerConfig)
local Remotes = require(Shared.Remotes)
local StoreConfig = require(Shared.Config.StoreConfig)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)
local getLiving = require(script.Parent.Parent.Chase.getLiving)

local TICK_SECONDS = 0.25

type Scene = { kind: "arrive" | "leave", endsAt: number }
type State = {
	countedAt: number, -- até quando deer.seconds já foi descontado
	wasInBase: boolean,
	scene: Scene?,
	retryAt: number, -- os.clock()
	interruptions: number,
}

local DeerService = {}

local services: Contracts.Services
local states: { [Player]: State } = {}

local function setStage(player: Player, data: Types.PlayerData, stage: string, seconds: number?)
	data.deer.stage = stage
	data.deer.seconds = seconds or 0
	states[player].interruptions = 0
	states[player].countedAt = Workspace:GetServerTimeNow()
	services.DataService.markChanged(player)
end

-- Nada pode interromper a cena nem ser interrompido por ela.
local function isFree(player: Player, position: Vector3): boolean
	return services.WorldService.isInSafeZone(position)
		and not services.BossService.isFighting(player)
		and not services.CombatService.isDown(player)
		and not services.CombatService.isHeld(player)
		and services.EggService.getEggState(player) == nil
		and not services.TradeService.isSettling(player)
		and not services.EventService.isNear(DeerConfig.eventGapSeconds)
end

local function startScene(player: Player, state: State, kind: "arrive" | "leave")
	state.scene = { kind = kind, endsAt = os.clock() + DeerConfig.sceneLimitSeconds }
	Remotes.event("DeerScene"):FireClient(player, kind)
end

local function endScene(player: Player, state: State, finished: boolean)
	local scene = state.scene
	local data = services.DataService.get(player)
	state.scene = nil
	if not scene or not data then
		return
	end
	if not finished then
		state.interruptions += 1
		state.retryAt = os.clock() + DeerConfig.retrySeconds
		if state.interruptions < DeerConfig.maxInterruptions then
			return
		end
	end
	if scene.kind == "arrive" and data.deer.stage == "waiting" then
		services.TempleService.lendExclusive(player, DeerConfig.creatureId)
		setStage(player, data, "trial", DeerConfig.trialSeconds)
	elseif scene.kind == "leave" and data.deer.stage == "ended" then
		-- Quem comprou durante a cena já está em "kept".
		services.TempleService.takeCreature(player, DeerConfig.creatureId)
		setStage(player, data, "gone")
	end
end

local function step(player: Player, state: State)
	local now = Workspace:GetServerTimeNow()
	local elapsed = math.max(0, now - state.countedAt)
	state.countedAt = now
	local data = services.DataService.get(player)
	-- No tutorial, uma criatura na mochila pularia passos.
	if not data or services.TutorialService.isActive(player) then
		return
	end
	local deer = data.deer
	if services.StoreService.ownsPass(player, DeerConfig.pass) then
		if deer.stage ~= "kept" then
			services.TempleService.addExclusive(player, DeerConfig.creatureId)
			setStage(player, data, "kept")
		end
		return
	end
	if deer.stage == "trial" then
		deer.seconds = math.max(0, deer.seconds - elapsed)
		if deer.seconds == 0 then
			setStage(player, data, "ended")
		end
	end
end

local function finishScene(player: Player, finished: any): Types.Result
	local state = states[player]
	if not state or not state.scene then
		return { ok = false }
	end
	step(player, state) -- uma compra que acabou de ser confirmada vale antes da despedida
	endScene(player, state, finished == true)
	return { ok = true }
end

local function tryScene(player: Player, state: State)
	local data = services.DataService.get(player)
	local living = getLiving(player)
	if not data or not living or services.TutorialService.isActive(player) then
		return
	end
	local position = living.root.Position
	local inBase = services.WorldService.isInBase(player, position)
	local leftBase = state.wasInBase and not inBase
	local stage = data.deer.stage
	local ready = os.clock() >= state.retryAt and not state.scene and isFree(player, position)
	-- Quem sai da base em um momento ruim continua "dentro": a cena vem assim que der, ainda na zona segura.
	if inBase or not services.WorldService.isInSafeZone(position) then
		state.wasInBase = inBase
	end
	if not ready then
		return
	elseif stage == "ended" then
		startScene(player, state, "leave")
	elseif stage == "waiting" and data.regionReached >= DeerConfig.regionReached and leftBase then
		startScene(player, state, "arrive")
	end
end

function DeerService.init(given: Contracts.Services)
	services = given
end

function DeerService.start()
	bindRemote("FinishDeerScene", finishScene)
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			for player, state in states do
				step(player, state)
				if state.scene and os.clock() >= state.scene.endsAt then
					endScene(player, state, true)
				end
				tryScene(player, state)
			end
		end
	end)
end

function DeerService.playerReady(player: Player)
	states[player] = {
		countedAt = Workspace:GetServerTimeNow(),
		wasInBase = false,
		scene = nil,
		retryAt = 0,
		interruptions = 0,
	}
	services.DataService.markChanged(player)
end

function DeerService.playerRemoving(player: Player)
	local state = states[player]
	if state then
		step(player, state)
		states[player] = nil
	end
end

function DeerService.getEndsAt(player: Player): number?
	local data = services.DataService.get(player)
	local state = states[player]
	return if data and state and data.deer.stage == "trial" then state.countedAt + data.deer.seconds else nil
end

-- O mesmo 2x do passe, nunca somado a ele. Fica fora de getIncome, como todo bônus temporário.
function DeerService.getMultiplier(player: Player): number
	local data = services.DataService.get(player)
	local lent = data and data.deer.stage == "trial" and not services.StoreService.ownsPass(player, DeerConfig.pass)
	return if lent then StoreConfig.moneyMultiplier else 1
end

-- Só para testes: volta a história para um ponto. "arrive" e "leave" começam a cena na hora.
function DeerService.setForTest(player: Player, stage: string, seconds: number?)
	local data = services.DataService.get(player)
	local state = states[player]
	if not data or not state then
		return
	end
	state.scene, state.retryAt = nil, 0
	if stage == "waiting" or stage == "arrive" then
		services.TempleService.takeCreature(player, DeerConfig.creatureId)
		setStage(player, data, "waiting")
	elseif stage == "trial" or stage == "leave" then
		services.TempleService.lendExclusive(player, DeerConfig.creatureId)
		setStage(player, data, if stage == "leave" then "ended" else "trial", seconds or DeerConfig.trialSeconds)
	else
		error(`ponto desconhecido: {stage}`)
	end
	if stage == "arrive" or stage == "leave" then
		startScene(player, state, stage)
	end
end

return DeerService
