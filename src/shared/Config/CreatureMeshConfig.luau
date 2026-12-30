--!strict
-- Criaturas e guardiões com modelo 3D da artista. As outras usam os blocos de ModelShapes.
-- Cada uma precisa também do módulo de movimento em Shared/Animations, com o mesmo id.
local ModifierLookConfig = require(script.Parent.ModifierLookConfig)

export type CreatureMesh = {
	assetId: number, -- modelo enviado ao Roblox
	scale: number, -- studs por unidade do Blender
	slotScale: number?, -- vezes maior só no slot do templo (6 x 6 studs); não muda quem segue nem a mão
	attackEffect: "HoofStomp"
		| "MagicOrb"
		| "VenomBite"
		| "ClawSlash"
		| "TalonStrike"
		| "SkyCharge"
		| "HornMagic"
		| "DarkOrb"
		| "RootSlam"
		| "HornGore"
		| "ChimeraSlash"
		| "AntlerCharge"
		| "EarthStomp"
		| "TalonRake"
		| "HoundClaws"
		| "TripleBite"
		| "CompanionBite", -- módulo em client/World/AttackEffects
	attackGap: number?, -- studs a mais entre ela e o que ataca, para o golpe não sair dentro do caixote
	flyHeight: number?, -- studs acima do chão ao seguir o jogador, sem contar a altura que já vem na animação
	transparency: { [string]: number }?, -- por peça
	particles: { ModifierLookConfig.Particles }?, -- saem do corpo o tempo todo, além das do modificador
}

return {
	fada = {
		assetId = 133535091303237,
		scale = 2.8, -- [TESTAR] uns 4 studs de altura, como as outras criaturas
		attackEffect = "MagicOrb",
		transparency = { WingLeft = 0.1, WingRight = 0.1 },
	},
	centauro = {
		assetId = 121865049482454,
		scale = 0.7, -- [TESTAR] uns 5 studs de altura
		slotScale = 1.35, -- [TESTAR] 6,7 studs na base: um pouco maior que o jogador
		attackGap = 0.8, -- [TESTAR]
		attackEffect = "HoofStomp",
	},
	basilisco = {
		assetId = 84560655834896,
		scale = 0.95, -- [TESTAR] uns 5 studs de altura
		attackGap = 3, -- [TESTAR]
		attackEffect = "VenomBite",
	},
	manticora = {
		assetId = 125613687616207,
		scale = 0.85, -- [TESTAR] uns 4 studs de altura e 7 de comprimento, com a cauda
		attackGap = 2.4, -- [TESTAR]
		attackEffect = "ClawSlash",
	},
	grifo = {
		assetId = 138944653562410,
		scale = 2.2, -- [TESTAR] uns 5 studs de altura e 7 de asa a asa
		attackGap = 2.4, -- [TESTAR]
		flyHeight = 1, -- [TESTAR] a animação já o levanta 1,2: baixo o bastante para as garras acertarem o caixote
		attackEffect = "TalonStrike",
	},
	pegaso = {
		assetId = 123304325805739,
		scale = 2.1, -- [TESTAR] uns 5 studs de altura
		attackGap = 1.5, -- [TESTAR]
		flyHeight = 1, -- [TESTAR] a animação já o levanta 1,4
		attackEffect = "SkyCharge",
	},
	unicornio = {
		assetId = 136306865233767,
		scale = 2.1, -- [TESTAR] uns 5 studs de altura
		attackGap = 0.8, -- [TESTAR]
		attackEffect = "HornMagic",
	},
	fada_das_trevas = {
		assetId = 121051171175156,
		scale = 2.8, -- [TESTAR] uns 4 studs de altura, como a Fada
		attackEffect = "DarkOrb",
		transparency = { WingLeft = 0.1, WingRight = 0.1 },
		particles = { -- [TESTAR]
			{
				texture = "smoke",
				colors = { Color3.fromRGB(20, 12, 30), Color3.fromRGB(70, 25, 130) },
				rate = 9,
				seconds = 2,
				speed = 0.7,
				size = 2,
				transparency = 0.1,
				glow = 0,
			},
		},
	},
	satiro = {
		assetId = 74066354225573,
		scale = 1.1, -- [TESTAR] uns 4,7 studs de altura
		attackGap = 0.9, -- [TESTAR] o anel do pisão se abre antes dos degraus do caixote
		attackEffect = "EarthStomp",
	},
	quimera = {
		assetId = 105865345463654,
		scale = 0.9, -- [TESTAR] uns 4,5 studs de altura
		attackGap = 0.9, -- [TESTAR]
		attackEffect = "ChimeraSlash",
	},
	harpia = {
		assetId = 100502233637172,
		scale = 2.9, -- [TESTAR] uns 4 studs de altura, como a Fada
		attackGap = 0.4, -- [TESTAR]
		flyHeight = 1, -- [TESTAR] a animação já a levanta: baixo o bastante para os pés acertarem o caixote
		attackEffect = "TalonRake",
		particles = { -- [TESTAR] a aura e as faíscas das asas do arquivo da artista
			{
				texture = "smoke",
				colors = { Color3.fromRGB(170, 70, 255), Color3.fromRGB(80, 20, 190) },
				rate = 14,
				seconds = 1.1,
				speed = 1.8,
				size = 2.4,
				transparency = 0.1,
				glow = 0.8,
			},
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(200, 130, 255), Color3.fromRGB(150, 60, 255) },
				rate = 7,
				seconds = 0.8,
				speed = 0.3,
				size = 0.8,
				transparency = 0,
				glow = 1,
			},
		},
	},
	cerbero = {
		assetId = 110086780934416,
		scale = 1, -- [TESTAR] uns 5 studs de altura e 6 de comprimento, com a cauda
		attackGap = 1.6, -- [TESTAR]
		attackEffect = "HoundClaws",
	},
	-- Anda voando baixo, pela própria animação, e pousa ao parar e ao atacar: por isso não tem `flies`.
	hidra = {
		assetId = 127380374075494,
		scale = 0.75, -- [TESTAR] uns 5,5 studs de altura e 7 de comprimento, com a cauda
		attackGap = 2.8, -- [TESTAR]
		attackEffect = "TripleBite",
	},
	medusa = {
		assetId = 70370597090171,
		scale = 0.85, -- [TESTAR] uns 5,5 studs de altura
		attackGap = 0.8, -- [TESTAR]
		attackEffect = "CompanionBite",
	},
	cervo_celestial = {
		assetId = 120979958337099,
		scale = 2.1, -- [TESTAR] uns 6 studs de altura, com a galhada
		attackGap = 1.4, -- [TESTAR]
		attackEffect = "AntlerCharge",
	},
	-- Guardião da região 1 (GuardianConfig.models).
	ent_ancestral = {
		assetId = 122489434848513,
		scale = 4.3, -- 15 studs de altura de pé, como GuardianConfig.height
		attackEffect = "RootSlam",
	},
	minotauro = {
		assetId = 105972336876193,
		scale = 5.05, -- 15 studs de altura de pé, como GuardianConfig.height
		attackEffect = "HornGore",
	},
} :: { [string]: CreatureMesh }
