--!strict
-- Atlantis: tudo o que se ajusta neste lugar, do penhasco aos bichos. Quem desenha é client/Life/Places/Atlantis. Tudo [TESTAR].
-- Posições a partir da entrada da região: x de -60 a 60, z de 0 a -90.
local rgb = Color3.fromRGB

return {
	cliff = {
		floor = rgb(20, 104, 150),
		patches = false, -- o chão é o mosaico de lajes
		footChance = 0, -- o pé da parede é dos enfeites de client/Life
		clear = { -- sem plantas em volta: { x = , z = , radius = }, a partir da entrada da região
			{ x = -64, z = -42, radius = 9 }, -- templos
			{ x = 64, z = -42, radius = 9 },
			{ x = -78, z = -68, radius = 9 }, -- águas-vivas gigantes
			{ x = 78, z = -68, radius = 9 },
			{ x = -70, z = -22, radius = 7 }, -- ruínas
			{ x = 70, z = -22, radius = 7 },
			{ x = -70, z = -58, radius = 7 },
			{ x = 70, z = -58, radius = 7 },
		},
		rock = { rgb(40, 92, 140), rgb(32, 76, 122), rgb(52, 110, 156) },
		stone = rgb(110, 190, 206),
		core = rgb(18, 46, 84),
		cap = { rgb(30, 180, 170), rgb(48, 202, 184), rgb(24, 156, 156) },
		trees = { "coral", "coral", "column" },
		bushes = { "coral", "rock", "coral" },
		leaves = { rgb(255, 104, 112), rgb(255, 150, 70), rgb(222, 70, 190), rgb(255, 210, 84) },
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
	pools = { -- os golfinhos saltam da primeira para a segunda e, por cima do corredor, para a terceira
		{ x = -40, z = -30, width = 24, depth = 18 },
		{ x = -40, z = -72, width = 24, depth = 18 },
		{ x = 44, z = -24, width = 20, depth = 14 },
	},
	dolphins = {
		count = 5,
		size = 1.35,
		body = rgb(118, 158, 226),
		belly = rgb(225, 240, 250),
		stripe = rgb(0, 190, 240), -- neon
		common = { -- de uma poça da esquerda para a outra
			together = 2,
			every = { 4, 8 }, -- segundos de descanso
			height = 17,
			seconds = 2.3,
			gap = 0.6, -- segundos entre um golfinho e o próximo
		},
		wow = { -- todos juntos por cima do corredor
			every = { 28, 45 },
			height = 34, -- menos que isto, eles passam baixo demais perto do jogador
			seconds = 3.5,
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
			{ x = -54, y = 17, z = -15, size = 1.2, kind = 1 },
			{ x = -55, y = 25, z = -52, size = 1.6, kind = 2 },
			{ x = -54, y = 15, z = -85, size = 1.1, kind = 3 },
			{ x = 53, y = 21, z = -38, size = 1.5, kind = 1 },
			{ x = 55, y = 14, z = -58, size = 1, kind = 2 },
			{ x = 52, y = 19, z = -82, size = 1.4, kind = 3 },
			{ x = 2, y = 26, z = -68, size = 1.7, kind = 2 }, -- sobre o meio do corredor
		},
		giant = { x = 78, y = 55, z = -68, size = 2.7 }, -- uma de cada lado, acima do penhasco
	},
	fish = {
		speed = 9,
		scare = 10, -- distância do jogador em que o cardume se abre
		schools = {
			{ count = 5, color = rgb(255, 112, 40), stripe = rgb(255, 250, 240), side = -1, far = -84 },
			{ count = 5, color = rgb(255, 208, 40), stripe = rgb(40, 90, 220), side = 1, far = -38 },
		},
	},
	gulls = { count = 4, speed = 17, size = 1.25 },
	turtles = { speed = 5, size = 1.25 },
	puffers = { -- incham quando o jogador chega perto
		scare = 11,
		list = { { x = -53, y = 5, z = -54 }, { x = 52, y = 5, z = -34 } },
	},
	manta = { speed = 9, size = 1.5 },
	bubbles = { region = 30, pool = 6, sparkles = 8 }, -- por segundo
}
