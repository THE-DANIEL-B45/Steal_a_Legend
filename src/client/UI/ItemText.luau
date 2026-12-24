--!strict
-- Textos que descrevem um ovo ou uma criatura.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local Formulas = require(Shared.Formulas)
local RegionConfig = require(Shared.Config.RegionConfig)
local Types = require(Shared.Types)

local Format = require(script.Parent.Format)

local SEPARATOR = " · "
local NO_MODIFIER = "Nenhum"

local ItemText = {}

local function creatureName(creatureId: string): string
	for _, creature in CreatureConfig do
		if creature.id == creatureId then
			return creature.name
		end
	end
	return creatureId
end

function ItemText.title(item: Types.Item): string
	if item.kind == "egg" then
		return `Ovo: {RegionConfig[item.regionId].name}`
	end
	return creatureName(item.creatureId)
end

function ItemText.details(item: Types.Item): string
	local details = { item.rarity }
	if item.kind == "creature" then
		table.insert(details, item.quality)
	end
	if item.modifier ~= NO_MODIFIER then
		table.insert(details, item.modifier)
	end
	if item.kind == "creature" then
		local income = Formulas.incomePerSecond(item.regionId, item.rarity, item.modifier, item.quality)
		table.insert(details, `${Format.number(income)}/s`)
	end
	return table.concat(details, SEPARATOR)
end

return ItemText
