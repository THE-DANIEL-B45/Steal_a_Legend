--!strict
-- Reinos Nórdicos: tudo o que se ajusta neste lugar, do penhasco aos bichos. Quem desenha é client/Life/Places/Nordic. Tudo [TESTAR].
-- Posições a partir da entrada da região: x de -60 a 60 e z de 0 a -90. `side`: -1 esquerda, 1 direita. `tier`: degrau do penhasco.
local rgb = Color3.fromRGB

return {
	cliff = {
		floor = rgb(66, 108, 178), -- aparece como a junta entre as lajes
		patches = false, -- manchas mais claras e mais escuras no chão
		footChance = 0, -- o pé da parede é dos enfeites de client/Life
		clear = { -- sem plantas em volta: a partir da entrada da região
			{ x = -65, z = -38, radius = 11 }, -- castelos
			{ x = 65, z = -38, radius = 11 },
			{ x = -70, z = -20, radius = 8 }, -- salões
			{ x = 70, z = -20, radius = 8 },
			{ x = -78, z = -66, radius = 13 }, -- drácares
			{ x = 78, z = -66, radius = 13 },
			{ x = 69, z = -50, radius = 8 }, -- ursos
			{ x = 69, z = -63, radius = 9 },
			{ x = 63, z = -61, radius = 9 }, -- papagaios-do-mar
			{ x = -63, z = -63, radius = 8 }, -- cachoeira congelada
			{ x = -69, z = -63, radius = 8 },
		},
		rock = { rgb(66, 80, 134), rgb(54, 67, 118), rgb(80, 97, 152) },
		stone = rgb(110, 190, 240),
		core = rgb(40, 54, 98),
		cap = { rgb(232, 241, 252), rgb(212, 228, 247), rgb(244, 249, 255) },
		trees = { "snowPine", "snowPine", "spike" },
		bushes = { "rock", "snowPine", "spike" },
		leaves = { rgb(34, 104, 112), rgb(46, 92, 164), rgb(30, 82, 98) },
	},
	colors = {
		snow = rgb(238, 245, 255),
		snowShade = rgb(196, 215, 243),
		slabs = { rgb(150, 182, 228), rgb(108, 148, 210) }, -- xadrez do chão
		river = rgb(84, 206, 246),
		riverLine = rgb(232, 250, 255),
		water = rgb(24, 74, 150), -- buraco no gelo e lago
		ice = rgb(112, 194, 244),
		iceLight = rgb(166, 222, 252),
		iceDeep = rgb(52, 108, 206), -- telhados dos castelos
		stone = rgb(104, 122, 164),
		wood = rgb(134, 80, 44),
		woodDark = rgb(92, 54, 36),
		red = rgb(196, 46, 50),
		blue = rgb(44, 92, 190),
		gold = rgb(232, 174, 62),
		pines = { rgb(30, 104, 104), rgb(48, 98, 176) },
		rune = rgb(20, 150, 255), -- neon aceso
		runeOff = rgb(22, 66, 128), -- neon apagado
		torch = rgb(255, 130, 24),
		torchDay = rgb(220, 120, 40),
		aurora = { rgb(10, 205, 95), rgb(10, 150, 230), rgb(125, 50, 240) }, -- de um lado ao outro do céu
	},

	portal = { x = 56, z = -5 },
	lamps = { { -1, -21 }, { -1, -53 }, { -1, -71 }, { 1, -28 }, { 1, -45 }, { 1, -79 } },
	doors = { { -1, -29 }, { 1, -19 }, { 1, -52 }, { 1, -68 } },
	pines = { { -1, -41, 9.5 }, { -1, -78, 10 }, { 1, -37, 9 }, { 1, -86, 10 } }, -- lado, z e altura
	lampLights = { { -1, -53 }, { 1, -45 } }, -- postes com luz de verdade
	runestones = { { -1, -35 }, { -1, -84 }, { 1, -57 }, { 1, -32 } },
	crystals = { { -1, -58, 6 }, { -1, -88, 5 }, { 1, -76, 5 } }, -- lado, z e altura
	ledgeCrystals = { { -1, 1, -21, 6 }, { 1, 1, -23, 5 }, { 1, 1, -75, 6 }, { -1, 2, -50, 8 }, { 1, 2, -80, 8 } }, -- lado, degrau, z e altura
	racks = { { -1, -47 }, { 1, -62 } }, -- escudos e lanças
	wallBanners = { { -1, 0, -17 }, { -1, 0, -50 }, { -1, 0, -75 }, { 1, 0, -12 }, { 1, 0, -40 }, { 1, 0, -83 }, { -1, 1, -78 }, { 1, 1, -13 } }, -- lado, degrau (0 é o chão) e z,
	fences = { { -1, -13 }, { -1, -53 }, { 1, -84 } },
	icicles = { { -1, 1, -25 }, { -1, 1, -45 }, { -1, 1, -74 }, { 1, 1, -24 }, { 1, 1, -47 }, { 1, 1, -73 }, { -1, 2, -34 }, { 1, 2, -32 } },
	mounds = { { -49, -10 }, { -50, -33 }, { -48, -78 }, { 48, -8 }, { 49, -30 }, { 50, -58 }, { 49, -85 } },
	pebbles = { { -36, -22 }, { 34, -14 }, { 30, -48 }, { -14, -36 }, { 38, -78 } },
	frostFlowers = 3,
	snowman = { x = -54, z = -26 },
	frozenFall = { side = -1, z = -63 },
	castles = { z = -38 },
	halls = { z = -20 },
	ships = { z = -66, sail = 9, sailRate = 0.4 }, -- graus e vezes por segundo que a vela balança
	runes = { every = 5, step = 0.5 }, -- segundos entre uma onda e outra, e entre uma runa e a próxima
	crystalPulse = 4, -- segundos

	aurora = { height = 77, blades = 14, size = Vector3.new(8.5, 17, 0.3), alpha = 0.62, wave = 3, rate = 0.12 },

	ravens = { x = 54, z = { -14, -14 }, top = 10, height = 18, seconds = 5.6, every = { 15, 25 }, delay = 3, notice = 26 },
	puffins = {
		march = 3,
		path = { { 49, -34 }, { 53, -40 }, { 50, -45 }, { 53, -50 }, { 48, -53 }, { 47, -43 } },
		spacing = 2.8,
		speed = 2,
		flee = { distance = 12, speed = 18, seconds = 1.3 },
		ledge = 2, -- quantos ficam no degrau da direita
		ledgeZ = -61,
	},
	seals = {
		hole = { x = 51, z = -20, radius = 5 },
		rest = { x = 46.4, z = -13.2, turn = 125 }, -- a que toma sol
		notice = 10,
		up = 4, -- segundos com a cabeça para fora
		every = { 3, 6 },
	},
	bears = { z = -56, speed = 2.4, cubSpeed = 4.5 },
	stoats = { speed = 20, notice = 10, peek = 1.3, wait = { 2, 5 }, spots = {
		{ { -53, -37 }, { -53.5, -56 } },
		{ { 54, -59 }, { 54.5, -48 } },
		{ { -53, -86 }, { -53, -73 } },
	} },
	flakes = { count = 8, speed = 3.2, colors = { rgb(20, 160, 255), rgb(120, 80, 255), rgb(0, 200, 235) } }, -- vagalumes gelados
	narwhals = { x = 51, z = -68, radius = 7, every = { 7, 12 }, seconds = 5.5, delay = 1, notice = 11 },
	sleipnir = {
		from = Vector3.new(-88, 62, 2),
		middle = 42, -- altura no meio do corredor
		to = Vector3.new(88, 62, -88),
		seconds = 7,
		every = { 35, 55 },
		delay = 5, -- da primeira vez
		scale = 1.9,
		trail = 3.2, -- segundos que a aurora fica depois dele
	},
}
