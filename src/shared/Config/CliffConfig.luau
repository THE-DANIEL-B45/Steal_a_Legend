--!strict
-- Penhascos em volta da zona segura e do corredor: formato, cores e plantas de cada lugar. Tudo [TESTAR].
-- O relevo cresce para fora do mapa: o espaço de jogo não muda.
export type Spot = { x: number, z: number, radius: number }
export type Theme = {
	rock: { Color3 }, -- tons sorteados bloco a bloco
	stone: Color3, -- pedras encravadas
	core: Color3, -- o fundo, que aparece entre os blocos
	cap: { Color3 }, -- grama, neve ou areia em cima dos degraus
	trees: { string }, -- desenhos de World/Flora
	bushes: { string },
	leaves: { Color3 },
	floor: Color3?, -- chão da região
	patches: boolean?, -- manchas no chão
	footChance: number?, -- no lugar da geral, abaixo
	seam: number?, -- onde os dois trechos de enfeites da região se encontram (shared/Stretches)
	clear: { Spot }?, -- sem plantas, no pé e nos degraus: lugar para um enfeite grande de client/Life
}

-- Ficam com o resto do lugar, em Config/Places.
local regions: { Theme } = {
	require(script.Parent.Places.Forest).cliff,
	require(script.Parent.Places.Crete).cliff,
	require(script.Parent.Places.Forge).cliff,
	require(script.Parent.Places.Atlantis).cliff,
	require(script.Parent.Places.Nordic).cliff,
	require(script.Parent.Places.Egypt).cliff,
	require(script.Parent.Places.Yokai).cliff,
}

return table.freeze({
	seed = 21, -- mude para sortear outro relevo
	-- De baixo para cima: altura do topo e recuo da frente de cada degrau.
	tiers = {
		{ top = 13, setback = 0 },
		{ top = 29, setback = 6 },
		{ top = 41, setback = 13 },
	},
	depth = 24, -- do pé até as costas do penhasco
	columnWidth = { 8, 14 },
	topJitter = 1.6, -- diferença de altura entre blocos vizinhos
	frontJitter = 1.8,
	turnDegrees = 7, -- cada bloco fica um pouco torto e pega a luz de um jeito
	capHeight = { 1.4, 2.2 },
	capOverhang = 0.7,
	drips = 3, -- máximo de pontas de grama penduradas por bloco
	dripLength = { 1, 4.5 },
	stones = 3, -- máximo de pedras e manchas de terra encravadas por bloco
	stoneChance = 0.55, -- de cada uma delas aparecer
	ledgeChance = 0.5, -- de cada bloco dos degraus ter uma planta
	treeChance = 0.6, -- de cada bloco do topo ter uma árvore
	footChance = 0.4, -- de haver uma planta no pé, junto de cada bloco
	barrierHeight = 60, -- parede invisível: ninguém sobe nos degraus
	waterfalls = { -146, 172 }, -- X, na parede da frente da zona segura
	waterfallWidth = 10,
	floorPatches = 54, -- manchas no chão de cada região
	safe = require(script.Parent.Places.Safe).cliff :: Theme,
	regions = regions,
})
