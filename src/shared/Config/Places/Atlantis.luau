--!strict
-- Atlantis: tudo o que se ajusta neste lugar, do penhasco aos bichos. Quem desenha é client/Life/Places/Atlantis. Tudo [TESTAR].
-- Posições a partir da entrada da região: x de -84 a 84, z de 0 a -90.
local rgb = Color3.fromRGB

return {
	cliff = {
		seam = -79, -- shared/Stretches
		floor = rgb(20, 104, 150),
		patches = false, -- o chão é o mosaico de lajes
		footChance = 0, -- o pé da parede é dos enfeites de client/Life
		clear = { -- sem plantas em volta: { x = , z = , radius = }, a partir da entrada da região
			{ x = -88, z = -42, radius = 9 }, -- templos
			{ x = 88, z = -42, radius = 9 },
			{ x = -102, z = -68, radius = 9 }, -- águas-vivas gigantes
			{ x = 102, z = -68, radius = 9 },
			{ x = -94, z = -22, radius = 7 }, -- ruínas
			{ x = 94, z = -22, radius = 7 },
			{ x = -94, z = -58, radius = 7 },
			{ x = 94, z = -58, radius = 7 },
		},
		rock = { rgb(40, 92, 140), rgb(32, 76, 122), rgb(52, 110, 156) },
		stone = rgb(110, 190, 206),
		core = rgb(18, 46, 84),
		cap = { rgb(30, 180, 170), rgb(48, 202, 184), rgb(24, 156, 156) },
		trees = { "coral", "coral", "column" },
		bushes = { "coral", "rock", "coral" },
		leaves = { rgb(255, 104, 112), rgb(255, 150, 70), rgb(222, 70, 190), rgb(255, 210, 84) },
	},
	-- Onde está o z de cada enfeite que se repete no segundo trecho (shared/Stretches).
	stretches = {
		sandSpots = 2,
		lamps = 2,
		doors = 2,
		branchCorals = 2,
		tubeCorals = 2,
		anemones = 2,
		weeds = 2,
		clams = 2,
		treasures = 2,
		pebbles = 2,
		starfish = 2,
		temples = "self",
		ruins = "self",
		ledgeCrystals = "z",
		ledgeCorals = "self",
		hangingLeft = "self",
		hangingRight = "self",
		hangingHigh = "self",
		["jellyfish.list"] = "z",
		["jellyfish.giant"] = "z",
		["puffers.list"] = "z",
	},

	colors = {
		tile = rgb(44, 158, 176),
		sand = rgb(240, 214, 150),
		water = rgb(16, 84, 190), -- funda, para se destacar do mosaico
		fall = rgb(40, 180, 240), -- queda d'água
		crystal = rgb(96, 124, 246),
		shine = rgb(170, 244, 255), -- reflexos e espuma
		stone = rgb(92, 150, 190),
		marble = rgb(196, 226, 228),
		gold = rgb(244, 196, 76),
		roof = rgb(38, 104, 206),
		bronze = rgb(30, 66, 84),
		weed = { rgb(60, 190, 96), rgb(110, 214, 70), rgb(36, 160, 110) },
		coral = { rgb(255, 92, 104), rgb(255, 146, 60), rgb(222, 70, 190), rgb(255, 206, 70) },
		cyan = rgb(0, 190, 235), -- neon
		magenta = rgb(235, 30, 190), -- neon
	},
	tridents = { -20, -106 }, -- z de cada selo no meio do chão, até o fim da região
	pools = { -- até o fim da região; `fall`: com queda d'água. As duas da esquerda acompanham os trechos
		{ x = -64, z = -30, width = 24, depth = 18, fall = true },
		{ x = -64, z = -84, width = 24, depth = 18, fall = true },
		{ x = -64, z = -126, width = 24, depth = 18 },
		{ x = 68, z = -24, width = 20, depth = 14, fall = true },
		{ x = 68, z = -124, width = 20, depth = 14 },
	},

	-- Chão e pé da parede: { x, z }
	sandSpots = { { -72, -10 }, { -74, -51 }, { -70, -86 }, { 72, -9 }, { 74, -41 }, { 72, -84 } },
	lamps = { { -81, -19 }, { -81, -45 }, { -81, -77 }, { 81, -15 }, { 81, -44 }, { 81, -76 } },
	doors = { { -83.3, -52 }, { -83.3, -69 }, { 83.3, -33 }, { 83.3, -56 } },
	branchCorals = { { -80, -12 }, { -80, -60 }, { -80, -87 }, { 80, -40 }, { 80, -50 }, { 80, -65 }, { 80, -87 } },
	tubeCorals = { { -81, -24 }, { -80.5, -40 }, { -81, -64 }, { -81, -81 }, { 81, -19 }, { 81, -61 }, { 80.5, -80 } },
	anemones = { { -75, -14 }, { -76, -46 }, { -74, -85 }, { 74, -35 }, { 76, -49 }, { 75, -84 } },
	weeds = {
		{ -82, -9 }, { -82, -36 }, { -82, -48 }, { -82, -57 }, { -82, -74 }, { -82, -84 },
		{ 82, -9.5 }, { 82, -31 }, { 82, -47 }, { 82, -53 }, { 82, -60 }, { 82, -73 }, { 82, -84 },
	},
	clams = { { -79, -55.5 }, { 79.5, -70 } },
	treasures = { { -79, -72 }, { 79, -11 } },
	pebbles = { { -28, -11 }, { 33.6, -13 }, { -25.2, -62 }, { 36.4, -33 }, { 11.2, -52 }, { -33.6, -52 } },
	starfish = { { -42, -13 }, { 47.6, -10 }, { -72, -56 }, { 71, -39 }, { -19.6, -80 }, { 69, -86 } },

	-- Degraus dos dois lados: z
	temples = { -42 },
	ruins = { -22, -58 },
	ledgeCrystals = { { tier = 1, z = -17 }, { tier = 1, z = -78 }, { tier = 2, z = -84 }, { tier = 2, z = -40 } },
	ledgeCorals = { -29, -53, -64, -87 }, -- na beira do primeiro degrau
	hangingLeft = { -12, -22, -38, -47, -60, -75, -84 }, -- algas penduradas, longe das portas e das quedas d'água
	hangingRight = { -12, -17.5, -38, -47, -63, -73, -83 },
	hangingHigh = { -14, -50, -74 }, -- no segundo degrau

	dolphins = {
		count = 5,
		size = 1.35,
		body = rgb(118, 158, 226),
		belly = rgb(225, 240, 250),
		stripe = rgb(0, 190, 240), -- neon
		common = { -- de uma poça da esquerda para a outra
			routes = { { 1, 2 }, { 2, 3 } }, -- de que poça para qual
			together = 2,
			every = { 4, 8 }, -- segundos de descanso
			height = 17,
			seconds = 2.7,
			gap = 0.6, -- segundos entre um golfinho e o próximo
		},
		wow = { -- todos juntos por cima do corredor
			routes = { { 1, 4 }, { 3, 5 } },
			every = { 28, 45 },
			height = 34, -- menos que isto, eles passam baixo demais perto do jogador
			seconds = 4.5,
			gap = 0.45,
			trail = 1.5, -- segundos que o rastro colorido dura
			trails = { rgb(40, 230, 255), rgb(50, 130, 255), rgb(150, 90, 255), rgb(255, 80, 210), rgb(255, 200, 70) },
		},
	},
	jellyfish = {
		rate = 0.4, -- pulsos por segundo
		flee = 9, -- distância do jogador que as faz subir
		kinds = { -- cor do corpo e da luz de dentro
			{ color = rgb(232, 24, 176), core = rgb(255, 190, 240) },
			{ color = rgb(0, 176, 228), core = rgb(190, 246, 255) },
			{ color = rgb(84, 30, 230), core = rgb(220, 200, 255) },
		},
		list = {
			{ x = -78, y = 17, z = -15, size = 1.2, kind = 1 },
			{ x = -79, y = 25, z = -52, size = 1.6, kind = 2 },
			{ x = -78, y = 15, z = -85, size = 1.1, kind = 3 },
			{ x = 77, y = 21, z = -38, size = 1.5, kind = 1 },
			{ x = 79, y = 14, z = -58, size = 1, kind = 2 },
			{ x = 76, y = 19, z = -82, size = 1.4, kind = 3 },
			{ x = 2.8, y = 26, z = -68, size = 1.7, kind = 2 }, -- sobre o meio do corredor
		},
		giant = { x = 102, y = 55, z = -68, size = 2.7 }, -- uma de cada lado, acima do penhasco
	},
	fish = {
		speed = 9,
		scare = 10, -- distância do jogador em que o cardume se abre
		schools = {
			{ count = 5, color = rgb(255, 112, 40), stripe = rgb(255, 250, 240), side = -1, near = -9, far = -66 },
			{ count = 5, color = rgb(255, 208, 40), stripe = rgb(40, 90, 220), side = 1, near = -9, far = -38 },
			{ count = 5, color = rgb(255, 208, 40), stripe = rgb(40, 90, 220), side = -1, near = -76, far = -138 },
			{ count = 5, color = rgb(255, 112, 40), stripe = rgb(255, 250, 240), side = 1, near = -63, far = -110 },
		},
	},
	gulls = { count = 4, speed = 17, size = 1.25 },
	turtles = { speed = 5, size = 1.25 },
	puffers = { -- incham quando o jogador chega perto
		scare = 11,
		list = { { x = -77, y = 5, z = -54 }, { x = 76, y = 5, z = -34 } },
	},
	manta = { speed = 9, size = 1.5 },
	bubbles = { region = 67, pool = 6, sparkles = 13 }, -- por segundo
}
