--!strict
-- Regras das trocas, iguais no servidor e na tela. Sem serviços do Roblox, para rodar em tests/run.luau.
local Formulas = require("./Formulas")
local PlayerConfig = require("./Config/PlayerConfig")
local RegionConfig = require("./Config/RegionConfig")
local TradeConfig = require("./Config/TradeConfig")
local Types = require("./Types")

local TradeRules = {}

-- Região mais distante de uma criatura que o jogador pode receber.
function TradeRules.regionLimit(regionReached: number): number
	return math.min(regionReached + TradeConfig.regionsAhead, #RegionConfig)
end

-- Por que a criatura não pode ir para quem recebe até `limit`; nil = pode. `paidAllowed`: Types.TradeStatus.
function TradeRules.getBlock(creature: Types.Creature, limit: number, paidAllowed: boolean): ("exclusive" | "region" | "polished")?
	if Formulas.isExclusive(creature.creatureId) then
		return "exclusive"
	end
	if creature.polished and not paidAllowed then
		return "polished"
	end
	return if creature.regionId > limit then "region" else nil
end

-- A mochila aguenta o que chega, já sem o que sai dela?
function TradeRules.fits(items: { [string]: Types.Item }, given: { string }, received: number): boolean
	local count = received
	for _, item in items do
		if not item.slot and not table.find(given, item.id) then
			count += 1
		end
	end
	-- Quem já passou do limite com prêmios ainda pode trocar sem aumentar.
	return received <= 0 or count <= PlayerConfig.inventoryLimit
end

return TradeRules
