--!strict
-- Aparência dos modelos de teste, só como dados. Quem monta as peças é o ModelService.
--
-- Posições em studs a partir do centro da base, com a frente em -Z.
-- A primeira peça de cada modelo vira a PrimaryPart e não deve ter `angles`.
export type Piece = {
	shape: ("Sphere" | "Cylinder")?, -- padrão: bloco. O cilindro fica em pé (Y = altura)
	size: Vector3,
	at: Vector3, -- centro da peça
	angles: Vector3?, -- graus
	mirror: boolean?, -- cria também a cópia do outro lado (X invertido)
	color: string, -- nome na paleta do modelo
	part: string?, -- nome da peça, para quem a anima (client/World/DeerBody)
}
export type Shape = {
	palette: { [string]: Color3 },
	groups: { { Piece } }, -- grupos permitem reaproveitar corpos parecidos
	glow: { [string]: boolean }?, -- cores da paleta que brilham
	fireTrail: boolean?, -- deixa fogo no chão por onde passa
}
export type GuardianShape = Shape & { height: number } -- altura em que as peças foram desenhadas

local rgb = Color3.fromRGB
local v3 = Vector3.new

local QUADRUPED: { Piece } = {
	{ size = v3(1.4, 1.3, 3), at = v3(0, 2.05, 0.2), color = "body" },
	{ size = v3(0.4, 1.4, 0.4), at = v3(0.45, 0.7, -1), mirror = true, color = "legs" },
	{ size = v3(0.4, 1.4, 0.4), at = v3(0.45, 0.7, 1.4), mirror = true, color = "legs" },
}

local HORSE_HEAD: { Piece } = {
	{ size = v3(0.7, 1.6, 0.8), at = v3(0, 3.2, -1.2), color = "body" },
	{ size = v3(0.7, 0.7, 1.4), at = v3(0, 3.9, -1.6), color = "body" },
	{ size = v3(0.15, 0.4, 0.15), at = v3(0.22, 4.4, -1.1), mirror = true, color = "body" },
	{ size = v3(0.25, 1.8, 0.35), at = v3(0, 3.6, -0.7), color = "hair" },
	{ size = v3(0.3, 1.4, 0.3), at = v3(0, 2, 1.95), angles = v3(-15, 0, 0), color = "hair" },
}

local WINGS: { Piece } = {
	{ size = v3(1.9, 0.2, 1.5), at = v3(1.4, 3.2, 0.3), angles = v3(0, 0, 35), mirror = true, color = "wings" },
}

local BIPED: { Piece } = {
	{ size = v3(1.1, 1.3, 0.7), at = v3(0, 2.35, 0), color = "body" },
	{ size = v3(0.45, 1.7, 0.5), at = v3(0.3, 0.85, 0), mirror = true, color = "legs" },
	{ shape = "Sphere", size = v3(1, 1.1, 1), at = v3(0, 3.5, 0), color = "skin" },
}

local ARMS: { Piece } = {
	{ size = v3(0.35, 1.3, 0.35), at = v3(0.75, 2.3, 0), mirror = true, color = "skin" },
}

local COIL: { Piece } = {
	{ size = v3(2.8, 0.8, 2.8), at = v3(0, 0.4, 0.5), color = "scales" },
	{ size = v3(1.9, 0.7, 1.9), at = v3(0, 1.15, 0.5), color = "scales" },
}

