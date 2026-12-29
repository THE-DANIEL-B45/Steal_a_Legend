--!strict
-- O ovo rachando, antes de a criatura sair: uma animação por raridade (client/World/EggOpening). Tudo aqui é [TESTAR].
export type Act = {
	seconds: number, -- até a criatura sair; os pedaços ainda voam depois
	-- Partes da animação, na ordem de client/World/EggOpening/Acts. A soma é 1.
	steps: { number },
	lift: number, -- studs que o ovo sobe
	core: Color3, -- a luz de dentro. O Neon aparece bem mais claro que o RGB
	light: { Color3 }, -- faíscas, anéis e feixes: clara e forte
	brightness: number, -- da luz de dentro, no auge
	throw: { number }, -- velocidade dos pedaços: para os lados e para cima
	shake: number, -- tremor da tela quando abre, em studs
	flash: number, -- força do clarão na tela, de 0 a 1
	open: string, -- o "plim", em SoundConfig.sounds
}

local rgb = Color3.fromRGB

local acts: { [string]: Act } = {
	-- Três bicadas de dentro, a tampa cai e a casca desmorona.
	["Comum"] = {
		seconds = 1.5,
		steps = { 0.24, 0.24, 0.24, 0.28 },
		lift = 0.22,
		core = rgb(190, 170, 120),
		light = { rgb(255, 255, 255), rgb(235, 225, 200) },
		brightness = 0,
		throw = { 7, 9 },
		shake = 0,
		flash = 0,
		open = "hatchOpen1",
	},
	-- Quica cada vez mais alto, a tampa estoura como uma rolha, sai um chafariz e a casca abre em pétalas.
	["Incomum"] = {
		seconds = 2.2,
		steps = { 0.16, 0.18, 0.2, 0.14, 0.32 },
		lift = 1.3,
		core = rgb(60, 200, 60),
		light = { rgb(215, 255, 150), rgb(60, 225, 90) },
		brightness = 1.5,
		throw = { 11, 12 },
		shake = 0.1,
		flash = 0,
		open = "hatchOpen2",
	},
	-- Sobe girando, a rachadura dá a volta em espiral e a casca se desenrola em um redemoinho.
	["Raro"] = {
		seconds = 3,
		steps = { 0.42, 0.46, 0.12 },
		lift = 1.2,
		core = rgb(30, 120, 255),
		light = { rgb(190, 240, 255), rgb(50, 140, 255) },
		brightness = 2,
		throw = { 24, 7 },
		shake = 0.2,
		flash = 0,
		open = "hatchOpen3",
	},
	-- Raios abrem a casca no ar, tudo é sugado por um buraco negro e volta em uma explosão.
	["Épico"] = {
		seconds = 3.9,
		steps = { 0.26, 0.36, 0.24, 0.14 },
		lift = 1.4,
		core = rgb(150, 40, 255),
		light = { rgb(255, 190, 255), rgb(165, 70, 255) },
		brightness = 3,
		throw = { 32, 14 },
		shake = 0.35,
		flash = 0.25,
		open = "hatchOpen4",
	},
	-- Vira ouro, solta feixes de sol pelas rachaduras, é atingido por três raios e vira fogos de artifício.
	["Lendário"] = {
		seconds = 4.9,
		steps = { 0.24, 0.42, 0.34 },
		lift = 1.5,
		core = rgb(255, 150, 0),
		light = { rgb(255, 250, 190), rgb(255, 180, 30) },
		brightness = 4,
		throw = { 17, 27 },
		shake = 0.5,
		flash = 0.45,
		open = "hatchOpen5",
	},
	-- Três batidas de coração, a casca explode e congela no ar, os pedaços viram uma fênix que se fecha e explode.
	["Mítico"] = {
		seconds = 7,
		steps = { 0.36, 0.13, 0.15, 0.24, 0.12 },
		lift = 1.7,
		core = rgb(255, 40, 20),
		light = { rgb(255, 225, 130), rgb(255, 60, 40) },
		brightness = 5,
		throw = { 30, 24 },
		shake = 0.8,
		flash = 0.6,
		open = "hatchOpen6",
	},
}

return table.freeze({
	acts = acts,

	-- O corpo do jogador, quando está entre a câmera e o ovo.
	bodyFade = 0.8, -- transparência
	bodyRadius = 3.2, -- studs até a linha entre os dois

	-- Pedaços soltos.
	gravity = 58,
	shardSeconds = 1.15, -- até sumirem
	shardFade = 0.35, -- parte final desse tempo em que ficam transparentes
	bounce = 0.38, -- parte da velocidade que volta ao bater no chão
	spin = 9, -- giro, em radianos por segundo

	-- Rachaduras.
	crackWidth = 0.13,
	crackColor = rgb(60, 45, 35), -- a do Comum, que não tem luz por dentro

	gold = { rgb(255, 205, 60), rgb(235, 160, 20) }, -- a casca do Lendário
	feathers = { rgb(255, 170, 30), rgb(255, 80, 10), rgb(215, 10, 40) }, -- a fênix do Mítico, do corpo para a ponta
	wingSpan = 4.3, -- studs de cada asa
	flaps = 2,
	rays = 9, -- feixes do Lendário
	fireworks = 5, -- estouros depois que o Lendário abre
	hole = rgb(12, 0, 24), -- o buraco negro do Épico
})
