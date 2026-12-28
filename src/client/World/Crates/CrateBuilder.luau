--!strict
-- Monta um caixote a partir das funções de CrateLooks. Tudo é medido em studs a partir do centro da base,
-- com a frente em -Z. Peças dentro de `spin` giram em volta do caixote; as outras ficam presas a ele.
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
export type Shell = {
	size: number,
	colors: { Color3 }, -- das placas, alternadas
	core: Color3, -- a energia lá dentro, que aparece pelos buracos
	columns: number,
	rows: number,
}
export type Builder = {
	parent: Instance,
	pieces: { Piece },
	panels: { Piece },
	spinning: Spin?,
	random: Random,
}

local PANEL_THICKNESS = 0.4
local GAP = 0.07 -- entre as placas, por onde a luz escapa
local FIRST_BREAK, LAST_BREAK = 0.22, 0.95 -- parte do dano em que cai a primeira e a última placa
local CRACK_LEAD = 0.34 -- quanto antes de cair a placa começa a rachar
local CRACK_STEPS = 4
local CRACK_WIDTH = 0.19

local CrateBuilder = {}
CrateBuilder.__index = CrateBuilder

function CrateBuilder.new(parent: Instance, seed: number)
	return setmetatable({
		parent = parent,
		pieces = {},
		panels = {},
		spinning = nil,
		random = Random.new(seed),
	} :: Builder, CrateBuilder)
end

local function add(self: Builder, part: BasePart, size: Vector3, at: CFrame, color: Color3, options: Options?): Piece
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

function CrateBuilder.block(self: Builder, size: Vector3, at: CFrame, color: Color3, options: Options?): Piece
	return add(self, Instance.new("Part"), size, at, color, options)
end

-- Em pé: a altura é o Y de `at`.
function CrateBuilder.cylinder(self: Builder, height: number, width: number, at: CFrame, color: Color3, options: Options?): Piece
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	return add(self, part, Vector3.new(height, width, width), at * CFrame.Angles(0, 0, math.pi / 2), color, options)
end

function CrateBuilder.ball(self: Builder, size: Vector3, at: CFrame, color: Color3, options: Options?): Piece
	local part = Instance.new("Part")
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	return add(self, part, size, at, color, options)
end

-- Rampa: baixa em -Z, alta em +Z.
function CrateBuilder.wedge(self: Builder, size: Vector3, at: CFrame, color: Color3, options: Options?): Piece
	return add(self, Instance.new("WedgePart"), size, at, color, options)
end

-- Ponta de quatro lados, com o centro da base em `at`.
function CrateBuilder.pyramid(self: Builder, width: number, height: number, at: CFrame, color: Color3, options: Options?)
	for turn = 0, 3 do
		-- O ponto alto da peça é o canto (+X, -Z) dela; cada uma cobre um quarto.
		local quarter = at * CFrame.Angles(0, turn * math.pi / 2, 0) * CFrame.new(-width / 4, height / 2, width / 4)
		add(self, Instance.new("CornerWedgePart"), Vector3.new(width / 2, height, width / 2), quarter, color, options)
	end
end

-- Cristal ou espinho: um bloco com a ponta em cima.
function CrateBuilder.crystal(self: Builder, width: number, height: number, at: CFrame, color: Color3, options: Options?)
	local body = height * 0.6
	CrateBuilder.block(self, Vector3.new(width, body, width), at * CFrame.new(0, body / 2, 0), color, options)
	CrateBuilder.pyramid(self, width, height - body, at * CFrame.new(0, body, 0), color, options)
end

