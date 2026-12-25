--!strict
-- Texto de um prêmio, igual na tela e no aviso de entrega. Sem serviços do Roblox.
local Format = require("./Format")
local Formulas = require("./Formulas")
local RegionConfig = require("./Config/RegionConfig")
local RewardConfig = require("./Config/RewardConfig")
local Types = require("./Types")

local PrizeText = {}

function PrizeText.describe(prize: Types.Prize, incomePerSecond: number, gainPerSecond: number, regionId: number): string
	local region = RegionConfig[regionId].name
	local parts = {}
	if prize.egg then
		table.insert(parts, `Ovo {prize.egg} aleatório ({region})`)
	end
	if prize.creature then
		local rarity = string.gsub(prize.creature, "o$", "a") -- Épico -> Épica
		table.insert(parts, `Criatura {rarity} aleatória ({region})`)
	end
	if prize.moneySeconds then
		table.insert(parts, `${Format.number(Formulas.moneyReward(incomePerSecond, prize.moneySeconds))}`)
	end
	if prize.velocidadeSeconds then
		local amount = Formulas.velocidadeReward(gainPerSecond, prize.velocidadeSeconds)
		table.insert(parts, `{Format.number(amount)} de Velocidade`)
	end
	if prize.boostSeconds then
		table.insert(
			parts,
			`{RewardConfig.boostMultiplier}x dinheiro e Velocidade por {math.round(prize.boostSeconds / 60)} min`
		)
	end
	return table.concat(parts, " + ")
end

return PrizeText
