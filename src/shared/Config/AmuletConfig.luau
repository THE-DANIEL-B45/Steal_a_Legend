--!strict
-- Amuletos: anéis comprados com diamantes na loja do spawn. Um de cada tipo equipado por vez.
-- `id` vai para o save: não renomear depois que houver jogadores.
export type Kind = "treadmill" | "money" | "diamonds" | "hatch"
export type Amulet = {
	id: string,
	kind: Kind,
	level: number, -- 1 a 5: a posição em `levels`
	name: string,
	multiplier: number,
	price: number,
	image: string, -- de tools/desenhar_amuletos.py; "" = ainda não enviada
}
export type Level = { name: string, multiplier: number, price: number }

-- Do mais fraco para o mais forte. Preço em diamantes: os três últimos custam um pacote inteiro da loja de Robux
-- (750, 1700 e 3800, ou 199, 399 e 799 Robux). [TESTAR]
local levels: { Level } = {
	{ name = "MORTAL", multiplier = 1.25, price = 75 },
	{ name = "HERO", multiplier = 1.5, price = 250 },
	{ name = "TITAN", multiplier = 1.75, price = 750 },
	{ name = "OLYMPUS", multiplier = 2, price = 1700 },
	{ name = "PRIMAL CHAOS", multiplier = 2.5, price = 3800 },
}
-- Na ordem das abas. O multiplicador vale para:
--   treadmill: o ganho da esteira; money: a renda das criaturas; diamonds: a chance de cada criatura dar um diamante;
--   hatch: a velocidade dos ovos (2x = metade do tempo).
local kinds: { Kind } = { "treadmill", "money", "diamonds", "hatch" }
local names: { [string]: { string } } = {
	treadmill = { "Runner's Ring", "Ring of Achilles", "Ring of Atalanta", "Ring of Hermes", "Speed of Chaos" },
	money = { "Merchant's Ring", "Ring of Croesus", "Ring of Midas", "Ring of Plutus", "Fortune of Chaos" },
	diamonds = { "Miner's Ring", "Ring of Perseus", "Ring of Hephaestus", "Ring of Hades", "Treasure of Chaos" },
	hatch = { "Nest Ring", "Ring of Chiron", "Ring of Gaia", "Ring of Cronus", "Genesis of Chaos" },
}
local images: { [string]: { string } } = {
	treadmill = {
		"rbxassetid://88505770023175",
		"rbxassetid://124784688347955",
		"rbxassetid://79273773363464",
		"rbxassetid://114628988602165",
		"rbxassetid://109820981957955",
	},
	money = {
		"rbxassetid://71215103973782",
		"rbxassetid://136651338622876",
		"rbxassetid://95220150953841",
		"rbxassetid://123417448101742",
		"rbxassetid://104318730288777",
	},
	diamonds = {
		"rbxassetid://83147000011752",
		"rbxassetid://113012545823886",
		"rbxassetid://96851917553168",
		"rbxassetid://101715701678017",
		"rbxassetid://92638232030703",
	},
	hatch = {
		"rbxassetid://82186056093371",
		"rbxassetid://115021467097804",
		"rbxassetid://116240099912852",
		"rbxassetid://133035682699482",
		"rbxassetid://78946414784465",
	},
}

local amulets: { Amulet } = {}
for _, kind in kinds do
	for index, level in levels do
		table.insert(amulets, {
			id = `{kind}{index}`,
			kind = kind,
			level = index,
			name = names[kind][index],
			multiplier = level.multiplier,
			price = level.price,
			image = images[kind][index],
		})
	end
end

return table.freeze({
	kinds = kinds,
	levels = levels,
	amulets = amulets,
})
