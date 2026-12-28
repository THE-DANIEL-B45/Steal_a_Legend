--!strict
-- Curva suave que passa por vários pontos, percorrida em studs (velocidade constante).
local SAMPLES = 12 -- por trecho

export type Path = {
	length: number,
	closed: boolean,
	at: (distance: number) -> CFrame, -- virado para a frente do caminho
}

local Path = {}

local function curve(a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: number): Vector3
	return 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t)
end

function Path.new(points: { Vector3 }, closed: boolean): Path
	local count = #points
	local spots: { Vector3 } = {}
	local travelled: { number } = {}
	local function get(index: number): Vector3
		return if closed then points[(index - 1) % count + 1] else points[math.clamp(index, 1, count)]
	end
	local length = 0
	for index = 1, if closed then count else count - 1 do
		for step = 0, SAMPLES - 1 do
			table.insert(spots, curve(get(index - 1), get(index), get(index + 1), get(index + 2), step / SAMPLES))
		end
	end
	table.insert(spots, if closed then points[1] else points[count])
	for index, spot in spots do
		length += if index > 1 then (spot - spots[index - 1]).Magnitude else 0
		travelled[index] = length
	end

	local function position(distance: number): Vector3
		local low, high = 1, #spots
		while high - low > 1 do
			local middle = (low + high) // 2
			if travelled[middle] <= distance then
				low = middle
			else
				high = middle
			end
		end
		local span = travelled[high] - travelled[low]
		return spots[low]:Lerp(spots[high], if span > 0 then (distance - travelled[low]) / span else 0)
	end

	return {
		length = length,
		closed = closed,
		at = function(distance: number): CFrame
			local here = if closed then distance % length else math.clamp(distance, 0, length)
			local ahead = if closed then (here + 1) % length else math.min(here + 1, length)
			local from, to = position(here), position(ahead)
			if (to - from).Magnitude < 0.01 then
				from, to = position(math.max(here - 1, 0)), from
				return CFrame.lookAlong(to, if (to - from).Magnitude > 0.01 then to - from else -Vector3.zAxis)
			end
			return CFrame.lookAt(from, to)
		end,
	}
end

return Path
