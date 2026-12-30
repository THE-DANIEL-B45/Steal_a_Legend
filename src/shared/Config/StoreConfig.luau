--!strict
-- O que se vende por Robux. Preços e "à venda" ficam no Creator Hub; a loja lê os dois de lá.
-- `id` vem do Creator Hub: não trocar, ou quem já comprou perde o passe. 0 = ainda não criado lá: a loja mostra "Em breve".
local Types = require("../Types")

export type Pass = { key: string, id: number, name: string, perks: { string } }
export type Product = {
	key: string,
	id: number,
	name: string,
	prize: Types.Prize,
	once: boolean?, -- uma vez por jogador
	regionPack: boolean?, -- o conteúdo sai de `regionPack`, uma vez por região
}

-- Comprados uma vez, valem para sempre.
local passes: { Pass } = {
	{
		key = "doubleMoney",
		id = 2133731177, -- 149 Robux
		name = "2x Money",
		perks = { "Doubles creature income", "Comes with the Celestial Stag" }, -- DeerConfig
	},
	{
		key = "vip",
		id = 2134008620, -- 199 Robux
		name = "VIP",
		perks = { "+20% treadmill gain", "20% offline income, up to 12 h", "Golden name with VIP" },
	},
	{
		key = "fastHatch",
		id = 2134848817, -- 199 Robux
		name = "Fast Hatch",
		perks = { "All your eggs", "hatch in half the time" },
	},
	{
		key = "extraSlots",
		id = 2133994681, -- 149 Robux
		name = "+2 Slots",
		perks = { "2 extra temple slots" },
	},
	{
		key = "autoCollect",
		id = 2134021403, -- 49 Robux
		name = "Auto Collect",
		perks = { "Money and diamonds", "straight to you" },
	},
}

local MINUTE, HOUR = 60, 3600

-- Em cada tipo, do menor para o maior: é a ordem da loja.
local products: { Product } = {
	{
		key = "starter",
		id = 3753159555, -- 99 Robux
		name = "Starter Pack",
		prize = { exclusive = "thunderbird", moneySeconds = 5 * MINUTE, boostSeconds = 10 * MINUTE }, -- [TESTAR]
		once = true,
	},
	{
		key = "regionPack",
		id = 3754831494, -- 149 Robux
		name = "Region Pack",
		prize = {},
		regionPack = true,
	},
	-- Bônus só para quem compra.
	{ key = "boost10", id = 3754831764, name = "2x for 10 minutes", prize = { boostSeconds = 10 * MINUTE } }, -- 15 Robux
	{ key = "boost", id = 3753159573, name = "2x for 30 minutes", prize = { boostSeconds = 30 * MINUTE } }, -- 39 Robux
	-- Bônus para o servidor inteiro.
	{ key = "party15", id = 3754831769, name = "Server Party: 15 minutes", prize = { partySeconds = 15 * MINUTE } }, -- 79 Robux
	{ key = "party45", id = 3754831772, name = "Server Party: 45 minutes", prize = { partySeconds = 45 * MINUTE } }, -- 179 Robux
	-- Dinheiro, em tempo de renda.
	{ key = "money5", id = 3754831775, name = "Money: 5 minutes", prize = { moneySeconds = 5 * MINUTE } }, -- 9 Robux
	{ key = "money30", id = 3753159558, name = "Money: 30 minutes", prize = { moneySeconds = 30 * MINUTE } }, -- 49 Robux
	{ key = "money70", id = 3753159563, name = "Money: 70 minutes", prize = { moneySeconds = 70 * MINUTE } }, -- 99 Robux
	{ key = "money180", id = 3753159568, name = "Money: 3 hours", prize = { moneySeconds = 3 * HOUR } }, -- 199 Robux
	{ key = "money420", id = 3754831782, name = "Money: 7 hours", prize = { moneySeconds = 7 * HOUR } }, -- 399 Robux
	{ key = "money960", id = 3754831793, name = "Money: 16 hours", prize = { moneySeconds = 16 * HOUR } }, -- 799 Robux
	-- Diamantes.
	{ key = "diamonds20", id = 3754831800, name = "20 Diamonds", prize = { diamonds = 20 } }, -- 9 Robux
	{ key = "diamonds120", id = 3753235242, name = "120 Diamonds", prize = { diamonds = 120 } }, -- 49 Robux
	{ key = "diamonds300", id = 3753235246, name = "300 Diamonds", prize = { diamonds = 300 } }, -- 99 Robux
	{ key = "diamonds750", id = 3753235250, name = "750 Diamonds", prize = { diamonds = 750 } }, -- 199 Robux
	{ key = "diamonds1700", id = 3754831807, name = "1700 Diamonds", prize = { diamonds = 1700 } }, -- 399 Robux
	{ key = "diamonds3800", id = 3754831810, name = "3800 Diamonds", prize = { diamonds = 3800 } }, -- 799 Robux
	-- Velocidade, em tempo de esteira.
	{ key = "velocidade10", id = 3754831815, name = "Speed: 10 minutes", prize = { velocidadeSeconds = 10 * MINUTE } }, -- 19 Robux
	{ key = "velocidade30", id = 3754831819, name = "Speed: 30 minutes", prize = { velocidadeSeconds = 30 * MINUTE } }, -- 49 Robux
	{ key = "velocidade70", id = 3754831825, name = "Speed: 70 minutes", prize = { velocidadeSeconds = 70 * MINUTE } }, -- 99 Robux
}

return table.freeze({
	passes = passes,
	products = products,
	moneyMultiplier = 2, -- passe 2x Dinheiro
	vipTreadmillMultiplier = 1.2,
	extraSlots = 2, -- passe +2 Slots
	hatchScale = 0.5, -- passe Choco Rápido: parte do tempo de choque
	-- Pacote da Região, em tempo do ganho típico dela (Formulas.regionPack). [TESTAR]
	regionPack = table.freeze({
		moneySeconds = 60 * MINUTE,
		velocidadeSeconds = 30 * MINUTE,
		diamonds = table.freeze({ 150, 200, 250, 300, 350, 400, 500 }), -- um por região
	}),
	receiptsKept = 100, -- recibos guardados no save, para nunca entregar a mesma compra duas vezes
})