-- Chifre, galho ou tentáculo: passa pelos pontos e afina de `from` até `to`. `tip` = cor na ponta.
function CrateBuilder.curve(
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
		CrateBuilder.block(
			self,
			Vector3.new(width, width, length),
			CFrame.lookAt((start + finish) / 2, finish, up),
			if tip then color:Lerp(tip, progress) else color,
			options
		)
	end
end

-- Chama `build` uma vez para cada volta, com o quadro já girado.
function CrateBuilder.around(self: Builder, count: number, build: (turn: CFrame, index: number) -> ())
	for index = 1, count do
		build(CFrame.Angles(0, (index - 1) / count * math.pi * 2, 0), index)
	end
end

-- As peças criadas em `build` são medidas a partir de `center` e giram em volta dele.
function CrateBuilder.spin(self: Builder, center: CFrame, speed: number, bob: number, build: () -> ())
	self.spinning = { center = center, speed = speed, bob = bob }
	build()
	self.spinning = nil
end

-- Anel feito de blocos.
function CrateBuilder.ring(self: Builder, radius: number, count: number, section: Vector2, color: Color3, options: Options?)
	local length = 2 * math.pi * radius / count * 1.06
	CrateBuilder.around(self, count, function(turn)
		CrateBuilder.block(self, Vector3.new(length, section.Y, section.X), turn * CFrame.new(0, 0, -radius), color, options)
	end)
end

-- Traço quebrado sobre uma placa. As partes aparecem uma a uma.
local function addCracks(self: Builder, panel: Piece, width: number, height: number, color: Color3)
	local random = self.random
	local cracks: { Piece } = {}
	for line = 1, 2 do
		local x = random:NextNumber(-0.25, 0.25) * width
		local y = (if line == 1 then 0.5 else -0.5) * height
		for step = 1, CRACK_STEPS do
			local side = if step % 2 == 0 then 1 else -1
			local nextX = math.clamp(x + side * random:NextNumber(0.12, 0.34) * width, -width * 0.46, width * 0.46)
			local nextY = y + (if line == 1 then -1 else 1) * height * random:NextNumber(0.16, 0.24)
			local start, finish = Vector3.new(x, y, 0), Vector3.new(nextX, nextY, 0)
			local middle = (start + finish) / 2
			local piece = add(
				self,
				Instance.new("Part"),
				Vector3.new((finish - start).Magnitude + 0.06, CRACK_WIDTH * (1.3 - step * 0.15), 0.08),
				panel.offset * CFrame.new(middle.X, middle.Y, -PANEL_THICKNESS / 2 - 0.02) * CFrame.Angles(0, 0, math.atan2(nextY - y, nextX - x)),
				color,
				{ glow = true }
			)
			-- Aqui `breaksAt` é quando ela aparece.
			piece.breaksAt = panel.breaksAt - CRACK_LEAD * (1 - ((step - 1) + (line - 1) * 0.5) / CRACK_STEPS)
			piece.part.Parent = nil -- só entra no mundo ao aparecer: são muitas
			table.insert(cracks, piece)
			x, y = nextX, nextY
		end
	end
	panel.cracks = cracks
	for _ = 1, #cracks do
		table.remove(self.pieces) -- quem cuida delas é a placa
	end
end

-- As placas em volta de um núcleo aceso: elas racham e caem uma a uma, e o núcleo aparece.
function CrateBuilder.shell(self: Builder, shell: Shell)
	local size = shell.size
	local inner = size - PANEL_THICKNESS * 1.5
	CrateBuilder.block(self, Vector3.one * inner, CFrame.new(0, size / 2, 0), shell.core, { glow = true })
	local panels: { { piece: Piece, width: number, height: number } } = {}
	local function face(at: CFrame, columns: number, rows: number)
		local width, height = size / columns, size / rows
		for column = 1, columns do
			for row = 1, rows do
				local x, y = (column - 0.5) * width - size / 2, (row - 0.5) * height - size / 2
				local color = shell.colors[(column + row) % #shell.colors + 1]
				local piece = CrateBuilder.block(
					self,
					Vector3.new(width - GAP, height - GAP, PANEL_THICKNESS),
					at * CFrame.new(x, y, -size / 2 + PANEL_THICKNESS / 2),
					color
				)
				table.insert(panels, { piece = piece, width = width, height = height })
			end
		end
	end
	local center = CFrame.new(0, size / 2, 0)
	CrateBuilder.around(self, 4, function(turn)
		face(center * turn, shell.columns, shell.rows)
	end)
	face(center * CFrame.Angles(math.pi / 2, 0, 0), 2, 2) -- em cima

	-- Em ordem sorteada, espalhadas pelo dano inteiro.
	for index = #panels, 2, -1 do
		local other = self.random:NextInteger(1, index)
		panels[index], panels[other] = panels[other], panels[index]
	end
	for index, panel in panels do
		local progress = (index - 1) / (#panels - 1)
		panel.piece.breaksAt = FIRST_BREAK + (LAST_BREAK - FIRST_BREAK) * progress
		addCracks(self, panel.piece, panel.width, panel.height, shell.core)
		table.insert(self.panels, panel.piece)
	end
end

return CrateBuilder
