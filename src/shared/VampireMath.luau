--!strict
-- Vampiros do Eclipse e postes de óleo, iguais no servidor (regras) e no cliente (desenho).
-- Um trecho é uma linha reta no chão. `startsAt` em workspace:GetServerTimeNow().
local EventConfig = require(script.Parent.Config.EventConfig)

export type Leg = { from: Vector3, to: Vector3, startsAt: number, speed: number }
export type Mood = "walk" | "chase" | "scared" | "hit"
export type Vampire = { id: number, leg: Leg, mood: Mood }

local VampireMath = {}

function VampireMath.position(leg: Leg, now: number): Vector3
	local distance = (leg.to - leg.from).Magnitude
	if distance < 0.01 then
		return leg.to
	end
	return leg.from:Lerp(leg.to, math.clamp((now - leg.startsAt) * leg.speed / distance, 0, 1))
end

function VampireMath.getLamps(): { Vector3 }
	local spots: { Vector3 } = {}
	for _, lamp in EventConfig.eclipse.lamps do
		table.insert(spots, Vector3.new(lamp.x, 0, lamp.z))
	end
	return spots
end

return VampireMath
