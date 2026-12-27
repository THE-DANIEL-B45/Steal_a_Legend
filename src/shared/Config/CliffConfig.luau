--!strict
-- Penhascos em volta da zona segura e do corredor: formato, cores e plantas de cada lugar. Tudo [TESTAR].
-- O relevo cresce para fora do mapa: o espaço de jogo não muda.
local rgb = Color3.fromRGB

export type Theme = {
	rock: { Color3 }, -- tons sorteados bloco a bloco
	stone: Color3, -- pedras encravadas
	core: Color3, -- o fundo, que aparece entre os blocos
	cap: { Color3 }, -- grama, neve ou areia em cima dos degraus
	trees: { string }, -- desenhos de World/Flora
	bushes: { string },
	leaves: { Color3 },
}

local GREENS = { rgb(76, 190, 40), rgb(92, 208, 48), rgb(62, 170, 38) }
local LEAVES = { rgb(58, 168, 48), rgb(84, 196, 60), rgb(42, 142, 52), rgb(120, 210, 62) }

local safe: Theme = {
	rock = { rgb(158, 106, 62), rgb(140, 91, 54), rgb(174, 121, 72), rgb(126, 81, 50) },
	stone = rgb(122, 142, 172),
	core = rgb(96, 60, 38),
	cap = GREENS,
	trees = { "round", "round", "pine" },
	bushes = { "bush", "bush", "flower", "rock" },
	leaves = LEAVES,
}

local regions: { Theme } = {
	{ -- Floresta Encantada
		rock = { rgb(134, 96, 62), rgb(116, 82, 56), rgb(152, 111, 72) },
		stone = rgb(104, 134, 128),
		core = rgb(66, 48, 38),
		cap = { rgb(58, 172, 58), rgb(76, 190, 62), rgb(46, 152, 60) },
		trees = { "round", "pine", "round" },
		bushes = { "bush", "bush", "flower", "mushroom" },
		leaves = { rgb(44, 150, 62), rgb(68, 178, 70), rgb(38, 128, 78), rgb(150, 96, 214) },
	},
	{ -- Labirinto de Creta
		rock = { rgb(204, 176, 128), rgb(188, 158, 112), rgb(218, 192, 146) },
		stone = rgb(236, 226, 204),
		core = rgb(140, 112, 78),
		cap = { rgb(142, 172, 62), rgb(158, 186, 74), rgb(126, 156, 58) },
		trees = { "column", "round", "column" },
		bushes = { "bush", "rock", "bush" },
		leaves = { rgb(118, 150, 66), rgb(138, 168, 78), rgb(100, 134, 62) },
	},
	{ -- Forja Vulcânica
		rock = { rgb(82, 56, 58), rgb(68, 47, 52), rgb(98, 64, 60) },
		stone = rgb(48, 40, 48),
		core = rgb(255, 96, 24), -- a lava entre as rochas
		cap = { rgb(54, 44, 50), rgb(62, 50, 54), rgb(46, 38, 46) },
		trees = { "spike", "ember", "spike" },
		bushes = { "ember", "rock", "rock" },
		leaves = { rgb(255, 120, 30), rgb(255, 80, 24) },
	},
	{ -- Atlantis
		rock = { rgb(52, 116, 140), rgb(44, 100, 128), rgb(64, 134, 154) },
		stone = rgb(150, 206, 206),
		core = rgb(26, 66, 92),
		cap = { rgb(48, 186, 160), rgb(64, 204, 172), rgb(38, 166, 150) },
		trees = { "coral", "column", "coral" },
		bushes = { "coral", "rock", "bush" },
		leaves = { rgb(255, 118, 128), rgb(255, 168, 84), rgb(188, 110, 226), rgb(255, 214, 96) },
	},
	{ -- Reinos Nórdicos
		rock = { rgb(112, 132, 160), rgb(98, 116, 146), rgb(130, 150, 176) },
		stone = rgb(160, 206, 236),
		core = rgb(66, 80, 108),
		cap = { rgb(236, 244, 252), rgb(224, 236, 248), rgb(246, 250, 255) },
		trees = { "snowPine", "snowPine", "spike" },
		bushes = { "rock", "snowPine", "rock" },
		leaves = { rgb(48, 118, 98), rgb(58, 134, 106), rgb(40, 100, 92) },
	},
	{ -- Deserto Egípcio
		rock = { rgb(220, 148, 74), rgb(204, 130, 62), rgb(234, 166, 92) },
		stone = rgb(246, 206, 136),
		core = rgb(156, 92, 48),
		cap = { rgb(248, 208, 122), rgb(240, 196, 108), rgb(252, 218, 138) },
		trees = { "palm", "cactus", "palm" },
		bushes = { "cactus", "rock", "bush" },
		leaves = { rgb(82, 172, 74), rgb(102, 188, 80), rgb(66, 150, 72) },
	},
	{ -- Floresta dos Yokais
		rock = { rgb(108, 84, 112), rgb(94, 72, 100), rgb(124, 96, 124) },
		stone = rgb(158, 146, 176),
		core = rgb(62, 46, 72),
		cap = { rgb(126, 184, 92), rgb(142, 198, 100), rgb(112, 168, 88) },
		trees = { "round", "round", "pine" },
		bushes = { "bush", "flower", "rock" },
		leaves = { rgb(255, 158, 200), rgb(255, 182, 214), rgb(244, 130, 184), rgb(255, 202, 226) },
	},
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
	waterfalls = { -118, 134 }, -- X, na parede da frente da zona segura
	waterfallWidth = 10,
	floorPatches = 16, -- manchas no chão de cada região
	safe = safe,
	regions = regions,
})
