--!strict
-- Quadro de placar no mapa: título e uma linha por jogador.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WorldConfig = require(ReplicatedStorage.Shared.Config.WorldConfig)

local PIXELS_PER_STUD = 30
local ROWS = WorldConfig.baseCount -- uma base por jogador
local TITLE_HEIGHT = 0.16 -- parte da altura do quadro
local PLACE_COLORS = {
	Color3.fromRGB(255, 205, 70),
	Color3.fromRGB(215, 220, 230),
	Color3.fromRGB(225, 150, 90),
}

export type Entry = { name: string, value: number }

local Board = {}

local function createLabel(parent: Instance, position: UDim2, size: UDim2, alignment: Enum.TextXAlignment): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = position
	label.Size = size
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextXAlignment = alignment
	label.Text = ""
	label.Parent = parent
	return label
end

-- Devolve a função que redesenha o quadro com as entradas já ordenadas.
function Board.create(part: BasePart, title: string, formatValue: (value: number) -> string): (entries: { Entry }) -> ()
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Board"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS_PER_STUD
	gui.LightInfluence = 0

	createLabel(gui, UDim2.fromScale(0.05, 0.03), UDim2.fromScale(0.9, TITLE_HEIGHT - 0.04), Enum.TextXAlignment.Center).Text =
		title

	local rows: { { name: TextLabel, value: TextLabel } } = {}
	local rowHeight = (1 - TITLE_HEIGHT - 0.03) / ROWS
	for index = 1, ROWS do
		local y = TITLE_HEIGHT + (index - 1) * rowHeight
		local height = rowHeight * 0.8
		local name = createLabel(gui, UDim2.fromScale(0.05, y), UDim2.fromScale(0.58, height), Enum.TextXAlignment.Left)
		local value = createLabel(gui, UDim2.fromScale(0.65, y), UDim2.fromScale(0.3, height), Enum.TextXAlignment.Right)
		local color = PLACE_COLORS[index]
		if color then
			name.TextColor3 = color
			value.TextColor3 = color
		end
		rows[index] = { name = name, value = value }
	end
	gui.Parent = part

	return function(entries: { Entry })
		for index, row in rows do
			local entry = entries[index]
			row.name.Text = if entry then `{index}º {entry.name}` else ""
			row.value.Text = if entry then formatValue(entry.value) else ""
		end
	end
end

return Board
