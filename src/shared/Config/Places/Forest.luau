--!strict
-- Floresta Encantada: tudo o que se ajusta neste lugar, do penhasco aos bichos. Quem desenha é client/Life/Places/Forest. Tudo [TESTAR].
-- Posições: x de -84 a 84 e z de 0 (entrada) a -90 (fundo). `side`: -1 é a parede esquerda e 1, a direita.
local rgb = Color3.fromRGB

return {
	cliff = {
		seam = -79, -- shared/Stretches
		floor = rgb(74, 150, 66),
		patches = false, -- o chão é o xadrez de grama de client/Life
		footChance = 0, -- o pé da parede é dos enfeites de client/Life
		clear = { -- sem plantas em volta: { x = , z = , radius = }, a partir da entrada da região
			{ x = -89, z = -38, radius = 8 }, -- moinhos
			{ x = 89, z = -40, radius = 8 },
			{ x = -94, z = -68, radius = 9 }, -- cogumelos gigantes
			{ x = 94, z = -66, radius = 9 },
			{ x = 90, z = -23, radius = 9 }, -- cascata
			{ x = -94, z = -22, radius = 6 }, -- casas de cogumelo
			{ x = 94, z = -50, radius = 6 },
			{ x = -88, z = -54, radius = 6 },
			{ x = 88, z = -80, radius = 6 },
			{ x = -104, z = -76, radius = 13 }, -- clareira no topo: é onde o alce para e olha
			{ x = 104, z = -76, radius = 13 },
		},
		rock = { rgb(150, 88, 50), rgb(128, 74, 44), rgb(170, 104, 60) },
		stone = rgb(112, 140, 168),
		core = rgb(74, 46, 34),
		cap = { rgb(72, 188, 52), rgb(92, 206, 58), rgb(56, 166, 56) },
		trees = { "round", "pine", "round" },
		bushes = { "bush", "bush", "flower", "mushroom" },
		leaves = { rgb(52, 164, 58), rgb(98, 200, 58), rgb(30, 128, 86), rgb(52, 112, 200) },
	},

	-- Onde está o z de cada enfeite que se repete no segundo trecho (shared/Stretches).
	stretches = {
		lamps = "z",
		doors = "z",
		appleTrees = "z",
		pines = "z",
		stumps = "z",
		logs = "z",
		mushrooms = "z",
		fairyMushrooms = "z",
		boulders = "z",
		mills = "z",
		giants = "z",
		houses = "z",
		ledgeTrees = "z",
		vines = "z",
		waterfall = "z",
		pond = "z",
		["butterflies.groups"] = "at",
		["fireflies.groups"] = "z",
		deer = "z",
		snails = "z",
	},

	colors = {
		tile = rgb(98, 186, 40), -- quadrados claros do xadrez
		dirt = rgb(156, 94, 54),
		path = { rgb(150, 170, 196), rgb(128, 148, 178), rgb(174, 190, 212) },
		wood = rgb(120, 72, 42),
		woodDark = rgb(84, 50, 34),
		cut = rgb(222, 176, 112), -- madeira cortada
		birch = rgb(230, 232, 226),
		cream = rgb(244, 232, 204),
		leaves = { rgb(66, 178, 54), rgb(104, 204, 58), rgb(44, 150, 62), rgb(138, 214, 62) },
		bluePine = rgb(48, 108, 206),
		greenPine = rgb(28, 128, 88),
		magenta = rgb(230, 50, 140),
		red = rgb(226, 52, 54),
		stone = rgb(214, 208, 196),
		boulder = rgb(118, 146, 182),
		water = rgb(52, 170, 236),
		waterLight = rgb(176, 234, 255),
		flowers = { rgb(255, 214, 64), rgb(255, 255, 255), rgb(255, 120, 190), rgb(186, 120, 255) },
		fairy = rgb(20, 170, 200), -- brilho ciano dos cogumelos
		fairyNight = rgb(50, 220, 240),
		lamp = rgb(214, 140, 40),
		lampNight = rgb(255, 180, 70),
	},

	-- Enfeites do chão
	portalZ = -13, -- as duas árvores do portal
	tiles = 15, -- lado de cada quadrado do xadrez, mais ou menos: cabe um número inteiro deles
	path = { groups = 33, sway = 13 }, -- trilha de pedras: grupos e quanto ela serpenteia
	lamps = { { side = -1, z = -22 }, { side = 1, z = -33 }, { side = -1, z = -45 }, { side = 1, z = -54 }, { side = -1, z = -68 }, { side = 1, z = -74 } },
	lampLights = 4, -- em cada trecho, quantos postes da lista, do primeiro em diante, têm luz de verdade
	doors = { { side = -1, z = -29 }, { side = -1, z = -60 }, { side = 1, z = -40 }, { side = 1, z = -67 } },
	appleTrees = { { x = -79.5, z = -37 }, { x = -80.5, z = -52 }, { x = -79.5, z = -77 }, { x = 79.5, z = -47 }, { x = 79.5, z = -61 }, { x = 79.5, z = -82 } },
	pines = { { x = -80, z = -85, blue = true }, { x = -78, z = -5, blue = true }, { x = 80, z = -4, blue = false } },
	stumps = { { x = -74, z = -30 }, { x = 74.5, z = -37 }, { x = -75, z = -83 }, { x = 75, z = -70 } },
	logs = { { x = -77.5, z = -32, turn = 12 }, { x = 77.5, z = -57, turn = -14 }, { x = -77, z = -71, turn = 20 }, { x = 77.5, z = -77, turn = 8 } },
	mushrooms = { -- cogumelos vermelhos e magenta do chão
		{ x = -77, z = -18 }, { x = 77.5, z = -43 }, { x = -79, z = -48 }, { x = 78, z = -64 }, { x = -78, z = -81 }, { x = 74, z = -86 }, { x = -73, z = -9 }, { x = 73.5, z = -8 },
	},
	fairyMushrooms = { { x = -82, z = -25 }, { x = 82, z = -36.5 }, { x = -82, z = -56 }, { x = 82, z = -70.5 }, { x = -82, z = -73 }, { x = 81.5, z = -50.5 } },
	boulders = { { x = -80, z = -41 }, { x = 81, z = -79 } },
	tufts = 40, -- capim com flor, sorteados

	-- Enfeites dos degraus
	mills = { { side = -1, z = -38, turns = 0.12 }, { side = 1, z = -40, turns = -0.1 } }, -- voltas por segundo
	giants = { { side = -1, z = -68, scale = 1.05 }, { side = 1, z = -66, scale = 0.95 } }, -- cogumelos gigantes
	houses = { { side = -1, tier = 2, z = -22 }, { side = 1, tier = 2, z = -50 }, { side = -1, tier = 1, z = -54 }, { side = 1, tier = 1, z = -80 } },
	ledgeTrees = {
		{ side = -1, tier = 1, z = -21 }, { side = -1, tier = 1, z = -67 }, { side = -1, tier = 1, z = -83 },
		{ side = -1, tier = 2, z = -33 }, { side = -1, tier = 2, z = -51 }, { side = -1, tier = 2, z = -84 },
		{ side = 1, tier = 1, z = -9 }, { side = 1, tier = 1, z = -54 }, { side = 1, tier = 1, z = -69 },
		{ side = 1, tier = 2, z = -36 }, { side = 1, tier = 2, z = -83 },
	},
	vines = { { side = -1, z = -17 }, { side = -1, z = -33 }, { side = -1, z = -49 }, { side = -1, z = -72 }, { side = 1, z = -46 }, { side = 1, z = -60 }, { side = 1, z = -72 }, { side = 1, z = -86 } },
	waterfall = { z = -23, width = 5, speed = 14 },
	pond = { x = 75.5, z = -23, radius = 6 },

	-- Bichos
	butterflies = {
		scale = 1.35,
		speed = 5,
		flee = 7, -- distância do jogador em que mudam de rumo
		groups = { -- centro e tamanho da caixa de cada nuvem
			{ count = 3, at = Vector3.new(-73, 5, -17), size = Vector3.new(12, 6, 14) },
			{ count = 3, at = Vector3.new(73, 6, -36), size = Vector3.new(12, 6, 14) },
			{ count = 2, at = Vector3.new(-74, 5, -78), size = Vector3.new(12, 6, 14) },
			{ count = 2, at = Vector3.new(0, 15, -34), size = Vector3.new(70, 4, 24) },
		},
		colors = { rgb(30, 120, 255), rgb(30, 120, 255), rgb(170, 80, 240), rgb(255, 150, 40), rgb(255, 90, 170) },
		glow = rgb(40, 130, 255), -- asas à noite
	},
	swarm = { count = 5, every = { 14, 24 }, speed = 8, height = 16, z = { -30, -130 } }, -- nuvem que atravessa o corredor
	fireflies = {
		perGroup = 2,
		color = rgb(150, 230, 30),
		speed = 2.5,
		groups = { { x = -76, z = -24 }, { x = 76, z = -44 }, { x = -78, z = -78 }, { x = 76, z = -72 }, { x = 75, z = -20 } },
	},
	wisps = { count = 5, speed = 1.5, flee = 10, core = rgb(60, 220, 190), halo = rgb(40, 190, 150) }, -- por lado
	deer = {
		{ side = 1, x = 73, z = -48, area = Vector2.new(5, 16), perchZ = -60 },
		{ side = -1, x = -74, z = -26, area = Vector2.new(5, 14), perchZ = -28 },
	},
	deerNotice = 18, -- distância em que pulam para o degrau
	deerWait = 8, -- segundos lá em cima
	frogs = { count = 3, notice = 9, every = { 3, 7 } },
	dragonflies = { count = 3, speed = 14, pause = { 0.8, 2 } },
	snails = { { x = 74, z = -65 }, { x = -75, z = -40 } },
	peckers = { { side = -1, y = 10 }, { side = 1, y = 12 } }, -- pica-paus nas árvores do portal

	-- O alce do tamanho de um morro, que passa por trás do penhasco
	moose = { x = 120, y = 55, from = -50, to = -150, speed = 4.5, stop = 5, every = { 35, 55 }, delay = 12, scale = 1 },

	leaves = { count = 4, fall = { 2.2, 3.6 }, rate = 9, sparkles = 8 }, -- folhas de bloco; `rate` e `sparkles`: folhas e brilhos de partículas, por segundo
}