local creatures: { [string]: Shape } = {
	fada = {
		palette = {
			body = rgb(110, 200, 90),
			legs = rgb(245, 205, 170),
			skin = rgb(245, 205, 170),
			hair = rgb(255, 120, 180),
			wings = rgb(170, 225, 255),
		},
		groups = {
			BIPED,
			ARMS,
			{
				{ size = v3(1.5, 0.6, 1.1), at = v3(0, 1.6, 0), color = "body" },
				{ size = v3(1.1, 0.4, 1.1), at = v3(0, 4, 0.05), color = "hair" },
				{ size = v3(1.6, 1, 0.1), at = v3(1.1, 3.2, 0.5), angles = v3(0, 0, 30), mirror = true, color = "wings" },
				{ size = v3(1.2, 0.7, 0.1), at = v3(1, 2.2, 0.5), angles = v3(0, 0, -25), mirror = true, color = "wings" },
			},
		},
	},
	centauro = {
		palette = {
			body = rgb(130, 80, 50),
			legs = rgb(90, 55, 35),
			skin = rgb(225, 170, 125),
			hair = rgb(50, 35, 30),
		},
		groups = {
			QUADRUPED,
			{
				{ size = v3(1.2, 1.7, 0.8), at = v3(0, 3.4, -0.9), color = "skin" },
				{ size = v3(0.35, 1.4, 0.35), at = v3(0.8, 3.4, -1), mirror = true, color = "skin" },
				{ shape = "Sphere", size = v3(0.9, 1, 0.9), at = v3(0, 4.7, -0.9), color = "skin" },
				{ size = v3(0.95, 0.5, 0.7), at = v3(0, 5, -0.7), color = "hair" },
				{ size = v3(0.3, 1.4, 0.3), at = v3(0, 2, 1.95), angles = v3(-15, 0, 0), color = "hair" },
			},
		},
	},
	basilisco = {
		palette = {
			scales = rgb(60, 130, 60),
			belly = rgb(200, 210, 110),
			crown = rgb(250, 200, 40),
			eyes = rgb(230, 40, 40),
		},
		groups = {
			COIL,
			{
				{ size = v3(0.9, 2.4, 0.9), at = v3(0, 2.6, 0), color = "scales" },
				{ size = v3(0.6, 2.2, 0.1), at = v3(0, 2.5, -0.5), color = "belly" },
				{ size = v3(1.3, 0.8, 1.7), at = v3(0, 4.1, -0.4), color = "scales" },
				{ size = v3(0.9, 0.5, 0.5), at = v3(0, 4.7, 0), color = "crown" },
				{ size = v3(0.15, 0.25, 0.25), at = v3(0.65, 4.25, -0.8), mirror = true, color = "eyes" },
			},
		},
	},
	manticora = {
		palette = {
			body = rgb(185, 95, 55),
			legs = rgb(160, 80, 45),
			mane = rgb(90, 50, 40),
			wings = rgb(120, 60, 45),
			tail = rgb(70, 65, 65),
			eyes = rgb(255, 190, 40),
		},
		groups = {
			QUADRUPED,
			WINGS,
			{
				{ size = v3(1.8, 1.9, 0.9), at = v3(0, 3.1, -1.1), color = "mane" },
				{ size = v3(1.1, 1.1, 1.1), at = v3(0, 3.3, -1.8), color = "body" },
				{ size = v3(0.6, 0.4, 0.4), at = v3(0, 3, -2.45), color = "body" },
				{ size = v3(0.2, 0.2, 0.1), at = v3(0.3, 3.5, -2.36), mirror = true, color = "eyes" },
				{ size = v3(0.35, 1.4, 0.35), at = v3(0, 2.7, 2.1), angles = v3(25, 0, 0), color = "tail" },
				{ size = v3(0.35, 0.35, 1.1), at = v3(0, 3.5, 1.9), angles = v3(-20, 0, 0), color = "tail" },
				{ size = v3(0.5, 0.5, 0.5), at = v3(0, 3.6, 1.3), color = "tail" },
			},
		},
	},
	grifo = {
		palette = {
			body = rgb(215, 160, 70),
			legs = rgb(190, 130, 50),
			feathers = rgb(245, 240, 230),
			wings = rgb(120, 75, 45),
			beak = rgb(255, 140, 30),
		},
		groups = {
			QUADRUPED,
			WINGS,
			{
				{ size = v3(1, 1.3, 1), at = v3(0, 2.9, -1), color = "feathers" },
				{ shape = "Sphere", size = v3(1.3, 1.3, 1.3), at = v3(0, 3.8, -1.2), color = "feathers" },
				{ size = v3(0.4, 0.4, 0.6), at = v3(0, 3.7, -2), color = "beak" },
				{ size = v3(0.2, 0.2, 0.8), at = v3(0, 2.3, 2), color = "body" },
			},
		},
	},
	pegaso = {
		palette = {
			body = rgb(245, 245, 250),
			legs = rgb(225, 225, 235),
			hair = rgb(250, 195, 60),
			wings = rgb(150, 210, 255),
		},
		groups = { QUADRUPED, HORSE_HEAD, WINGS },
	},
	unicornio = {
		palette = {
			body = rgb(215, 180, 250),
			legs = rgb(185, 145, 230),
			hair = rgb(255, 90, 170),
			horn = rgb(255, 215, 60),
		},
		groups = {
			QUADRUPED,
			HORSE_HEAD,
			{
				{ size = v3(0.25, 1.4, 0.25), at = v3(0, 4.8, -1.9), angles = v3(-20, 0, 0), color = "horn" },
			},
		},
	},

	fada_das_trevas = {
		palette = {
			body = rgb(45, 42, 55),
			legs = rgb(105, 75, 95),
			skin = rgb(105, 75, 95),
			hair = rgb(35, 32, 42),
			wings = rgb(130, 60, 200),
			trim = rgb(170, 90, 235),
		},
		groups = {
			BIPED,
			ARMS,
			{
				{ size = v3(1.5, 0.6, 1.1), at = v3(0, 1.6, 0), color = "body" },
				{ size = v3(1.6, 0.15, 1.2), at = v3(0, 1.3, 0), color = "trim" },
				{ size = v3(1.1, 0.4, 1.1), at = v3(0, 4, 0.05), color = "hair" },
				{ size = v3(1.1, 0.9, 0.3), at = v3(0, 3.5, 0.5), color = "hair" },
				{ size = v3(0.2, 0.3, 0.1), at = v3(0.25, 3.45, -0.5), mirror = true, color = "trim" },
				{ size = v3(1.6, 1, 0.1), at = v3(1.1, 3.2, 0.7), angles = v3(0, 0, 30), mirror = true, color = "wings" },
				{ size = v3(1.2, 0.7, 0.1), at = v3(1, 2.2, 0.7), angles = v3(0, 0, -25), mirror = true, color = "wings" },
			},
		},
	},

	satiro = {
		palette = {
			body = rgb(215, 155, 110),
			skin = rgb(215, 155, 110),
			legs = rgb(100, 65, 40),
			horns = rgb(235, 225, 200),
			flute = rgb(200, 170, 60),
		},
		groups = {
			BIPED,
			ARMS,
			{
				{ size = v3(1.2, 0.6, 0.9), at = v3(0, 1.6, 0), color = "legs" },
				{ size = v3(0.4, 0.5, 0.2), at = v3(0, 2.95, -0.45), color = "legs" },
				{ size = v3(0.25, 0.8, 0.25), at = v3(0.35, 4.2, 0), angles = v3(0, 0, -20), mirror = true, color = "horns" },
				{ size = v3(1.4, 0.25, 0.25), at = v3(0.5, 2.7, -0.6), color = "flute" },
			},
		},
	},
	harpia = {
		palette = {
			body = rgb(130, 70, 150),
			skin = rgb(240, 200, 170),
			legs = rgb(240, 180, 50),
			wings = rgb(90, 45, 115),
			hair = rgb(60, 30, 80),
		},
		groups = {
			BIPED,
			{
				{ size = v3(1.7, 1.6, 0.25), at = v3(1.4, 2.7, 0.1), angles = v3(0, 0, 15), mirror = true, color = "wings" },
				{ size = v3(1.1, 0.8, 0.6), at = v3(0, 3.7, 0.35), color = "hair" },
				{ size = v3(0.5, 0.2, 0.9), at = v3(0.3, 0.1, -0.3), mirror = true, color = "legs" },
				{ size = v3(0.9, 0.2, 1.2), at = v3(0, 1.8, 0.8), color = "wings" },
			},
		},
	},
	cerbero = {
		palette = {
			body = rgb(60, 55, 65),
			legs = rgb(45, 40, 50),
			snout = rgb(130, 90, 70),
			eyes = rgb(255, 70, 30),
		},
		groups = {
			QUADRUPED,
			{
				{ size = v3(0.9, 0.9, 1), at = v3(0, 3.3, -1.4), color = "body" },
				{ size = v3(0.5, 0.4, 0.5), at = v3(0, 3.1, -2.1), color = "snout" },
				{ size = v3(0.2, 0.2, 0.1), at = v3(0.25, 3.5, -1.92), mirror = true, color = "eyes" },
				{ size = v3(0.9, 0.9, 1), at = v3(1.05, 2.8, -1.2), mirror = true, color = "body" },
				{ size = v3(0.5, 0.4, 0.5), at = v3(1.05, 2.6, -1.9), mirror = true, color = "snout" },
				{ size = v3(0.5, 0.2, 0.1), at = v3(1.05, 3, -1.72), mirror = true, color = "eyes" },
				{ size = v3(0.2, 0.4, 0.2), at = v3(0.3, 3.9, -1.2), mirror = true, color = "body" },
				{ size = v3(0.25, 1, 0.25), at = v3(0, 2.8, 1.8), angles = v3(20, 0, 0), color = "body" },
			},
		},
	},
	quimera = {
		palette = {
			body = rgb(230, 140, 50),
			legs = rgb(205, 115, 40),
			mane = rgb(140, 50, 30),
			goat = rgb(235, 230, 220),
			horns = rgb(90, 80, 75),
			snake = rgb(70, 170, 70),
		},
		groups = {
			QUADRUPED,
			{
				{ size = v3(1.9, 1.9, 0.6), at = v3(0, 2.8, -1.2), color = "mane" },
				{ size = v3(1.1, 1.1, 0.9), at = v3(0, 2.8, -1.9), color = "body" },
				{ size = v3(0.5, 1.2, 0.5), at = v3(0, 3.2, 0.4), color = "goat" },
				{ size = v3(0.6, 0.6, 1), at = v3(0, 4, 0.2), color = "goat" },
				{ size = v3(0.2, 0.7, 0.2), at = v3(0.2, 4.6, 0.5), angles = v3(20, 0, 0), mirror = true, color = "horns" },
				{ size = v3(0.3, 1.7, 0.3), at = v3(0, 2.9, 1.85), color = "snake" },
				{ size = v3(0.5, 0.4, 0.8), at = v3(0, 3.9, 1.7), color = "snake" },
			},
		},
	},
	medusa = {
		palette = {
			scales = rgb(40, 120, 90),
			skin = rgb(165, 205, 140),
			dress = rgb(235, 190, 70),
			snakes = rgb(130, 230, 60),
			eyes = rgb(230, 40, 90),
		},
		groups = {
			COIL,
			{
				{ size = v3(1.1, 1.7, 0.7), at = v3(0, 2.3, 0.3), color = "dress" },
				{ size = v3(0.35, 1.4, 0.35), at = v3(0.75, 2.4, 0.2), mirror = true, color = "skin" },
				{ shape = "Sphere", size = v3(1.1, 1.2, 1.1), at = v3(0, 3.7, 0.3), color = "skin" },
				{ size = v3(0.2, 0.2, 0.15), at = v3(0.22, 3.8, -0.22), mirror = true, color = "eyes" },
				{ size = v3(0.2, 1, 0.2), at = v3(0.25, 4.5, 0.3), angles = v3(0, 0, -15), mirror = true, color = "snakes" },
				{ size = v3(0.2, 1, 0.2), at = v3(0.75, 4.1, 0.3), angles = v3(0, 0, -60), mirror = true, color = "snakes" },
				{ size = v3(0.2, 1, 0.2), at = v3(0.75, 3.4, 0.4), angles = v3(0, 0, -115), mirror = true, color = "snakes" },
			},
		},
	},
	hidra = {
		palette = {
			body = rgb(30, 140, 160),
			belly = rgb(150, 220, 210),
			heads = rgb(20, 100, 130),
			eyes = rgb(255, 230, 60),
		},
		groups = {
			{
				{ size = v3(2.2, 1.4, 2.4), at = v3(0, 1.4, 0.6), color = "body" },
				{ size = v3(1.6, 1, 0.1), at = v3(0, 1.4, -0.62), color = "belly" },
				{ size = v3(0.7, 0.9, 0.8), at = v3(1, 0.45, -0.2), mirror = true, color = "body" },
				{ size = v3(0.7, 0.9, 0.8), at = v3(1, 0.45, 1.4), mirror = true, color = "body" },
				{ size = v3(0.5, 2.6, 0.5), at = v3(0, 3.3, 0), color = "body" },
				{ size = v3(0.8, 0.7, 1.3), at = v3(0, 4.8, -0.4), color = "heads" },
				{ size = v3(0.5, 0.2, 0.1), at = v3(0, 4.95, -1.07), color = "eyes" },
				{ size = v3(0.5, 2.2, 0.5), at = v3(1.1, 2.9, -0.3), angles = v3(0, 0, -25), mirror = true, color = "body" },
				{ size = v3(0.8, 0.7, 1.3), at = v3(1.6, 4, -0.8), mirror = true, color = "heads" },
				{ size = v3(0.5, 0.2, 0.1), at = v3(1.6, 4.15, -1.47), mirror = true, color = "eyes" },
			},
		},
	},

	salamandra = {
		palette = {
			body = rgb(235, 95, 40),
			legs = rgb(190, 60, 30),
			spots = rgb(255, 205, 60),
			eyes = rgb(30, 25, 25),
		},
		groups = {
			{
				{ size = v3(1.3, 0.8, 2.6), at = v3(0, 0.9, 0.2), color = "body" },
				{ size = v3(1.2, 0.7, 1.1), at = v3(0, 1.1, -1.6), color = "body" },
				{ size = v3(0.9, 0.35, 0.35), at = v3(0.9, 0.35, -0.7), mirror = true, color = "legs" },
				{ size = v3(0.9, 0.35, 0.35), at = v3(0.9, 0.35, 1.1), mirror = true, color = "legs" },
				{ size = v3(0.6, 0.5, 1.4), at = v3(0, 0.8, 2.1), color = "body" },
				{ size = v3(0.35, 0.35, 1.1), at = v3(0, 0.75, 3.2), color = "spots" },
				{ size = v3(0.5, 0.1, 0.5), at = v3(0.3, 1.33, -0.3), color = "spots" },
				{ size = v3(0.5, 0.1, 0.5), at = v3(-0.3, 1.33, 0.7), color = "spots" },
				{ size = v3(0.25, 0.3, 0.25), at = v3(0.4, 1.5, -1.8), mirror = true, color = "eyes" },
			},
		},
	},
	cao_infernal = {
		palette = {
			body = rgb(70, 30, 30),
			legs = rgb(45, 20, 22),
			fire = rgb(255, 130, 30),
			snout = rgb(110, 45, 40),
			eyes = rgb(255, 230, 70),
		},
		groups = {
			QUADRUPED,
			{
				{ size = v3(1.2, 1.2, 1.2), at = v3(0, 3.1, -1.5), color = "body" },
				{ size = v3(0.7, 0.5, 0.8), at = v3(0, 2.8, -2.4), color = "snout" },
				{ size = v3(0.25, 0.2, 0.1), at = v3(0.32, 3.35, -2.12), mirror = true, color = "eyes" },
				{ size = v3(0.3, 0.7, 0.3), at = v3(0.4, 4, -1.3), angles = v3(0, 0, -15), mirror = true, color = "body" },
				{ size = v3(0.4, 0.8, 0.5), at = v3(0, 3, -0.6), angles = v3(20, 0, 0), color = "fire" },
				{ size = v3(0.4, 0.7, 0.5), at = v3(0, 2.95, 0.3), angles = v3(20, 0, 0), color = "fire" },
				{ size = v3(0.4, 1.3, 0.4), at = v3(0, 2.9, 1.9), angles = v3(30, 0, 0), color = "fire" },
			},
		},
	},
	elemental_lava = {
		palette = {
			rock = rgb(70, 60, 65),
			lava = rgb(255, 110, 20),
			glow = rgb(255, 210, 70),
		},
		groups = {
			{
				{ size = v3(2, 1.7, 1.4), at = v3(0, 2.7, 0), color = "rock" },
				{ size = v3(1.3, 0.5, 1), at = v3(0, 1.6, 0), color = "lava" },
				{ size = v3(0.7, 1.4, 0.8), at = v3(0.55, 0.7, 0), mirror = true, color = "rock" },
				{ size = v3(0.8, 0.9, 0.1), at = v3(0, 2.8, -0.72), color = "lava" },
				{ size = v3(1, 0.8, 0.9), at = v3(0, 4, -0.1), color = "rock" },
				{ size = v3(0.25, 0.2, 0.1), at = v3(0.25, 4.05, -0.57), mirror = true, color = "glow" },
				{ size = v3(0.6, 0.7, 0.6), at = v3(1.45, 3, 0), mirror = true, color = "lava" },
				{ size = v3(0.9, 1.4, 0.9), at = v3(1.55, 2, 0), mirror = true, color = "rock" },
			},
		},
	},
	ifrit = {
		palette = {
			body = rgb(175, 35, 40),
			skin = rgb(205, 55, 45),
			smoke = rgb(75, 55, 70),
			horns = rgb(40, 30, 35),
			fire = rgb(255, 170, 40),
		},
		groups = {
			{
				{ shape = "Cylinder", size = v3(0.8, 0.8, 0.8), at = v3(0, 0.4, 0), color = "smoke" },
				{ shape = "Cylinder", size = v3(1.4, 0.8, 1.4), at = v3(0, 1.2, 0), color = "smoke" },
				{ size = v3(1.9, 1.6, 1), at = v3(0, 2.4, 0), color = "body" },
				{ size = v3(1.5, 0.3, 1.1), at = v3(0, 1.7, 0), color = "fire" },
				{ size = v3(0.6, 1.6, 0.6), at = v3(1.35, 2.4, -0.1), angles = v3(0, 0, 12), mirror = true, color = "skin" },
				{ size = v3(1, 1, 1), at = v3(0, 3.8, 0), color = "skin" },
				{ size = v3(0.25, 0.15, 0.1), at = v3(0.25, 3.9, -0.52), mirror = true, color = "fire" },
				{ size = v3(0.3, 1.1, 0.3), at = v3(0.6, 4.6, 0), angles = v3(0, 0, -25), mirror = true, color = "horns" },
				{ size = v3(0.5, 0.9, 0.5), at = v3(0, 4.7, 0.1), color = "fire" },
			},
		},
	},
	dragao_fogo = {
		palette = {
			body = rgb(200, 40, 35),
			legs = rgb(150, 28, 28),
			wings = rgb(95, 20, 30),
			belly = rgb(250, 190, 90),
			horns = rgb(245, 230, 200),
		},
		groups = {
			QUADRUPED,
			{
				{ size = v3(2.6, 0.2, 2), at = v3(1.8, 3.5, 0.3), angles = v3(0, 0, 35), mirror = true, color = "wings" },
				{ size = v3(1, 0.1, 2.4), at = v3(0, 1.36, 0.1), color = "belly" },
				{ size = v3(0.7, 1.7, 0.7), at = v3(0, 3.3, -1.2), angles = v3(15, 0, 0), color = "body" },
				{ size = v3(1, 0.9, 1.6), at = v3(0, 4.3, -1.8), color = "body" },
				{ size = v3(0.8, 0.2, 0.9), at = v3(0, 3.8, -2.2), color = "belly" },
				{ size = v3(0.25, 0.9, 0.25), at = v3(0.35, 5, -1.2), angles = v3(30, 0, 0), mirror = true, color = "horns" },
				{ size = v3(0.6, 0.6, 1.4), at = v3(0, 1.9, 2.3), color = "body" },
				{ size = v3(0.35, 0.35, 1.2), at = v3(0, 1.9, 3.5), color = "legs" },
				{ size = v3(0.9, 0.2, 0.6), at = v3(0, 1.9, 4.2), color = "horns" },
			},
		},
	},
	fenix = {
		palette = {
			body = rgb(255, 120, 30),
			wings = rgb(235, 60, 30),
			tips = rgb(255, 220, 80),
			beak = rgb(120, 60, 30),
		},
		groups = {
			{
				{ shape = "Sphere", size = v3(1.6, 1.9, 2.2), at = v3(0, 2.3, 0), color = "body" },
				{ size = v3(2, 0.2, 1.4), at = v3(1.6, 3, 0.1), angles = v3(0, 0, 30), mirror = true, color = "wings" },
				{ size = v3(1.1, 0.2, 1.1), at = v3(2.9, 3.8, 0.2), angles = v3(0, 0, 30), mirror = true, color = "tips" },
				{ shape = "Sphere", size = v3(1, 1, 1), at = v3(0, 3.6, -0.8), color = "body" },
				{ size = v3(0.3, 0.3, 0.6), at = v3(0, 3.5, -1.4), color = "beak" },
				{ size = v3(0.2, 0.9, 0.3), at = v3(0, 4.4, -0.6), angles = v3(20, 0, 0), color = "tips" },
				{ size = v3(0.2, 0.7, 0.3), at = v3(0.25, 4.2, -0.5), angles = v3(20, 0, -20), mirror = true, color = "tips" },
				{ size = v3(0.2, 1.4, 0.2), at = v3(0.35, 0.7, 0), mirror = true, color = "beak" },
				{ size = v3(0.4, 0.2, 2.2), at = v3(0, 1.9, 2), angles = v3(-20, 0, 0), color = "wings" },
				{ size = v3(0.4, 0.2, 1.9), at = v3(0.5, 1.9, 1.8), angles = v3(-20, 15, 0), mirror = true, color = "tips" },
			},
		},
	},

	-- Provisório, até o modelo da artista. As peças com nome se mexem em client/World/DeerBody.
	cervo_celestial = {
		palette = {
			body = rgb(245, 244, 236),
			belly = rgb(214, 232, 214),
			-- O Neon clareia muito.
			crystal = rgb(45, 170, 75),
			light = rgb(110, 200, 95),
			leaf = rgb(70, 175, 85),
			gold = rgb(240, 190, 70),
			dark = rgb(38, 52, 58),
		},
		glow = { crystal = true, light = true },
		groups = {
			{
				{ size = v3(1.15, 1.25, 2.5), at = v3(0, 2.35, 0.2), color = "body" },
				{ shape = "Sphere", size = v3(1.4, 1.65, 1.5), at = v3(0, 2.45, -0.9), color = "body" },
				{ shape = "Sphere", size = v3(1.35, 1.5, 1.4), at = v3(0, 2.4, 1.2), color = "body" },
				{ size = v3(0.8, 0.35, 2), at = v3(0, 1.72, 0.15), color = "belly" },
				-- Constelação nos flancos.
				{ size = v3(0.08, 0.18, 0.18), at = v3(0.6, 2.7, 0.5), angles = v3(45, 0, 0), mirror = true, color = "light" },
				{ size = v3(0.08, 0.14, 0.14), at = v3(0.6, 2.4, 0.1), angles = v3(45, 0, 0), mirror = true, color = "light" },
				{ size = v3(0.08, 0.16, 0.16), at = v3(0.7, 2.75, 1.1), angles = v3(45, 0, 0), mirror = true, color = "light" },
				-- Folhas no lombo.
				{ size = v3(0.5, 0.12, 0.7), at = v3(0.28, 3.05, -0.4), angles = v3(12, 25, -22), mirror = true, color = "leaf" },
				{ size = v3(0.45, 0.12, 0.6), at = v3(0.25, 3.03, 0.3), angles = v3(12, 25, -22), mirror = true, color = "leaf" },
				{ size = v3(0.3, 0.7, 0.4), at = v3(0, 2.8, 1.9), angles = v3(30, 0, 0), color = "belly", part = "Tail" },
				{ size = v3(0.32, 1.7, 0.36), at = v3(0.42, 1, -0.95), mirror = true, color = "body", part = "LegFront" },
				{ size = v3(0.4, 0.28, 0.5), at = v3(0.42, 0.14, -1), mirror = true, color = "crystal", part = "LegFront" },
				{ size = v3(0.36, 1.7, 0.42), at = v3(0.42, 1, 1.3), mirror = true, color = "body", part = "LegBack" },
				{ size = v3(0.4, 0.28, 0.5), at = v3(0.42, 0.14, 1.25), mirror = true, color = "crystal", part = "LegBack" },
				{ size = v3(0.66, 1.8, 0.75), at = v3(0, 3.35, -1.45), angles = v3(-22, 0, 0), color = "body", part = "Head" },
				{ size = v3(0.8, 0.5, 0.5), at = v3(0, 2.85, -1.75), angles = v3(-22, 0, 0), color = "leaf", part = "Head" },
				{ size = v3(0.7, 0.68, 0.95), at = v3(0, 4.3, -1.95), color = "body", part = "Head" },
				{ size = v3(0.44, 0.42, 0.65), at = v3(0, 4.17, -2.65), color = "belly", part = "Head" },
				{ size = v3(0.28, 0.2, 0.12), at = v3(0, 4.28, -2.98), color = "dark", part = "Head" },
				{ size = v3(0.1, 0.24, 0.2), at = v3(0.35, 4.42, -2.2), mirror = true, color = "dark", part = "Head" },
				{ size = v3(0.6, 0.12, 0.3), at = v3(0.6, 4.55, -1.7), angles = v3(0, 20, 20), mirror = true, color = "body", part = "Head" },
				{ size = v3(0.2, 0.2, 0.1), at = v3(0, 4.55, -2.42), angles = v3(0, 0, 45), color = "gold", part = "Head" },
				-- Chifres de cristal.
				{ size = v3(0.2, 0.9, 0.2), at = v3(0.4, 5, -1.75), angles = v3(12, 0, -30), mirror = true, color = "crystal", part = "Head" },
				{ size = v3(0.18, 1.1, 0.18), at = v3(0.88, 5.75, -1.5), angles = v3(16, 0, -34), mirror = true, color = "crystal", part = "Head" },
				{ size = v3(0.16, 1, 0.16), at = v3(1.1, 6.6, -1.3), angles = v3(8, 0, 6), mirror = true, color = "crystal", part = "Head" },
				{ size = v3(0.14, 0.75, 0.14), at = v3(0.55, 5.6, -2.05), angles = v3(-35, 0, -5), mirror = true, color = "crystal", part = "Head" },
				{ size = v3(0.14, 0.8, 0.14), at = v3(1.5, 5.95, -1.5), angles = v3(0, 0, -62), mirror = true, color = "crystal", part = "Head" },
				{ size = v3(0.14, 0.7, 0.14), at = v3(0.72, 6.5, -1.35), angles = v3(0, 0, 32), mirror = true, color = "crystal", part = "Head" },
				-- Estrelas nas pontas e a lua de Ártemis.
				{ size = v3(0.24, 0.24, 0.24), at = v3(1.03, 7.25, -1.2), angles = v3(45, 0, 45), mirror = true, color = "light", part = "Head" },
				{ size = v3(0.2, 0.2, 0.2), at = v3(1.95, 6.2, -1.5), angles = v3(45, 0, 45), mirror = true, color = "light", part = "Head" },
				{ size = v3(0.5, 0.14, 0.14), at = v3(0, 6.05, -1.6), color = "gold", part = "Head" },
				{ size = v3(0.14, 0.45, 0.14), at = v3(0.3, 6.26, -1.6), angles = v3(0, 0, -20), mirror = true, color = "gold", part = "Head" },
			},
		},
	},
	fenix_celestial = {
		palette = {
			body = rgb(250, 248, 240),
			gold = rgb(235, 165, 40),
			-- O Neon clareia muito: estas viram dourado pálido.
			feathers = rgb(180, 145, 100),
			light = rgb(190, 160, 110),
			eyes = rgb(60, 45, 30),
		},
		glow = { feathers = true, light = true },
		fireTrail = true,
		groups = {
			{
				{ shape = "Sphere", size = v3(1.6, 1.9, 2.1), at = v3(0, 2.15, 0), color = "body" },
				{ size = v3(0.8, 0.8, 0.3), at = v3(0, 2.15, -0.9), angles = v3(15, 0, 45), color = "gold" },
				{ size = v3(0.75, 1.1, 0.75), at = v3(0, 2.95, -0.55), angles = v3(15, 0, 0), color = "body" },
				{ shape = "Sphere", size = v3(1, 1, 1), at = v3(0, 3.7, -0.75), color = "body" },
				{ size = v3(0.3, 0.3, 0.6), at = v3(0, 3.6, -1.35), angles = v3(-10, 0, 0), color = "gold" },
				{ size = v3(0.12, 0.2, 0.2), at = v3(0.44, 3.8, -1), mirror = true, color = "eyes" },
				-- Asas erguidas: ossos brancos e dourados, penas de luz.
				{ size = v3(1.5, 0.35, 0.9), at = v3(1.15, 3.05, 0.1), angles = v3(0, 0, 45), mirror = true, color = "body" },
				{ size = v3(1.2, 0.28, 0.7), at = v3(1.85, 4.05, 0.1), angles = v3(0, 0, 65), mirror = true, color = "gold" },
				{ size = v3(0.36, 1.1, 0.18), at = v3(0.95, 2.35, 0.4), angles = v3(0, 0, 10), mirror = true, color = "feathers" },
				{ size = v3(0.36, 1.4, 0.18), at = v3(1.35, 2.6, 0.4), angles = v3(0, 0, 16), mirror = true, color = "feathers" },
				{ size = v3(0.36, 1.6, 0.18), at = v3(1.75, 3.05, 0.4), angles = v3(0, 0, 22), mirror = true, color = "feathers" },
				{ size = v3(0.36, 1.4, 0.18), at = v3(2.05, 3.85, 0.4), angles = v3(0, 0, 18), mirror = true, color = "feathers" },
				-- Cauda.
				{ size = v3(0.45, 0.2, 1.9), at = v3(0, 1.75, 1.65), angles = v3(-15, 0, 0), color = "body" },
				{ size = v3(0.36, 0.2, 1.7), at = v3(0.45, 1.75, 1.5), angles = v3(-15, 18, 0), mirror = true, color = "gold" },
				{ size = v3(0.55, 0.2, 0.55), at = v3(0, 2.05, 2.6), angles = v3(-15, 45, 0), color = "feathers" },
				{ size = v3(0.45, 0.2, 0.45), at = v3(0.75, 2, 2.35), angles = v3(-15, 45, 0), mirror = true, color = "feathers" },
				{ size = v3(0.2, 1.4, 0.2), at = v3(0.4, 0.7, 0), mirror = true, color = "gold" },
				{ size = v3(0.45, 0.15, 0.6), at = v3(0.4, 0.08, -0.15), mirror = true, color = "gold" },
				-- Coroa de luz, solta acima da cabeça.
				{ size = v3(0.46, 0.12, 0.1), at = v3(0, 4.45, -1.3), angles = v3(0, 0, 0), color = "light" },
				{ size = v3(0.46, 0.12, 0.1), at = v3(0.39, 4.45, -1.14), angles = v3(0, -45, 0), mirror = true, color = "light" },
				{ size = v3(0.46, 0.12, 0.1), at = v3(0.55, 4.45, -0.75), angles = v3(0, -90, 0), mirror = true, color = "light" },
				{ size = v3(0.46, 0.12, 0.1), at = v3(0.39, 4.45, -0.36), angles = v3(0, -135, 0), mirror = true, color = "light" },
				{ size = v3(0.46, 0.12, 0.1), at = v3(0, 4.45, -0.2), angles = v3(0, -180, 0), color = "light" },
				{ size = v3(0.14, 0.55, 0.1), at = v3(0, 4.78, -1.3), angles = v3(0, 0, 0), color = "light" },
				{ size = v3(0.14, 0.4, 0.1), at = v3(0.52, 4.7, -0.92), angles = v3(0, -72, 0), mirror = true, color = "light" },
				{ size = v3(0.14, 0.4, 0.1), at = v3(0.32, 4.7, -0.31), angles = v3(0, -144, 0), mirror = true, color = "light" },
			},
		},
	},

	peixe_abissal = {
		palette = {
			body = rgb(45, 60, 95),
			fins = rgb(70, 95, 140),
			belly = rgb(150, 165, 190),
			light = rgb(140, 255, 220),
			teeth = rgb(245, 245, 235),
		},
		groups = {
			{
				{ shape = "Sphere", size = v3(2, 2, 2.6), at = v3(0, 2, 0), color = "body" },
				{ size = v3(1.5, 0.5, 0.4), at = v3(0, 1.4, -1.2), color = "belly" },
				{ size = v3(0.15, 0.4, 0.15), at = v3(0.4, 1.75, -1.35), mirror = true, color = "teeth" },
				{ size = v3(0.15, 0.4, 0.15), at = v3(0, 1.75, -1.4), color = "teeth" },
				{ shape = "Sphere", size = v3(0.45, 0.45, 0.3), at = v3(0.6, 2.5, -0.95), mirror = true, color = "light" },
				{ size = v3(0.15, 1.3, 0.15), at = v3(0, 3.4, -0.7), angles = v3(-35, 0, 0), color = "fins" },
				{ shape = "Sphere", size = v3(0.5, 0.5, 0.5), at = v3(0, 3.9, -1.2), color = "light" },
				{ size = v3(0.9, 0.15, 0.8), at = v3(1.2, 1.9, 0.1), angles = v3(0, 0, -20), mirror = true, color = "fins" },
				{ size = v3(0.2, 1.6, 0.9), at = v3(0, 2, 1.7), color = "fins" },
			},
		},
	},
	hipocampo = {
		palette = {
			body = rgb(70, 185, 200),
			legs = rgb(55, 150, 170),
			hair = rgb(250, 235, 150),
			fins = rgb(240, 130, 150),
		},
		groups = {
			HORSE_HEAD,
			{
				{ size = v3(1.4, 1.3, 1.8), at = v3(0, 2.05, -0.4), color = "body" },
				{ size = v3(0.4, 1.4, 0.4), at = v3(0.45, 0.7, -1), mirror = true, color = "legs" },
				{ size = v3(1.1, 1, 1.2), at = v3(0, 1.6, 1), color = "body" },
				{ size = v3(0.8, 0.7, 1.2), at = v3(0, 1, 2), color = "legs" },
				{ size = v3(0.5, 0.5, 1), at = v3(0, 1.1, 2.9), angles = v3(-30, 0, 0), color = "legs" },
				{ size = v3(0.9, 0.15, 0.9), at = v3(0.5, 1.6, 3.4), angles = v3(-30, 25, 0), mirror = true, color = "fins" },
				{ size = v3(0.15, 0.8, 0.8), at = v3(0.75, 2.4, 0.2), angles = v3(0, 0, -25), mirror = true, color = "fins" },
			},
		},
	},
	sereia = {
		palette = {
			skin = rgb(245, 205, 175),
			tail = rgb(50, 175, 150),
			fins = rgb(120, 225, 200),
			hair = rgb(225, 80, 90),
			shell = rgb(250, 215, 130),
		},
		groups = {
			ARMS,
			{
				{ size = v3(1.1, 1.2, 0.7), at = v3(0, 2.4, 0), color = "skin" },
				{ size = v3(1.15, 0.4, 0.75), at = v3(0, 2.6, 0), color = "shell" },
				{ shape = "Sphere", size = v3(1, 1.1, 1), at = v3(0, 3.6, 0), color = "skin" },
				{ size = v3(1.1, 0.4, 1.1), at = v3(0, 4.1, 0.05), color = "hair" },
				{ size = v3(1.1, 1.8, 0.35), at = v3(0, 3.2, 0.55), color = "hair" },
				{ size = v3(1.1, 0.9, 0.9), at = v3(0, 1.5, 0.1), color = "tail" },
				{ size = v3(0.9, 0.8, 1.2), at = v3(0, 0.7, 0.5), color = "tail" },
				{ size = v3(0.6, 0.5, 1.2), at = v3(0, 0.4, 1.5), color = "tail" },
				{ size = v3(1, 0.15, 1.1), at = v3(0.55, 0.45, 2.4), angles = v3(0, 25, 0), mirror = true, color = "fins" },
			},
		},
	},
	serpente_marinha = {
		palette = {
			scales = rgb(40, 110, 170),
			belly = rgb(190, 230, 220),
			fins = rgb(90, 220, 190),
			eyes = rgb(255, 220, 60),
		},
		groups = {
			COIL,
			{
				{ size = v3(0.9, 2.6, 0.9), at = v3(0, 2.7, 0.3), color = "scales" },
				{ size = v3(0.6, 2.4, 0.1), at = v3(0, 2.7, -0.2), color = "belly" },
				{ size = v3(1.2, 0.8, 1.8), at = v3(0, 4.3, -0.2), color = "scales" },
				{ size = v3(0.8, 0.2, 1), at = v3(0, 3.85, -0.6), color = "belly" },
				{ size = v3(0.15, 1.2, 1.1), at = v3(0.75, 4.3, 0.5), angles = v3(0, 35, 0), mirror = true, color = "fins" },
				{ size = v3(0.15, 0.8, 1.2), at = v3(0, 4.9, 0.1), color = "fins" },
				{ size = v3(0.15, 1.6, 0.7), at = v3(0, 2.9, 1), color = "fins" },
				{ size = v3(0.15, 0.25, 0.25), at = v3(0.6, 4.45, -0.7), mirror = true, color = "eyes" },
			},
		},
	},
	megalodon = {
		palette = {
			body = rgb(95, 115, 140),
			belly = rgb(225, 230, 235),
			fins = rgb(70, 88, 112),
			teeth = rgb(255, 255, 250),
			eyes = rgb(20, 20, 25),
		},
		groups = {
			{
				{ size = v3(2.2, 1.9, 3.4), at = v3(0, 2, 0), color = "body" },
				{ size = v3(2, 0.6, 3), at = v3(0, 1, 0), color = "belly" },
				{ size = v3(1.8, 1.1, 1.2), at = v3(0, 2.4, -2.1), color = "body" },
				{ size = v3(1.5, 0.3, 0.9), at = v3(0, 1.3, -2), color = "belly" },
				{ size = v3(1.4, 0.35, 0.15), at = v3(0, 1.75, -2.55), color = "teeth" },
				{ size = v3(0.15, 0.3, 0.3), at = v3(0.92, 2.6, -2), mirror = true, color = "eyes" },
				{ size = v3(0.25, 1.5, 1.1), at = v3(0, 3.5, 0), angles = v3(20, 0, 0), color = "fins" },
				{ size = v3(1.7, 0.2, 1), at = v3(1.7, 1.5, -0.3), angles = v3(0, -20, -20), mirror = true, color = "fins" },
				{ size = v3(1.2, 1.1, 1.4), at = v3(0, 2, 2.3), color = "body" },
				{ size = v3(0.25, 2.6, 0.9), at = v3(0, 2.3, 3.3), color = "fins" },
			},
		},
	},
	leviata = {
		palette = {
			scales = rgb(30, 70, 110),
			belly = rgb(110, 210, 200),
			spikes = rgb(240, 200, 90),
			eyes = rgb(255, 80, 80),
			fins = rgb(60, 150, 190),
		},
		groups = {
			{
				{ size = v3(3, 1, 3), at = v3(0, 0.5, 0.6), color = "scales" },
				{ size = v3(2.1, 0.9, 2.1), at = v3(0, 1.4, 0.6), color = "scales" },
				{ size = v3(1.3, 2.4, 1.2), at = v3(0, 2.9, 0.3), color = "scales" },
				{ size = v3(0.9, 2.2, 0.1), at = v3(0, 2.9, -0.35), color = "belly" },
				{ size = v3(1.7, 1.1, 2.2), at = v3(0, 4.7, -0.4), color = "scales" },
				{ size = v3(1.3, 0.3, 1.5), at = v3(0, 4, -0.8), color = "belly" },
				{ size = v3(0.3, 1.2, 0.3), at = v3(0.6, 5.7, 0.3), angles = v3(25, 0, -15), mirror = true, color = "spikes" },
				{ size = v3(0.25, 0.8, 0.25), at = v3(0, 5.6, -0.4), color = "spikes" },
				{ size = v3(0.25, 0.8, 0.5), at = v3(0, 3.6, 1.1), angles = v3(30, 0, 0), color = "spikes" },
				{ size = v3(0.1, 0.3, 0.4), at = v3(0.87, 5, -0.9), mirror = true, color = "eyes" },
				{ size = v3(1.6, 1.4, 0.15), at = v3(1.3, 3.3, 0.5), angles = v3(0, -20, 25), mirror = true, color = "fins" },
			},
		},
	},

	ratatoskr = {
		palette = {
			fur = rgb(190, 95, 45),
			belly = rgb(250, 225, 185),
			tail = rgb(225, 130, 60),
			eyes = rgb(30, 25, 25),
			horn = rgb(235, 225, 200),
		},
		groups = {
			{
				{ size = v3(1.3, 1.6, 1.2), at = v3(0, 1.3, 0), color = "fur" },
				{ size = v3(0.9, 1.2, 0.1), at = v3(0, 1.3, -0.62), color = "belly" },
				{ shape = "Sphere", size = v3(1.4, 1.3, 1.3), at = v3(0, 2.7, -0.2), color = "fur" },
				{ size = v3(0.5, 0.35, 0.4), at = v3(0, 2.5, -0.9), color = "belly" },
				{ size = v3(0.2, 0.25, 0.1), at = v3(0.4, 2.9, -0.8), mirror = true, color = "eyes" },
				{ size = v3(0.25, 0.7, 0.2), at = v3(0.45, 3.5, 0), angles = v3(0, 0, -12), mirror = true, color = "fur" },
				{ size = v3(0.2, 0.7, 0.2), at = v3(0, 3.5, -0.4), angles = v3(-15, 0, 0), color = "horn" },
				{ size = v3(0.3, 0.9, 0.3), at = v3(0.6, 1.6, -0.6), angles = v3(50, 0, 0), mirror = true, color = "fur" },
				{ size = v3(0.6, 0.4, 0.9), at = v3(0.45, 0.2, -0.2), mirror = true, color = "fur" },
				{ size = v3(0.9, 1.8, 0.8), at = v3(0, 1.4, 1.1), angles = v3(15, 0, 0), color = "tail" },
				{ size = v3(1.1, 1.4, 1), at = v3(0, 2.9, 1.4), angles = v3(-15, 0, 0), color = "tail" },
			},
		},
	},
	troll = {
		palette = {
			skin = rgb(110, 150, 105),
			cloth = rgb(115, 80, 55),
			nose = rgb(150, 175, 120),
			teeth = rgb(245, 240, 220),
			wood = rgb(95, 65, 45),
		},
		groups = {
			{
				{ size = v3(2.2, 2, 1.5), at = v3(0, 2.3, 0), color = "skin" },
				{ size = v3(2.3, 0.8, 1.6), at = v3(0, 1.3, 0), color = "cloth" },
				{ size = v3(0.8, 1, 0.9), at = v3(0.6, 0.5, 0), mirror = true, color = "skin" },
				{ size = v3(1.5, 1.2, 1.3), at = v3(0, 3.8, -0.3), color = "skin" },
				{ size = v3(0.5, 0.7, 0.6), at = v3(0, 3.7, -1.1), color = "nose" },
				{ size = v3(0.2, 0.4, 0.2), at = v3(0.4, 3.5, -1), mirror = true, color = "teeth" },
				{ size = v3(0.2, 0.5, 0.8), at = v3(0.85, 3.9, -0.1), angles = v3(0, 25, 0), mirror = true, color = "skin" },
				{ size = v3(0.8, 0.6, 0.8), at = v3(0, 4.6, -0.2), color = "cloth" },
				{ size = v3(0.7, 2.2, 0.8), at = v3(1.5, 2, -0.1), angles = v3(0, 0, 10), mirror = true, color = "skin" },
				{ size = v3(0.6, 2.8, 0.6), at = v3(1.8, 1.7, -1.1), angles = v3(60, 0, 0), color = "wood" },
			},
		},
	},
	valquiria = {
		palette = {
			body = rgb(210, 215, 225),
			legs = rgb(70, 90, 150),
			skin = rgb(245, 210, 180),
			hair = rgb(245, 210, 110),
			wings = rgb(250, 250, 255),
			gold = rgb(235, 180, 60),
		},
		groups = {
			BIPED,
			ARMS,
			WINGS,
			{
				{ size = v3(1.15, 0.4, 1.1), at = v3(0, 3.95, 0), color = "gold" },
				{ size = v3(0.15, 0.8, 0.5), at = v3(0.6, 4.3, 0.1), angles = v3(0, 0, -15), mirror = true, color = "wings" },
				{ size = v3(0.4, 1.6, 0.3), at = v3(0.4, 2.9, 0.55), mirror = true, color = "hair" },
				{ size = v3(1.2, 0.3, 0.8), at = v3(0, 1.8, 0), color = "gold" },
				{ size = v3(0.15, 4.2, 0.15), at = v3(0.95, 2.3, -0.5), color = "legs" },
				{ size = v3(0.35, 0.8, 0.2), at = v3(0.95, 4.7, -0.5), color = "gold" },
			},
		},
	},
	gigante_gelo = {
		palette = {
			ice = rgb(150, 205, 240),
			rock = rgb(85, 125, 175),
			beard = rgb(240, 248, 255),
			eyes = rgb(40, 90, 220),
		},
		groups = {
			{
				{ size = v3(2.6, 2.4, 1.7), at = v3(0, 3.2, 0), color = "ice" },
				{ size = v3(1, 2, 1.1), at = v3(0.7, 1, 0), mirror = true, color = "rock" },
				{ size = v3(2.8, 0.6, 1.9), at = v3(0, 2, 0), color = "rock" },
				{ size = v3(1.4, 1.3, 1.3), at = v3(0, 5.1, -0.1), color = "ice" },
				{ size = v3(1.2, 1.3, 0.4), at = v3(0, 4.5, -0.8), color = "beard" },
				{ size = v3(0.3, 0.2, 0.1), at = v3(0.35, 5.3, -0.78), mirror = true, color = "eyes" },
				{ size = v3(0.3, 1.1, 0.3), at = v3(0.4, 6.1, 0), angles = v3(0, 0, -15), mirror = true, color = "beard" },
				{ size = v3(1.3, 1, 1.3), at = v3(1.8, 4.2, 0), angles = v3(0, 0, -15), mirror = true, color = "rock" },
				{ size = v3(0.8, 2.2, 0.9), at = v3(1.9, 2.8, 0), angles = v3(0, 0, 8), mirror = true, color = "ice" },
				{ size = v3(0.35, 1, 0.35), at = v3(1.8, 5, 0), angles = v3(0, 0, -20), mirror = true, color = "beard" },
			},
		},
	},
	dragao_gelo = {
		palette = {
			body = rgb(125, 190, 230),
			legs = rgb(90, 150, 205),
			belly = rgb(235, 248, 255),
			wings = rgb(190, 230, 250),
			spikes = rgb(70, 110, 190),
			eyes = rgb(30, 60, 190),
		},
		groups = {
			QUADRUPED,
			WINGS,
			{
				{ size = v3(1, 0.2, 2.6), at = v3(0, 1.4, 0.2), color = "belly" },
				{ size = v3(0.8, 1.7, 0.8), at = v3(0, 3.2, -1.3), angles = v3(20, 0, 0), color = "body" },
				{ size = v3(1.1, 0.9, 1.7), at = v3(0, 4.3, -1.9), color = "body" },
				{ size = v3(0.8, 0.25, 1), at = v3(0, 3.8, -2.2), color = "belly" },
				{ size = v3(0.1, 0.25, 0.3), at = v3(0.57, 4.5, -2.1), mirror = true, color = "eyes" },
				{ size = v3(0.2, 0.9, 0.2), at = v3(0.35, 5, -1.3), angles = v3(30, 0, -10), mirror = true, color = "spikes" },
				{ size = v3(0.2, 0.7, 0.5), at = v3(0, 3, -0.2), color = "spikes" },
				{ size = v3(0.2, 0.7, 0.5), at = v3(0, 3, 0.9), color = "spikes" },
				{ size = v3(0.7, 0.6, 1.8), at = v3(0, 1.9, 2.5), angles = v3(15, 0, 0), color = "body" },
				{ size = v3(0.4, 0.4, 1.3), at = v3(0, 1.6, 3.8), color = "spikes" },
			},
		},
	},
	fenrir = {
		palette = {
			body = rgb(60, 68, 90),
			legs = rgb(45, 50, 70),
			mane = rgb(165, 185, 215),
			teeth = rgb(250, 250, 250),
			eyes = rgb(90, 220, 255),
			chain = rgb(215, 170, 70),
		},
		groups = {
			{
				{ size = v3(2, 1.9, 3.6), at = v3(0, 2.7, 0.3), color = "body" },
				{ size = v3(0.65, 2, 0.7), at = v3(0.65, 1, -1.1), mirror = true, color = "legs" },
				{ size = v3(0.65, 2, 0.7), at = v3(0.65, 1, 1.7), mirror = true, color = "legs" },
				{ size = v3(2.4, 2.3, 1.3), at = v3(0, 3.2, -1.2), color = "mane" },
				{ size = v3(1.7, 1.5, 1.5), at = v3(0, 4.2, -2.1), color = "body" },
				{ size = v3(0.95, 0.75, 1.2), at = v3(0, 3.9, -3.3), color = "legs" },
				{ size = v3(0.8, 0.25, 0.9), at = v3(0, 3.45, -3.2), color = "teeth" },
				{ size = v3(0.35, 0.2, 0.1), at = v3(0.45, 4.5, -2.88), mirror = true, color = "eyes" },
				{ size = v3(0.45, 1, 0.3), at = v3(0.55, 5.3, -1.8), mirror = true, color = "mane" },
				{ size = v3(2.5, 0.35, 1.4), at = v3(0, 2.6, -1.2), color = "chain" },
				{ size = v3(0.35, 1.2, 0.35), at = v3(0.5, 1.8, -1.95), color = "chain" },
				{ size = v3(0.8, 0.8, 2.2), at = v3(0, 3.3, 2.9), angles = v3(25, 0, 0), color = "mane" },
			},
		},
	},

	escaravelho_gigante = {
		palette = {
			shell = rgb(35, 110, 130),
			gold = rgb(235, 185, 60),
			legs = rgb(30, 40, 55),
			orb = rgb(245, 130, 50),
		},
		groups = {
			{
				{ size = v3(1.8, 0.8, 2.4), at = v3(0, 1, 0.3), color = "legs" },
				{ size = v3(1.05, 1, 2.3), at = v3(0.54, 1.7, 0.5), angles = v3(0, 0, -10), mirror = true, color = "shell" },
				{ size = v3(0.15, 1.1, 2.2), at = v3(0, 1.8, 0.5), color = "gold" },
				{ size = v3(1.8, 0.9, 0.8), at = v3(0, 1.6, -1), color = "gold" },
				{ size = v3(1.2, 0.7, 0.7), at = v3(0, 1.4, -1.7), color = "shell" },
				{ size = v3(0.2, 0.9, 0.2), at = v3(0.35, 2, -1.9), angles = v3(-25, 0, -15), mirror = true, color = "gold" },
				{ size = v3(1.1, 0.25, 0.25), at = v3(1.4, 0.6, -0.7), angles = v3(0, 20, -35), mirror = true, color = "legs" },
				{ size = v3(1.1, 0.25, 0.25), at = v3(1.4, 0.6, 0.3), angles = v3(0, 0, -35), mirror = true, color = "legs" },
				{ size = v3(1.1, 0.25, 0.25), at = v3(1.4, 0.6, 1.2), angles = v3(0, -20, -35), mirror = true, color = "legs" },
				{ shape = "Sphere", size = v3(0.8, 0.8, 0.8), at = v3(0, 2.9, -0.9), color = "orb" },
			},
		},
	},
	gato_sagrado = {
		palette = {
			fur = rgb(50, 48, 62),
			gold = rgb(240, 190, 65),
			eyes = rgb(90, 235, 170),
			cloth = rgb(45, 120, 190),
		},
		groups = {
			{
				{ size = v3(1.2, 1.8, 1.1), at = v3(0, 1.5, 0.4), color = "fur" },
				{ size = v3(0.4, 1.7, 0.4), at = v3(0.35, 0.85, -0.3), mirror = true, color = "fur" },
				{ size = v3(0.6, 0.7, 1.2), at = v3(0.6, 0.35, 0.6), mirror = true, color = "fur" },
				{ size = v3(1.1, 0.35, 1.1), at = v3(0, 2.4, 0.1), color = "gold" },
				{ size = v3(0.8, 0.5, 0.2), at = v3(0, 2.1, -0.4), color = "cloth" },
				{ size = v3(1.2, 1, 1.1), at = v3(0, 3.1, -0.1), color = "fur" },
				{ size = v3(0.5, 0.35, 0.3), at = v3(0, 2.85, -0.75), color = "fur" },
				{ size = v3(0.3, 0.2, 0.1), at = v3(0.3, 3.2, -0.66), mirror = true, color = "eyes" },
				{ size = v3(0.35, 0.7, 0.25), at = v3(0.4, 3.9, 0), angles = v3(0, 0, -8), mirror = true, color = "fur" },
				{ size = v3(0.12, 0.35, 0.3), at = v3(0.62, 3.75, 0), mirror = true, color = "gold" },
				{ size = v3(0.3, 2, 0.3), at = v3(0, 1.6, 1.4), angles = v3(25, 0, 0), color = "fur" },
			},
		},
	},
	ammit = {
		palette = {
			body = rgb(165, 125, 75),
			legs = rgb(120, 125, 130),
			head = rgb(85, 130, 70),
			mane = rgb(205, 120, 45),
			teeth = rgb(250, 245, 225),
			eyes = rgb(255, 210, 50),
		},
		groups = {
			{
				{ size = v3(1.9, 1.7, 3.2), at = v3(0, 1.9, 0.4), color = "body" },
				{ size = v3(0.7, 1.2, 0.8), at = v3(0.6, 0.6, -0.8), mirror = true, color = "body" },
				{ size = v3(0.9, 1.3, 1), at = v3(0.6, 0.65, 1.5), mirror = true, color = "legs" },
				{ size = v3(2, 1.2, 1), at = v3(0, 1.9, 1.7), color = "legs" },
				{ size = v3(2.3, 2.2, 0.9), at = v3(0, 2.6, -1.2), color = "mane" },
				{ size = v3(1.3, 0.9, 1.2), at = v3(0, 2.9, -1.9), color = "head" },
				{ size = v3(0.9, 0.45, 1.6), at = v3(0, 2.9, -3), color = "head" },
				{ size = v3(0.8, 0.3, 1.4), at = v3(0, 2.4, -2.8), angles = v3(12, 0, 0), color = "head" },
				{ size = v3(0.85, 0.15, 1.3), at = v3(0, 2.65, -2.95), color = "teeth" },
				{ size = v3(0.25, 0.3, 0.3), at = v3(0.4, 3.45, -2), mirror = true, color = "eyes" },
				{ size = v3(0.3, 0.3, 1.2), at = v3(0, 2, 2.6), angles = v3(-20, 0, 0), color = "legs" },
			},
		},
	},
	djinn = {
		palette = {
			skin = rgb(70, 120, 215),
			smoke = rgb(130, 175, 245),
			gold = rgb(245, 195, 70),
			cloth = rgb(170, 60, 160),
			eyes = rgb(255, 245, 170),
		},
		groups = {
			{
				{ size = v3(1.7, 1.5, 1), at = v3(0, 3.4, 0), color = "skin" },
				{ size = v3(1.4, 0.8, 1), at = v3(0, 2.4, 0.1), color = "cloth" },
				{ size = v3(1.1, 0.7, 0.9), at = v3(0, 1.7, 0.2), color = "smoke" },
				{ size = v3(0.8, 0.7, 0.7), at = v3(0, 1.1, 0.4), angles = v3(0, 25, 0), color = "smoke" },
				{ size = v3(0.5, 0.7, 0.5), at = v3(0, 0.5, 0.2), angles = v3(0, 50, 0), color = "smoke" },
				{ size = v3(1.75, 0.3, 1.1), at = v3(0, 2.75, 0), color = "gold" },
				{ size = v3(1, 1, 0.95), at = v3(0, 4.7, -0.1), color = "skin" },
				{ size = v3(1.2, 0.5, 1.15), at = v3(0, 5.3, -0.05), color = "cloth" },
				{ shape = "Sphere", size = v3(0.4, 0.5, 0.3), at = v3(0, 5.4, -0.6), color = "gold" },
				{ size = v3(0.25, 0.15, 0.1), at = v3(0.25, 4.8, -0.6), mirror = true, color = "eyes" },
				{ size = v3(0.3, 0.6, 0.3), at = v3(0, 4.05, -0.5), color = "cloth" },
				{ size = v3(0.55, 1.2, 0.6), at = v3(1.15, 3.5, -0.1), angles = v3(0, 0, 15), mirror = true, color = "skin" },
				{ size = v3(1.3, 0.45, 0.45), at = v3(0.4, 3, -0.75), angles = v3(0, 0, 10), mirror = true, color = "skin" },
				{ size = v3(0.65, 0.3, 0.7), at = v3(1.2, 3, -0.1), mirror = true, color = "gold" },
			},
		},
	},
	serpente_apep = {
		palette = {
			scales = rgb(95, 35, 50),
			belly = rgb(235, 175, 90),
			spikes = rgb(30, 25, 35),
			eyes = rgb(255, 240, 90),
			sun = rgb(255, 150, 40),
		},
		groups = {
			COIL,
			{
				{ size = v3(1, 2.8, 1), at = v3(0, 2.8, 0.4), color = "scales" },
				{ size = v3(0.7, 2.6, 0.1), at = v3(0, 2.8, -0.15), color = "belly" },
				{ size = v3(2.8, 1.8, 0.4), at = v3(0, 4, 0.4), color = "scales" },
				{ size = v3(2, 1.3, 0.1), at = v3(0, 4, 0.15), color = "belly" },
				{ size = v3(1.3, 0.9, 1.8), at = v3(0, 4.9, -0.3), color = "scales" },
				{ size = v3(0.9, 0.2, 1.2), at = v3(0, 4.4, -0.6), color = "belly" },
				{ size = v3(0.15, 0.3, 0.35), at = v3(0.62, 5.1, -0.8), mirror = true, color = "eyes" },
				{ size = v3(0.2, 0.9, 0.3), at = v3(0.4, 5.6, 0.3), angles = v3(30, 0, -15), mirror = true, color = "spikes" },
				{ size = v3(0.15, 0.6, 0.15), at = v3(0.35, 4.1, -1.1), mirror = true, color = "spikes" },
				{ shape = "Sphere", size = v3(0.9, 0.9, 0.9), at = v3(0, 6, -0.3), color = "sun" },
			},
		},
	},
	anubis = {
		palette = {
			body = rgb(40, 38, 50),
			legs = rgb(40, 38, 50),
			skin = rgb(40, 38, 50),
			gold = rgb(245, 195, 65),
			cloth = rgb(245, 240, 225),
			eyes = rgb(70, 220, 255),
		},
		groups = {
			ARMS,
			{
				{ size = v3(1.3, 1.5, 0.8), at = v3(0, 2.9, 0), color = "body" },
				{ size = v3(0.45, 1.5, 0.5), at = v3(0.35, 0.75, 0), mirror = true, color = "legs" },
				{ size = v3(1.4, 1, 0.9), at = v3(0, 1.8, 0), color = "cloth" },
				{ size = v3(0.4, 1.1, 0.15), at = v3(0, 1.7, -0.5), color = "gold" },
				{ size = v3(1.6, 0.5, 1), at = v3(0, 3.6, 0), color = "gold" },
				{ size = v3(1, 1, 1), at = v3(0, 4.4, 0), color = "body" },
				{ size = v3(0.5, 0.5, 1.1), at = v3(0, 4.2, -0.9), color = "body" },
				{ size = v3(0.25, 0.15, 0.1), at = v3(0.27, 4.6, -0.52), mirror = true, color = "eyes" },
				{ size = v3(0.3, 1.2, 0.25), at = v3(0.35, 5.4, 0.1), mirror = true, color = "body" },
				{ size = v3(0.1, 0.8, 0.1), at = v3(0.35, 5.35, -0.05), mirror = true, color = "gold" },
				{ size = v3(0.25, 1.4, 1.1), at = v3(0.6, 4, 0.15), mirror = true, color = "gold" },
				{ size = v3(0.15, 4.8, 0.15), at = v3(1.1, 2.6, -0.5), color = "gold" },
				{ size = v3(0.7, 0.2, 0.2), at = v3(1.1, 5, -0.5), color = "gold" },
				{ shape = "Sphere", size = v3(0.6, 0.6, 0.6), at = v3(1.1, 5.4, -0.5), color = "eyes" },
			},
		},
	},

	tanuki = {
		palette = {
			fur = rgb(145, 105, 70),
			belly = rgb(235, 215, 180),
			mask = rgb(60, 45, 40),
			leaf = rgb(100, 190, 80),
			eyes = rgb(250, 250, 240),
		},
		groups = {
			{
				{ shape = "Sphere", size = v3(2, 2, 1.8), at = v3(0, 1.5, 0.1), color = "fur" },
				{ shape = "Sphere", size = v3(1.5, 1.6, 0.6), at = v3(0, 1.4, -0.7), color = "belly" },
				{ size = v3(0.6, 0.5, 0.9), at = v3(0.5, 0.25, -0.2), mirror = true, color = "mask" },
				{ size = v3(0.4, 1, 0.4), at = v3(1, 1.6, -0.3), angles = v3(30, 0, 15), mirror = true, color = "mask" },
				{ size = v3(1.5, 1.1, 1.2), at = v3(0, 3, -0.1), color = "fur" },
				{ size = v3(0.5, 0.4, 0.15), at = v3(0.38, 3.05, -0.72), mirror = true, color = "mask" },
				{ size = v3(0.18, 0.18, 0.1), at = v3(0.38, 3.08, -0.82), mirror = true, color = "eyes" },
				{ size = v3(0.5, 0.35, 0.4), at = v3(0, 2.75, -0.85), color = "belly" },
				{ size = v3(0.4, 0.45, 0.25), at = v3(0.5, 3.7, 0), mirror = true, color = "mask" },
				{ size = v3(0.8, 0.12, 0.6), at = v3(0, 3.65, -0.2), angles = v3(0, 30, 8), color = "leaf" },
				{ size = v3(0.8, 0.8, 1), at = v3(0, 1.1, 1.3), angles = v3(20, 0, 0), color = "fur" },
				{ size = v3(0.82, 0.82, 0.5), at = v3(0, 1.4, 2), angles = v3(20, 0, 0), color = "mask" },
			},
		},
	},
	kappa = {
		palette = {
			skin = rgb(95, 170, 95),
			shell = rgb(120, 85, 50),
			belly = rgb(215, 215, 140),
			beak = rgb(240, 185, 60),
			water = rgb(120, 215, 255),
			hair = rgb(35, 50, 45),
		},
		groups = {
			ARMS,
			{
				{ size = v3(1.3, 1.5, 0.8), at = v3(0, 2, 0), color = "skin" },
				{ size = v3(1, 1.2, 0.1), at = v3(0, 2, -0.42), color = "belly" },
				{ shape = "Sphere", size = v3(1.7, 2, 1), at = v3(0, 2.1, 0.6), color = "shell" },
				{ size = v3(0.45, 1.3, 0.5), at = v3(0.35, 0.65, 0), mirror = true, color = "skin" },
				{ size = v3(0.7, 0.2, 0.9), at = v3(0.4, 0.1, -0.2), mirror = true, color = "beak" },
				{ size = v3(1.2, 1, 1.1), at = v3(0, 3.3, 0), color = "skin" },
				{ size = v3(0.7, 0.35, 0.6), at = v3(0, 3.1, -0.8), color = "beak" },
				{ size = v3(0.2, 0.25, 0.1), at = v3(0.35, 3.5, -0.56), mirror = true, color = "hair" },
				{ size = v3(1.4, 0.3, 1.3), at = v3(0, 3.8, 0), color = "hair" },
				{ shape = "Cylinder", size = v3(0.9, 0.15, 0.9), at = v3(0, 4, 0), color = "water" },
			},
		},
	},
	tengu = {
		palette = {
			body = rgb(60, 75, 135),
			legs = rgb(235, 230, 215),
			skin = rgb(215, 60, 50),
			wings = rgb(45, 42, 55),
			hair = rgb(245, 245, 240),
			wood = rgb(130, 90, 55),
		},
		groups = {
			BIPED,
			ARMS,
			WINGS,
			{
				{ size = v3(0.25, 0.25, 1.2), at = v3(0, 3.5, -1), color = "skin" },
				{ size = v3(0.45, 0.15, 0.1), at = v3(0.25, 3.8, -0.5), mirror = true, color = "hair" },
				{ size = v3(0.8, 0.5, 0.3), at = v3(0, 3.05, -0.4), color = "hair" },
				{ size = v3(1.1, 0.8, 0.5), at = v3(0, 3.7, 0.4), color = "hair" },
				{ size = v3(0.5, 0.4, 0.5), at = v3(0, 4.2, -0.15), color = "wings" },
				{ size = v3(1.15, 0.25, 0.75), at = v3(0, 1.8, 0), color = "skin" },
				{ size = v3(0.5, 0.3, 0.8), at = v3(0.3, 0.1, 0), mirror = true, color = "wood" },
				{ size = v3(0.1, 1.5, 0.9), at = v3(0.95, 2.4, -0.7), angles = v3(0, 0, -10), color = "hair" },
			},
		},
	},
	yuki_onna = {
		palette = {
			robe = rgb(235, 243, 255),
			sash = rgb(130, 175, 235),
			skin = rgb(225, 232, 250),
			hair = rgb(40, 45, 75),
			ice = rgb(150, 225, 255),
		},
		groups = {
			{
				{ size = v3(1.9, 0.8, 1.7), at = v3(0, 0.5, 0.1), color = "robe" },
				{ size = v3(1.5, 1, 1.3), at = v3(0, 1.3, 0), color = "robe" },
				{ size = v3(1.2, 1.4, 0.8), at = v3(0, 2.5, 0), color = "robe" },
				{ size = v3(1.25, 0.4, 0.9), at = v3(0, 2.1, 0), color = "sash" },
				{ size = v3(0.6, 1.4, 0.9), at = v3(0.9, 2.3, -0.2), angles = v3(20, 0, 18), mirror = true, color = "robe" },
				{ size = v3(0.6, 0.2, 0.9), at = v3(1.1, 1.65, -0.4), angles = v3(20, 0, 18), mirror = true, color = "sash" },
				{ shape = "Sphere", size = v3(1, 1.1, 1), at = v3(0, 3.8, -0.05), color = "skin" },
				{ size = v3(1.2, 0.5, 1.15), at = v3(0, 4.3, 0.05), color = "hair" },
				{ size = v3(1.2, 2.8, 0.4), at = v3(0, 3, 0.6), color = "hair" },
				{ size = v3(0.25, 1.2, 0.4), at = v3(0.55, 3.6, -0.1), mirror = true, color = "hair" },
				{ size = v3(0.35, 0.35, 0.1), at = v3(0.4, 4.4, -0.55), angles = v3(0, 0, 45), color = "ice" },
				{ shape = "Sphere", size = v3(0.5, 0.5, 0.5), at = v3(1.5, 3.4, -0.4), mirror = true, color = "ice" },
				{ shape = "Sphere", size = v3(0.35, 0.35, 0.35), at = v3(1.2, 4.8, 0), mirror = true, color = "ice" },
			},
		},
	},
	kirin = {
		palette = {
			body = rgb(250, 205, 90),
			legs = rgb(230, 175, 70),
			hair = rgb(235, 90, 60),
			scales = rgb(70, 185, 160),
			horn = rgb(250, 245, 225),
		},
		groups = {
			QUADRUPED,
			HORSE_HEAD,
			{
				{ size = v3(1.5, 0.6, 2.4), at = v3(0, 2.6, 0.3), color = "scales" },
				{ size = v3(0.2, 1.3, 0.2), at = v3(0.25, 4.9, -1.3), angles = v3(25, 0, -12), mirror = true, color = "horn" },
				{ size = v3(0.2, 0.7, 0.2), at = v3(0.5, 5.2, -0.9), angles = v3(0, 0, -50), mirror = true, color = "horn" },
				{ size = v3(0.5, 0.8, 0.6), at = v3(0.5, 0.6, -1), mirror = true, color = "hair" },
				{ size = v3(0.5, 0.8, 0.6), at = v3(0.5, 0.6, 1.4), mirror = true, color = "hair" },
				{ size = v3(0.9, 1.2, 0.5), at = v3(0, 2.6, -1.4), color = "scales" },
				{ size = v3(0.12, 0.12, 1), at = v3(0.4, 3.7, -2.2), angles = v3(0, -25, 0), mirror = true, color = "hair" },
				{ size = v3(0.8, 0.9, 1), at = v3(0, 2.5, 2.4), angles = v3(30, 0, 0), color = "hair" },
			},
		},
	},
	kitsune = {
		palette = {
			fur = rgb(250, 250, 245),
			tips = rgb(245, 125, 55),
			mask = rgb(215, 45, 55),
			eyes = rgb(255, 205, 60),
			fire = rgb(95, 175, 255),
		},
		groups = {
			{
				{ size = v3(1.4, 1.4, 2.6), at = v3(0, 2, 0), color = "fur" },
				{ size = v3(0.4, 1.5, 0.4), at = v3(0.42, 0.75, -0.9), mirror = true, color = "fur" },
				{ size = v3(0.42, 0.5, 0.42), at = v3(0.42, 0.25, -0.9), mirror = true, color = "tips" },
				{ size = v3(0.4, 1.5, 0.4), at = v3(0.42, 0.75, 0.9), mirror = true, color = "fur" },
				{ size = v3(0.42, 0.5, 0.42), at = v3(0.42, 0.25, 0.9), mirror = true, color = "tips" },
				{ size = v3(1.2, 1.1, 0.8), at = v3(0, 2.6, -1.2), color = "fur" },
				{ size = v3(1.3, 1, 1.1), at = v3(0, 3.5, -1.5), color = "fur" },
				{ size = v3(0.5, 0.4, 0.8), at = v3(0, 3.25, -2.3), color = "fur" },
				{ size = v3(0.35, 0.15, 0.1), at = v3(0.35, 3.65, -2.08), mirror = true, color = "eyes" },
				{ size = v3(0.2, 0.5, 0.1), at = v3(0, 3.8, -2.08), color = "mask" },
				{ size = v3(0.4, 0.9, 0.25), at = v3(0.42, 4.3, -1.3), angles = v3(0, 0, -10), mirror = true, color = "tips" },
				{ size = v3(0.6, 0.6, 2.6), at = v3(0, 3, 2.2), angles = v3(45, 0, 0), color = "fur" },
				{ size = v3(0.6, 0.6, 2.6), at = v3(0.8, 2.7, 2.1), angles = v3(35, 25, 0), mirror = true, color = "fur" },
				{ size = v3(0.6, 0.6, 2.4), at = v3(1.4, 2.2, 1.9), angles = v3(20, 50, 0), mirror = true, color = "fur" },
				{ size = v3(0.65, 0.65, 0.8), at = v3(0, 4.1, 3.3), angles = v3(45, 0, 0), color = "tips" },
				{ size = v3(0.65, 0.65, 0.8), at = v3(1.4, 3.6, 3.1), angles = v3(35, 25, 0), mirror = true, color = "tips" },
				{ size = v3(0.65, 0.65, 0.8), at = v3(2.4, 2.7, 2.7), angles = v3(20, 50, 0), mirror = true, color = "tips" },
				{ shape = "Sphere", size = v3(0.6, 0.6, 0.6), at = v3(1.5, 4.5, -0.6), mirror = true, color = "fire" },
			},
		},
	},
}

