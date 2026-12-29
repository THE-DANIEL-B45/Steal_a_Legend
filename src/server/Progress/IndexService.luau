--!strict
-- Único dono de indexClaimed. Quem marca a descoberta é o TempleService, ao chocar.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(script.Parent.Parent.Contracts)
local CreatureConfig = require(ReplicatedStorage.Shared.Config.CreatureConfig)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local RewardConfig = require(ReplicatedStorage.Shared.Config.RewardConfig)
local Types = require(ReplicatedStorage.Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)

local IndexService = {}

local services: Contracts.Services

-- Os dados do jogador, ou o motivo de não poder resgatar nada agora.
local function getData(player: Player): (Types.PlayerData?, Types.Result)
	-- O dinheiro do prêmio pularia o passo de coletar.
	if services.TutorialService.isActive(player) then
		return nil, { ok = false, message = "Termine o tutorial para resgatar." }
	end
	return services.DataService.get(player), { ok = false }
end

-- Entrega os prêmios de `creatureIds` e `regionIds`, já conferidos, com um aviso só.
local function pay(player: Player, data: Types.PlayerData, creatureIds: { string }, regionIds: { number }): Types.Result
	local diamonds = 0
	for _, creatureId in creatureIds do
		data.indexClaimed[creatureId] = true
	end
	for _, regionId in regionIds do
		data.indexClaimed[Formulas.regionPrizeKey(regionId)] = true
		diamonds += RewardConfig.regionDiamonds[regionId]
	end
	local parts = {}
	if #creatureIds > 0 then
		local amount = services.RewardService.giveMoney(player, RewardConfig.discoverySeconds * #creatureIds)
		table.insert(parts, `${Format.number(amount)}`)
	end
	if diamonds > 0 then
		services.DiamondService.add(player, diamonds)
		table.insert(parts, `{Format.number(diamonds)} diamantes`)
	end
	local look = if #parts > 1 then "gift" elseif diamonds > 0 then "diamonds" else "money"
	Remotes.event("Notify"):FireClient(player, "Prêmio do Índice: " .. table.concat(parts, " + "), look)
	return { ok = true }
end

local function claimCreature(player: Player, creatureId: any): Types.Result
	local data, refusal = getData(player)
	if not data or type(creatureId) ~= "string" then
		return refusal
	end
	if not Formulas.canClaimDiscovery(data, creatureId) then
		return { ok = false, message = "Esse prêmio não está disponível." }
	end
	return pay(player, data, { creatureId }, {})
end

local function claimRegion(player: Player, regionId: any): Types.Result
	local data, refusal = getData(player)
	if not data or type(regionId) ~= "number" then
		return refusal
	end
	if not Formulas.canClaimRegion(data, regionId) then
		return { ok = false, message = "Descubra todas as criaturas da região primeiro." }
	end
	return pay(player, data, {}, { regionId })
end

local function claimAll(player: Player): Types.Result
	local data, refusal = getData(player)
	if not data then
		return refusal
	end
	local creatureIds, regionIds = {}, {}
	for _, creature in CreatureConfig do
		if Formulas.canClaimDiscovery(data, creature.id) then
			table.insert(creatureIds, creature.id)
		end
	end
	for regionId in RewardConfig.regionDiamonds do
		if Formulas.canClaimRegion(data, regionId) then
			table.insert(regionIds, regionId)
		end
	end
	if #creatureIds + #regionIds == 0 then
		return { ok = false, message = "Nenhum prêmio para resgatar." }
	end
	return pay(player, data, creatureIds, regionIds)
end

function IndexService.init(given: Contracts.Services)
	services = given
end

function IndexService.start()
	bindRemote("ClaimDiscovery", claimCreature)
	bindRemote("ClaimRegion", claimRegion)
	bindRemote("ClaimAllDiscoveries", claimAll)
end

return IndexService
