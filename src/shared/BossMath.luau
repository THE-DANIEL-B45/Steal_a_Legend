--!strict
-- Geometria da arena do chefe, igual no servidor (acertos) e no cliente (desenho).
-- Sem serviços do Roblox, para rodar em tests/run.luau.
--
-- Posições (x, z) a partir do centro. Ângulo 0 aponta para -Z e cresce em sentido anti-horário
-- visto de cima, como CFrame.Angles(0, ângulo, 0).
local BossMath = {}

local TAU = 2 * math.pi

export type Point = { x: number, z: number }
export type Triangle = { a: Point, b: Point } -- o terceiro vértice é o centro
type Shadow = { angle: number, half: number, front: number }

function BossMath.angleOf(x: number, z: number): number
	return math.atan2(-x, -z)
end

function BossMath.pointAt(angle: number, distance: number): Point
	return { x = -math.sin(angle) * distance, z = -math.cos(angle) * distance }
end

-- Do centro à parede da arena quadrada.
function BossMath.wallDistance(angle: number, half: number): number
	return half / math.max(math.abs(math.sin(angle)), math.abs(math.cos(angle)))
end

-- Diferença entre ângulos, em [-pi, pi).
function BossMath.difference(a: number, b: number): number
	return (a - b + math.pi) % TAU - math.pi
end

-- A cauda foi de `from` até `to` (to >= from): passou por `angle`?
function BossMath.sweptOver(from: number, to: number, angle: number): boolean
	return (angle - from) % TAU <= to - from
end

local function distance(a: Point, b: Point): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- Maior distância que alguém na arena teria de andar até a rocha mais próxima. Ignora os cantos:
-- contar com eles obrigaria uma rocha perto de cada um, sempre no mesmo desenho.
function BossMath.farthestFromRocks(rocks: { Point }, half: number): number
	local farthest = 0
	for x = -half, half, half / 7 do
		for z = -half, half, half / 7 do
			if x ^ 2 + z ^ 2 > half ^ 2 then
				continue
			end
			local nearest = math.huge
			for _, rock in rocks do
				nearest = math.min(nearest, distance(rock, { x = x, z = z }))
			end
			farthest = math.max(farthest, nearest)
		end
	end
	return farthest
end

export type ScatterRules = {
	half: number, -- do centro à parede
	wallMargin: number,
	minDistance: number, -- do centro
	minGap: number, -- entre duas rochas
	maxWalk: number, -- de qualquer ponto, menos os cantos, até a rocha mais próxima
}

-- Rochas em pontos sorteados da arena. Sorteia tudo de novo enquanto alguém ficaria longe demais de todas.
function BossMath.scatterRocks(count: number, rules: ScatterRules, random: () -> number): { Point }
	local best: { Point } = {}
	local bestWalk = math.huge
	local reach = rules.half - rules.wallMargin
	for _ = 1, 100 do
		local rocks: { Point } = {}
		for _ = 1, 200 do
			local point = { x = (random() * 2 - 1) * reach, z = (random() * 2 - 1) * reach }
			local fits = distance(point, { x = 0, z = 0 }) >= rules.minDistance
			for _, rock in rocks do
				fits = fits and distance(point, rock) >= rules.minGap
			end
			if fits then
				table.insert(rocks, point)
				if #rocks == count then
					break
				end
			end
		end
		local walk = BossMath.farthestFromRocks(rocks, rules.half)
		if walk < bestWalk then
			best, bestWalk = rocks, walk
		end
		if walk <= rules.maxWalk then
			break
		end
	end
	return best
end

-- Sombra de uma rocha virada de frente para o centro.
local function getShadow(rock: Point, width: number, depth: number): Shadow
	local front = math.sqrt(rock.x ^ 2 + rock.z ^ 2) - depth / 2
	return { angle = BossMath.angleOf(rock.x, rock.z), half = math.atan(width / 2 / front), front = front }
end

-- Triângulos que cobrem o chão atingido por um raio que sai do centro e para nas rochas.
function BossMath.litTriangles(rocks: { Point }, width: number, depth: number, half: number): { Triangle }
	local shadows: { Shadow } = {}
	local cuts: { number } = {}
	for corner = 0, 3 do
		table.insert(cuts, math.pi / 4 + corner * math.pi / 2)
	end
	for _, rock in rocks do
		local shadow = getShadow(rock, width, depth)
		table.insert(shadows, shadow)
		table.insert(cuts, (shadow.angle - shadow.half) % TAU)
		table.insert(cuts, (shadow.angle + shadow.half) % TAU)
	end
	table.sort(cuts)

	local triangles: { Triangle } = {}
	for index, from in cuts do
		local to = cuts[index + 1] or cuts[1] + TAU
		if to - from < 1e-6 then
			continue
		end
		local middle = (from + to) / 2
		local nearest: Shadow? = nil
		for _, shadow in shadows do
			if
				math.abs(BossMath.difference(middle, shadow.angle)) < shadow.half
				and (not nearest or shadow.front < nearest.front)
			then
				nearest = shadow
			end
		end
		local function reach(angle: number): number
			return if nearest
				then nearest.front / math.cos(BossMath.difference(angle, nearest.angle))
				else BossMath.wallDistance(angle, half)
		end
		table.insert(triangles, {
			a = BossMath.pointAt(from, reach(from)),
			b = BossMath.pointAt(to, reach(to)),
		})
	end
	return triangles
end

return BossMath
