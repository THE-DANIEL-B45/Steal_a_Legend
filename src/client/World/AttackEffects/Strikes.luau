--!strict
-- Os golpes das criaturas das regiões 3 a 7, das exclusivas e dos guardiões delas: um anel com lascas no ponto do impacto (SkyCharge), gotas ou um sopro
-- que saem da boca (VenomBite), ou os dois. Tempo e lugar são os dos efeitos do arquivo da artista (as linhas FX
-- de tools/exportar_criatura.py); as cores e os tamanhos são [TESTAR]. Um nome por criatura, em `attackEffect`.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local SkyCharge = require(script.Parent:WaitForChild("SkyCharge"))
local VenomBite = require(script.Parent:WaitForChild("VenomBite"))

type Effect = { ring: SkyCharge.Effect?, drops: VenomBite.Effect? }

local rgb = Color3.fromRGB

local function strike(ring: SkyCharge.Look?, drops: VenomBite.Look?)
	return {
		create = function(): Effect
			return {
				ring = if ring then SkyCharge.create(ring) else nil,
				drops = if drops then VenomBite.create(drops) else nil,
			}
		end,
		update = function(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number)
			if effect.ring then
				SkyCharge.update(effect.ring, rig, model, time, ring)
			end
			if effect.drops then
				VenomBite.update(effect.drops, rig, model, time, drops)
			end
		end,
		destroy = function(effect: Effect)
			if effect.ring then
				SkyCharge.destroy(effect.ring)
			end
			if effect.drops then
				VenomBite.destroy(effect.drops)
			end
		end,
	}
end

-- `size`: raio do anel aberto. Lugares na unidade do Blender.
local function ring(at: number, where: Vector3, size: number, color: Color3, chips: Color3, flat: boolean?): SkyCharge.Look
	return {
		ringColor = color,
		ringAt = where,
		ringTo = size,
		flat = flat,
		feathers = { at = at, color = chips, from = where + Vector3.new(0, 0, 0.4) },
	}
end

