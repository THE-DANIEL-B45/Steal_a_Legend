--!strict
-- Único lugar que calcula prêmios. O tamanho vem em segundos de ganho, nunca do saldo do jogador.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(ReplicatedStorage.Shared.Formulas)

local RewardService = {}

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

function RewardService.giveMoney(player: Player, seconds: number): number
	local amount = RewardService.getMoney(player, seconds)
	services.EconomyService.addMoney(player, amount)
	return amount
end

function RewardService.giveVelocidade(player: Player, seconds: number): number
	local amount = RewardService.getVelocidade(player, seconds)
	services.SpeedService.addVelocidade(player, amount)
	return amount
end

return RewardService
