--!strict
-- Labirinto de Creta: tudo o que se ajusta neste lugar, do penhasco aos bichos. Quem desenha é client/Life/Places/Crete. Tudo [TESTAR].
-- Posições: `side` -1 é a esquerda de quem entra e 1, a direita; z vai de 0 (entrada) a -90 (fundo).
local rgb = Color3.fromRGB

return {
	cliff = {
		seam = -75, -- shared/Stretches
		floor = rgb(210, 176, 124),
		patches = false, -- o chão é de lajes, abaixo
		footChance = 0, -- o pé da parede é dos enfeites de client/Life
		clear = { -- sem plantas em volta: x, z e raio, a partir da entrada da região
			{ x = -90, z = -36, radius = 10 }, -- palácios
			{ x = 90, z = -36, radius = 10 },
			{ x = -103, z = -66, radius = 9 }, -- touros de ouro
			{ x = 103, z = -66, radius = 9 },
			{ x = -94, z = -20, radius = 6 }, -- pérgolas
			{ x = 94, z = -20, radius = 6 },
			{ x = -94, z = -46, radius = 6 },
			{ x = 94, z = -46, radius = 6 },
			{ x = -93, z = -80, radius = 9 }, -- cabras
			{ x = -93, z = -56, radius = 7 },
			{ x = 93, z = -56, radius = 7 },
			{ x = 93, z = -80, radius = 9 },
		},
		rock = { rgb(228, 194, 140), rgb(208, 166, 112), rgb(236, 212, 168) },
		stone = rgb(70, 118, 196),
		core = rgb(160, 126, 92),
		cap = { rgb(112, 176, 58), rgb(134, 194, 70), rgb(96, 156, 52) },
		trees = { "round" },
		bushes = { "bush", "flower", "bush" },
		leaves = { rgb(104, 152, 66), rgb(228, 64, 148), rgb(130, 172, 80), rgb(206, 48, 132) },
	},
	-- Onde está o z de cada enfeite que se repete no segundo trecho (shared/Stretches).
	stretches = {
		torches = "z",
		loggias = "z",
		stalls = "z",
		doors = "z",
		ruins = "z",
		olives = "z",
		amphoras = "z",
		planters = "z",
		owlColumns = "z",
		hives = "z",
		lowMaze = "z",
		palaces = "z",
		bulls = "z",
		pergolas = "z",
		banners = "z",
		cypresses = "z",
		vines = "z",
		["goats.homes"] = "z",
		["hedgehogs.homes"] = "z",
		["butterflies.homes"] = "z",
	},

	colors = {
		cream = rgb(242, 232, 210),
		creamDark = rgb(206, 188, 154),
		cobalt = rgb(30, 78, 184),
		cobaltDark = rgb(22, 52, 128),
		sky = rgb(74, 156, 226),
		red = rgb(190, 44, 38),
		gold = rgb(244, 184, 52),
		goldDark = rgb(204, 136, 36),
		black = rgb(34, 28, 34),
		white = rgb(252, 248, 238),
		clay = rgb(206, 104, 62),
		wood = rgb(120, 78, 48),
		olive = { rgb(126, 156, 84), rgb(146, 174, 98), rgb(108, 138, 74) },
		oliveFruit = rgb(86, 44, 96),
		hedge = rgb(66, 138, 58),
		cypress = { rgb(40, 104, 62), rgb(50, 120, 68) },
		bougainvillea = { rgb(232, 52, 146), rgb(206, 38, 128), rgb(246, 96, 172) },
		slabs = { rgb(232, 212, 172), rgb(232, 212, 172), rgb(112, 152, 210) },
		windowDay = rgb(255, 176, 60), -- neon
		windowNight = rgb(255, 140, 20),
		flame = rgb(255, 104, 10), -- neon
		flameCore = rgb(255, 190, 40),
	},

	-- Chão
	slabSize = 10.6, -- lajes em xadrez, uma a cada 11 studs
	slabMissing = 0.1, -- parte das lajes que falta
	-- Desenhos no meio da região: z de cada um
	seals = { -26, -108 }, -- labirinto
	axes = { -67 }, -- machado de duas lâminas
	border = 66.2, -- faixa de meandros: distância do meio do corredor
	tufts = 5,

	-- Enfeites do pé da parede
	portal = { x = 80, z = -5 },
	torches = {
		{ side = -1, z = -18, light = true },
		{ side = -1, z = -48 },
		{ side = -1, z = -72, light = true },
		{ side = 1, z = -17, light = true },
		{ side = 1, z = -45 },
		{ side = 1, z = -71, light = true },
	},
	loggias = { { side = -1, z = -26 }, { side = -1, z = -80 }, { side = 1, z = -26 }, { side = 1, z = -61 } }, -- colunas e afresco
	stalls = { { side = -1, z = -37 }, { side = 1, z = -84 } }, -- barracas de toldo
	doors = { { side = -1, z = -61 }, { side = 1, z = -39 } },
	ruins = { { side = -1, z = -11.5 }, { side = 1, z = -76 } }, -- muros altos do labirinto
	olives = { { side = -1, z = -54 }, { side = 1, z = -51 }, { side = -1, z = -87 } },
	amphoras = {
		{ x = -77.5, z = -20 },
		{ x = -78, z = -32.5 },
		{ x = -78, z = -57 },
		{ x = -77.8, z = -74.5 },
		{ x = 78, z = -20 },
		{ x = 78, z = -32 },
		{ x = 80, z = -68 },
		{ x = 78, z = -78.5 },
	},
	planters = { { x = -74, z = -14 }, { x = -74, z = -52 }, { x = 74, z = -14 }, { x = 74, z = -36 } },
	owlColumns = { { side = -1, z = -67 }, { side = -1, z = -45.5 }, { side = 1, z = -12 } },
	hives = { { side = -1, z = -43 }, { side = 1, z = -34.5 } },
	lowMaze = { side = -1, z = -24, walls = 5, gap = 4 }, -- muretes por onde o novelo rola

	-- Enfeites dos degraus
	palaces = { { side = -1, z = -36 }, { side = 1, z = -36 } },
	bulls = { { side = -1, z = -66 }, { side = 1, z = -66 } },
	bullScale = 1.15,
	pergolas = { { side = -1, z = -20 }, { side = 1, z = -20 }, { side = -1, z = -46 }, { side = 1, z = -46 } },
	banners = { { side = -1, z = -61 }, { side = -1, z = -87 }, { side = 1, z = -61 }, { side = 1, z = -87 } },
	cypresses = {
		{ side = -1, tier = 1, z = -49 },
		{ side = -1, tier = 1, z = -22 },
		{ side = -1, tier = 2, z = -36 },
		{ side = 1, tier = 1, z = -49 },
		{ side = 1, tier = 1, z = -22 },
		{ side = 1, tier = 2, z = -36 },
	},
	vines = { -- buganvílias penduradas na beira do degrau
		{ side = -1, tier = 1, z = -15 },
		{ side = -1, tier = 1, z = -46 },
		{ side = -1, tier = 1, z = -70 },
		{ side = -1, tier = 2, z = -27 },
		{ side = 1, tier = 1, z = -15 },
		{ side = 1, tier = 1, z = -48 },
		{ side = 1, tier = 1, z = -70 },
		{ side = 1, tier = 2, z = -27 },
		{ side = 1, tier = 2, z = -70 },
	},

	-- Luz e partículas
	torchLight = { color = rgb(255, 180, 90), range = 18, brightness = 1.6 },
	portalLight = { color = rgb(255, 170, 70), range = 24, brightness = 1.8 },
	pollenRate = 48,
	petalRate = 14,

	-- Bichos
	owls = { scale = 1.25, turn = 120, every = { 2, 5 }, notice = 25 },
	swallows = { count = 8, scale = 1.5, speed = 24, spacing = 0.014, low = 17, high = 29 },
	goats = { -- vivem nos degraus, perto destes z
		scale = 1.35,
		homes = { { side = -1, z = -80 }, { side = -1, z = -56 }, { side = 1, z = -80 }, { side = 1, z = -56 } },
		range = 3, -- studs para os lados
		every = { 4, 9 }, -- segundos entre um salto e outro
		jumpSeconds = 0.7,
		scare = 22, -- distância do jogador que faz a cabra subir
	},
	bees = { perHive = 5, scale = 1.3, radius = 3, speed = 7, flee = 6 },
	hedgehogs = {
		scale = 1.15,
		speed = 1.5,
		scare = 9,
		curlSeconds = 4,
		homes = { -- meio da área e o tamanho dela
			{ x = -73.5, z = -64, width = 5, length = 16 },
			{ x = 74, z = -26, width = 5, length = 14 },
			{ x = 74, z = -84, width = 5, length = 9 },
		},
	},
	yarn = { speed = 4, fleeSpeed = 12, scare = 8, color = rgb(70, 184, 240) },
	butterflies = {
		scale = 1.3,
		speed = 5,
		homes = { { x = -74, y = 4, z = -14 }, { x = -74, y = 4, z = -52 }, { x = 74, y = 4, z = -14 }, { x = 74, y = 4, z = -36 }, { x = -78, y = 6, z = -78 } },
		wings = { rgb(38, 98, 230), rgb(255, 204, 40), rgb(255, 120, 40) },
	},
	icarus = { every = { 35, 55 }, delay = 5, seconds = 15, high = 62, low = 34, loop = 9 }, -- voo de Dédalo e Ícaro
}
