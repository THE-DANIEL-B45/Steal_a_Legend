--!strict
-- Aparência das criaturas de cada modificador, do menos para o mais especial. "Nenhum" não tem.
-- Tudo aqui é [TESTAR].
export type Particles = {
	texture: "sparkle" | "smoke",
	colors: { Color3 }, -- do nascimento ao fim
	rate: number, -- por segundo
	size: number, -- studs
	seconds: number,
	speed: number, -- para cima
	glow: number, -- 0 a 1
	transparency: number,
}
export type Look = {
	eggColor: Color3, -- a faixa do ovo
	nameColor: Color3,
	blockTint: Color3, -- criaturas de blocos: mistura com a cor de cada peça
	blockStrength: number, -- 0 = cor original, 1 = só blockTint
	reflectance: number, -- idem: reflexo do céu
	textureTint: Color3, -- criaturas da artista: multiplica a textura, então branco não muda nada
	glowColor: Color3, -- brilho próprio da textura
	glowStrength: number,
	-- Fraca de propósito: com os 12 slots cheios as luzes se somam e lavam a base.
	light: { color: Color3, brightness: number, range: number }?,
	outline: { color: Color3, fillTransparency: number }?, -- o preenchimento cobre as cores que a textura não deixa mudar
	cycle: { Color3 }?, -- o contorno, a luz e o brilho passam por estas cores
	cycleSeconds: number?,
	halo: Color3?,
	particles: { Particles },
}

local rgb = Color3.fromRGB

return {
	["Secreto"] = {
		eggColor = rgb(25, 25, 30),
		nameColor = rgb(200, 205, 225),
		blockTint = rgb(95, 105, 175),
		blockStrength = 0.5,
		reflectance = 0.04,
		textureTint = rgb(150, 155, 225),
		glowColor = rgb(125, 140, 255),
		glowStrength = 0.45,
		particles = {
			{ texture = "smoke", colors = { rgb(60, 60, 85) }, rate = 5, size = 1.5, seconds = 1.8, speed = 0.8, glow = 0, transparency = 0.6 },
			{ texture = "sparkle", colors = { rgb(225, 230, 255) }, rate = 5, size = 0.45, seconds = 1, speed = 0.4, glow = 0.8, transparency = 0 },
		},
	},
	["Diamante"] = {
		eggColor = rgb(130, 240, 255),
		nameColor = rgb(130, 240, 255),
		blockTint = rgb(40, 200, 255),
		blockStrength = 0.5,
		reflectance = 0.12,
		textureTint = rgb(165, 225, 255),
		glowColor = rgb(70, 205, 255),
		glowStrength = 1,
		light = { color = rgb(130, 235, 255), brightness = 0.25, range = 6 },
		outline = { color = rgb(90, 205, 255), fillTransparency = 0.68 },
		particles = {
			{ texture = "sparkle", colors = { rgb(255, 255, 255), rgb(120, 230, 255) }, rate = 10, size = 0.65, seconds = 0.9, speed = 0.3, glow = 0.8, transparency = 0 },
		},
	},
	["Cósmico"] = {
		eggColor = rgb(85, 40, 200),
		nameColor = rgb(200, 150, 255),
		blockTint = rgb(110, 30, 230),
		blockStrength = 0.5,
		reflectance = 0.04,
		textureTint = rgb(195, 160, 255),
		glowColor = rgb(150, 80, 255),
		glowStrength = 0.9,
		light = { color = rgb(150, 80, 255), brightness = 0.35, range = 7 },
		outline = { color = rgb(170, 90, 255), fillTransparency = 0.8 },
		cycle = { rgb(150, 80, 255), rgb(225, 80, 255), rgb(80, 150, 255) },
		cycleSeconds = 4,
		particles = {
			{ texture = "sparkle", colors = { rgb(255, 255, 255), rgb(255, 120, 230), rgb(110, 120, 255) }, rate = 14, size = 0.6, seconds = 1.5, speed = 1, glow = 0.8, transparency = 0 },
			{ texture = "smoke", colors = { rgb(130, 70, 255), rgb(255, 90, 210) }, rate = 4, size = 1.6, seconds = 1.8, speed = 0.6, glow = 0.5, transparency = 0.8 },
		},
	},
	["Divino"] = {
		eggColor = rgb(255, 245, 170),
		nameColor = rgb(255, 225, 90),
		blockTint = rgb(255, 175, 20),
		blockStrength = 0.65,
		reflectance = 0.05,
		textureTint = rgb(255, 232, 150),
		glowColor = rgb(255, 205, 80),
		glowStrength = 1.2,
		light = { color = rgb(255, 215, 110), brightness = 0.5, range = 8 },
		outline = { color = rgb(255, 220, 80), fillTransparency = 0.93 },
		halo = rgb(255, 225, 110),
		particles = {
			{ texture = "sparkle", colors = { rgb(255, 255, 230), rgb(255, 205, 60) }, rate = 18, size = 0.7, seconds = 1.6, speed = 1.8, glow = 0.8, transparency = 0 },
			{ texture = "smoke", colors = { rgb(255, 220, 110) }, rate = 5, size = 2, seconds = 1.6, speed = 1, glow = 0.8, transparency = 0.82 },
		},
	},
} :: { [string]: Look }
