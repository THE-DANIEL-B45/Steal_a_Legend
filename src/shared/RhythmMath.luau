--!strict
-- Regras do jogo de ritmo da esteira, iguais no servidor e no cliente. Sem serviços do Roblox, para rodar nos testes.
local RhythmConfig = require("./Config/RhythmConfig")

export type Hit = "perfect" | "good" | "miss"

local RhythmMath = {}

local function between(range: { slow: number, fast: number }, meter: number): number
	return range.slow + (range.fast - range.slow) * math.clamp(meter, 0, 1)
end

function RhythmMath.interval(meter: number): number
	return between(RhythmConfig.interval, meter)
end

function RhythmMath.fallSeconds(meter: number): number
	return between(RhythmConfig.fallSeconds, meter)
end

-- `offset`: segundos entre o toque e o momento certo. nil = fora do tempo.
function RhythmMath.judge(offset: number): Hit?
	local distance = math.abs(offset)
	if distance <= RhythmConfig.perfectSeconds then
		return "perfect"
	end
	return if distance <= RhythmConfig.goodSeconds then "good" else nil
end

-- A barra depois de um toque.
function RhythmMath.apply(meter: number, hit: Hit): number
	if hit == "miss" then
		return math.max(0, meter - RhythmConfig.missLoss)
	end
	local gain = RhythmMath.interval(meter) / RhythmConfig.secondsToFull
	return math.min(1, meter + gain * (if hit == "good" then RhythmConfig.goodShare else 1))
end

-- 0 = nenhum nível ainda.
function RhythmMath.level(meter: number): number
	local found = 0
	for index, level in RhythmConfig.levels do
		if meter >= level.from then
			found = index
		end
	end
	return found
end

function RhythmMath.multiplier(meter: number): number
	local level = RhythmConfig.levels[RhythmMath.level(meter)]
	return if level then level.multiplier else 1
end

return RhythmMath
