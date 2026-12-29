--!strict
-- Céu do mapa inteiro: tudo o que se ajusta neste lugar. Quem desenha é client/Life/Places/Heavens. Tudo [TESTAR].
-- Quem atravessa o céu nasce à frente da câmera (`depth` studs) e passa da esquerda para a direita de quem olha.
-- A câmera do jogo só mostra uns 17 graus acima do horizonte: subir muito um bicho o tira da tela.
local rgb = Color3.fromRGB

return {
	limits = { near = 330, far = -1160 }, -- z do mundo em que as travessias podem passar
	dark = 0.35, -- escuridão (0 a 1) em que quem é do dia para de sair e os da noite começam

	-- Duas filas: em cada uma, um grupo atravessa por vez, na ordem, com `pause` segundos de céu vazio entre eles.
	-- `half`: até onde vão para cada lado do meio do corredor. `height` vale de dia; `nightLift` sobe tudo à noite,
	-- porque da zona segura o paredão tapa o céu mais baixo.
	near = { firstDelay = 2, pause = { 4, 9 } },
	far = { firstDelay = 9, pause = { 8, 16 } },

	geese = {
		count = 9,
		scale = 2.1,
		speed = 32,
		half = 250,
		depth = { 165, 225 },
		height = { 74, 80 },
		spacing = 14, -- studs entre uma ave e a próxima no V
		lean = 5.5, -- o lado de lá do V voa mais alto, para ele aparecer de quem está embaixo
		flaps = 1.5, -- batidas por segundo
		beak = rgb(255, 150, 40),
		-- Corpo e ponta das asas: os escuros recortam contra o céu, os claros brilham no sol.
		looks = {
			{ body = rgb(250, 250, 255), tip = rgb(60, 130, 235) },
			{ body = rgb(45, 60, 125), tip = rgb(255, 190, 60) },
		},
	},
	iris = {
		count = 12,
		scale = 2.6,
		speed = 36,
		half = 250,
		depth = { 165, 215 },
		height = { 70, 78 },
		swarm = Vector3.new(34, 12, 17), -- tamanho da nuvem de pássaros para cada lado
		flaps = 3,
		trailSeconds = 0.8,
		beak = rgb(255, 190, 50),
		colors = {
			rgb(235, 55, 65),
			rgb(255, 135, 30),
			rgb(255, 210, 40),
			rgb(70, 200, 75),
			rgb(35, 190, 225),
			rgb(65, 95, 240),
			rgb(180, 70, 230),
		},
	},
	pegasus = {
		count = 2,
		scale = 2.5,
		speed = 32,
		half = 250,
		depth = { 165, 205 },
		height = { 74, 80 },
		nightLift = 14,
		flaps = 0.9,
		gallop = 1.2, -- passadas por segundo
		trailSeconds = 2.2,
		coat = rgb(250, 248, 255),
		mane = rgb(255, 190, 60),
		hoof = rgb(225, 150, 40),
		feather = rgb(150, 205, 255),
		rainbow = { rgb(255, 80, 90), rgb(255, 200, 60), rgb(80, 215, 110), rgb(70, 150, 255), rgb(185, 95, 245) },
	},
	whale = { -- Ceto, a baleia das estrelas, com o filhote
		scale = 1.35,
		speed = 17,
		half = 290,
		depth = { 285, 315 },
		height = { 102, 108 },
		nightLift = 38,
		back = rgb(112, 48, 190),
		crown = rgb(140, 66, 215), -- a parte de cima
		tail = rgb(92, 40, 175),
		belly = rgb(205, 222, 255),
		line = rgb(20, 190, 235),
		coral = rgb(255, 180, 50),
		starDay = rgb(120, 225, 255),
		starNight = rgb(190, 240, 255),
		calfScale = 0.42,
		calf = rgb(235, 110, 190),
		calfBelly = rgb(255, 220, 240),
	},
	mantas = {
		scale = { 4.6, 3.4, 2.9 },
		speed = 21,
		half = 300,
		depth = { 300, 340 },
		height = { 106, 112 },
		looks = {
			{ back = rgb(255, 140, 185), belly = rgb(255, 200, 225) },
			{ back = rgb(70, 200, 225), belly = rgb(185, 240, 255) },
			{ back = rgb(255, 195, 90), belly = rgb(255, 232, 165) },
		},
	},
	eagle = {
		scale = 1.7,
		speed = 22,
		center = Vector3.new(0, 88, -260),
		radius = 58,
		body = rgb(125, 75, 35),
		wing = rgb(155, 98, 45),
		tip = rgb(75, 42, 25),
		head = rgb(255, 250, 235),
		gold = rgb(255, 185, 40),
	},
	sheep = { -- carneiros-nuvem de Hélio, que derivam sem parar
		speed = 4,
		half = 330,
		hopEvery = 26,
		hopSeconds = 3,
		hopHeight = 16,
		wool = rgb(255, 255, 255),
		shade = rgb(222, 232, 255),
		face = rgb(255, 214, 170),
		horn = rgb(240, 175, 60),
		-- Posição no mundo e tamanho.
		flock = {
			{ position = Vector3.new(-110, 155, -330), scale = 3 },
			{ position = Vector3.new(150, 220, -900), scale = 4 },
			{ position = Vector3.new(-60, 195, -1240), scale = 5 },
			{ position = Vector3.new(30, 140, 290), scale = 3.2 },
		},
	},
	meteors = { -- só à noite
		count = 5,
		scale = 1.6,
		from = 0.6, -- escuridão em que começam
		every = { 1.5, 5 }, -- segundos de descanso de cada um
		seconds = 2.2,
		speed = 135,
		fall = 19, -- graus: quase deitados, para não lembrarem um ataque
		depth = { 430, 520 },
		height = { 270, 330 },
		half = 260,
		head = rgb(170, 225, 255),
		middle = rgb(40, 165, 240),
		tail = rgb(120, 60, 230),
	},
	constellations = { -- só à noite, bem acima do paredão
		z = -864,
		scale = 2.8,
		star = rgb(120, 180, 255),
		line = rgb(50, 95, 235),
		lineAlpha = 0.2,
		-- Estrelas em x e y a partir do meio da figura; linhas pelo número das estrelas.
		figures = {
			{ -- Lira de Orfeu
				x = -320,
				y = 432,
				stars = {
					{ 0, -34 }, { -20, -16 }, { -25, 10 }, { -14, 36 }, { 20, -16 }, { 25, 10 }, { 14, 36 }, { 0, 10 },
				},
				lines = { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 1, 5 }, { 5, 6 }, { 6, 7 }, { 3, 8 }, { 8, 6 }, { 1, 8 } },
			},
			{ -- Leão de Nemeia
				x = 0,
				y = 488,
				stars = {
					{ -48, 10 }, { -34, 32 }, { -22, 6 }, { 8, 12 }, { 34, 14 }, { 54, 38 }, { 32, -26 }, { -20, -28 },
				},
				lines = { { 1, 2 }, { 2, 3 }, { 1, 3 }, { 3, 4 }, { 4, 5 }, { 5, 6 }, { 5, 7 }, { 3, 8 } },
			},
			{ -- Escorpião de Ártemis
				x = 320,
				y = 432,
				stars = {
					{ -46, 28 }, { -46, -4 }, { -24, 10 }, { -2, 0 }, { 16, -18 }, { 36, -18 }, { 48, 4 }, { 34, 24 },
				},
				lines = { { 1, 3 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 6 }, { 6, 7 }, { 7, 8 } },
			},
		},
	},
}
