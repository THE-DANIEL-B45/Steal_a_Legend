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
}
export type Shape = {
	palette: { [string]: Color3 },
	groups: { { Piece } }, -- grupos permitem reaproveitar corpos parecidos
	glow: { [string]: boolean }?, -- cores da paleta que brilham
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

	-- Só aparece se o modelo da artista não carregar.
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
				{ size = v3(0.3, 0.7, 0.4), at = v3(0, 2.8, 1.9), angles = v3(30, 0, 0), color = "belly" },
				{ size = v3(0.32, 1.7, 0.36), at = v3(0.42, 1, -0.95), mirror = true, color = "body" },
				{ size = v3(0.4, 0.28, 0.5), at = v3(0.42, 0.14, -1), mirror = true, color = "crystal" },
				{ size = v3(0.36, 1.7, 0.42), at = v3(0.42, 1, 1.3), mirror = true, color = "body" },
				{ size = v3(0.4, 0.28, 0.5), at = v3(0.42, 0.14, 1.25), mirror = true, color = "crystal" },
				{ size = v3(0.66, 1.8, 0.75), at = v3(0, 3.35, -1.45), angles = v3(-22, 0, 0), color = "body" },
				{ size = v3(0.8, 0.5, 0.5), at = v3(0, 2.85, -1.75), angles = v3(-22, 0, 0), color = "leaf" },
				{ size = v3(0.7, 0.68, 0.95), at = v3(0, 4.3, -1.95), color = "body" },
				{ size = v3(0.44, 0.42, 0.65), at = v3(0, 4.17, -2.65), color = "belly" },
				{ size = v3(0.28, 0.2, 0.12), at = v3(0, 4.28, -2.98), color = "dark" },
				{ size = v3(0.1, 0.24, 0.2), at = v3(0.35, 4.42, -2.2), mirror = true, color = "dark" },
				{ size = v3(0.6, 0.12, 0.3), at = v3(0.6, 4.55, -1.7), angles = v3(0, 20, 20), mirror = true, color = "body" },
				{ size = v3(0.2, 0.2, 0.1), at = v3(0, 4.55, -2.42), angles = v3(0, 0, 45), color = "gold" },
				-- Chifres de cristal.
				{ size = v3(0.2, 0.9, 0.2), at = v3(0.4, 5, -1.75), angles = v3(12, 0, -30), mirror = true, color = "crystal" },
				{ size = v3(0.18, 1.1, 0.18), at = v3(0.88, 5.75, -1.5), angles = v3(16, 0, -34), mirror = true, color = "crystal" },
				{ size = v3(0.16, 1, 0.16), at = v3(1.1, 6.6, -1.3), angles = v3(8, 0, 6), mirror = true, color = "crystal" },
				{ size = v3(0.14, 0.75, 0.14), at = v3(0.55, 5.6, -2.05), angles = v3(-35, 0, -5), mirror = true, color = "crystal" },
				{ size = v3(0.14, 0.8, 0.14), at = v3(1.5, 5.95, -1.5), angles = v3(0, 0, -62), mirror = true, color = "crystal" },
				{ size = v3(0.14, 0.7, 0.14), at = v3(0.72, 6.5, -1.35), angles = v3(0, 0, 32), mirror = true, color = "crystal" },
				-- Estrelas nas pontas e a lua de Ártemis.
				{ size = v3(0.24, 0.24, 0.24), at = v3(1.03, 7.25, -1.2), angles = v3(45, 0, 45), mirror = true, color = "light" },
				{ size = v3(0.2, 0.2, 0.2), at = v3(1.95, 6.2, -1.5), angles = v3(45, 0, 45), mirror = true, color = "light" },
				{ size = v3(0.5, 0.14, 0.14), at = v3(0, 6.05, -1.6), color = "gold" },
				{ size = v3(0.14, 0.45, 0.14), at = v3(0.3, 6.26, -1.6), angles = v3(0, 0, -20), mirror = true, color = "gold" },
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

-- Estátua cinza, no lugar de uma criatura da artista que não carregou e não tem mais modelo de blocos.
local missing: Shape = {
	palette = { body = rgb(150, 150, 155), legs = rgb(130, 130, 135), skin = rgb(165, 165, 170) },
	groups = { BIPED, ARMS },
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
	missing = missing,
})
