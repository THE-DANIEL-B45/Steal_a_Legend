--!strict
-- Floresta dos Yokais: tudo o que se ajusta neste lugar, do penhasco aos bichos. Quem desenha é client/Life/Places/Yokai. Tudo [TESTAR].
-- Posições a partir da entrada da região: x de -84 a 84, z de 0 a -90. `side`: -1 esquerda, 1 direita.
local rgb = Color3.fromRGB

return {
	cliff = {
		seam = -87, -- shared/Stretches: os lagos de carpas ficam só no primeiro trecho
		floor = rgb(168, 62, 116), -- aparece nas juntas das lajes
		patches = false, -- o chão é de lajes
		footChance = 0, -- o pé da parede é dos enfeites de client/Life
		clear = {
			{ x = -90, z = -36, radius = 9 }, -- pagodes
			{ x = 90, z = -36, radius = 9 },
			{ x = -95, z = -76, radius = 7 }, -- casas de chá
			{ x = 95, z = -76, radius = 7 },
			{ x = -104, z = -62, radius = 12 }, -- grandes cerejeiras
			{ x = 104, z = -62, radius = 12 },
			{ x = 0, z = -96, radius = 24 }, -- salão e lua, no penhasco do fundo (só no segundo trecho)
		},
		rock = { rgb(104, 62, 104), rgb(88, 52, 92), rgb(122, 74, 116) },
		stone = rgb(158, 140, 196),
		core = rgb(50, 32, 66),
		cap = { rgb(104, 190, 72), rgb(124, 206, 82), rgb(88, 170, 68) },
		trees = { "round" },
		bushes = { "bush", "flower", "flower" },
		leaves = { rgb(255, 138, 196), rgb(240, 98, 176), rgb(255, 188, 220), rgb(200, 140, 248) },
	},

	-- Onde está o z de cada enfeite que se repete no segundo trecho (shared/Stretches).
	stretches = {
		["ponds.spring"] = "z",
		lamps = "self",
		doors = "self",
		smallTorii = "self",
		banners = "self",
		wisterias = "self",
		stoneLanterns = "z",
		cherries = "z",
		bamboos = "z",
		pagoda = "self",
		teahouse = "self",
		greatCherry = "self",
		ledgeBamboos = "z",
		ledgeLanterns = "z",
		lanternString = "from",
		["cranes.standing"] = "z",
		["kodamas.spots"] = "z",
		["skyLanterns.spots"] = "Z",
		monkeys = "z",
	},

	palette = {
		tiles = { rgb(240, 134, 180), rgb(220, 96, 154) },
		red = rgb(214, 38, 36),
		darkRed = rgb(150, 26, 38),
		roof = rgb(38, 44, 92),
		roofLight = rgb(56, 66, 128),
		black = rgb(34, 30, 46),
		gold = rgb(246, 186, 52),
		cream = rgb(250, 230, 190),
		white = rgb(255, 246, 246),
		wood = rgb(104, 62, 52),
		bark = rgb(92, 56, 62),
		stone = rgb(156, 156, 186),
		lightStone = rgb(206, 204, 222),
		bamboo = rgb(104, 196, 62),
		bambooDark = rgb(66, 150, 58),
		blossom = { rgb(255, 138, 196), rgb(240, 98, 176), rgb(255, 188, 220) },
		wisteria = { rgb(186, 116, 244), rgb(244, 116, 194) },
		water = rgb(40, 172, 204),
		waterLight = rgb(120, 220, 232),
		spring = rgb(104, 208, 204), -- fonte termal
		lily = rgb(62, 168, 78),
		lotus = rgb(255, 70, 160),
		window = rgb(255, 142, 28), -- neon
		windowNight = rgb(255, 172, 44),
		lantern = rgb(255, 72, 14), -- neon
		lanternNight = rgb(255, 104, 20),
		moon = rgb(255, 204, 120), -- neon
	},

	flowers = { { x = 0, z = -26, scale = 1.5 }, { x = 0, z = -76, scale = 1.2 }, { x = 0, z = -118, scale = 1.4 } }, -- flores de cerejeira no chão, até o fim da região
	petals = 32, -- pétalas espalhadas no chão
	tufts = 10,

	ponds = {
		-- Até o fim da região.
		koi = { { x = 69, z = -32, width = 22, depth = 16 }, { x = -71, z = -24, width = 18, depth = 13 }, { x = -67, z = -104, width = 18, depth = 13 } },
		spring = { x = 70, z = -72, width = 20, depth = 14 }, -- dos macacos
	},
	bridges = { { x = 78, z = -32, length = 18 }, { x = -78, z = -24, length = 15 } },

	-- No pé das paredes.
	lamps = { -20, -44, -68 }, -- z, dos dois lados
	doors = { -28, -60 },
	smallTorii = { -60 }, -- na frente da porta
	banners = { -36, -52, -76 },
	endBanners = { -36, 36 }, -- x, na parede do fundo
	stoneLanterns = { { x = -78, z = -38 }, { x = -78, z = -76 }, { x = 78, z = -17 }, { x = 79, z = -52 } },
	cherries = { { x = -80, z = -13 }, { x = -80, z = -83 }, { x = 80, z = -12 }, { x = 80, z = -85 } },
	bamboos = { { x = -81, z = -51 }, { x = -69, z = -87.5 }, { x = 81, z = -48 } },

	-- Nos degraus dos dois lados.
	pagoda = -36,
	teahouse = -76,
	greatCherry = -62,
	ledgeBamboos = { { side = -1, tier = 1, z = -17 }, { side = 1, tier = 1, z = -57 }, { side = -1, tier = 2, z = -44 }, { side = 1, tier = 2, z = -22 }, { side = -1, tier = 3, z = -24 } },
	ledgeLanterns = { { side = -1, tier = 1, z = -58 } },
	wisterias = { -14, -24, -44, -58, -68, -84 },
	lanternString = { from = -62, to = -82 }, -- na beira do primeiro degrau

	shrineZ = -141.4, -- salão, no fim do corredor
	moon = { y = 47, z = -149.5, size = 34 },

	light = { warm = rgb(255, 150, 70), moon = rgb(255, 196, 120) },

	-- Ryūjin: dá voltas no corredor e se enrola na lua, atrás da pérola.
	dragon = {
		segments = 23,
		spacing = 2.7,
		width = { 4.2, 1.2 }, -- do pescoço à cauda
		headScale = 1.35,
		speed = 21,
		wave = 2, -- ondulação para cima e para baixo
		sway = 3, -- e para os lados
		waveLength = 27,
		pearlAhead = 13,
		body = { rgb(222, 34, 26), rgb(255, 112, 20) }, -- do pescoço à cauda
		belly = rgb(255, 104, 10), -- neon
		mane = rgb(255, 168, 24), -- neon
		pearl = rgb(130, 220, 255), -- neon
		sparks = 90, -- faíscas quando passa pela lua
		-- Sempre acima de y = 14 no corredor, e sem cruzar o torii (z = -5).
		path = {
			Vector3.new(0, 21, -17), Vector3.new(42, 23, -32), Vector3.new(62, 28, -70), Vector3.new(50, 35, -114),
			Vector3.new(18, 36, -139), Vector3.new(-12, 39, -142), Vector3.new(-25, 52, -148), Vector3.new(-9, 69, -155),
			Vector3.new(15, 66, -155), Vector3.new(26, 49, -147), Vector3.new(6, 36, -138), Vector3.new(-32, 32, -124),
			Vector3.new(-60, 27, -80), Vector3.new(-42, 22, -36),
		},
		moonAt = 6, -- ponto do caminho em que solta as faíscas
	},

	koi = {
		speed = 3.2,
		perPond = { 3, 2, 2 },
		leap = { height = 5, seconds = 1.1, every = { 5, 9 } },
		spots = { rgb(255, 92, 20), rgb(255, 176, 30), rgb(232, 44, 32) },
	},
	cranes = {
		standing = { { x = 73, z = -20, turn = 60 }, { x = 69, z = -44, turn = 130 } },
		danceEvery = { 6, 12 },
		danceSeconds = 4.5,
		notice = 12, -- dança também quando o jogador chega perto
		flySpeed = 13,
	},
	kodamas = {
		spots = { { side = -1, tier = 1, z = -10 }, { side = 1, tier = 1, z = -27 }, { side = -1, tier = 1, z = -48 }, { side = 1, tier = 1, z = -47 }, { side = -1, tier = 1, z = -25 } },
		color = rgb(150, 232, 140),
		scale = 1.9,
		headEvery = { 1.5, 4.5 },
		hideDistance = 15, -- na horizontal
	},
	origami = {
		count = 5,
		speed = 9,
		scale = 1.7,
		colors = { rgb(255, 250, 250), rgb(255, 120, 180), rgb(110, 196, 255), rgb(255, 200, 60), rgb(170, 130, 255) },
	},
	skyLanterns = {
		-- Sem rosto e sempre acima de y = 14: os fantasmas do Oni usam lanternas.
		spots = {
			Vector3.new(-74, 21, -16), Vector3.new(76, 26, -14), Vector3.new(-78, 31, -42), Vector3.new(78, 20, -56),
			Vector3.new(-74, 23, -72), Vector3.new(74, 34, -80), Vector3.new(11, 42, -38),
		},
		bob = 2.5,
		sway = 2.5,
	},
	monkeys = { { x = 74, z = -68, turn = 60 }, { x = 77, z = -73, turn = 95 }, { x = 70, z = -76, turn = 150 } },
}
