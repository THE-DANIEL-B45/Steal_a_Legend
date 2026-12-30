--!strict
-- Textos que descrevem um ovo ou uma criatura.

local CreatureConfig = require("./Config/CreatureConfig")
local Formulas = require("./Formulas")
local RegionConfig = require("./Config/RegionConfig")
local RetiredCreatureConfig = require("./Config/RetiredCreatureConfig")
local Types = require("./Types")

local Format = require("./Format")

local SEPARATOR = " · "
local NO_MODIFIER = "Nenhum"

local ItemText = {}

local function creatureName(creatureId: string): string
	for _, creature in CreatureConfig do
		if creature.id == creatureId then
			return creature.name
		end
	end
	return RetiredCreatureConfig[creatureId] or creatureId
end

function ItemText.rarity(creatureId: string, rarity: string): string
	return if Formulas.isExclusive(creatureId) then "Exclusiva" else rarity
end

-- "Bom · 1 em 57,000"; o número já vem com o peso da região
function ItemText.odds(creature: Types.Creature): string
	local chance = Formulas.creatureChance(creature)
	return creature.quality .. SEPARATOR .. (if chance then `1 em {Format.odds(1 / chance)}` else "Exclusiva")
end

function ItemText.title(item: Types.Item): string
	if item.kind == "egg" then
		return `Ovo {item.rarity}`
	end
	return creatureName(item.creatureId)
end

function ItemText.details(item: Types.Item): string
	local details = if item.kind == "egg"
		then { RegionConfig[item.regionId].name }
		else { ItemText.rarity(item.creatureId, item.rarity), item.quality }
	if item.modifier ~= NO_MODIFIER then
		table.insert(details, item.modifier)
	end
	if item.kind == "creature" then
		local income = Formulas.incomePerSecond(item.regionId, item.rarity, item.modifier, item.quality)
		table.insert(details, `${Format.number(income)}/s`)
		table.insert(details, `Dano {Format.number(Formulas.creatureDamage(item))}`)
	end
	return table.concat(details, SEPARATOR)
end

return ItemText
