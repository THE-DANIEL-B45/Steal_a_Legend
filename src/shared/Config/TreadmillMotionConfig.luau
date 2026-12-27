--!strict
-- Animações das esteiras, desenhadas por client/World/TreadmillMotion. Quando alguém corre nela, tudo acelera.
-- O nome é o da peça, sem "Glow" na frente e sem o número da malha. Os que têm "da artista" seguem o Treadmill.blend.
-- Eixos do modelo: X para o lado, Y para cima, Z na direção do painel. Tempos em segundos. Tudo [TESTAR].
local rgb = Color3.fromRGB

export type Sway = { axis: Vector3, degrees: number, seconds: number, phase: number? }
export type Motion = {
	parent: string?, -- acompanha outra peça
	busyOnly: boolean?, -- só se mexe com alguém correndo
	spin: { axis: Vector3, turnSeconds: number }?, -- tempo de uma volta; negativo gira ao contrário
	sway: { Sway }?, -- vai e volta
	lift: { studs: number, seconds: number, phase: number? }?, -- sobe e desce
	glow: { low: number, high: number, seconds: number }?, -- força do brilho
	flash: { seconds: number }?, -- relampeja uma vez a cada tantos segundos
	blink: { seconds: number, phase: number }?, -- aparece e some
	travel: { seconds: number, phase: number }?, -- percorre o caminho que veio do .blend e recomeça
}
export type Particles = {
	center: Vector3,
	area: Vector3,
	look: "sparkle" | "smoke",
	colors: { Color3 },
	size: number,
	rate: number, -- por segundo, sem ninguém correndo
	busyRate: number,
	speed: number,
	direction: Enum.NormalId,
	lifetime: number,
	lightEmission: number,
}
export type Treadmill = { motions: { [string]: Motion }, particles: { Particles } }

local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
local CYCLE = 2.5 -- o ciclo da artista: 60 quadros a 24 por segundo

local function sway(axis: Vector3, degrees: number, seconds: number, phase: number?): Motion
	return { sway = { { axis = axis, degrees = degrees, seconds = seconds, phase = phase } } }
end

local function spin(axis: Vector3, turnSeconds: number): Motion
	return { spin = { axis = axis, turnSeconds = turnSeconds } }
end

-- Estrelas em três turnos, da artista.
local function addStars(motions: { [string]: Motion }): { [string]: Motion }
	for index = 1, 3 do
		motions[`Sparkle{index}`] = { blink = { seconds = CYCLE, phase = (index - 1) / 3 } }
	end
	return motions
end

-- O que a lona joga para trás de quem corre.
local function trail(look: "sparkle" | "smoke", colors: { Color3 }, size: number, lightEmission: number): Particles
	return {
		center = Vector3.new(0, 0.7, -4.6),
		area = Vector3.new(3.6, 0.2, 0.4),
		look = look,
		colors = colors,
		size = size,
		rate = 0,
		busyRate = 14,
		speed = 4,
		direction = Enum.NormalId.Front,
		lifetime = 0.8,
		lightEmission = lightEmission,
	}
end

local lava: { [string]: Motion } = {
	Glow = { glow = { low = 0.7, high = 1.3, seconds = CYCLE } }, -- da artista
	WingLeft = sway(Y, 14, 2.6),
	WingRight = sway(Y, -14, 2.6),
}
for index = 1, 3 do
	local phase = (index - 1) / 3
	lava[`Spark{index}`] = { travel = { seconds = CYCLE, phase = phase } } -- da artista
	for _, letter in { "a", "b", "c", "d" } do
		lava[`Drop{index}{letter}`] = { travel = { seconds = CYCLE, phase = phase } } -- da artista
	end
end

local galaxy: { [string]: Motion } = addStars({
	Glow = { glow = { low = 0.7, high = 1.3, seconds = CYCLE } }, -- da artista
	Image_Galaxy_Sphere = spin(Y, 14),
	-- Daqui para baixo, os tempos são da artista.
	Hand = spin(Z, CYCLE),
	Pendulum = sway(Z, 7, CYCLE),
	NovaRing1 = spin(Y, -CYCLE),
	NovaRing2 = spin(Y, CYCLE),
	Orbit1 = spin(Y, CYCLE * 2),
	Orbit2 = spin(Y, -CYCLE * 2),
	Orbit3 = spin(Y, CYCLE * 2),
	Gear1 = spin(Z, CYCLE * 5),
	Gear2 = spin(Z, -CYCLE * 5),
	Gear3 = spin(Z, CYCLE * 5),
	Gear4 = spin(Z, CYCLE * 5),
	Gear5 = spin(Z, -CYCLE * 6),
	Gear6 = spin(Z, CYCLE * 6),
	Gear7 = spin(Z, CYCLE * 5),
	Gear8 = spin(Z, -CYCLE * 5),
})

