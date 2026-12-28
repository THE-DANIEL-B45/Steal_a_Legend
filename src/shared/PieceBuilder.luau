--!strict
-- Monta enfeites de blocos: os caixotes (client/World/Crates), os ovos e os ninhos (shared/Eggs).
-- Tudo é medido em studs a partir do centro da base, com a frente em -Z. Peças dentro de `spin` giram
-- em volta do centro; as outras ficam presas a ele.
export type Options = {
	glow: boolean?,
	clear: number?, -- transparência
	loose: number?, -- parte do dano (0 a 1) em que a peça se solta
}
export type Spin = {
	center: CFrame, -- o eixo do giro é o Y dele
	speed: number, -- voltas por segundo; negativo = ao contrário
	bob: number, -- sobe e desce tantos studs
}
export type Piece = {
	part: BasePart,
	offset: CFrame, -- a partir da base ou, se girar, do centro do giro
	spin: Spin?,
	breaksAt: number, -- maior que 1 = só no fim
	cracks: { Piece }?, -- rachaduras de uma placa: caem com ela
}
export type Builder = {
	parent: Instance,
	pieces: { Piece },
	panels: { Piece }, -- só dos caixotes
	spinning: Spin?,
	random: Random,
}

local PieceBuilder = {}
PieceBuilder.__index = PieceBuilder

function PieceBuilder.new(parent: Instance, seed: number)
	return setmetatable({
		parent = parent,
		pieces = {},
		panels = {},
		spinning = nil,
		random = Random.new(seed),
	} :: Builder, PieceBuilder)
end

-- As outras funções passam por aqui.
function PieceBuilder.add(self: Builder, part: BasePart, size: Vector3, at: CFrame, color: Color3, options: Options?): Piece
	local given: Options = options or {}
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Size = size
	part.Color = color
	part.Material = if given.glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
	part.Transparency = given.clear or 0
	part.CastShadow = not given.glow and not given.clear
	part.Parent = self.parent
	local piece: Piece = { part = part, offset = at, spin = self.spinning, breaksAt = given.loose or 2, cracks = nil }
	table.insert(self.pieces, piece)
	return piece
end

function PieceBuilder.block(self: Builder, size: Vector3, at: CFrame, color: Color3, options: Options?): Piece
	return PieceBuilder.add(self, Instance.new("Part"), size, at, color, options)
end

-- Em pé: a altura é o Y de `at`.
function PieceBuilder.cylinder(self: Builder, height: number, width: number, at: CFrame, color: Color3, options: Options?): Piece
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	return PieceBuilder.add(self, part, Vector3.new(height, width, width), at * CFrame.Angles(0, 0, math.pi / 2), color, options)
end

function PieceBuilder.ball(self: Builder, size: Vector3, at: CFrame, color: Color3, options: Options?): Piece
	local part = Instance.new("Part")
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	return PieceBuilder.add(self, part, size, at, color, options)
end

-- Rampa: baixa em -Z, alta em +Z.
function PieceBuilder.wedge(self: Builder, size: Vector3, at: CFrame, color: Color3, options: Options?): Piece
	return PieceBuilder.add(self, Instance.new("WedgePart"), size, at, color, options)
end

-- Ponta de quatro lados, com o centro da base em `at`.
function PieceBuilder.pyramid(self: Builder, width: number, height: number, at: CFrame, color: Color3, options: Options?)
	for turn = 0, 3 do
		-- O ponto alto da peça é o canto (+X, -Z) dela; cada uma cobre um quarto.
		local quarter = at * CFrame.Angles(0, turn * math.pi / 2, 0) * CFrame.new(-width / 4, height / 2, width / 4)
		PieceBuilder.add(self, Instance.new("CornerWedgePart"), Vector3.new(width / 2, height, width / 2), quarter, color, options)
	end
end

-- Cristal ou espinho: um bloco com a ponta em cima.
function PieceBuilder.crystal(self: Builder, width: number, height: number, at: CFrame, color: Color3, options: Options?)
	local body = height * 0.6
	PieceBuilder.block(self, Vector3.new(width, body, width), at * CFrame.new(0, body / 2, 0), color, options)
	PieceBuilder.pyramid(self, width, height - body, at * CFrame.new(0, body, 0), color, options)
end

-- Chifre, galho ou tentáculo: passa pelos pontos e afina de `from` até `to`. `tip` = cor na ponta.
function PieceBuilder.curve(
	self: Builder,
	at: CFrame,
	points: { Vector3 },
	from: number,
	to: number,
	color: Color3,
	options: Options?,
	tip: Color3?
)
	for index = 1, #points - 1 do
		local start, finish = at * points[index], at * points[index + 1]
		local progress = (index - 1) / math.max(#points - 2, 1)
		local width = from + (to - from) * progress
		local length = (finish - start).Magnitude + width * 0.35 -- encosta na próxima sem fresta
		local up = if math.abs((finish - start).Unit.Y) > 0.98 then Vector3.zAxis else Vector3.yAxis
		PieceBuilder.block(
			self,
			Vector3.new(width, width, length),
			CFrame.lookAt((start + finish) / 2, finish, up),
			if tip then color:Lerp(tip, progress) else color,
			options
		)
	end
end

-- Chama `build` uma vez para cada volta, com o quadro já girado.
function PieceBuilder.around(self: Builder, count: number, build: (turn: CFrame, index: number) -> ())
	for index = 1, count do
		build(CFrame.Angles(0, (index - 1) / count * math.pi * 2, 0), index)
	end
end

-- As peças criadas em `build` são medidas a partir de `center` e giram em volta dele.
function PieceBuilder.spin(self: Builder, center: CFrame, speed: number, bob: number, build: () -> ())
	self.spinning = { center = center, speed = speed, bob = bob }
	build()
	self.spinning = nil
end

-- Anel feito de blocos.
function PieceBuilder.ring(self: Builder, radius: number, count: number, section: Vector2, color: Color3, options: Options?)
	local length = 2 * math.pi * radius / count * 1.06
	PieceBuilder.around(self, count, function(turn)
		PieceBuilder.block(self, Vector3.new(length, section.Y, section.X), turn * CFrame.new(0, 0, -radius), color, options)
	end)
end

return PieceBuilder
