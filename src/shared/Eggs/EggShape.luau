--!strict
-- O molde de todos os ovos: camadas de blocos, como o resto do mapa, e onde encaixar enfeites nelas.
-- Medidas do ovo Comum: 2,8 studs de altura, com a frente em -Z. O tamanho de cada raridade está em EggLookConfig.
local PieceBuilder = require(script.Parent.Parent.PieceBuilder)

export type Builder = typeof(PieceBuilder.new(workspace, 1))
export type Theme = {
	-- Studs de verdade, a partir do chão. Até 3,4 de raio, e baixo no meio, onde o ovo se apoia.
	nest: (Builder) -> (),
	guardianNest: ((Builder) -> ())?, -- a cama do guardião
	guardianNestScale: number?, -- vezes o tamanho desenhado
	-- `level`: 1 = Comum até 6 = Mítico; cada um soma peças aos anteriores. `tone`: a cor da raridade.
	body: (b: Builder, level: number, tone: Color3) -> (),
	-- O que gira em volta, só dentro de `b:spin`. Começa no nível 3.
	aura: (b: Builder, level: number, tone: Color3) -> (),
}

local WIDTHS = { 1.2, 1.72, 2, 2.1, 2, 1.76, 1.36, 0.88 } -- de baixo para cima
local LAYER = 0.35

local EggShape = {}

EggShape.height = LAYER * #WIDTHS
EggShape.width = 2.1
EggShape.layer = LAYER
EggShape.widths = WIDTHS
EggShape.shellPieces = #WIDTHS * 3 -- a casca vem primeiro em todos os corpos

function EggShape.at(x: number, y: number, z: number, angleX: number?, angleY: number?, angleZ: number?): CFrame
	return CFrame.new(x, y, z)
		* CFrame.Angles(0, math.rad(angleY or 0), 0)
		* CFrame.Angles(math.rad(angleX or 0), 0, math.rad(angleZ or 0))
end

-- Um de cada lado; `side` vale 1 e -1.
function EggShape.both(build: (side: number) -> ())
	build(1)
	build(-1)
end

-- As camadas. `colors` vale de baixo para cima e pode ter menos cores que camadas: a última se repete.
function EggShape.shell(b: Builder, colors: { Color3 })
	for index, width in WIDTHS do
		local color = colors[math.min(index, #colors)]
		local y = (index - 0.5) * LAYER
		-- Uma cruz com um quadrado no meio: redondo de longe, em degraus de perto.
		b:block(Vector3.new(width, LAYER, width * 0.6), CFrame.new(0, y, 0), color)
		b:block(Vector3.new(width * 0.6, LAYER, width), CFrame.new(0, y, 0), color)
		b:block(Vector3.new(width * 0.8, LAYER, width * 0.8), CFrame.new(0, y, 0), color)
	end
end

local function radius(y: number, degrees: number): number
	local width = WIDTHS[math.clamp(math.floor(y / LAYER) + 1, 1, #WIDTHS)]
	return width * (0.5 + 0.06 * math.sin(math.rad(degrees) * 2) ^ 2)
end

-- Ponto na casca, com -Z para fora. 0 grau é a frente. `out`: studs para fora dela.
function EggShape.on(y: number, degrees: number, out: number?): CFrame
	return CFrame.Angles(0, math.rad(degrees), 0) * CFrame.new(0, y, -radius(y, degrees) - (out or 0))
end

-- Faixa em volta da casca: um bloco por lado, mais os cantos.
function EggShape.band(b: Builder, y: number, height: number, color: Color3, options: PieceBuilder.Options?, out: number?)
	local width = WIDTHS[math.clamp(math.floor(y / LAYER) + 1, 1, #WIDTHS)] + (out or 0.12)
	local at = CFrame.new(0, y, 0)
	b:block(Vector3.new(width, height, width * 0.6), at, color, options)
	b:block(Vector3.new(width * 0.6, height, width), at, color, options)
	b:block(Vector3.new(width * 0.8, height, width * 0.8), at, color, options)
end

-- Cipó, corda ou serpente que sobe em espiral. `out`: distância da casca.
function EggShape.wrap(
	b: Builder,
	from: Vector2, -- X = graus, Y = altura
	to: Vector2,
	steps: number,
	width: Vector2, -- X = no começo, Y = no fim
	color: Color3,
	options: PieceBuilder.Options?,
	out: number?,
	tip: Color3?
)
	local points = {}
	for step = 0, steps do
		local spot = from:Lerp(to, step / steps)
		table.insert(points, EggShape.on(spot.Y, spot.X, out).Position)
	end
	b:curve(CFrame.identity, points, width.X, width.Y, color, options, tip)
end

-- As pedras da raridade, iguais em todas as regiões: é por elas que se reconhece a raridade.
function EggShape.gems(b: Builder, level: number, tone: Color3, setting: Color3)
	if level < 2 then
		return
	end
	local count = if level >= 4 then 8 else 4
	local size = 0.34 + level * 0.03
	b:around(count, function(_, index)
		local spot = EggShape.on(0.9, (index - 1) * 360 / count) * CFrame.Angles(0, 0, math.pi / 4)
		b:block(Vector3.new(size + 0.16, size + 0.16, 0.16), spot, setting)
		b:block(Vector3.new(size, size, 0.3), spot, tone, { glow = true })
	end)
end

return EggShape
