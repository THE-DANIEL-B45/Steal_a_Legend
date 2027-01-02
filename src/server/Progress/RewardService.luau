--!strict
-- Único lugar que calcula prêmios. O tamanho vem em segundos de ganho, nunca do saldo do jogador.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(script.Parent.Parent.Contracts)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local PrizeText = require(ReplicatedStorage.Shared.PrizeText)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)

-- Partes de um prêmio e o aviso de cada uma (client/UI/Toast).
local LOOKS: { [string]: string } = {
	moneySeconds = "money",
	velocidadeSeconds = "velocidade",
	egg = "egg",
	creature = "creature",
	diamonds = "diamonds",
	boostSeconds = "boost",
	exclusive = "creature",
	partySeconds = "party",
}

local RewardService = {}

local function getLook(prize: Types.Prize): string
	local found: string? = nil
	for part, look in LOOKS do
		if (prize :: any)[part] then
			if found then
				return "gift"
			end
			found = look
		end
	end
	return found or "gift"
end

local services: Contracts.Services

function RewardService.init(given: Contracts.Services)
	services = given
end

function RewardService.getMoney(player: Player, seconds: number): number
	return Formulas.moneyReward(services.EconomyService.getIncome(player), seconds)
end

function RewardService.getVelocidade(player: Player, seconds: number): number
	return Formulas.velocidadeReward(services.SpeedService.getGainPerSecond(player), seconds)
end

function RewardService.giveMoney(player: Player, seconds: number, source: string): number
	local amount = RewardService.getMoney(player, seconds)
	services.EconomyService.addMoney(player, amount, source)
	return amount
end

function RewardService.giveVelocidade(player: Player, seconds: number): number
	local amount = RewardService.getVelocidade(player, seconds)
	services.SpeedService.addVelocidade(player, amount)
	return amount
end

function RewardService.claimPrize(
	player: Player,
	prize: Types.Prize,
	source: string,
	detail: string?,
	markClaimed: () -> ()
): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return { ok = false, message = "Your progress is still loading." }
	end
	-- Um prêmio no meio do tutorial pularia passos dele.
	if services.TutorialService.isActive(player) then
		return { ok = false, message = "Finish the tutorial to claim." }
	end
	if (prize.egg or prize.creature) and not services.TempleService.hasInventorySpace(player) then
		return { ok = false, message = "Your backpack is full. Make room to claim." }
	end
	markClaimed()
	RewardService.givePrize(player, prize, source, detail)
	return { ok = true }
end

function RewardService.givePrize(player: Player, prize: Types.Prize, source: string, detail: string?): string
	local data = services.DataService.get(player)
	if not data then
		return ""
	end
	local regionId = Formulas.farthestRegion(data.items)
	local economy, speed = services.EconomyService, services.SpeedService
	local income, gain = economy.getIncome(player), speed.getGainPerSecond(player)
	local text = PrizeText.describe(prize, income, gain, regionId)
	if prize.moneySeconds then
		economy.addMoney(player, Formulas.moneyReward(income, prize.moneySeconds), source, detail)
	end
	if prize.velocidadeSeconds then
		speed.addVelocidade(player, Formulas.velocidadeReward(gain, prize.velocidadeSeconds))
	end
	if prize.diamonds then
		services.DiamondService.add(player, prize.diamonds, source, detail)
	end
	if prize.boostSeconds then
		services.BoostService.add(player, prize.boostSeconds)
	end
	if prize.exclusive then
		services.TempleService.addExclusive(player, prize.exclusive)
	end
	if prize.egg then
		services.TempleService.addEgg(player, regionId, prize.egg, "Nenhum", true)
	end
	if prize.creature then
		services.TempleService.addCreature(player, regionId, prize.creature)
	end
	if prize.partySeconds then
		services.BoostService.addParty(player, prize.partySeconds)
	end
	services.DataService.markChanged(player)
	Remotes.event("Notify"):FireClient(player, `You received: {text}`, getLook(prize))
	return text
end

function RewardService.getRegionPack(player: Player, regionId: number): Types.RegionPack
	local economy, speed = services.EconomyService, services.SpeedService
	return Formulas.regionPack(
		regionId,
		economy.getIncome(player),
		speed.getGainPerSecond(player),
		economy.getMultiplier(player),
		speed.getMultiplier(player)
	)
end

function RewardService.giveRegionPack(player: Player, regionId: number)
	local pack = RewardService.getRegionPack(player, regionId)
	local detail = `regionPack {regionId}`
	services.EconomyService.addMoney(player, pack.money, "store", detail)
	services.SpeedService.addVelocidade(player, pack.velocidade)
	services.DiamondService.add(player, pack.diamonds, "store", detail)
	local text = `${Format.number(pack.money)} + {Format.number(pack.velocidade)} Speed + {Format.number(pack.diamonds)} diamonds`
	Remotes.event("Notify"):FireClient(player, `You received: {text}`, "gift")
end

function RewardService.giveCratePrize(player: Player, prize: Types.Prize, regionId: number): Types.Gains
	local gains: Types.Gains = {}
	if not services.DataService.get(player) then
		return gains
	end
	local economy, speed = services.EconomyService, services.SpeedService
	local income, gain = Formulas.crateGains(regionId)
	if prize.moneySeconds then
		local amount = Formulas.moneyReward(income * economy.getMultiplier(player), prize.moneySeconds)
		economy.addMoney(player, amount, "crate")
		gains.money = amount
	end
	if prize.velocidadeSeconds then
		local amount = Formulas.velocidadeReward(gain * speed.getMultiplier(player), prize.velocidadeSeconds)
		speed.addVelocidade(player, amount)
		gains.velocidade = amount
	end
	if prize.diamonds then
		services.DiamondService.add(player, prize.diamonds, "crate")
		gains.diamonds = prize.diamonds
	end
	services.DataService.markChanged(player)
	return gains
end

return RewardService