local treadmills: { [string]: Treadmill } = {
	esteira1 = {
		motions = {
			Handles = {
				busyOnly = true,
				sway = { { axis = X, degrees = 0.9, seconds = 0.6 }, { axis = Z, degrees = 0.6, seconds = 0.9 } },
			},
		},
		particles = { trail("smoke", { rgb(214, 180, 136) }, 0.7, 0) },
	},
	esteira2 = {
		motions = {
			PegasusLeft = sway(X, 7, 1.8),
			PegasusRight = sway(X, 7, 1.8, 0.5),
			Needle1 = sway(Z, 40, 2.2),
			Needle2 = sway(Z, 55, 3.1, 0.3),
			Needle3 = sway(Z, 40, 2.7, 0.6),
		},
		particles = {
			trail("sparkle", { rgb(255, 214, 90) }, 0.5, 0.8),
			{
				center = Vector3.new(0, 8, 3.2),
				area = Vector3.new(6, 9, 1.6),
				look = "sparkle",
				colors = { rgb(255, 236, 150) },
				size = 0.9,
				rate = 4,
				busyRate = 9,
				speed = 0.2,
				direction = Enum.NormalId.Top,
				lifetime = 0.9,
				lightEmission = 1,
			},
		},
	},
	esteira3 = {
		motions = addStars({
			Glow = { glow = { low = 0.6, high = 1.3, seconds = CYCLE } },
			Bolt = { flash = { seconds = 3 } },
			PegasusLeft = sway(X, 7, 1.8),
			PegasusRight = sway(X, 7, 1.8, 0.5),
		}),
		particles = { trail("sparkle", { rgb(190, 235, 255), rgb(255, 200, 240) }, 0.6, 1) },
	},
	esteira4 = {
		motions = lava,
		particles = {
			trail("sparkle", { rgb(255, 150, 40), rgb(255, 80, 20) }, 0.6, 1),
			-- As duas chaminés; no .blend, a fumaça eram bolinhas que cresciam.
			{
				center = Vector3.new(3.55, 3, 4.75),
				area = Vector3.new(0.2, 0.2, 0.2),
				look = "smoke",
				colors = { rgb(88, 82, 88) },
				size = 1,
				rate = 5,
				busyRate = 11,
				speed = 1.4,
				direction = Enum.NormalId.Top,
				lifetime = 1.8,
				lightEmission = 0,
			},
			{
				center = Vector3.new(-3.55, 3, 4.75),
				area = Vector3.new(0.2, 0.2, 0.2),
				look = "smoke",
				colors = { rgb(88, 82, 88) },
				size = 1,
				rate = 5,
				busyRate = 11,
				speed = 1.4,
				direction = Enum.NormalId.Top,
				lifetime = 1.8,
				lightEmission = 0,
			},
		},
	},
	esteira5 = {
		motions = addStars({
			Rainbow = { glow = { low = 0.1, high = 0.6, seconds = CYCLE } }, -- da artista
			Unicorn = sway(Z, 3.5, 2.4),
			WingLeft = { parent = "Unicorn", sway = { { axis = X, degrees = 15, seconds = 1.2 } } },
			WingRight = { parent = "Unicorn", sway = { { axis = X, degrees = -15, seconds = 1.2 } } },
			FoalLeft = sway(Z, 5, 1.6),
			FoalRight = sway(Z, -5, 1.6, 0.4),
		}),
		particles = {
			trail("sparkle", { rgb(255, 130, 190), rgb(255, 226, 110), rgb(120, 225, 255), rgb(190, 140, 255) }, 0.6, 0.8),
		},
	},
	esteira6 = {
		motions = addStars({
			Glow = { glow = { low = 0.7, high = 1.4, seconds = CYCLE } }, -- da artista
			Orb = { glow = { low = 0.3, high = 1.2, seconds = CYCLE } }, -- da artista
			Head = { sway = { { axis = Y, degrees = 9, seconds = 5 }, { axis = X, degrees = 4, seconds = 3.4 } } },
			Mist = { lift = { studs = 0.12, seconds = 4 } },
			-- O giro é da artista.
			Energy1 = { spin = { axis = Y, turnSeconds = CYCLE }, lift = { studs = 0.3, seconds = 3 } },
			Energy2 = { spin = { axis = Y, turnSeconds = -CYCLE }, lift = { studs = 0.3, seconds = 3, phase = 0.5 } },
			Energy3 = { spin = { axis = Y, turnSeconds = -CYCLE }, lift = { studs = 0.3, seconds = 3, phase = 0.25 } },
			Energy4 = { spin = { axis = Y, turnSeconds = CYCLE }, lift = { studs = 0.3, seconds = 3, phase = 0.75 } },
		}),
		particles = { trail("sparkle", { rgb(110, 255, 180), rgb(255, 220, 110) }, 0.6, 1) },
	},
	esteira7 = {
		motions = galaxy,
		particles = { trail("sparkle", { rgb(180, 130, 255), rgb(120, 200, 255) }, 0.7, 1) },
	},
}

local TreadmillMotionConfig = {
	busySpeed = 2, -- quantas vezes mais rápido com alguém correndo
	busyFadeSeconds = 0.6, -- para acelerar e desacelerar
	maxDistance = 170, -- da câmera; mais longe que isso, a esteira fica parada
	treadmills = treadmills,
}

-- O movimento de uma peça pelo nome dela no modelo.
function TreadmillMotionConfig.find(treadmill: string, piece: string): Motion?
	local entry = treadmills[treadmill]
	if not entry then
		return nil
	end
	local name = string.gsub(piece, "_%d+$", "")
	return entry.motions[name] or entry.motions[(string.gsub(name, "^Glow", ""))]
end

return table.freeze(TreadmillMotionConfig)
