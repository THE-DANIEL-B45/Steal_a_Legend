--!strict
-- Texto de um prêmio, igual na tela e no aviso de entrega. Sem serviços do Roblox.
local CreatureConfig = require("./Config/CreatureConfig")
local Format = require("./Format")
local Formulas = require("./Formulas")
local Label = require("./Label")
local RegionConfig = require("./Config/RegionConfig")
local RewardConfig = require("./Config/RewardConfig")
local Types = require("./Types")

local PrizeText = {}

function PrizeText.describe(prize: Types.Prize, incomePerSecond: number, gainPerSecond: number, regionId: number): string
	local region = RegionConfig[regionId].name
	local parts = {}
	for _, creature in CreatureConfig do
		if creature.exclusiveQuality and creature.id == prize.exclusive then
			local income =
				Formulas.incomePerSecond(creature.regionId, creature.rarity, "Nenhum", creature.exclusiveQuality)
			table.insert(
				parts,
				`{creature.name} (exclusive, {Label.of(creature.exclusiveQuality)}, ${Format.number(income)}/s)`
			)
		end
	end
	if prize.egg then
		table.insert(parts, `Random {Label.egg(prize.egg)} ({region})`)
	end
	if prize.creature then
		table.insert(parts, `Random {Label.of(prize.creature)} Creature ({region})`)
	end
	if prize.moneySeconds then
		table.insert(parts, `${Format.number(Formulas.moneyReward(incomePerSecond, prize.moneySeconds))}`)
	end
	if prize.velocidadeSeconds then
		local amount = Formulas.velocidadeReward(gainPerSecond, prize.velocidadeSeconds)
		table.insert(parts, `{Format.number(amount)} Speed`)
	end
	if prize.diamonds then
		table.insert(parts, `{Format.number(prize.diamonds)} diamonds`)
	end
	if prize.boostSeconds then
		table.insert(
			parts,
			`{RewardConfig.boostMultiplier}x money and Speed for {math.round(prize.boostSeconds / 60)} min`
		)
	end
	if prize.partySeconds then
		table.insert(parts, `Server Party for {math.round(prize.partySeconds / 60)} min`)
	end
	return table.concat(parts, " + ")
end

return PrizeText
