--!strict
-- Criaturas do jogador, da maior renda para a menor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Types = require(ReplicatedStorage.Shared.Types)

local function getIncome(creature: Types.Creature): number
	return Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
end

local function listCreatures(state: Types.PlayerState): { Types.Creature }
	local creatures: { Types.Creature } = {}
	for _, item in state.items do
		if item.kind == "creature" then
			table.insert(creatures, item)
		end
	end
	table.sort(creatures, function(a, b)
		local incomeA, incomeB = getIncome(a), getIncome(b)
		return if incomeA ~= incomeB then incomeA > incomeB else a.id < b.id
	end)
	return creatures
end

return listCreatures