-- A posição na lista é o número da região.
local guardians: { GuardianShape } = {
	{ -- Ent Ancestral
		height = 15,
		palette = {
			bark = rgb(105, 75, 50),
			roots = rgb(80, 55, 35),
			leaves = rgb(65, 140, 60),
			moss = rgb(120, 170, 80),
			eyes = rgb(255, 220, 80),
		},
		groups = {
			{
				{ size = v3(4, 8.5, 3.6), at = v3(0, 6.5, 0), color = "bark" },
				{ size = v3(1.8, 3, 3), at = v3(1.4, 1.5, 0), mirror = true, color = "roots" },
				{ size = v3(1.3, 6, 1.3), at = v3(3.2, 6.5, -0.4), angles = v3(0, 0, 20), mirror = true, color = "roots" },
				{ size = v3(0.8, 0.6, 0.3), at = v3(0.9, 8.4, -1.9), mirror = true, color = "eyes" },
				{ size = v3(2, 2.6, 0.5), at = v3(0, 6.4, -2), color = "moss" },
				{ shape = "Sphere", size = v3(8, 5, 8), at = v3(0, 12.5, 0), color = "leaves" },
				{ shape = "Sphere", size = v3(4.5, 3.5, 4.5), at = v3(3, 11, 0), mirror = true, color = "leaves" },
			},
		},
	},
	{ -- Minotauro
		height = 15,
		palette = {
			skin = rgb(140, 75, 50),
			fur = rgb(80, 45, 35),
			horns = rgb(240, 230, 200),
			cloth = rgb(160, 35, 35),
			gold = rgb(240, 190, 50),
			eyes = rgb(255, 60, 40),
		},
		groups = {
			{
				{ size = v3(5, 5, 2.8), at = v3(0, 7.5, 0), color = "skin" },
				{ size = v3(1.8, 5, 2.2), at = v3(1.3, 2.5, 0), mirror = true, color = "fur" },
				{ size = v3(4.4, 1.8, 3.1), at = v3(0, 4.9, 0), color = "cloth" },
				{ size = v3(1.6, 5.5, 1.8), at = v3(3.3, 7, -0.2), mirror = true, color = "skin" },
				{ size = v3(2.8, 2.8, 3), at = v3(0, 11.2, -0.6), color = "fur" },
				{ size = v3(1.8, 1.3, 1.2), at = v3(0, 10.6, -2.6), color = "skin" },
				{ size = v3(0.7, 0.6, 0.2), at = v3(0, 10.1, -3.25), color = "gold" },
				{ size = v3(0.6, 0.4, 0.2), at = v3(0.75, 11.8, -2.15), mirror = true, color = "eyes" },
				{ size = v3(1.8, 0.8, 0.8), at = v3(2.1, 12, -0.5), mirror = true, color = "horns" },
				{ size = v3(0.8, 2.8, 0.8), at = v3(2.8, 13.6, -0.5), mirror = true, color = "horns" },
			},
		},
	},
	{ -- Ciclope
		height = 15,
		palette = {
			skin = rgb(205, 130, 85),
			apron = rgb(85, 60, 50),
			metal = rgb(120, 120, 130),
			eye = rgb(250, 245, 230),
			pupil = rgb(230, 70, 30),
			brow = rgb(110, 60, 40),
		},
		groups = {
			{
				{ size = v3(6, 5, 3.4), at = v3(0, 7.8, 0), color = "skin" },
				{ size = v3(2, 5, 2.4), at = v3(1.5, 2.5, 0), mirror = true, color = "skin" },
				{ size = v3(5, 5.5, 0.4), at = v3(0, 6.2, -1.85), color = "apron" },
				{ size = v3(6.2, 0.8, 3.6), at = v3(0, 5.2, 0), color = "metal" },
				{ size = v3(2, 6, 2.2), at = v3(4, 7, -0.2), angles = v3(0, 0, 8), mirror = true, color = "skin" },
				{ size = v3(2.4, 1.2, 2.6), at = v3(4.3, 4.6, -0.2), mirror = true, color = "metal" },
				{ size = v3(4, 4, 3.6), at = v3(0, 12.3, -0.2), color = "skin" },
				{ shape = "Sphere", size = v3(2.2, 2.2, 0.8), at = v3(0, 12.6, -2), color = "eye" },
				{ shape = "Sphere", size = v3(1, 1, 0.5), at = v3(0, 12.6, -2.3), color = "pupil" },
				{ size = v3(2.8, 0.6, 0.6), at = v3(0, 14, -2), color = "brow" },
				{ size = v3(1.8, 0.4, 0.2), at = v3(0, 10.9, -2.05), color = "brow" },
				{ size = v3(0.8, 0.7, 0.8), at = v3(0, 14.65, -0.4), color = "brow" },
			},
		},
	},
	{ -- Kraken
		height = 15,
		palette = {
			skin = rgb(150, 60, 120),
			arms = rgb(115, 45, 100),
			suckers = rgb(235, 170, 200),
			eyes = rgb(255, 225, 70),
			pupils = rgb(25, 20, 30),
		},
		groups = {
			{
				{ shape = "Sphere", size = v3(8, 9, 8), at = v3(0, 10.5, 0.5), color = "skin" },
				{ size = v3(5.5, 4, 5), at = v3(0, 5.6, 0), color = "skin" },
				{ shape = "Sphere", size = v3(1.8, 1.8, 0.9), at = v3(1.7, 7.6, -3.1), mirror = true, color = "eyes" },
				{ size = v3(0.4, 1.2, 0.3), at = v3(1.7, 7.6, -3.55), mirror = true, color = "pupils" },
				{ size = v3(1.4, 0.7, 0.4), at = v3(0, 5.2, -2.6), color = "pupils" },
				{ size = v3(1.5, 5.5, 1.5), at = v3(1.6, 2.3, -2.4), angles = v3(25, 0, 12), mirror = true, color = "arms" },
				{ size = v3(1.5, 5.5, 1.5), at = v3(1.6, 2.3, 2.4), angles = v3(-25, 0, 12), mirror = true, color = "arms" },
				{ size = v3(1.6, 6, 1.6), at = v3(3.6, 2.6, 0), angles = v3(0, 0, 35), mirror = true, color = "arms" },
				{ size = v3(1.3, 5, 1.3), at = v3(4.8, 6.6, -0.6), angles = v3(0, 0, -25), mirror = true, color = "arms" },
				{ size = v3(0.7, 0.7, 0.2), at = v3(4.9, 7.4, -1.3), mirror = true, color = "suckers" },
				{ size = v3(0.7, 0.7, 0.2), at = v3(4.5, 6, -1.3), mirror = true, color = "suckers" },
			},
		},
	},
	{ -- Jörmungandr
		height = 15,
		palette = {
			scales = rgb(35, 95, 85),
			belly = rgb(175, 200, 130),
			spikes = rgb(130, 220, 225),
			eyes = rgb(255, 210, 50),
			fangs = rgb(250, 250, 235),
			venom = rgb(120, 230, 50),
		},
		groups = {
			{
				{ shape = "Cylinder", size = v3(10, 2.4, 10), at = v3(0, 1.2, 1), color = "scales" },
				{ shape = "Cylinder", size = v3(7.4, 2, 7.4), at = v3(0, 3.4, 1), color = "scales" },
				{ size = v3(3.2, 6.5, 3), at = v3(0, 7.2, 0.8), color = "scales" },
				{ size = v3(2.2, 6, 0.3), at = v3(0, 7.2, -0.8), color = "belly" },
				{ size = v3(5, 3, 6), at = v3(0, 11.8, -1), color = "scales" },
				{ size = v3(4, 0.8, 4.6), at = v3(0, 9.7, -1.2), color = "belly" },
				{ size = v3(3.4, 0.3, 0.3), at = v3(0, 10.2, -3.6), color = "venom" },
				{ size = v3(0.5, 1.5, 0.5), at = v3(1.3, 9.8, -3.7), mirror = true, color = "fangs" },
				{ size = v3(0.3, 0.8, 1), at = v3(2.45, 12.3, -2.4), mirror = true, color = "eyes" },
				{ size = v3(0.6, 3, 0.8), at = v3(1.6, 14, 0.8), angles = v3(-30, 0, -15), mirror = true, color = "spikes" },
				{ size = v3(0.5, 1.8, 1.2), at = v3(0, 13.8, 0), angles = v3(-20, 0, 0), color = "spikes" },
				{ size = v3(0.5, 1.6, 1.4), at = v3(0, 8.6, 2.6), angles = v3(-20, 0, 0), color = "spikes" },
				{ size = v3(0.5, 1.6, 1.4), at = v3(0, 6, 2.6), angles = v3(-20, 0, 0), color = "spikes" },
				{ size = v3(1.6, 1.4, 4.5), at = v3(4.6, 0.8, 4.5), angles = v3(0, 40, 0), color = "scales" },
			},
		},
	},
	{ -- Esfinge
		height = 15,
		palette = {
			fur = rgb(225, 175, 95),
			stripe = rgb(45, 90, 170),
			skin = rgb(205, 145, 90),
			gold = rgb(250, 205, 75),
			wings = rgb(245, 235, 210),
			eyes = rgb(60, 230, 255),
		},
		groups = {
			{
				{ size = v3(6, 4.5, 10), at = v3(0, 4.8, 1.5), color = "fur" },
				{ size = v3(1.8, 3, 2), at = v3(2, 1.5, -2.6), mirror = true, color = "fur" },
				{ size = v3(2, 3, 2.4), at = v3(2, 1.5, 5), mirror = true, color = "fur" },
				{ size = v3(2, 1, 2.6), at = v3(2, 0.5, -4), mirror = true, color = "fur" },
				{ size = v3(4.6, 4, 3), at = v3(0, 7.8, -2.6), color = "fur" },
				{ size = v3(4.8, 1, 3.2), at = v3(0, 8.8, -2.7), color = "gold" },
				{ size = v3(3, 3.4, 3), at = v3(0, 11.2, -3), color = "skin" },
				{ size = v3(4, 1.2, 3.8), at = v3(0, 13.3, -2.8), color = "stripe" },
				{ size = v3(1, 4.6, 2.6), at = v3(2.1, 10.8, -2.6), angles = v3(0, 0, 8), mirror = true, color = "stripe" },
				{ size = v3(1.1, 0.5, 2.7), at = v3(2.15, 10, -2.6), angles = v3(0, 0, 8), mirror = true, color = "gold" },
				{ size = v3(0.6, 1.6, 0.6), at = v3(0, 14.1, -4.6), color = "gold" },
				{ size = v3(0.7, 0.35, 0.2), at = v3(0.75, 11.6, -4.55), mirror = true, color = "eyes" },
				{ size = v3(0.6, 1.3, 0.6), at = v3(0, 9.1, -4.4), color = "stripe" },
				{ size = v3(0.5, 4.5, 6), at = v3(4, 8.4, 2), angles = v3(-20, 0, -30), mirror = true, color = "wings" },
				{ size = v3(0.8, 0.8, 4), at = v3(0, 6, 7.6), angles = v3(35, 0, 0), color = "fur" },
			},
		},
	},
	{ -- Oni
		height = 15,
		palette = {
			skin = rgb(200, 50, 45),
			cloth = rgb(235, 180, 60),
			stripe = rgb(45, 35, 35),
			hair = rgb(40, 35, 50),
			horn = rgb(245, 235, 210),
			club = rgb(70, 70, 85),
			eyes = rgb(255, 235, 90),
		},
		groups = {
			{
				{ size = v3(7, 5.5, 4), at = v3(0, 7.6, 0), color = "skin" },
				{ size = v3(6.4, 2.4, 4.2), at = v3(0, 4.2, 0), color = "cloth" },
				{ size = v3(0.8, 2.5, 4.3), at = v3(1.6, 4.2, 0), mirror = true, color = "stripe" },
				{ size = v3(2.4, 3.6, 2.6), at = v3(1.8, 1.8, 0), mirror = true, color = "skin" },
				{ size = v3(3.8, 3.4, 3.4), at = v3(0, 11.9, -0.6), color = "skin" },
				{ size = v3(4.2, 1.2, 3.8), at = v3(0, 13.6, -0.3), color = "hair" },
				{ size = v3(4, 2.6, 1), at = v3(0, 12, 1.4), color = "hair" },
				{ size = v3(0.7, 2.2, 0.7), at = v3(1.2, 14.4, -1.4), angles = v3(-15, 0, -12), mirror = true, color = "horn" },
				{ size = v3(0.8, 0.4, 0.2), at = v3(0.9, 12.4, -2.35), mirror = true, color = "eyes" },
				{ size = v3(2.4, 0.7, 0.4), at = v3(0, 10.9, -2.3), color = "stripe" },
				{ size = v3(0.4, 1, 0.4), at = v3(0.8, 11.2, -2.5), mirror = true, color = "horn" },
				{ size = v3(2.2, 5.4, 2.4), at = v3(4.6, 7.6, -0.4), angles = v3(15, 0, 12), mirror = true, color = "skin" },
				{ size = v3(1.6, 1.6, 8), at = v3(5.2, 5.2, -4), color = "club" },
				{ size = v3(2.2, 2.2, 4), at = v3(5.2, 5.2, -6.4), color = "club" },
				{ size = v3(2.6, 0.5, 0.5), at = v3(5.2, 5.2, -5.4), color = "horn" },
				{ size = v3(2.6, 0.5, 0.5), at = v3(5.2, 5.2, -7.4), color = "horn" },
				{ size = v3(0.5, 2.6, 0.5), at = v3(5.2, 5.2, -6.4), color = "horn" },
			},
		},
	},
}

