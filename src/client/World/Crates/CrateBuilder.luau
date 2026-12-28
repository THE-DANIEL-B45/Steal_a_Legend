--!strict
-- O PieceBuilder com o que só o caixote tem: as placas que racham e caem em volta de um núcleo aceso.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PieceBuilder = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PieceBuilder"))

export type Piece = PieceBuilder.Piece
export type Builder = PieceBuilder.Builder
export type Shell = {
	size: number,
	colors: { Color3 }, -- das placas, alternadas
	core: Color3, -- a energia lá dentro, que aparece pelos buracos
	columns: number,
	rows: number,
}

local PANEL_THICKNESS = 0.4
local GAP = 0.07 -- entre as placas, por onde a luz escapa
local FIRST_BREAK, LAST_BREAK = 0.22, 0.95 -- parte do dano em que cai a primeira e a última placa
local CRACK_LEAD = 0.34 -- quanto antes de cair a placa começa a rachar
local CRACK_STEPS = 4
local CRACK_WIDTH = 0.19

local CrateBuilder = table.clone(PieceBuilder)
CrateBuilder.__index = CrateBuilder

function CrateBuilder.new(parent: Instance, seed: number)
	return setmetatable(PieceBuilder.new(parent, seed) :: any, CrateBuilder)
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
			local piece = PieceBuilder.add(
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
