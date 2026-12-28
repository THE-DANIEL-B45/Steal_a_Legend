--!strict
-- Zona segura: tudo o que se ajusta neste lugar, do penhasco aos bichos. Quem desenha é client/Life/Places/Safe. Tudo [TESTAR].
-- Posições em studs do mundo: x de -164 a 164, z de 0 (entrada do corredor) a 40 (começo dos pátios).
local rgb = Color3.fromRGB

local GREENS = { rgb(76, 190, 40), rgb(92, 208, 48), rgb(62, 170, 38) }
local LEAVES = { rgb(58, 168, 48), rgb(84, 196, 60), rgb(42, 142, 52), rgb(120, 210, 62) }

return {
	cliff = {
		-- Sem plantas nem pedras soltas em volta: { x = , z = , radius = }
		clear = {
			{ x = -122, z = 20, radius = 17 }, -- lagos
			{ x = 148, z = 20, radius = 16 },
			{ x = -100, z = -9, radius = 11 }, -- Zeus
			{ x = 98, z = -20, radius = 17 }, -- templo do Olimpo
			{ x = -66, z = 23, radius = 13 }, -- fontes
			{ x = 66, z = 23, radius = 13 },
			{ x = -90, z = 25, radius = 17 }, -- jardins dos coelhos
			{ x = 90, z = 25, radius = 17 },
			{ x = -149, z = 23, radius = 14 },
			{ x = 120, z = 25, radius = 14 }, -- pavão
			{ x = -52, z = 20, radius = 9 }, -- bancos e postes
			{ x = 52, z = 20, radius = 9 },
			{ x = -52, z = 35, radius = 8 }, -- caminho de lajes
			{ x = 52, z = 35, radius = 8 },
			{ x = -112, z = 36, radius = 9 },
			{ x = 134, z = 34, radius = 8 },
		},
		rock = { rgb(158, 106, 62), rgb(140, 91, 54), rgb(174, 121, 72), rgb(126, 81, 50) },
		stone = rgb(122, 142, 172),
		core = rgb(96, 60, 38),
		cap = GREENS,
		trees = { "round", "round", "pine" },
		bushes = { "bush", "bush", "flower", "rock" },
		leaves = LEAVES,
	},

	colors = {
		marble = rgb(230, 212, 180),
		shade = rgb(192, 172, 144),
		gold = rgb(240, 176, 44),
		blue = rgb(44, 88, 200),
		deepBlue = rgb(28, 52, 132),
		bronze = rgb(44, 58, 92),
		terracotta = rgb(210, 98, 60),
		dark = rgb(30, 26, 44),
		wood = rgb(130, 82, 48),
		soil = rgb(96, 62, 42),
		cypress = { rgb(36, 122, 36), rgb(48, 138, 40), rgb(30, 106, 38) },
		leaves = LEAVES,
		petals = { rgb(255, 84, 160), rgb(255, 206, 50), rgb(250, 248, 255), rgb(164, 92, 250), rgb(255, 120, 60) },
		vines = { rgb(232, 60, 146), rgb(190, 74, 226), rgb(250, 110, 176) },
		water = rgb(64, 190, 246),
		waterDeep = rgb(36, 146, 226),
		waterLight = rgb(186, 238, 255),
		stones = { rgb(150, 164, 188), rgb(174, 184, 202), rgb(128, 142, 170) },
		slabs = { rgb(214, 200, 172), rgb(198, 186, 164), rgb(170, 184, 212), rgb(224, 208, 176) },
		flame = rgb(255, 100, 0),
		bolt = rgb(0, 90, 255),
		boltFlash = rgb(170, 225, 255),
	},

	-- Postes: acendem um a um ao anoitecer, na ordem desta lista. `light`: tem luz de verdade.
	lamps = {
		{ x = -51, z = 6, light = true },
		{ x = 51, z = 6, light = true },
		{ x = -51, z = 29, light = true },
		{ x = 51, z = 29, light = true },
		{ x = -40, z = 38.7 },
		{ x = 40, z = 38.7 },
		{ x = -80, z = 38.7, light = true },
		{ x = 80, z = 38.7, light = true },
		{ x = -104, z = 14 },
		{ x = 110, z = 15 },
		{ x = -120, z = 38.7, light = true },
		{ x = 120, z = 38.7, light = true },
		{ x = -160, z = 37 },
		{ x = 160, z = 37 },
	},
	lampLight = { color = rgb(255, 190, 100), range = 24, brightness = 1.2 },
	lampGlass = { day = rgb(92, 84, 70), night = rgb(255, 140, 20) },

	medallion = { x = 0, z = 21 },
	pathHalfWidth = 14, -- do caminho de lajes até o corredor
	rowsEnd = 132, -- até onde vão as lajes na frente dos templos
	fountains = { { x = -66, z = 23 }, { x = 66, z = 23 } },
	lakes = { { x = -122, z = 20, width = 26 }, { x = 148, z = 20, width = 22 } },
	benches = { -- turn 90 = virado para o x negativo
		{ x = -53, z = 14, turn = -90 },
		{ x = -53, z = 21, turn = -90 },
		{ x = 53, z = 14, turn = 90 },
		{ x = 53, z = 21, turn = 90 },
		{ x = -137.5, z = 20, turn = -90 },
		{ x = 134, z = 19, turn = -90 },
	},
	planters = {
		{ x = 86, z = 11.5, turn = 0 },
		{ x = 110, z = 9, turn = 0 },
		{ x = -104, z = 8, turn = 0 },
		{ x = -84, z = 28.5, turn = 0 },
		{ x = -104, z = 28.5, turn = 0 },
		{ x = 84, z = 28.5, turn = 0 },
		{ x = 104, z = 28.5, turn = 0 },
	},
	amphoras = {
		{ x = -62, z = 4 },
		{ x = 62, z = 4 },
		{ x = -97, z = 4 },
		{ x = -65.5, z = 5 },
		{ x = 86, z = 4 },
		{ x = 110, z = 3.5 },
		{ x = 131, z = 4 },
	},
	cypresses = {
		{ x = 0, z = 62 },
		{ x = -40, z = 58 },
		{ x = 40, z = 58 },
		{ x = -80, z = 58 },
		{ x = 80, z = 58 },
		{ x = -120, z = 58 },
		{ x = 120, z = 58 },
		{ x = 0, z = 102 },
		{ x = -40, z = 100 },
		{ x = 40, z = 100 },
		{ x = -80, z = 100 },
		{ x = 80, z = 100 },
	},
	banners = { { x = -63, z = 10 }, { x = 63, z = 10 }, { x = -141, z = 4 }, { x = 135.5, z = 5 } },
	columns = { 65, 112, 138, -65, -109, -134 }, -- X das colunas quebradas no primeiro degrau
	vines = 14, -- trepadeiras floridas penduradas nos penhascos
	tufts = 14,
	zeus = { x = -100, z = -9.5, scale = 1.1, flashEvery = 12 },
	olympus = { x = 98, z = -19 },

	-- Coelhos: cada jardim tem os seus moradores e as moitas em que eles se escondem.
	rabbit = {
		gardens = {
			{ x = -90, z = 22.5, width = 27, depth = 14, count = 3, bushes = { { x = -101, z = 19 }, { x = -77, z = 17 }, { x = -93, z = 28 } } },
			{ x = 90, z = 22.5, width = 27, depth = 14, count = 3, bushes = { { x = 101, z = 19 }, { x = 77, z = 17 }, { x = 93, z = 28 } } },
			{ x = -149, z = 22, width = 20, depth = 24, count = 2, bushes = { { x = -157, z = 13 }, { x = -158, z = 28 }, { x = -141, z = 32 } } },
		},
		furs = { rgb(250, 246, 240), rgb(206, 142, 84), rgb(158, 158, 176), rgb(120, 78, 54) },
		scale = { 1.15, 1.4 },
		hop = { length = 2.5, height = 0.95, seconds = 0.36 },
		hopsInRow = { 2, 5 },
		rest = { 1.2, 3.5 }, -- segundos parado entre um passeio e outro
		fleeDistance = 14, -- distância do jogador que assusta
		alertSeconds = 0.15, -- orelhas em pé antes de fugir
		fleeHop = { length = 5, height = 1.5, seconds = 0.16, panic = 5 }, -- `panic`: studs a mais com o jogador colado
		fleeMargin = 5, -- quanto a fuga pode sair do jardim
		bushDistance = 6, -- escondido, só sai correndo se o jogador chegar mais perto que isto
		safeDistance = 20, -- só volta a passear com o jogador além disto...
		hideSeconds = { 2, 5 }, -- ...por este tempo
		sleepNight = 0.75,
	},
	doves = {
		count = 5,
		color = rgb(250, 250, 255),
		wing = rgb(206, 216, 240),
		beak = rgb(255, 170, 90),
		scare = 15, -- distância do jogador à fonte que faz o bando voar para a outra
		speed = 28,
		height = 20,
	},
	butterflies = {
		wings = { rgb(255, 90, 180), rgb(255, 200, 40), rgb(60, 180, 255), rgb(176, 104, 255), rgb(255, 130, 40) },
		spots = { { x = -84, z = 27 }, { x = -104, z = 22 }, { x = 84, z = 27 }, { x = 108, z = 24 }, { x = 0, z = 34 } },
		scale = 1.35,
		speed = 5,
	},
	swan = { speed = 1.6, radiusX = 7.5, radiusZ = 4.2, flapEvery = { 11, 18 }, notice = 14 },
	peacock = {
		x = 121,
		z = 24,
		width = 17,
		depth = 11,
		speed = 2.6,
		openEvery = { 12, 20 },
		openSeconds = 5,
		notice = 13, -- distância em que se exibe para o jogador
		scale = 1.25,
	},
	-- Momento uau: o carneiro do velocino de ouro sai de uma cascata, galopa no céu e entra na outra.
	ram = { every = { 40, 65 }, firstDelay = 15, speed = 25, height = 27, scale = 1.35 },
	fireflies = {
		color = rgb(150, 230, 30),
		scale = 0.75,
		speed = 2.5,
		spots = { { x = -120, z = 33 }, { x = -80, z = 24 }, { x = -40, z = 36 }, { x = 0, z = 36 }, { x = 40, z = 36 }, { x = 80, z = 24 }, { x = 120, z = 33 } },
	},
}