return {
	-- Coice com os dois cascos: água.
	HoofSplash = strike(ring(0.3, Vector3.new(0, 2.95, -5.5), 1.4, rgb(70, 175, 245), rgb(150, 220, 255))),
	-- Giro com a cauda.
	MermaidSpin = strike(ring(0.32, Vector3.new(0, 2.4, -3.4), 1.6, rgb(45, 190, 165), rgb(165, 240, 220))),
	-- Mordida com a energia das runas.
	RuneBite = strike(ring(0.3, Vector3.new(0, 1.5, -5), 1.4, rgb(30, 195, 245), rgb(120, 235, 255)), {
		at = 0.3,
		seconds = 0.4,
		jaw = "JawLower",
		colors = { rgb(30, 195, 245), rgb(120, 235, 255) },
		size = 0.45,
	}),
	-- Estocada do tridente.
	TridentThrust = strike(ring(0.33, Vector3.new(0.84, 3.2, -5.3), 1.35, rgb(45, 120, 240), rgb(255, 200, 70))),
	-- Chicotada da cauda.
	AbyssWhip = strike(ring(0.38, Vector3.new(0, 2.2, -8.4), 1.5, rgb(125, 70, 235), rgb(70, 190, 255))),
	-- Bote com uma mordida.
	LeviathanBite = strike(ring(0.37, Vector3.new(0, 2.6, -5.9), 1.6, rgb(35, 135, 180), rgb(255, 190, 60)), {
		at = 0.37,
		seconds = 0.4,
		jaw = "JawLower",
		colors = { rgb(60, 160, 215), rgb(165, 220, 245) },
		size = 0.5,
	}),
	-- A cauda bate no chão: terra.
	PotSlam = strike(ring(0.48, Vector3.new(0, 0.3, -3.4), 2.3, rgb(190, 160, 115), rgb(105, 65, 35), true)),
	-- Tapa com a vitória-régia: água.
	LeafSlap = strike(ring(0.33, Vector3.new(0, 1.8, -4.5), 1.4, rgb(90, 205, 235), rgb(175, 240, 250), true)),
	-- Soco de caratê.
	KaratePunch = strike(ring(0.3, Vector3.new(0.14, 2.6, -2.9), 0.9, rgb(255, 235, 200), rgb(130, 85, 50))),
	-- Sopro de neve.
	FrostBreath = strike(nil, {
		at = 0.12,
		seconds = 0.4,
		jaw = "MouthOpen",
		colors = { rgb(225, 245, 255), rgb(130, 215, 250) },
		size = 0.75,
		breath = 9,
	}),
	-- Sopro de fogo.
	FireBreath = strike(nil, {
		at = 0.05,
		seconds = 0.25,
		jaw = "Jaw",
		colors = { rgb(255, 120, 25), rgb(255, 195, 45) },
		size = 0.75,
		breath = 11,
	}),
	-- Chicotada do dragão oriental.
	DragonWhip = strike(ring(0.43, Vector3.new(-0.5, 1.6, -5.2), 1.7, rgb(35, 190, 175), rgb(255, 130, 40))),
	-- Soco duplo do Elemental de Lava.
	LavaPunch = strike(ring(0.42, Vector3.new(0, 3.6, -6.2), 1.9, rgb(255, 110, 25), rgb(110, 45, 30))),
	-- Mergulho do Inseto das Fornalhas: brasas.
	EmberDive = strike(ring(0.38, Vector3.new(0, 3.2, -5.6), 1.5, rgb(255, 110, 25), rgb(255, 200, 60)), {
		at = 0.38,
		seconds = 0.4,
		jaw = "Head",
		colors = { rgb(255, 110, 25), rgb(255, 200, 60) },
		size = 0.4,
	}),
	-- Chifrada do Touro de Bronze.
	BronzeGore = strike(ring(0.37, Vector3.new(0, 3, -6.6), 2, rgb(215, 130, 60), rgb(255, 110, 25))),
	-- Sopro do Dragão de Fogo.
	DragonFire = strike(nil, {
		at = 0.33,
		seconds = 0.4,
		jaw = "Jaw",
		colors = { rgb(255, 110, 25), rgb(255, 200, 60) },
		size = 0.95,
		breath = 14,
	}),
	-- Explosão de fogo da Fênix.
	PhoenixBurst = strike(ring(0.27, Vector3.new(-0.18, 3.87, -5.1), 2, rgb(255, 110, 25), rgb(255, 200, 60)), {
		at = 0.3,
		seconds = 0.35,
		jaw = "BeakLower",
		colors = { rgb(255, 110, 25), rgb(255, 200, 60) },
		size = 0.5,
	}),
	-- Faíscas da palma do Ifrit.
	PalmSparks = strike(nil, {
		at = 0.15,
		seconds = 0.4,
		jaw = "HandR",
		colors = { rgb(255, 110, 25), rgb(255, 200, 60) },
		size = 0.4,
		breath = 9,
	}),
	-- Golpe do Gigante de Gelo.
	IceSpear = strike(ring(0.3, Vector3.new(1.06, 3.94, -6.36), 1.8, rgb(120, 215, 255), rgb(230, 248, 255))),
	-- Mordida do Fenrir.
	WolfBite = strike(ring(0.4, Vector3.new(0, 7, -9.6), 2.4, rgb(80, 190, 255), rgb(230, 248, 255)), {
		at = 0.4,
		seconds = 0.4,
		jaw = "Jaw",
		colors = { rgb(80, 190, 255), rgb(230, 248, 255) },
		size = 0.6,
	}),
	-- Os cascos do Sleipnir batem no chão.
	RuneHooves = strike(ring(0.42, Vector3.new(0, 0.2, -3.4), 1.9, rgb(255, 190, 50), rgb(90, 220, 255), true)),
	-- Machadada da Valquíria.
	AxeSweep = strike(ring(0.27, Vector3.new(-1.2, 1.6, -3.4), 1.5, rgb(255, 190, 50), rgb(255, 240, 190))),
	-- Sopro do Dragão de Gelo.
	WyrmFrost = strike(nil, {
		at = 0.1,
		seconds = 0.4,
		jaw = "JawLower",
		colors = { rgb(230, 248, 255), rgb(120, 215, 255) },
		size = 0.8,
		breath = 12,
	}),
	-- Garras do Corvo Mágico.
	RavenClaws = strike(ring(0.37, Vector3.new(0, 3.79, -3.3), 1.5, rgb(150, 70, 255), rgb(90, 220, 255))),
	-- Patada do Gato Sagrado.
	CatPaw = strike(ring(0.35, Vector3.new(-0.2, 1.8, -4), 1.1, rgb(255, 190, 50), rgb(60, 200, 210))),
	-- Chifrada do Escaravelho Gigante.
	ScarabHorn = strike(ring(0.33, Vector3.new(-0.02, 4.08, -5.5), 1.9, rgb(255, 190, 50), rgb(40, 170, 190))),
	-- Magia do Ammit.
	AmmitMagic = strike(ring(0.3, Vector3.new(0.09, 2.84, -2.9), 1.8, rgb(70, 225, 160), rgb(255, 190, 50))),
	-- Rajada do Djinn, uma mão depois da outra.
	DjinnBlast = strike(ring(0.23, Vector3.new(0.88, 5.48, -2.7), 1.2, rgb(90, 170, 255), rgb(255, 190, 50)), {
		at = 0.43,
		seconds = 0.35,
		jaw = "HandLeft01",
		colors = { rgb(90, 170, 255), rgb(190, 225, 255) },
		size = 0.45,
		breath = 10,
	}),
	-- Estalo de dedos do Anúbis.
	AnubisSnap = strike(ring(0.22, Vector3.new(0.95, 2.98, -1.4), 1.7, rgb(255, 190, 50), rgb(80, 110, 255))),
	-- Bote da Serpente Apep.
	ApepBite = strike(ring(0.37, Vector3.new(0, 3.8, -7), 1.7, rgb(160, 60, 235), rgb(255, 190, 50)), {
		at = 0.37,
		seconds = 0.4,
		jaw = "Jaw",
		colors = { rgb(160, 60, 235), rgb(215, 140, 255) },
		size = 0.5,
	}),
	-- Rugido do Baihu: um sopro de estrelas.
	StarRoar = strike(ring(0.17, Vector3.new(0, 2.9, -3.4), 1.6, rgb(120, 90, 255), rgb(150, 235, 255)), {
		at = 0.15,
		seconds = 0.4,
		jaw = "JawLower",
		colors = { rgb(255, 255, 255), rgb(150, 120, 255), rgb(110, 225, 255) },
		size = 0.4,
		breath = 11,
	}),
	-- Raios das garras do Thunderbird.
	TalonBolts = strike(ring(0.35, Vector3.new(0, 2.5, -3.3), 2, rgb(60, 160, 255), rgb(230, 248, 255)), {
		at = 0.35,
		seconds = 0.4,
		jaw = "FootL",
		colors = { rgb(60, 160, 255), rgb(230, 248, 255) },
		size = 0.4,
		breath = 14,
	}),
	-- Guardiões (GuardianView). Porrete do Ciclope: brasas.
	ClubSlam = strike(ring(0.38, Vector3.new(-0.6, 2.2, -4.2), 1.7, rgb(255, 120, 35), rgb(255, 190, 80))),
	-- Os dois tentáculos do Kraken no chão: água.
	KrakenSlam = strike(ring(0.42, Vector3.new(0, 0.15, -3.5), 2.2, rgb(70, 175, 245), rgb(170, 225, 255), true)),
	-- Mordida de gelo de Jörmungandr.
	SerpentBite = strike(ring(0.36, Vector3.new(0, 2.4, -8.2), 2.4, rgb(110, 215, 245), rgb(225, 248, 255)), {
		at = 0.36,
		seconds = 0.4,
		jaw = "Jaw",
		colors = { rgb(110, 215, 245), rgb(225, 248, 255) },
		size = 0.4,
	}),
	-- Pata da Esfinge: areia e ouro.
	SphinxPaw = strike(ring(0.37, Vector3.new(0, 1.2, -2.8), 1.5, rgb(245, 195, 60), rgb(240, 215, 150))),
	-- Kanabo do Oni no chão.
	KanaboSlam = strike(ring(0.37, Vector3.new(1.2, 0.2, -6.8), 3.2, rgb(235, 45, 45), rgb(255, 150, 60), true)),
}
