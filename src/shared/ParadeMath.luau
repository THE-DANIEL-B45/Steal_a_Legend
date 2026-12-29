--!strict
-- O círculo de yokais do Oni, igual no servidor (acertos) e no cliente (desenho).
-- Só números, sem serviços do Roblox, para rodar nos testes. Ângulo 0 = direção da saída (+Z).
local GuardianConfig = require("./Config/GuardianConfig")
local PlayerConfig = require("./Config/PlayerConfig")
local WorldConfig = require("./Config/WorldConfig")

local config = GuardianConfig.parade.ring

export type Ring = {
	locksAt: number, -- Workspace:GetServerTimeNow(); até aqui o círculo corre junto com o jogador
	radius: number,
	gap: number, -- ângulo do meio da abertura em `locksAt`
	side: number, -- 1 ou -1: para onde a abertura desliza
	drift: number, -- studs/s para a saída, depois de travar
}

local ParadeMath = {}

ParadeMath.halfGap = math.rad(config.gapDegrees) / 2

function ParadeMath.ringRadius(walkSpeed: number): number
	return math.clamp(walkSpeed * config.radiusSeconds, PlayerConfig.baseWalkSpeed, config.maxRadius)
end

-- `roll` em [0, 1).
function ParadeMath.newRing(startsAt: number, walkSpeed: number, side: number, roll: number): Ring
	local degrees = config.minGapDegrees + (config.maxGapDegrees - config.minGapDegrees) * roll
	return {
		locksAt = startsAt + config.warningSeconds,
		radius = ParadeMath.ringRadius(walkSpeed),
		gap = math.rad(degrees) * side,
		side = side,
		drift = walkSpeed * config.driftScale,
	}
end

-- A abertura, do lado `side` de quem está em `x`, cabe inteira no corredor?
function ParadeMath.fits(x: number, radius: number, side: number): boolean
	return x * side + radius + config.sideRoom <= WorldConfig.corridorWidth / 2
end

-- O mesmo círculo com a abertura do outro lado, quando ela sairia pela parede. nil = não precisa.
-- Troca só antes de travar, e sobra `turnSeconds` para o jogador ver.
function ParadeMath.turn(ring: Ring, now: number, x: number): Ring?
	if now >= ring.locksAt or ParadeMath.fits(x, ring.radius, ring.side) or not ParadeMath.fits(x, ring.radius, -ring.side) then
		return nil
	end
	return {
		locksAt = math.max(ring.locksAt, now + config.turnSeconds),
		radius = ring.radius,
		gap = -ring.gap,
		side = -ring.side,
		drift = ring.drift,
	}
end

function ParadeMath.closesAt(ring: Ring): number
	return ring.locksAt + config.closeSeconds
end

function ParadeMath.radiusAt(ring: Ring, now: number): number
	local progress = math.clamp((now - ring.locksAt) / config.closeSeconds, 0, 1)
	return ring.radius + (config.endRadius - ring.radius) * progress
end

function ParadeMath.gapAt(ring: Ring, now: number): number
	return ring.gap + math.rad(config.spinDegrees) * ring.side * (now - ring.locksAt)
end

-- Quanto o centro já avançou para a saída desde que o círculo travou.
function ParadeMath.driftAt(ring: Ring, now: number): number
	return ring.drift * math.clamp(now - ring.locksAt, 0, config.closeSeconds)
end

-- Onde o jogador está em relação ao círculo travado. `x` e `z` contam a partir do centro na hora em que travou.
function ParadeMath.check(ring: Ring, now: number, x: number, z: number): "inside" | "escaped" | "hit"
	z -= ParadeMath.driftAt(ring, now)
	local distance = math.sqrt(x * x + z * z)
	local radius = ParadeMath.radiusAt(ring, now)
	if distance < radius then
		return if now >= ParadeMath.closesAt(ring) then "hit" else "inside"
	end
	local difference = (math.atan2(x, z) - ParadeMath.gapAt(ring, now) + math.pi) % (2 * math.pi) - math.pi
	return if math.abs(difference) <= ParadeMath.halfGap then "escaped" else "hit"
end

return ParadeMath
