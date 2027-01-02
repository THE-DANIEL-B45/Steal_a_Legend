--!strict
-- Único dono de money e pendingMoney.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local PlayerConfig = require(ReplicatedStorage.Shared.Config.PlayerConfig)
local StoreConfig = require(ReplicatedStorage.Shared.Config.StoreConfig)
local isStandingOn = require(script.Parent.isStandingOn)

local TICK_SECONDS = 0.25
local UPDATE_SECONDS = 1 -- entre envios da renda e entre coletas de quem fica parado no botão

type State = { accruedAt: number, sentAt: number, collectedAt: number }

local EconomyService = {}

local services: Contracts.Services
local states: { [Player]: State } = {}

local function isValidAmount(amount: number): boolean
	return type(amount) == "number" and amount >= 0 and amount < math.huge
end

local function step(player: Player, state: State)
	local now = os.clock()
	-- Segundos inteiros, para a renda subir em valores redondos.
	local seconds = math.floor(now - state.accruedAt)
	state.accruedAt += seconds
	local data = services.DataService.get(player)
	if not data then
		return
	end

	-- O botão só fica azul quando a coleta automática está valendo.
	local automatic = Formulas.collectsAlone(services.StoreService.ownsPass(player, "autoCollect"), data.tutorialStep)
	services.WorldService.setAutoCollect(player, automatic)

	local income = EconomyService.getIncome(player)
	data.pendingMoney += income
		* services.BoostService.getMultiplier(player)
		* services.DeerService.getMultiplier(player)
		* seconds

	local collecting = now - state.collectedAt >= UPDATE_SECONDS
		and (automatic or isStandingOn(player, services.WorldService.getCollectButton(player)))
	if collecting then
		services.DiamondService.collect(player)
	end
	-- Só reais inteiros vão para o saldo; a fração continua pendente.
	local amount = math.floor(data.pendingMoney)
	if collecting and amount > 0 then
		data.pendingMoney -= amount
		state.collectedAt = now
		state.sentAt = now
		EconomyService.addMoney(player, amount, "creatures")
	elseif income > 0 and now - state.sentAt >= UPDATE_SECONDS then
		state.sentAt = now
		services.DataService.markChanged(player)
	end
end

function EconomyService.init(given: Contracts.Services)
	services = given
end

function EconomyService.start()
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			for player, state in states do
				step(player, state)
			end
		end
	end)
end

function EconomyService.playerReady(player: Player)
	states[player] = { accruedAt = os.clock(), sentAt = 0, collectedAt = 0 }
end

function EconomyService.playerRemoving(player: Player)
	states[player] = nil
end

function EconomyService.addMoney(player: Player, amount: number, source: string, detail: string?)
	local data = services.DataService.get(player)
	if not isValidAmount(amount) then
		warn(`[EconomyService] valor recusado: {amount}`)
		return
	end
	if data then
		data.money += amount
		services.DataService.markChanged(player)
		services.StatsService.earned(player, "money", amount, source, detail)
	end
end

function EconomyService.trySpend(player: Player, amount: number, sink: string, detail: string?): boolean
	local data = services.DataService.get(player)
	if not data or not isValidAmount(amount) or data.money < amount then
		return false
	end
	data.money -= amount
	services.DataService.markChanged(player)
	services.StatsService.spent(player, "money", amount, sink, detail)
	return true
end

-- Com o que ainda não foi coletado.
function EconomyService.reset(player: Player)
	local data = services.DataService.get(player)
	if data then
		local lost = data.money - PlayerConfig.startMoney
		data.money = PlayerConfig.startMoney
		data.pendingMoney = 0
		services.DataService.markChanged(player)
		services.StatsService.spent(player, "money", lost, "rebirth")
	end
end

function EconomyService.getMultiplier(player: Player): number
	local multiplier = services.RebirthService.getMultipliers(player)
	multiplier *= services.FriendService.getMultiplier(player)
	multiplier *= services.AmuletService.getMultiplier(player, "money")
	if services.StoreService.ownsPass(player, "doubleMoney") then
		multiplier *= StoreConfig.moneyMultiplier
	end
	return multiplier
end

-- Renda das criaturas, com o rebirth e o passe 2x, sem o bônus temporário.
function EconomyService.getIncome(player: Player): number
	local data = services.DataService.get(player)
	local total = 0
	if data then
		for _, item in data.items do
			if item.kind == "creature" and item.slot then
				total += Formulas.incomePerSecond(item.regionId, item.rarity, item.modifier, item.quality)
			end
		end
	end
	return total * EconomyService.getMultiplier(player)
end

return EconomyService
