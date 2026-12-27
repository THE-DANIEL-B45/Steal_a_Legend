--!strict
-- Voo dos morcegos do Eclipse, igual no servidor (acertos) e no cliente (desenho).
-- Um trecho é uma linha reta. `startsAt` em workspace:GetServerTimeNow().
export type Leg = { from: Vector3, to: Vector3, startsAt: number, speed: number }
export type Bat = { id: number, leg: Leg }

local BatMath = {}

function BatMath.position(leg: Leg, now: number): Vector3
	local distance = (leg.to - leg.from).Magnitude
	if distance < 0.01 then
		return leg.to
	end
	return leg.from:Lerp(leg.to, math.clamp((now - leg.startsAt) * leg.speed / distance, 0, 1))
end

return BatMath
