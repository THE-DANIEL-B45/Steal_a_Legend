--!strict
-- O que se vende por Robux. Preços e "à venda" ficam no Creator Hub; a loja lê os dois de lá.
-- `id` vem do Creator Hub: não trocar, ou quem já comprou perde o passe.
local Types = require("../Types")

export type Pass = { key: string, id: number, name: string, text: string }
export type Product = { key: string, id: number, name: string, text: string?, prize: Types.Prize, once: boolean? }

-- Comprados uma vez, valem para sempre.
local passes: { Pass } = {
	{
		key = "doubleMoney",
		id = 2133731177, -- 149 Robux
		name = "2x Dinheiro",
		text = "Dobra a renda das suas criaturas. Multiplica junto com o rebirth.",
	},
	{
		key = "vip",
		id = 2134008620, -- 199 Robux
		name = "VIP",
		text = "Nome dourado com etiqueta VIP, +20% na esteira e ganho offline de 20% por até 12 horas.",
	},
	{
		key = "extraSlots",
		id = 2133994681, -- 149 Robux
		name = "+2 Slots",
		text = "Dois slots a mais no templo, além dos que você compra.",
	},
}

local products: { Product } = {
	{
		key = "starter",
		id = 3753159555, -- 99 Robux
		name = "Pacote Inicial",
		prize = { exclusive = "fenix_celestial", moneySeconds = 5 * 60, boostSeconds = 10 * 60 }, -- [TESTAR]
		once = true,
	},
	{
		key = "boost",
		id = 3753159573, -- 39 Robux
		name = "2x por 30 minutos",
		text = "O tempo só corre com você no jogo.",
		prize = { boostSeconds = 30 * 60 },
	},
	{
		key = "money30",
		id = 3753159558, -- 49 Robux
		name = "Dinheiro: 30 minutos",
		text = "30 minutos da sua renda.",
		prize = { moneySeconds = 30 * 60 },
	},
	{
		key = "money60",
		id = 3753159563, -- 99 Robux
		name = "Dinheiro: 1 hora",
		text = "1 hora da sua renda.",
		prize = { moneySeconds = 60 * 60 },
	},
	{
		key = "money180",
		id = 3753159568, -- 199 Robux
		name = "Dinheiro: 3 horas",
		text = "3 horas da sua renda.",
		prize = { moneySeconds = 3 * 60 * 60 },
	},
	{
		key = "diamonds120",
		id = 3753235242, -- 49 Robux
		name = "120 Diamantes",
		text = "Para comprar amuletos no spawn. O rebirth não tira.",
		prize = { diamonds = 120 },
	},
	{
		key = "diamonds300",
		id = 3753235246, -- 99 Robux
		name = "300 Diamantes",
		text = "Para comprar amuletos no spawn. O rebirth não tira.",
		prize = { diamonds = 300 },
	},
	{
		key = "diamonds750",
		id = 3753235250, -- 199 Robux
		name = "750 Diamantes",
		text = "Para comprar amuletos no spawn. O rebirth não tira.",
		prize = { diamonds = 750 },
	},
}

return table.freeze({
	passes = passes,
	products = products,
	moneyMultiplier = 2, -- passe 2x Dinheiro
	vipTreadmillMultiplier = 1.2,
	extraSlots = 2, -- passe +2 Slots
	receiptsKept = 100, -- recibos guardados no save, para nunca entregar a mesma compra duas vezes
})
