--!strict
-- Forja Vulcânica: tudo o que se ajusta neste lugar, do penhasco aos bichos. Quem desenha é client/Life/Places/Forge. Tudo [TESTAR].
-- Posições: x de -84 (esquerda) a 84 e z de 0 (entrada) a -90 (fundo). `side`: -1 esquerda, 1 direita.
local rgb = Color3.fromRGB

return {
	cliff = {
		seam = -80, -- shared/Stretches
		floor = rgb(50, 36, 40),
		patches = false, -- o chão tem lajes
		footChance = 0, -- o pé da parede é dos enfeites de client/Life
		clear = { -- sem plantas em volta: a partir da entrada da região
			{ x = -91, z = -36, radius = 14 }, -- vulcões
			{ x = 91, z = -36, radius = 14 },
			{ x = -104, z = -70, radius = 11 }, -- fornalhas
			{ x = 104, z = -70, radius = 11 },
			{ x = 104, z = -43, radius = 13 }, -- tartaruga-vulcão
			{ x = -86, z = -60, radius = 5 }, -- toupeiras
			{ x = 86, z = -60, radius = 5 },
		},
		rock = { rgb(96, 50, 48), rgb(78, 42, 47), rgb(112, 58, 50) },
		stone = rgb(50, 38, 50),
		core = rgb(255, 96, 24), -- a lava entre as rochas
		cap = { rgb(74, 48, 52), rgb(88, 56, 56), rgb(62, 42, 48) },
		trees = { "spike", "spike", "ember" },
		bushes = { "ember", "rock", "spike" },
		leaves = { rgb(230, 84, 10), rgb(216, 66, 6), rgb(236, 120, 16) },
	},

	-- Onde está o z de cada enfeite que se repete no segundo trecho (shared/Stretches).
	stretches = {
		pebbles = 2,
		cracks = 2,
		lamps = 2,
		doors = 2,
		anvils = 2,
		weapons = 2,
		crystals = 3,
		ledgeCrystals = 3,
		trees = 3,
		needles = 3,
		basalt = 3,
		chains = 2,
		cauldrons = 2,
		trickles = 2,
		volcano = "z",
		furnaceZ = "self",
		pool = "z",
		["crabs.areas"] = 2,
		["moths.spots"] = 3,
		["birds.perches"] = 2,
		["armadillos.tracks"] = 2,
		["moles.spots"] = 2,
	},

	colors = {
		slabs = { rgb(82, 58, 58), rgb(70, 49, 52), rgb(93, 64, 60) },
		crust = rgb(220, 82, 2), -- beira da lava
		lava = rgb(246, 106, 6),
		lavaHot = rgb(255, 140, 14),
		plate = rgb(255, 196, 40), -- placas claras que correm na lava
		basalt = rgb(58, 45, 58),
		basaltLight = rgb(82, 62, 74),
		iron = rgb(70, 78, 100),
		ironLight = rgb(118, 130, 156),
		bronze = rgb(206, 132, 52),
		gold = rgb(246, 186, 60),
		brick = rgb(178, 84, 50),
		brickDark = rgb(132, 58, 42),
		wood = rgb(66, 44, 44),
		glass = rgb(255, 140, 24), -- lanternas
		glassNight = rgb(255, 176, 50),
		crystal = rgb(232, 76, 22),
		crystalCore = rgb(255, 104, 10),
		obsidian = rgb(64, 46, 82),
		obsidianCore = rgb(96, 66, 126),
		canopy = { rgb(224, 66, 22), rgb(244, 98, 26), rgb(196, 44, 24) },
		canopyTip = rgb(255, 184, 48),
	},

	rivers = {
		width = 7,
		core = 4.2, -- largura da parte clara
		speed = 3.2, -- studs por segundo
		plates = 13, -- placas claras em cada rio
		-- x do meio do rio, a cada 9 studs a partir da entrada.
		{ -70, -68, -66, -69, -73, -76, -76, -75, -72, -69, -73, -76, -76, -75, -72, -69, -68 },
		{ 70, 67, 64, 61, 64, 68, 66, 62, 66, 61, 64, 68, 66, 62, 66, 70, 69 },
	},
	pulse = { rate = 0.35, wave = 24 }, -- clarão que corre na lava: vezes por segundo e studs entre dois

	-- Chão: { x, z }
	pebbles = { { -13, -17 }, { 41, -8 }, { -42, -20 }, { 17, -52 }, { -8, -66 }, { 39, -79 }, { -46, -84 } },
	cracks = { { -29, -14 }, { 34, -22 }, { -36, -31 }, { 29, -47 }, { 38, -66 }, { -28, -80 }, { 22, -83 } },

	-- Enfeites do rodapé (x positivo) e dos degraus: { side, z, ... }
	lamps = { { -1, -13 }, { -1, -43 }, { -1, -64 }, { -1, -86 }, { 1, -14 }, { 1, -43 }, { 1, -63 }, { 1, -85 } },
	doors = { { -1, -25 }, { -1, -51 }, { -1, -76 }, { 1, -50 }, { 1, -74 } },
	anvils = { { -1, -19 }, { 1, -57 } },
	weapons = { { -1, -70 }, { 1, -68 } },
	crystals = { -- side, x, z, altura, obsidiana?
		{ -1, 79, -31, 5 },
		{ -1, 81, -57, 6, true },
		{ -1, 79.5, -82, 6 },
		{ 1, 79.5, -9, 6 },
		{ 1, 80.5, -31, 4.5, true },
		{ 1, 79.5, -79, 6 },
	},
	ledgeCrystals = { -- side, degrau, z, altura, obsidiana?
		{ -1, 1, -17, 7 },
		{ -1, 1, -67, 7.5 },
		{ -1, 1, -83, 6, true },
		{ -1, 2, -52, 8 },
		{ -1, 2, -22, 8, true },
		{ 1, 1, -13, 7.5 },
		{ 1, 1, -68, 7 },
		{ 1, 1, -84, 6.5, true },
		{ 1, 2, -21, 8 },
		{ 1, 2, -57, 8, true },
	},
	trees = { -- side, degrau, z, tamanho
		{ -1, 2, -12, 1.25 },
		{ -1, 2, -63, 1.3 },
		{ -1, 2, -80, 1.1 },
		{ 1, 2, -10, 1.1 },
		{ 1, 2, -66, 1.2 },
		{ 1, 2, -82, 1.3 },
	},
	needles = { { -1, 1, -8 }, { -1, 1, -88 }, { 1, 1, -88 }, { 1, 2, -50 }, { -1, 2, -88 }, { 1, 2, -74 } },
	basalt = { { -1, 81, -7.5 }, { -1, 81, -46 }, { -1, 81, -89 }, { 1, 81.5, -19 }, { 1, 81, -46 }, { 1, 80.5, -88.5 } },
	chains = { { -1, -20 }, { -1, -57 }, { -1, -70 }, { 1, -10 }, { 1, -56 }, { 1, -67 }, { 1, -80 } },
	cauldrons = { { -1, -56 }, { -1, -86 }, { 1, -56 }, { 1, -86 } }, -- side, z
	trickles = { { -1, -72 }, { 1, -72 } }, -- fios de lava entre os degraus

	volcano = { z = -36, height = 18, width = 18 },
	fireballs = {
		perVolcano = 2,
		every = { 1.2, 3 }, -- segundos entre a queda e o próximo lançamento
		seconds = 1.8, -- de voo
		height = { 8, 12 }, -- acima da boca
		x = { 77, 82 }, -- onde caem: sempre junto da parede
		spread = 13, -- studs para cada lado do vulcão
		colors = { rgb(255, 176, 30), rgb(255, 140, 16), rgb(244, 96, 8), rgb(214, 60, 8) }, -- a bola e o rastro
	},
	furnaceZ = -70,
	gearSpeed = 30, -- graus por segundo
	fallSpeed = 5, -- lava que desce a parede

	crabs = {
		scale = 1.35,
		speed = 4,
		flee = { distance = 11, speed = 26 },
		pause = { 1, 4 },
		areas = { -- x, z, largura e comprimento de onde cada um anda
			{ -76, -20, 5, 18 },
			{ -76, -83, 5, 11 },
			{ 74.5, -48, 7, 16 },
			{ 75, -80, 6, 14 },
		},
		shell = rgb(92, 58, 72),
		claw = rgb(206, 78, 44),
	},
	pool = { x = 75, z = -24 },
	fish = { count = 4, scale = 1.5, height = 7, seconds = 1.15, every = { 2.5, 7 } },
	moths = {
		perGroup = 3,
		scale = 1.6,
		speed = 6,
		spots = { { 78, 8.5, -14 }, { -78, 8.5, -13 }, { 78, 8.5, -63 } }, -- em volta dos postes
	},
	birds = {
		count = 3,
		scale = 1.45,
		speed = 22,
		rest = { 6, 14 }, -- segundos em cada poleiro
		arc = 14, -- sobem isto acima dos poleiros ao cruzar o corredor
		perches = { { -1, -23 }, { -1, -50 }, { -1, -77 }, { 1, -23 }, { 1, -50 }, { 1, -77 } },
	},
	armadillos = {
		scale = 1.5,
		walk = 2.2,
		roll = 24,
		distance = 11, -- o jogador mais perto que isto: vira bola e rola para longe
		every = { 7, 14 }, -- de vez em quando rola sem susto
		tracks = { { 76, -52, -74 }, { -77, -8, -30 } }, -- x, e z de uma ponta à outra
	},
	moles = {
		scale = 1.7,
		every = { 2, 5 }, -- segundos dentro do buraco
		notice = 16,
		spots = { { -1, -60 }, { 1, -60 } },
	},
	turtle = {
		x = 116,
		y = 38.5,
		z = -97,
		scale = 1.1,
		rise = 9,
		every = { 30, 50 }, -- segundos entre uma erupção e outra
		first = 10,
		seconds = 4, -- de erupção
	},
	embers = 90, -- brasas por segundo na região toda
}
