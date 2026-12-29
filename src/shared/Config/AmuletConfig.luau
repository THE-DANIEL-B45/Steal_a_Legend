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
	{ name = "HERÓI", multiplier = 1.5, price = 250 },
	{ name = "TITÃ", multiplier = 1.75, price = 750 },
	{ name = "OLIMPO", multiplier = 2, price = 1700 },
	{ name = "CAOS PRIMORDIAL", multiplier = 2.5, price = 3800 },
}
-- Na ordem das abas. O multiplicador vale para:
--   treadmill: o ganho da esteira; money: a renda das criaturas; diamonds: a chance de cada criatura dar um diamante;
--   hatch: a velocidade dos ovos (2x = metade do tempo).
local kinds: { Kind } = { "treadmill", "money", "diamonds", "hatch" }
local names: { [string]: { string } } = {
	treadmill = { "Anel do Corredor", "Anel de Aquiles", "Anel de Atalanta", "Anel de Hermes", "Velocidade do Caos" },
	money = { "Anel do Mercador", "Anel de Creso", "Anel de Midas", "Anel de Pluto", "Fortuna do Caos" },
	diamonds = { "Anel do Mineiro", "Anel de Perseu", "Anel de Hefesto", "Anel de Hades", "Tesouro do Caos" },
	hatch = { "Anel do Ninho", "Anel de Quíron", "Anel de Gaia", "Anel de Cronos", "Gênese do Caos" },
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
