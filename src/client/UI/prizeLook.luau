--!strict
-- Ícone, texto curto e cor de cada parte de um prêmio, para as janelas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local RewardConfig = require(Shared.Config.RewardConfig)
local Types = require(Shared.Types)

local MenuKit = require(script.Parent:WaitForChild("MenuKit"))

export type Piece = { icon: string, text: string, theme: MenuKit.Theme }

-- As criaturas exclusivas ficam de fora: a loja mostra a foto delas.
local function prizeLook(prize: Types.Prize, state: Types.PlayerState): { Piece }
	local pieces: { Piece } = {}
	if prize.egg then
		table.insert(pieces, {
			icon = MenuKit.icons.egg,
			text = `Ovo {prize.egg}`,
			theme = MenuKit.rarityThemes[prize.egg],
		})
	end
	if prize.creature then
		local rarity = string.gsub(prize.creature, "o$", "a") -- Épico -> Épica
		table.insert(pieces, {
			icon = MenuKit.icons.paw,
			text = `Criatura {rarity}`,
			theme = MenuKit.rarityThemes[prize.creature],
		})
	end
	if prize.moneySeconds then
		local amount = Formulas.moneyReward(state.incomePerSecond, prize.moneySeconds)
		table.insert(pieces, { icon = MenuKit.icons.money, text = `${Format.number(amount)}`, theme = "green" })
	end
	if prize.velocidadeSeconds then
		local amount = Formulas.velocidadeReward(state.velocidadePerSecond, prize.velocidadeSeconds)
		table.insert(pieces, { icon = MenuKit.icons.velocidade, text = `+{Format.number(amount)}`, theme = "blue" })
	end
	if prize.diamonds then
		table.insert(pieces, {
			icon = MenuKit.icons.diamond,
			text = `+{Format.number(prize.diamonds)}`,
			theme = "teal",
		})
	end
	if prize.boostSeconds then
		table.insert(pieces, {
			icon = MenuKit.icons.boost,
			text = `{RewardConfig.boostMultiplier}x por {math.round(prize.boostSeconds / 60)} min`,
			theme = "orange",
		})
	end
	return pieces
end

return prizeLook
