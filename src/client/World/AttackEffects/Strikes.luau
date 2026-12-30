--!strict
-- Os golpes das criaturas das regiões 4 e 7: um anel com lascas no ponto do impacto (SkyCharge), gotas ou um sopro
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
}
