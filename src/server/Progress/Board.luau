--!strict
-- Quadro de placar no mapa: título e uma placa por jogador, com foto, nome e valor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local PodiumConfig = require(Shared.Config.PodiumConfig)
local TextStyle = require(Shared.TextStyle)
local WorldConfig = require(Shared.Config.WorldConfig)

local PIXELS_PER_STUD = 50
local ROWS = WorldConfig.baseCount -- uma base por jogador
local MARGIN = 40
local TITLE_HEIGHT = 120
local GAP = 9

local rgb = Color3.fromRGB
local BACK = { rgb(30, 58, 150), rgb(13, 20, 62) }
local EMPTY = { rgb(34, 48, 110), rgb(26, 36, 88) }
local ROW = { rgb(66, 110, 225), rgb(42, 72, 175) }
local WHITE = { rgb(255, 255, 255), rgb(215, 228, 255) }
local GOLD = { rgb(255, 246, 170), rgb(255, 185, 40) }

export type Entry = { userId: number, name: string, value: number }
type Row = { plate: Frame, photo: ImageLabel, name: TextLabel, value: TextLabel, icon: ImageLabel, place: number }

local Board = {}

local function fill(object: GuiObject, colors: { Color3 })
	local gradient = object:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(colors[1], colors[2])
	gradient.Rotation = 90
	gradient.Parent = object
end

local function newFrame(parent: Instance, size: UDim2, position: UDim2, colors: { Color3 }, corner: UDim, border: Color3?): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BorderSizePixel = 0
	frame.Size = size
	frame.Position = position
	fill(frame, colors)
	local round = Instance.new("UICorner")
	round.CornerRadius = corner
	round.Parent = frame
	if border then
		local stroke = Instance.new("UIStroke")
		stroke.Color = border
		stroke.Thickness = 4
		stroke.Parent = frame
	end
	frame.Parent = parent
	return frame
end

local function newText(parent: Instance, x: number, width: number, height: number, colors: { Color3 }, align: Enum.TextXAlignment): TextLabel
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.Position = UDim2.new(0, x, 0.5, 0)
	label.Size = UDim2.fromOffset(width, height)
	label.TextScaled = true
	label.TextXAlignment = align
	label.Text = ""
	TextStyle.apply(label, colors)
	label.Parent = parent
	return label
end

local function newImage(parent: Instance, image: string, x: number, size: number): ImageLabel
	local label = Instance.new("ImageLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.Position = UDim2.new(0, x, 0.5, 0)
	label.Size = UDim2.fromOffset(size, size)
	label.Image = image
	label.Parent = parent
	return label
end

local function getMetal(place: number): PodiumConfig.Metal?
	local config = PodiumConfig.places[place]
	return config and config.metal
end

local function newRow(gui: Instance, place: number, width: number, height: number, icon: string): Row
	local y = TITLE_HEIGHT + 22 + (place - 1) * (height + GAP)
	local plate = newFrame(gui, UDim2.fromOffset(width, height), UDim2.fromOffset(MARGIN, y), EMPTY, UDim.new(0, 18), rgb(10, 16, 50))
	local metal = getMetal(place)
	local medal = newFrame(
		plate,
		UDim2.fromOffset(height - 14, height - 14),
		UDim2.fromOffset(12, 7),
		if metal then { metal.light, metal.base } else { rgb(110, 130, 190), rgb(70, 88, 150) },
		UDim.new(0.5, 0),
		if metal then metal.dark else rgb(40, 52, 105)
	)
	newText(medal, 4, height - 22, height - 32, WHITE, Enum.TextXAlignment.Center).Text = `{place}º`
	local photo = newImage(plate, "", height + 12, height - 10)
	photo.BackgroundTransparency = 0.6
	photo.BackgroundColor3 = Color3.new()
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = photo
	return {
		plate = plate,
		photo = photo,
		name = newText(plate, height * 2 + 20, width - height * 2 - 20 - 330, height - 24, WHITE, Enum.TextXAlignment.Left),
		icon = newImage(plate, icon, width - 300, height - 6),
		value = newText(plate, width - 300 + height, 300 - height - 24, height - 20, GOLD, Enum.TextXAlignment.Left),
		place = place,
	}
end

local function drawRow(row: Row, entry: Entry?, formatValue: (value: number) -> string)
	row.photo.Visible = entry ~= nil
	row.icon.Visible = entry ~= nil
	row.name.Text = if entry then entry.name else ""
	row.value.Text = if entry then formatValue(entry.value) else ""
	-- UserId negativo: jogador de mentira do teste do Studio.
	local image = if entry and entry.userId > 0 then `rbxthumb://type=AvatarHeadShot&id={entry.userId}&w=150&h=150` else ""
	if row.photo.Image ~= image then
		row.photo.Image = image
	end
	local metal = getMetal(row.place)
	row.plate.BackgroundTransparency = if entry then 0 else 0.45
	fill(row.plate, if not entry then EMPTY elseif metal then { metal.base, metal.dark } else ROW)
end

-- Devolve a função que redesenha o quadro com as entradas já ordenadas. `icon` fica ao lado do valor.
function Board.create(part: BasePart, title: string, icon: string, formatValue: (value: number) -> string): (entries: { Entry }) -> ()
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Board"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS_PER_STUD
	gui.LightInfluence = 0
	local pixels = Vector2.new(part.Size.X, part.Size.Y) * PIXELS_PER_STUD
	newFrame(gui, UDim2.fromScale(1, 1), UDim2.new(), BACK, UDim.new()).ZIndex = 0

	local ribbon = newFrame(gui, UDim2.new(1, -MARGIN * 2, 0, TITLE_HEIGHT - 26), UDim2.fromOffset(MARGIN, 30), {
		rgb(255, 214, 92),
		rgb(226, 140, 20),
	}, UDim.new(0, 24), rgb(120, 62, 8))
	local width = pixels.X - MARGIN * 2
	newText(ribbon, 110, width - 220, TITLE_HEIGHT - 44, WHITE, Enum.TextXAlignment.Center).Text = title
	newImage(ribbon, icon, 8, TITLE_HEIGHT - 20).Rotation = -10
	newImage(ribbon, icon, width - TITLE_HEIGHT + 12, TITLE_HEIGHT - 20).Rotation = 10

	local rows: { Row } = {}
	local height = math.floor((pixels.Y - TITLE_HEIGHT - 22 - 30) / ROWS) - GAP
	for place = 1, ROWS do
		rows[place] = newRow(gui, place, width, height, icon)
		drawRow(rows[place], nil, formatValue)
	end
	gui.Parent = part

	return function(entries: { Entry })
		for place, row in rows do
			drawRow(row, entries[place], formatValue)
		end
	end
end

return Board
