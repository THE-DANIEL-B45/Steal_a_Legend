--!strict
-- Textos que descrevem um ovo ou uma criatura.

local CreatureConfig = require("./Config/CreatureConfig")
local Formulas = require("./Formulas")
local RegionConfig = require("./Config/RegionConfig")
local RetiredCreatureConfig = require("./Config/RetiredCreatureConfig")
local Types = require("./Types")

local Format = require("./Format")
local Label = require("./Label")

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

-- O código, não o nome: escolhe as cores. Na tela, use Label.of.
function ItemText.rarity(creatureId: string, rarity: string): string
	return if Formulas.isExclusive(creatureId) then "Exclusiva" else rarity
end

-- "Bom · 1 em 57,000"; o número já vem com o peso da região
function ItemText.odds(creature: Types.Creature): string
	local chance = Formulas.creatureChance(creature)
	return Label.of(creature.quality) .. SEPARATOR .. (if chance then `1 in {Format.odds(1 / chance)}` else Label.of("Exclusiva"))
end

function ItemText.title(item: Types.Item): string
	if item.kind == "egg" then
		return Label.egg(item.rarity)
	end
	return creatureName(item.creatureId)
end

function ItemText.details(item: Types.Item): string
	local details = if item.kind == "egg"
		then { RegionConfig[item.regionId].name }
		else { Label.of(ItemText.rarity(item.creatureId, item.rarity)), Label.of(item.quality) }
	if item.modifier ~= NO_MODIFIER then
		table.insert(details, Label.of(item.modifier))
	end
	if item.kind == "creature" then
		local income = Formulas.incomePerSecond(item.regionId, item.rarity, item.modifier, item.quality)
		table.insert(details, `${Format.number(income)}/s`)
		table.insert(details, `Damage {Format.number(Formulas.creatureDamage(item))}`)
	end
	return table.concat(details, SEPARATOR)
end

return ItemText
