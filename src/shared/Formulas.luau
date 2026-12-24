--!strict
-- Regras puras: sem serviços do Roblox, para rodar em tests/run.luau.
local CreatureConfig = require("./Config/CreatureConfig")
local EconomyConfig = require("./Config/EconomyConfig")
local EggConfig = require("./Config/EggConfig")
local GuardianConfig = require("./Config/GuardianConfig")
local PlayerConfig = require("./Config/PlayerConfig")
local RegionConfig = require("./Config/RegionConfig")

local Formulas = {}

local function find<T>(list: { T & { id: string } }, id: string): T
	for _, entry in list do
		if entry.id == id then
			return entry
		end
	end
	error(`id desconhecido: {id}`)
end

-- `roll` em [0, 1). Devolve o id sorteado.
function Formulas.pick(list: { { id: string, chance: number } }, roll: number): string
	local total = 0
	for _, entry in list do
		total += entry.chance
		if roll < total then
			return entry.id
		end
	end
	-- Só chega aqui por arredondamento: usa a primeira, que é a mais comum.
	return list[1].id
end

function Formulas.rollRarity(roll: number): string
	return Formulas.pick(EggConfig.rarities :: any, roll)
end

function Formulas.rollModifier(roll: number): string
	return Formulas.pick(EggConfig.modifiers :: any, roll)
end

function Formulas.rollQuality(roll: number): string
	return Formulas.pick(EggConfig.qualities :: any, roll)
end

-- Qualquer criatura da região com aquela raridade, com chances iguais.
function Formulas.rollCreature(regionId: number, rarity: string, roll: number): string
	local options = {}
	for _, creature in CreatureConfig do
		if creature.regionId == regionId and creature.rarity == rarity then
			table.insert(options, creature.id)
		end
	end
	assert(#options > 0, `nenhuma criatura {rarity} na região {regionId}`)
	return options[math.min(math.floor(roll * #options) + 1, #options)]
end

-- Os bônus se somam; não se multiplicam.
function Formulas.incomePerSecond(regionId: number, rarity: string, modifier: string, quality: string): number
	local total = find(EggConfig.rarities :: any, rarity).multiplier
		+ find(EggConfig.modifiers :: any, modifier).bonus
		+ find(EggConfig.qualities :: any, quality).bonus
	return RegionConfig[regionId].baseIncome * total
end

function Formulas.sellValue(incomePerSecond: number): number
	return math.round(incomePerSecond * EconomyConfig.sellIncomeSeconds)
end

-- Próxima compra de slots; nil quando o templo está completo.
function Formulas.nextSlotUpgrade(slotCount: number): EconomyConfig.SlotUpgrade?
	for _, upgrade in EconomyConfig.slotUpgrades do
		if upgrade.slots > slotCount then
			return upgrade
		end
	end
	return nil
end

function Formulas.hatchSeconds(rarity: string, modifier: string): number
	return find(EggConfig.rarities :: any, rarity).hatchSeconds * find(EggConfig.modifiers :: any, modifier).hatchScale
end

-- Movimento real do personagem. A Velocidade (atributo) nunca entra aqui.
function Formulas.walkSpeed(followerRegionId: number?): number
	local multiplier = if followerRegionId then RegionConfig[followerRegionId].moveMultiplier else 1
	return PlayerConfig.baseWalkSpeed * multiplier
end

-- Velocidade do guardião em studs/s. `walkSpeed` é a do perseguido correndo, mesmo que ele esteja parado:
-- assim quem para é alcançado.
function Formulas.guardianSpeed(walkSpeed: number, velocidade: number, requirement: number): number
	if velocidade >= requirement then
		return walkSpeed * GuardianConfig.reachedSpeedScale
	end
	local missing = 1 - velocidade / requirement
	local extra = math.max(GuardianConfig.minExtraSpeed, GuardianConfig.maxExtraSpeed * missing)
	return walkSpeed * (1 + extra)
end

return Formulas
