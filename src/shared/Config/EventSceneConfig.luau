--!strict
-- Cenas de abertura da Fúria dos Deuses e do Eclipse (client/World/EventScene). Tudo [TESTAR].
-- A duração total é EventConfig.sceneSeconds; os tempos abaixo são segundos desde o começo da cena.
-- Posições do mapa em studs: X = 0 é o meio do corredor, Z negativo vai para dentro dele, e o paredão fica em Z = -2.
local rgb = Color3.fromRGB

return table.freeze({
	wallSeconds = 0.9, -- o paredão cai
	returnSeconds = 1, -- a câmera chega perto do jogador e o jogo volta
	maxLateSeconds = 2, -- quem recebe o aviso depois disto (acabou de entrar) não vê a cena
	eye = Vector3.new(0, 13, 60), -- de onde todos assistem: na frente do templo do meio, que começa em Z = 65

	-- O que o paredão mostra.
	walls = {
		fury = { text = "WRATH OF THE GODS STARTING", pixels = 80, sky = { rgb(25, 20, 85), rgb(70, 60, 190), rgb(150, 170, 255) } },
		eclipse = { text = "ECLIPSE HAPPENING", pixels = 100, sky = { rgb(15, 4, 20), rgb(80, 12, 45), rgb(185, 45, 60) } },
	} :: { [string]: { text: string, pixels: number, sky: { Color3 } } },

	-- Luz do mapa, da cena até o fim do evento: de noite, para os raios e as cores de néon brilharem.
	lights = {
		fury = {
			Brightness = 0.7,
			Ambient = rgb(118, 110, 148), -- clara o bastante para a mão aparecer
			OutdoorAmbient = rgb(118, 110, 148),
			ColorShift_Top = Color3.new(),
			ExposureCompensation = 0,
		},
		eclipse = {
			Brightness = 0.7,
			Ambient = rgb(84, 82, 134), -- noite clara: dá para ver o mapa sem a lanterna
			OutdoorAmbient = rgb(84, 82, 134),
			ColorShift_Top = Color3.new(),
			ExposureCompensation = 0,
		},
	},

	eclipse = {
		darkSeconds = 2, -- para escurecer
		center = Vector3.new(0, 278, -336),
		width = 230, -- da lua
		playOffset = Vector3.new(0, 172, -458), -- da câmera até a lua depois da cena: mais baixa, para aparecer durante o jogo
		lowerSeconds = 2.5,
		appears = { 0.5, 2.5 }, -- a lua se acende
		looksUp = { 1.6, 4.2 }, -- a câmera sai do paredão e vai para ela
		covers = { 3.4, 12.4 }, -- a sombra passa
		wallPitch = 17, -- graus para cima: paredão e lua juntos
		fieldOfView = 70,
		closeFieldOfView = 36,
		shadow = 0.968, -- da sombra em relação à lua: o que sobra é o anel
		moon = rgb(255, 246, 214),
		crater = rgb(232, 214, 168),
		moonGlow = rgb(170, 195, 255),
		ring = rgb(255, 244, 225),
		ringGlow = rgb(255, 70, 40),
		dark = rgb(5, 5, 12),
	},

	fury = {
		darkSeconds = 1.6,
		looksUp = { 1, 2.6 },
		cracks = { 1.9, 2.8 }, -- a rachadura corre pelo céu
		opens = { 2.8, 4.2 },
		anger = 6.2, -- a harpa para, Zeus rosna e entra a música da fúria
		reaches = { 6.4, 7.2 }, -- a mão sai do rasgo
		throws = { 7.9, 9.7, 11.5, 13.75 }, -- cada raio sai da mão; o último acerta o paredão no fim da cena
		flightSeconds = 0.25, -- da mão até o chão
		raiseSeconds = 0.55,
		throwSeconds = 0.22,
		wallPitch = 13,
		skyPitch = 33,
		fieldOfView = 70,
		closeFieldOfView = 62,
		calmEvery = 0.75, -- entre um raio solto e o próximo, antes e depois da raiva de Zeus
		angryEvery = 0.2,
		volley = 5, -- raios que caem junto com cada um que ele lança
		boltWidth = 2.4,
		boltSeconds = 0.32,
		boltCore = rgb(255, 252, 235),
		boltGlow = rgb(255, 190, 50),
		-- Mesmo formato de EntranceConfig.rift. Dentro dele não há nada: só o brilho do outro lado.
		rift = {
			center = Vector3.new(0, 230, -216),
			width = 620,
			height = 210,
			columns = 14,
			slope = 0.06,
			depth = 260,
			-- Escuro nas bordas e claro no meio, em degraus pequenos: parece luz.
			sky = {
				rgb(58, 46, 96),
				rgb(72, 58, 114),
				rgb(88, 73, 134),
				rgb(106, 90, 154),
				rgb(122, 106, 170),
				rgb(106, 90, 154),
				rgb(88, 73, 134),
				rgb(72, 58, 114),
				rgb(58, 46, 96),
			},
			skyLevels = { -105, -75, -45, -15, 15, 45, 75, 105 },
			rim = rgb(255, 250, 255),
			glow = rgb(190, 120, 255),
			cracks = 13,
			shards = 26,
			scale = 3.6, -- grossura da borda, das rachaduras e dos pedaços
			empty = true,
		},
		hand = {
			scale = 4.4,
			-- Cotovelo e direção do braço, nos eixos do rasgo.
			hidden = { elbow = Vector3.new(90, 50, -240), direction = Vector3.new(-0.3, -0.1, 1) },
			raise = { elbow = Vector3.new(66, -14, -26), direction = Vector3.new(-0.38, 0.6, 0.7) },
			throw = { elbow = Vector3.new(56, 0, 0), direction = Vector3.new(-0.42, -0.62, 0.66) },
		},
		-- Onde os raios caem no corredor.
		halfWidth = 76,
		depths = { 25, 300 },
	},
})
