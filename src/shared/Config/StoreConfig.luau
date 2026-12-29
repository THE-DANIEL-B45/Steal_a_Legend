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
		name = "2x Dinheiro",
		perks = { "Dobra a renda das criaturas", "Vem com o Cervo Celestial" }, -- DeerConfig
	},
	{
		key = "vip",
		id = 2134008620, -- 199 Robux
		name = "VIP",
		perks = { "+20% de ganho na esteira", "20% da renda offline, até 12 h", "Nome dourado com VIP" },
	},
	{
		key = "fastHatch",
		id = 2134848817, -- 199 Robux
		name = "Choco Rápido",
		perks = { "Todos os seus ovos", "chocam na metade do tempo" },
	},
	{
		key = "extraSlots",
		id = 2133994681, -- 149 Robux
		name = "+2 Slots",
		perks = { "2 slots a mais no templo" },
	},
	{
		key = "autoCollect",
		id = 2134021403, -- 49 Robux
		name = "Coleta Automática",
		perks = { "Dinheiro e diamantes", "direto para você" },
	},
}

local MINUTE, HOUR = 60, 3600

-- Em cada tipo, do menor para o maior: é a ordem da loja.
local products: { Product } = {
	{
		key = "starter",
		id = 3753159555, -- 99 Robux
		name = "Pacote Inicial",
		prize = { exclusive = "fenix_celestial", moneySeconds = 5 * MINUTE, boostSeconds = 10 * MINUTE }, -- [TESTAR]
		once = true,
	},
	{
		key = "regionPack",
		id = 3754831494, -- 149 Robux
		name = "Pacote da Região",
		prize = {},
		regionPack = true,
	},
	-- Bônus só para quem compra.
	{ key = "boost10", id = 3754831764, name = "2x por 10 minutos", prize = { boostSeconds = 10 * MINUTE } }, -- 15 Robux
	{ key = "boost", id = 3753159573, name = "2x por 30 minutos", prize = { boostSeconds = 30 * MINUTE } }, -- 39 Robux
	-- Bônus para o servidor inteiro.
	{ key = "party15", id = 3754831769, name = "Festa do Servidor: 15 minutos", prize = { partySeconds = 15 * MINUTE } }, -- 79 Robux
	{ key = "party45", id = 3754831772, name = "Festa do Servidor: 45 minutos", prize = { partySeconds = 45 * MINUTE } }, -- 179 Robux
	-- Dinheiro, em tempo de renda.
	{ key = "money5", id = 3754831775, name = "Dinheiro: 5 minutos", prize = { moneySeconds = 5 * MINUTE } }, -- 9 Robux
	{ key = "money30", id = 3753159558, name = "Dinheiro: 30 minutos", prize = { moneySeconds = 30 * MINUTE } }, -- 49 Robux
	{ key = "money70", id = 3753159563, name = "Dinheiro: 70 minutos", prize = { moneySeconds = 70 * MINUTE } }, -- 99 Robux
	{ key = "money180", id = 3753159568, name = "Dinheiro: 3 horas", prize = { moneySeconds = 3 * HOUR } }, -- 199 Robux
	{ key = "money420", id = 3754831782, name = "Dinheiro: 7 horas", prize = { moneySeconds = 7 * HOUR } }, -- 399 Robux
	{ key = "money960", id = 3754831793, name = "Dinheiro: 16 horas", prize = { moneySeconds = 16 * HOUR } }, -- 799 Robux
	-- Diamantes.
	{ key = "diamonds20", id = 3754831800, name = "20 Diamantes", prize = { diamonds = 20 } }, -- 9 Robux
	{ key = "diamonds120", id = 3753235242, name = "120 Diamantes", prize = { diamonds = 120 } }, -- 49 Robux
	{ key = "diamonds300", id = 3753235246, name = "300 Diamantes", prize = { diamonds = 300 } }, -- 99 Robux
	{ key = "diamonds750", id = 3753235250, name = "750 Diamantes", prize = { diamonds = 750 } }, -- 199 Robux
	{ key = "diamonds1700", id = 3754831807, name = "1700 Diamantes", prize = { diamonds = 1700 } }, -- 399 Robux
	{ key = "diamonds3800", id = 3754831810, name = "3800 Diamantes", prize = { diamonds = 3800 } }, -- 799 Robux
	-- Velocidade, em tempo de esteira.
	{ key = "velocidade10", id = 3754831815, name = "Velocidade: 10 minutos", prize = { velocidadeSeconds = 10 * MINUTE } }, -- 19 Robux
	{ key = "velocidade30", id = 3754831819, name = "Velocidade: 30 minutos", prize = { velocidadeSeconds = 30 * MINUTE } }, -- 49 Robux
	{ key = "velocidade70", id = 3754831825, name = "Velocidade: 70 minutos", prize = { velocidadeSeconds = 70 * MINUTE } }, -- 99 Robux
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
