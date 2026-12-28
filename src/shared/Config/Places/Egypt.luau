--!strict
-- Deserto Egípcio: tudo o que se ajusta neste lugar, do penhasco aos bichos. Quem desenha é client/Life/Places/Egypt. Tudo [TESTAR].
-- Posições: x de -60 a 60, z de 0 (entrada) a -90 (fundo). `side`: -1 esquerda, 1 direita.
local rgb = Color3.fromRGB
local L, R = -1, 1

return {
	cliff = {
		floor = rgb(236, 180, 98),
		patches = false, -- as dunas e a avenida já desenham o chão
		footChance = 0, -- o pé da parede é dos enfeites de client/Life
		clear = { -- sem plantas em volta: { x = , z = , radius = }, a partir da entrada da região
			{ x = -65, z = -70, radius = 8 }, -- Anúbis
			{ x = 65, z = -70, radius = 8 },
			{ x = -65, z = -40, radius = 8 }, -- fachadas
			{ x = 65, z = -40, radius = 8 },
			{ x = -82, z = -34, radius = 15 }, -- pirâmides
			{ x = 82, z = -34, radius = 15 },
			{ x = -63, z = -27, radius = 5 }, -- cachoeira
			{ x = -70, z = -20, radius = 6 }, -- toldos
			{ x = 70, z = -20, radius = 6 },
			{ x = -70, z = -56, radius = 6 },
			{ x = 70, z = -56, radius = 6 },
			{ x = -78, z = -52, radius = 7 }, -- passagem da barca solar
			{ x = 78, z = -52, radius = 7 },
		},
		rock = { rgb(222, 128, 66), rgb(200, 104, 54), rgb(236, 154, 84) },
		stone = rgb(250, 212, 144),
		core = rgb(146, 74, 44),
		cap = { rgb(250, 218, 146), rgb(244, 206, 128), rgb(253, 228, 164) },
		trees = { "palm", "cactus", "palm" },
		bushes = { "cactus", "rock", "bush" },
		leaves = { rgb(66, 172, 74), rgb(88, 190, 80), rgb(48, 148, 76) },
	},
	colors = {
		sandLight = rgb(252, 214, 140),
		sandDark = rgb(216, 150, 78),
		stone = rgb(250, 216, 152),
		stoneDark = rgb(228, 178, 108),
		lapis = rgb(28, 70, 184),
		turquoise = rgb(28, 180, 176),
		gold = rgb(250, 192, 44),
		brick = rgb(198, 66, 42),
		cream = rgb(252, 240, 210),
		obsidian = rgb(38, 40, 62), -- Anúbis e gatos
		wood = rgb(124, 74, 42),
		trunk = rgb(150, 92, 50),
		leaf = rgb(58, 172, 70),
		leafLight = rgb(110, 204, 82),
		water = rgb(26, 164, 196),
		waterLight = rgb(96, 218, 226),
		glow = rgb(255, 160, 20), -- neon dourado
		ember = rgb(255, 96, 16),
		pink = rgb(255, 110, 168),
	},
	avenue = { pairs = 10, from = -6, to = -84 },
	scarabZ = -30, -- escaravelho desenhado no chão
	sunZ = -66, -- sol desenhado no chão
	ripples = { -- ondas de areia: x, z, comprimento, giro
		{ -25, -14, 15, 14 }, { -36, -34, 13, -12 }, { -21, -46, 14, 20 }, { -35, -66, 16, -10 }, { -21, -82, 12, 12 },
		{ 25, -14, 15, -14 }, { 36, -29, 13, 12 }, { 36, -84, 14, 10 },
	},
	pebbles = 8,
	oasis = { x = -52, z = -28 },
	portalX = 56.5,
	portalZ = -5,
	braziers = { { side = L, z = -16 }, { side = L, z = -49 }, { side = L, z = -85 }, { side = R, z = -20 }, { side = R, z = -58 }, { side = R, z = -85 } },
	litBraziers = { 1, 3, 4, 5 }, -- quais têm luz
	doors = { { side = L, z = -44 }, { side = L, z = -78 }, { side = R, z = -14 }, { side = R, z = -52 } },
	obelisks = { { side = L, z = -11 }, { side = L, z = -88 }, { side = R, z = -45 }, { side = R, z = -79 } },
	cats = { { side = L, z = -39.5 }, { side = L, z = -73 }, { side = R, z = -38 }, { side = R, z = -66 } },
	stalls = { { side = L, z = -56 }, { side = R, z = -29 } },
	treasures = { { side = L, z = -82 }, { side = R, z = -62 } },
	vases = { -- x, z
		{ -55, -51.5 }, { -55, -61.5 }, { 55, -10.5 }, { 53.6, -11.5 }, { 55, -23.5 }, { 55, -34.5 }, { 55, -48.5 },
	},
	groundPalms = { { -57, -20.5 }, { -56.5, -67 }, { 57, -34 }, { 57, -89 } }, -- x, z
	ledgePalms = { { side = L, z = -54 }, { side = R, z = -58 } },
	cacti = { { side = L, z = -13 }, { side = L, z = -84 }, { side = R, z = -26 }, { side = R, z = -81 } }, -- no primeiro degrau
	ruins = { { side = L, z = -84 }, { side = R, z = -87 } },
	vines = { -- `tier`: degrau de onde caem
		{ side = L, tier = 1, z = -20 }, { side = L, tier = 1, z = -34 }, { side = L, tier = 2, z = -28 }, { side = L, tier = 2, z = -80 },
		{ side = R, tier = 1, z = -32 }, { side = R, tier = 1, z = -50 }, { side = R, tier = 1, z = -80 }, { side = R, tier = 2, z = -12 },
	},
	friezes = { { side = L, z = -13 }, { side = L, z = -54 }, { side = L, z = -84 }, { side = R, z = -20 }, { side = R, z = -55 } },
	facadeZ = -40,
	anubisZ = -70,
	pyramidZ = -34,
	awnings = { -20, -56 }, -- z, dos dois lados, no segundo degrau
	flag = { rate = 0.8, turn = 16 }, -- balanço das bandeiras do portal

	creatures = {
		ibis = { count = 3, scale = 1.25, speed = 1.3, notice = 14, away = { 8, 11 } }, -- segundos no poleiro depois do susto
		camels = { x = -52, z = -64.5, lyingZ = -74, speed = 1.6, notice = 22 },
		falcons = { scale = 1.6, speed = 14, radius = 30, heights = { 34, 41 } },
		jerboas = { -- centro da área de cada um, de 5 x 12 studs
			scale = 1.25, speed = 7, hop = { height = 2.6, length = 5 }, pause = { 0.5, 2.6 }, flee = { distance = 12, speed = 26 },
			spots = { { -49, -48 }, { -48.5, -86 }, { 49, -36 }, { 49.5, -48 }, { 49, -80 } },
		},
		hippo = { period = 14, notice = 9 },
		meerkats = { scale = 1.45, lookSeconds = 1.7, notice = 48, spots = { { side = L, z = -8 }, { side = L, z = -10.5 }, { side = R, z = -14 }, { side = R, z = -16.5 } } },
		locusts = { speed = 5, flee = { distance = 7, speed = 16 }, spots = { { -46, -20 }, { -45.5, -37 }, { 48, -14 }, { 48, -58 }, { 49, -70 } } },
		beetles = { speed = 5, spots = { { -50, -14 }, { -49, -36 }, { -50, -58 }, { 50, -24 }, { 50, -84 } } }, -- escaravelhos voadores
		barge = { -- barca solar de Rá, de um lado ao outro por cima do corredor
			every = { 40, 60 }, delay = 14, seconds = 12, z = -52, reach = 112, low = 35, climb = 40,
			sun = rgb(255, 150, 16), moon = rgb(110, 160, 235), -- disco de dia e à noite
		},
	},
}