-- Medusa Colossal, o chefe. Outra silhueta e outras cores que a criatura Medusa: roxa, de armadura e coroa.
local boss = {
	height = 10,
	body = {
		palette = {
			scales = rgb(85, 55, 130),
			belly = rgb(200, 175, 110),
			armor = rgb(225, 170, 50),
			skin = rgb(120, 175, 140),
		},
		groups = {
			{
				{ shape = "Cylinder", size = v3(7.2, 1.4, 7.2), at = v3(0, 0.7, 0), color = "scales" },
				{ shape = "Cylinder", size = v3(5.6, 1.2, 5.6), at = v3(0, 2, 0), color = "scales" },
				{ shape = "Cylinder", size = v3(3.8, 1, 3.8), at = v3(0, 3.1, 0), color = "scales" },
				{ size = v3(1.9, 2.6, 1.3), at = v3(0, 4.9, 0), color = "skin" },
				{ size = v3(1.3, 2.2, 0.2), at = v3(0, 4.5, -0.7), color = "belly" },
				{ size = v3(2.2, 0.9, 1.5), at = v3(0, 5.6, 0), color = "armor" },
				{ size = v3(1, 0.7, 1.2), at = v3(1.5, 5.9, 0), angles = v3(0, 0, -15), mirror = true, color = "armor" },
				{ size = v3(0.5, 2.4, 0.6), at = v3(1.6, 4.5, -0.1), angles = v3(0, 0, 12), mirror = true, color = "skin" },
			},
		},
	} :: Shape,
	head = {
		palette = {
			skin = rgb(120, 175, 140),
			eyes = rgb(120, 255, 90),
			crown = rgb(225, 170, 50),
			snakes = rgb(60, 130, 70),
			mouths = rgb(190, 45, 60),
		},
		groups = {
			{
				{ size = v3(1.7, 1.7, 1.6), at = v3(0, 7, 0), color = "skin" },
				{ size = v3(0.4, 0.25, 0.1), at = v3(0.42, 7.2, -0.82), mirror = true, color = "eyes" },
				{ size = v3(0.8, 0.15, 0.1), at = v3(0, 6.5, -0.82), color = "mouths" },
				{ size = v3(1.9, 0.4, 1.8), at = v3(0, 7.95, 0), color = "crown" },
				{ size = v3(0.35, 1.8, 0.35), at = v3(0.4, 8.9, -0.4), angles = v3(-12, 0, -8), mirror = true, color = "snakes" },
				{ size = v3(0.35, 1.8, 0.35), at = v3(0.5, 8.9, 0.4), angles = v3(12, 0, -14), mirror = true, color = "snakes" },
				{ size = v3(0.35, 1.7, 0.35), at = v3(1.3, 8.3, 0), angles = v3(0, 0, -50), mirror = true, color = "snakes" },
				{ size = v3(0.35, 1.8, 0.35), at = v3(1.2, 6.9, 0.5), angles = v3(0, 0, 35), mirror = true, color = "snakes" },
				{ size = v3(0.5, 0.35, 0.6), at = v3(0.55, 9.8, -0.75), mirror = true, color = "mouths" },
				{ size = v3(0.6, 0.35, 0.5), at = v3(2.05, 8.85, 0), mirror = true, color = "mouths" },
			},
		},
	} :: Shape,
}

return table.freeze({
	boss = boss,
	creatures = creatures,
	guardians = guardians,
})
