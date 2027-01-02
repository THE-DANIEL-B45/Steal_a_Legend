--!strict
-- Único dono de tutorialStep. O passo é deduzido do estado do jogador, então quem sai no meio
-- continua do lugar certo. O cliente só mostra o texto e a seta.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local EconomyConfig = require(Shared.Config.EconomyConfig)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)

local TICK_SECONDS = 0.25
local SAFE_POINT = Vector3.new(0, 0, 3) -- logo depois da linha segura

type State = {
	trainFrom: number?, -- Velocidade ao começar o passo da esteira
	sentStep: string?,
	sentTarget: Vector3?,
}

local TutorialService = {}

local services: Contracts.Services
local states: { [Player]: State } = {}

local function firstFreeSlot(data: Types.PlayerData): number
	local used = {}
	for _, item in data.items do
		if item.slot then
			used[item.slot] = true
		end
	end
	for slot = 1, data.slotCount do
		if not used[slot] then
			return slot
		end
	end
	return 1
end

local function slotOf(data: Types.PlayerData, kind: "egg" | "creature"): number
	for _, item in data.items do
		if item.kind == kind and item.slot then
			return item.slot
		end
	end
	return 1
end

-- Para onde a seta aponta.
local function getTarget(player: Player, data: Types.PlayerData, step: string): Vector3?
	local world = services.WorldService
	if step == "steal" or step == "recover" then
		return services.EggService.getTutorialEgg(player)
	elseif step == "escape" then
		return SAFE_POINT
	elseif step == "place" or step == "hatch" or step == "follow" then
		local slot = if step == "place"
			then firstFreeSlot(data)
			else slotOf(data, if step == "hatch" then "egg" else "creature")
		local cframe = world.getSlotCFrame(player, slot)
		return cframe and cframe.Position
	end
	local part: Instance? = nil
	if step == "collect" then
		part = world.getCollectButton(player)
	elseif step == "train" then
		part = world.getTreadmill(player)
	elseif step == "upgrade" then
		local base = world.getBase(player)
		part = base and base:FindFirstChild("TempleSign")
	end
	return if part and part:IsA("BasePart") then part.Position else nil
end

local function update(player: Player, state: State)
	local data = services.DataService.get(player)
	if not data or not TutorialService.isActive(player) then
		return
	end
	if data.tutorialStep == "hatch" then
		services.TempleService.hatchReady(player)
	end
	local trained = if state.trainFrom then data.velocidade - state.trainFrom else 0
	local step = Formulas.nextTutorialStep(data, services.EggService.getEggState(player), trained)
	if step ~= data.tutorialStep then
		data.tutorialStep = step
		services.DataService.markChanged(player)
		services.StatsService.tutorialChanged(player, step)
	end

	if step == "upgrade" then
		-- O GDD garante o dinheiro do primeiro upgrade.
		local missing = EconomyConfig.slotUpgrades[1].price - data.money
		if missing > 0 then
			services.EconomyService.addMoney(player, missing, "tutorial")
		end
	elseif step == "train" then
		state.trainFrom = state.trainFrom or data.velocidade
	end

	local target = getTarget(player, data, step)
	if step ~= state.sentStep or target ~= state.sentTarget then
		state.sentStep, state.sentTarget = step, target
		Remotes.event("TutorialChanged"):FireClient(player, step, target)
	end
end

function TutorialService.init(given: Contracts.Services)
	services = given
end

function TutorialService.start()
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			for player, state in states do
				update(player, state)
			end
		end
	end)
end

function TutorialService.playerReady(player: Player)
	local data = services.DataService.get(player)
	if data and TutorialService.isActive(player) then
		states[player] = {}
		services.StatsService.tutorialChanged(player, data.tutorialStep)
	end
end

function TutorialService.playerRemoving(player: Player)
	states[player] = nil
end

-- Durante o tutorial o bastão não funciona, nem contra o jogador nem com ele, e ele só pega o
-- próprio ovo (EggService). O guardião o golpeia como a qualquer um.
function TutorialService.isActive(player: Player): boolean
	local data = services.DataService.get(player)
	return data ~= nil and data.tutorialStep ~= "done"
end

return TutorialService
