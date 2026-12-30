--!strict
-- Criaturas e guardiões com modelo 3D da artista. As outras usam os blocos de ModelShapes.
-- Cada uma precisa também do módulo de movimento em Shared/Animations, com o mesmo id.
local ModifierLookConfig = require(script.Parent.ModifierLookConfig)

export type CreatureMesh = {
	assetId: number, -- modelo enviado ao Roblox
	scale: number, -- studs por unidade do Blender
	slotScale: number?, -- vezes maior só no slot do templo, além de SceneryConfig.slotScale; não muda quem segue nem a mão
	-- nil em quem não golpeia, como o tentáculo
	attackEffect: ("HoofStomp"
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
		| "CompanionBite"
		| "HoofSplash"
		| "MermaidSpin"
		| "RuneBite"
		| "TridentThrust"
		| "AbyssWhip"
		| "LeviathanBite"
		| "PotSlam"
		| "LeafSlap"
		| "KaratePunch"
		| "FrostBreath"
		| "FireBreath"
		| "DragonWhip"
		| "LavaPunch"
		| "EmberDive"
		| "BronzeGore"
		| "DragonFire"
		| "PhoenixBurst"
		| "PalmSparks"
		| "IceSpear"
		| "WolfBite"
		| "RuneHooves"
		| "AxeSweep"
		| "WyrmFrost"
		| "RavenClaws"
		| "CatPaw"
		| "ScarabHorn"
		| "AmmitMagic"
		| "DjinnBlast"
		| "AnubisSnap"
		| "ApepBite"
		| "StarRoar"
		| "TalonBolts"
		| "ClubSlam"
		| "KrakenSlam"
		| "SerpentBite"
		| "SphinxPaw"
		| "KanaboSlam")?, -- módulo em client/World/AttackEffects
	attackGap: number?, -- com a criatura no tamanho 0.6 (FollowerConfig): studs a mais entre ela e o que ataca, para o golpe não sair dentro do caixote
	flyHeight: number?, -- studs acima do chão ao seguir o jogador, sem contar a altura que já vem na animação
	transparency: { [string]: number }?, -- por peça
	aura: "storm"?, -- raios em volta dela (client/World/CreatureAura)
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
	-- Regiões 3 a 7 e exclusivas. Voam, flutuam ou correm pela própria animação: por isso não têm `flies`.
	hipocampo = {
		assetId = 136039448950549,
		scale = 0.75, -- [TESTAR] uns 5 studs de altura e 8 de comprimento, com a cauda
		attackGap = 2.4, -- [TESTAR]
		attackEffect = "HoofSplash",
	},
	sereia = {
		assetId = 88323809407271,
		scale = 0.8, -- [TESTAR] uns 5,5 studs de altura
		attackGap = 0.9, -- [TESTAR]
		attackEffect = "MermaidSpin",
	},
	megalodon = {
		assetId = 123014096758576,
		scale = 0.75, -- [TESTAR] uns 3,5 studs de altura e 7,5 de comprimento
		attackGap = 2, -- [TESTAR]
		attackEffect = "RuneBite",
		particles = { -- [TESTAR]
			{
				texture = "smoke",
				colors = { Color3.fromRGB(60, 210, 255), Color3.fromRGB(20, 90, 200) },
				rate = 9,
				seconds = 1.2,
				speed = 1.5,
				size = 2,
				transparency = 0.4,
				glow = 0.8,
			},
		},
	},
	tritao = {
		assetId = 117991237257333,
		scale = 0.85, -- [TESTAR] uns 5,5 studs de altura
		attackGap = 2.4, -- [TESTAR]
		attackEffect = "TridentThrust",
	},
	dragao_aquatico = {
		assetId = 77278119877680,
		scale = 0.8, -- [TESTAR] uns 5 studs de altura e 6,5 de comprimento
		attackGap = 4.5, -- [TESTAR]
		attackEffect = "AbyssWhip",
	},
	leviata = {
		assetId = 124439131063523,
		scale = 0.8, -- [TESTAR] uns 6 studs de altura e 7,5 de comprimento
		attackGap = 2.9, -- [TESTAR]
		attackEffect = "LeviathanBite",
	},
	tanuki = {
		assetId = 110213495337871,
		scale = 0.85, -- [TESTAR] uns 4 studs de altura
		attackGap = 2, -- [TESTAR]
		attackEffect = "PotSlam",
	},
	kappa = {
		assetId = 127236602514554,
		scale = 1.1, -- [TESTAR] uns 4,3 studs de altura
		attackGap = 3, -- [TESTAR]
		attackEffect = "LeafSlap",
	},
	tengu = {
		assetId = 126886753115268,
		scale = 0.8, -- [TESTAR] uns 4,5 studs de altura
		attackGap = 0.6, -- [TESTAR]
		attackEffect = "KaratePunch",
	},
	yuki_onna = {
		assetId = 132780384593152,
		scale = 0.9, -- [TESTAR] uns 5 studs de altura
		attackGap = 2.2, -- [TESTAR]
		attackEffect = "FrostBreath",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 225, 255) },
				rate = 16,
				seconds = 2,
				speed = 2,
				size = 0.6,
				transparency = 0,
				glow = 0.5,
			},
		},
	},
	kirin = {
		assetId = 101237937794296,
		scale = 0.85, -- [TESTAR] uns 5,5 studs de altura
		attackGap = 1.6, -- [TESTAR]
		attackEffect = "FireBreath",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 205, 80), Color3.fromRGB(255, 90, 20) },
				rate = 18,
				seconds = 1.4,
				speed = 2.6,
				size = 0.7,
				transparency = 0,
				glow = 1,
			},
		},
	},
	dragao_oriental = {
		assetId = 86872080531693,
		scale = 0.9, -- [TESTAR] uns 6 studs de altura
		attackGap = 3, -- [TESTAR]
		attackEffect = "DragonWhip",
		particles = { -- [TESTAR]
			{
				texture = "smoke",
				colors = { Color3.fromRGB(255, 250, 235), Color3.fromRGB(215, 225, 230) },
				rate = 8,
				seconds = 1.8,
				speed = 1,
				size = 2.2,
				transparency = 0.5,
				glow = 0.1,
			},
		},
	},
	cervo_celestial = {
		assetId = 120979958337099,
		scale = 2.1, -- [TESTAR] uns 6 studs de altura, com a galhada
		attackGap = 1.4, -- [TESTAR]
		attackEffect = "AntlerCharge",
	},
	elemental_lava = {
		assetId = 129995775757400,
		scale = 0.75, -- [TESTAR] uns 4,7 studs de altura
		attackGap = 2.2, -- [TESTAR]
		attackEffect = "LavaPunch",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 215, 90), Color3.fromRGB(255, 85, 20) },
				rate = 16,
				seconds = 1.3,
				speed = 2.6,
				size = 0.7,
				transparency = 0,
				glow = 1,
			},
		},
	},
	pyrausta = {
		assetId = 91236506542768,
		scale = 0.85, -- [TESTAR] uns 4 studs de altura
		attackGap = 1.6, -- [TESTAR]
		attackEffect = "EmberDive",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 215, 90), Color3.fromRGB(255, 85, 20) },
				rate = 16,
				seconds = 1.3,
				speed = 2.6,
				size = 0.7,
				transparency = 0,
				glow = 1,
			},
		},
	},
	touro_bronze = {
		assetId = 131041597544177,
		scale = 0.65, -- [TESTAR] uns 4,1 studs de altura
		attackGap = 2.5, -- [TESTAR]
		attackEffect = "BronzeGore",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 215, 90), Color3.fromRGB(255, 85, 20) },
				rate = 16,
				seconds = 1.3,
				speed = 2.6,
				size = 0.7,
				transparency = 0,
				glow = 1,
			},
		},
	},
	dragao_fogo = {
		assetId = 110781542226636,
		scale = 0.75, -- [TESTAR] uns 4,8 studs de altura
		attackGap = 3.2, -- [TESTAR]
		attackEffect = "DragonFire",
	},
	fenix = {
		assetId = 138014342476846,
		scale = 0.65, -- [TESTAR] uns 5 studs de altura
		attackGap = 1.7, -- [TESTAR]
		attackEffect = "PhoenixBurst",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 215, 90), Color3.fromRGB(255, 85, 20) },
				rate = 16,
				seconds = 1.3,
				speed = 2.6,
				size = 0.7,
				transparency = 0,
				glow = 1,
			},
		},
	},
	ifrit = {
		assetId = 102465489632175,
		scale = 0.95, -- [TESTAR] uns 4,9 studs de altura
		attackGap = 1.4, -- [TESTAR]
		attackEffect = "PalmSparks",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 215, 90), Color3.fromRGB(255, 85, 20) },
				rate = 16,
				seconds = 1.3,
				speed = 2.6,
				size = 0.7,
				transparency = 0,
				glow = 1,
			},
		},
	},
	gigante_gelo = {
		assetId = 91982481556629,
		scale = 0.7, -- [TESTAR] uns 5,8 studs de altura
		attackGap = 2.7, -- [TESTAR]
		attackEffect = "IceSpear",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 220, 255) },
				rate = 14,
				seconds = 1.8,
				speed = 1.6,
				size = 0.6,
				transparency = 0,
				glow = 0.6,
			},
		},
	},
	fenrir = {
		assetId = 102322696555230,
		scale = 0.48, -- [TESTAR] uns 5,8 studs de altura
		attackGap = 2, -- [TESTAR]
		attackEffect = "WolfBite",
	},
	sleipnir = {
		assetId = 92451563443937,
		scale = 0.8, -- [TESTAR] uns 5,4 studs de altura
		attackGap = 0.8, -- [TESTAR]
		attackEffect = "RuneHooves",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(140, 235, 255), Color3.fromRGB(120, 90, 255) },
				rate = 14,
				seconds = 1.4,
				speed = 1.8,
				size = 0.7,
				transparency = 0,
				glow = 1,
			},
		},
	},
	valquiria = {
		assetId = 128992534088940,
		scale = 0.85, -- [TESTAR] uns 5,4 studs de altura
		attackGap = 0.4, -- [TESTAR]
		attackEffect = "AxeSweep",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 235, 150), Color3.fromRGB(255, 180, 40) },
				rate = 12,
				seconds = 1.4,
				speed = 1.6,
				size = 0.6,
				transparency = 0,
				glow = 1,
			},
		},
	},
	dragao_gelo = {
		assetId = 85233348425694,
		scale = 0.8, -- [TESTAR] uns 4,7 studs de altura
		attackGap = 3.8, -- [TESTAR]
		attackEffect = "WyrmFrost",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 220, 255) },
				rate = 14,
				seconds = 1.8,
				speed = 1.6,
				size = 0.6,
				transparency = 0,
				glow = 0.6,
			},
		},
	},
	corvo_magico = {
		assetId = 77269350736843,
		scale = 0.85, -- [TESTAR] uns 5,3 studs de altura
		attackGap = 0.9, -- [TESTAR]
		attackEffect = "RavenClaws",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(140, 235, 255), Color3.fromRGB(120, 90, 255) },
				rate = 14,
				seconds = 1.4,
				speed = 1.8,
				size = 0.7,
				transparency = 0,
				glow = 1,
			},
		},
	},
	gato_sagrado = {
		assetId = 111291955279387,
		scale = 0.8, -- [TESTAR] uns 4,6 studs de altura
		attackGap = 1.2, -- [TESTAR]
		attackEffect = "CatPaw",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 235, 150), Color3.fromRGB(255, 180, 40) },
				rate = 12,
				seconds = 1.4,
				speed = 1.6,
				size = 0.6,
				transparency = 0,
				glow = 1,
			},
		},
	},
	escaravelho_gigante = {
		assetId = 90035267632541,
		scale = 0.9, -- [TESTAR] uns 3,9 studs de altura
		attackGap = 3.1, -- [TESTAR]
		attackEffect = "ScarabHorn",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 235, 150), Color3.fromRGB(255, 180, 40) },
				rate = 12,
				seconds = 1.4,
				speed = 1.6,
				size = 0.6,
				transparency = 0,
				glow = 1,
			},
		},
	},
	ammit = {
		assetId = 95609823097384,
		scale = 0.85, -- [TESTAR] uns 4,8 studs de altura
		attackGap = 0.7, -- [TESTAR]
		attackEffect = "AmmitMagic",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 235, 150), Color3.fromRGB(255, 180, 40) },
				rate = 12,
				seconds = 1.4,
				speed = 1.6,
				size = 0.6,
				transparency = 0,
				glow = 1,
			},
		},
	},
	djinn = {
		assetId = 79575114738279,
		scale = 0.75, -- [TESTAR] uns 5,7 studs de altura
		attackGap = 0.6, -- [TESTAR]
		attackEffect = "DjinnBlast",
		particles = { -- [TESTAR]
			{
				texture = "smoke",
				colors = { Color3.fromRGB(90, 200, 255), Color3.fromRGB(60, 70, 220) },
				rate = 8,
				seconds = 1.4,
				speed = 1.4,
				size = 2,
				transparency = 0.45,
				glow = 0.7,
			},
		},
	},
	anubis = {
		assetId = 130619082408644,
		scale = 1.05, -- [TESTAR] uns 4,7 studs de altura
		attackGap = 0.8, -- [TESTAR]
		attackEffect = "AnubisSnap",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 235, 150), Color3.fromRGB(255, 180, 40) },
				rate = 12,
				seconds = 1.4,
				speed = 1.6,
				size = 0.6,
				transparency = 0,
				glow = 1,
			},
		},
	},
	serpente_apep = {
		assetId = 98267179234724,
		scale = 0.85, -- [TESTAR] uns 5,7 studs de altura
		attackGap = 3.4, -- [TESTAR]
		attackEffect = "ApepBite",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 235, 150), Color3.fromRGB(255, 180, 40) },
				rate = 12,
				seconds = 1.4,
				speed = 1.6,
				size = 0.6,
				transparency = 0,
				glow = 1,
			},
		},
	},
	baihu = {
		assetId = 70396590090515,
		scale = 1, -- [TESTAR] uns 5 studs de altura
		attackGap = 2.4, -- [TESTAR]
		attackEffect = "StarRoar",
		particles = { -- [TESTAR] estrelas e fumaça de galáxia
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(110, 220, 255) },
				rate = 18,
				seconds = 1.8,
				speed = 1.6,
				size = 0.7,
				transparency = 0,
				glow = 1,
			},
			{
				texture = "smoke",
				colors = { Color3.fromRGB(70, 110, 255), Color3.fromRGB(170, 70, 255) },
				rate = 8,
				seconds = 1.8,
				speed = 1,
				size = 2.2,
				transparency = 0.55,
				glow = 0.6,
			},
		},
	},
	thunderbird = {
		assetId = 135231113454750,
		scale = 1.05, -- [TESTAR] uns 5,7 studs de altura
		attackGap = 3.4, -- [TESTAR]
		attackEffect = "TalonBolts",
		aura = "storm",
		particles = { -- [TESTAR]
			{
				texture = "sparkle",
				colors = { Color3.fromRGB(225, 245, 255), Color3.fromRGB(40, 140, 255) },
				rate = 18,
				seconds = 1.2,
				speed = 2.4,
				size = 0.7,
				transparency = 0,
				glow = 1,
			},
		},
	},
	-- Guardião da região 1 (GuardianConfig.models).
	ent_ancestral = {
		assetId = 122489434848513,
		scale = 5.73, -- 20 studs de altura de pé
		attackEffect = "RootSlam",
	},
	minotauro = {
		assetId = 105972336876193,
		scale = 6.73, -- 20 studs de altura de pé
		attackEffect = "HornGore",
	},
	ciclope = {
		assetId = 136802293907646,
		scale = 4.89, -- 23 studs de altura de pé
		attackEffect = "ClubSlam",
	},
	kraken = {
		assetId = 90668156225929,
		scale = 7, -- 28 studs de altura e uns 40 de um tentáculo ao outro
		attackEffect = "KrakenSlam",
	},
	jormungandr = {
		assetId = 131643132224681,
		scale = 4.52, -- 30 studs de altura acordado, 15 enrolado
		attackEffect = "SerpentBite",
	},
	esfinge = {
		assetId = 95547746877917,
		scale = 6.4, -- 30 studs de altura de pé
		attackEffect = "SphinxPaw",
	},
	oni = {
		assetId = 134318384425950,
		scale = 3.7, -- 30 studs de altura de pé, sem contar o porrete
		attackEffect = "KanaboSlam",
	},
	-- O que brota do chão no ataque do Kraken (GuardianConfig.tentacles e client/World/TentacleView).
	tentaculo = {
		assetId = 99521806386738,
		scale = 2.6, -- a base tem a largura em que ele prende
	},
} :: { [string]: CreatureMesh }
