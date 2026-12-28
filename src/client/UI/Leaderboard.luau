--!strict
-- Placar do servidor, no canto de cima à direita, no lugar da lista de jogadores do Roblox.
-- O troféu do topo e a tecla Tab mostram e escondem. No celular começa escondido, por falta de espaço.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local LeaderboardConfig = require(Shared.Config.LeaderboardConfig)

local Hud = require(script.Parent.Hud)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local StudUI = require(script.Parent:WaitForChild("StudUI"))

local WIDTH = 480
local HEADER_HEIGHT = 34
local ROW_HEIGHT = 34
local BORDER = 5
local MIN_SCALE = 0.8 -- menor que isso, as letras não dão para ler
local SMALL_SCREEN = 500 -- altura; abaixo, o placar cobriria o jogo
-- Centro de cada coluna, menos a do nome, que começa na esquerda.
local NAME_X, NAME_WIDTH = 14, 158
local INCOME_X, VELOCIDADE_X, REBIRTHS_X = 232, 344, 434

local rgb = Color3.fromRGB
local ROW_COLORS = { rgb(38, 41, 52), rgb(26, 28, 37) }
local HEADER_TEXT = rgb(190, 197, 212)
local SELF_NAME = rgb(255, 210, 63)
local REBIRTHS = rgb(255, 135, 205)

type Look = { icon: string, color: Color3 }
-- Uma aparência a mais que os degraus de LeaderboardConfig.
local INCOME_LOOKS: { Look } = {
	{ icon = Icons.money, color = rgb(120, 245, 120) },
	{ icon = Icons.moneyBlue, color = rgb(110, 205, 255) },
	{ icon = Icons.moneyPurple, color = rgb(215, 140, 255) },
	{ icon = Icons.moneyGold, color = rgb(255, 210, 70) },
}
local VELOCIDADE_LOOKS: { Look } = {
	{ icon = Icons.velocidade, color = rgb(255, 255, 255) },
	{ icon = Icons.velocidadeRed, color = rgb(255, 140, 130) },
	{ icon = Icons.velocidadeGold, color = rgb(255, 210, 70) },
}

type Cell = { icon: ImageLabel, label: TextLabel }
type Row = { frame: Frame, name: TextLabel, income: Cell, velocidade: Cell, rebirths: TextLabel }

local Leaderboard = {}

local board: Frame
local rows: { Row } = {}
local isOpen = false
local chosen = false -- o jogador já abriu ou fechou

local function addText(parent: Instance, text: string, x: number, width: number, size: number): TextLabel
	return StudUI.Text(parent, text, {
		TextSize = size,
		Size = UDim2.new(0, width, 1, 0),
		Position = UDim2.new(0, x, 0.5, 0),
		Thickness = 2,
	})
end

local function alignLeft(label: TextLabel)
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
end

-- Ícone e valor, centralizados juntos na coluna.
local function addCell(parent: Frame, x: number): Cell
	local group = HudKit.group(parent, "Cell", Enum.FillDirection.Horizontal, 4)
	group.AnchorPoint = Vector2.new(0.5, 0.5)
	group.Position = UDim2.new(0, x, 0.5, 0)
	local icon = HudKit.icon(group, "", 26)
	icon.LayoutOrder = 1
	local label = StudUI.Text(group, "", { TextSize = 18, Size = UDim2.fromOffset(0, 26), AutoX = true, Thickness = 2 })
	label.LayoutOrder = 2
	return { icon = icon, label = label }
end

local function addRow(index: number): Row
	local frame = Instance.new("Frame")
	frame.Name = `Row{index}`
	frame.BackgroundColor3 = ROW_COLORS[(index - 1) % #ROW_COLORS + 1]
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	frame.Position = UDim2.fromOffset(BORDER, HEADER_HEIGHT + (index - 1) * ROW_HEIGHT)
	frame.Size = UDim2.new(1, -BORDER * 2, 0, ROW_HEIGHT)
	StudUI.Corner(frame, 4)
	frame.Parent = board
	local name = addText(frame, "", NAME_X - BORDER, NAME_WIDTH, 18)
	alignLeft(name)
	local rebirths = addText(frame, "", REBIRTHS_X - BORDER, 80, 18)
	rebirths.TextColor3 = REBIRTHS
	return {
		frame = frame,
		name = name,
		income = addCell(frame, INCOME_X - BORDER),
		velocidade = addCell(frame, VELOCIDADE_X - BORDER),
		rebirths = rebirths,
	}
end

local function getLook(looks: { Look }, tiers: { number }, value: number): Look
	local tier = 1
	for index, minimum in tiers do
		if value >= minimum then
			tier = index + 1
		end
	end
	return looks[tier]
end

local function setCell(cell: Cell, text: string, look: Look)
	cell.icon.Image = look.icon
	cell.label.Text = text
	cell.label.TextColor3 = look.color
end

local function get(player: Player, name: string): number
	return player:GetAttribute(name) or 0
end

local function setOpen(open: boolean)
	isOpen = open
	board.Visible = open
	Leaderboard.tick()
end

local function toggle()
	chosen = true
	setOpen(not isOpen)
end

function Leaderboard.start()
	-- O Roblox pode ainda não ter registrado esta função logo na entrada.
	task.spawn(function()
		while not pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, false) do
			task.wait(1)
		end
	end)

	local screen = Kit.screen("Leaderboard", 1)
	board = Instance.new("Frame")
	board.Name = "Board"
	board.AnchorPoint = Vector2.new(1, 0)
	board.Position = UDim2.new(1, -10, 0, 6)
	board.BackgroundColor3 = rgb(14, 15, 21)
	board.BackgroundTransparency = 0.1
	board.BorderSizePixel = 0
	StudUI.Corner(board, 10)
	StudUI.Stroke(board, rgb(8, 9, 13), 3)
	HudKit.scale(board, MIN_SCALE)
	board.Parent = screen

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.BackgroundTransparency = 1
	header.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
	header.Parent = board
	alignLeft(addText(header, "Jogador", NAME_X, NAME_WIDTH, 15))
	addText(header, "Dinheiro/s", INCOME_X, 110, 15)
	addText(header, "Velocidade", VELOCIDADE_X, 110, 15)
	addText(header, "Rebirths", REBIRTHS_X, 80, 15)
	for _, label in header:GetChildren() do
		(label :: TextLabel).TextColor3 = HEADER_TEXT
	end

	local button = Instance.new("ImageButton")
	button.Name = "LeaderboardButton"
	button.BackgroundTransparency = 1
	button.Size = UDim2.fromOffset(40, 40)
	button.Activated:Connect(function()
		toggle()
	end)
	local icon = HudKit.icon(button, Icons.trophy, 36)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	HudKit.bounce(button, icon)
	Hud.addToTopRight(button)

	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if input.KeyCode == Enum.KeyCode.Tab and not processed then
			toggle()
		end
	end)

	-- Na entrada, a câmera ainda não tem o tamanho da tela.
	HudKit.onResize(function()
		local camera = Workspace.CurrentCamera
		if camera and not chosen then
			setOpen(math.min(camera.ViewportSize.X, camera.ViewportSize.Y) >= SMALL_SCREEN)
		end
	end)
	board:GetPropertyChangedSignal("AbsoluteSize"):Connect(Leaderboard.tick)
end

-- Quem fez mais rebirths primeiro; no empate, quem tem mais Velocidade.
function Leaderboard.tick()
	if not isOpen then
		Hud.setRightTop(0)
		return
	end
	local ranked = Players:GetPlayers()
	table.sort(ranked, function(a, b)
		for _, name in { "Rebirths", "Velocidade" } do
			local valueA, valueB = get(a, name), get(b, name)
			if valueA ~= valueB then
				return valueA > valueB
			end
		end
		return a.UserId < b.UserId
	end)
	for index, player in ranked do
		local row = rows[index] or addRow(index)
		rows[index] = row
		row.frame.Visible = true
		row.name.Text = player.DisplayName
		row.name.TextColor3 = if player == Players.LocalPlayer then SELF_NAME else Kit.colors.text
		local income, velocidade = get(player, "Income"), get(player, "Velocidade")
		setCell(
			row.income,
			`{Format.number(income)}/s`,
			getLook(INCOME_LOOKS, LeaderboardConfig.incomeTiers, income)
		)
		setCell(
			row.velocidade,
			Format.number(velocidade),
			getLook(VELOCIDADE_LOOKS, LeaderboardConfig.velocidadeTiers, velocidade)
		)
		row.rebirths.Text = Format.number(get(player, "Rebirths"))
	end
	for index = #ranked + 1, #rows do
		rows[index].frame.Visible = false
	end
	board.Size = UDim2.fromOffset(WIDTH, HEADER_HEIGHT + #ranked * ROW_HEIGHT + BORDER)
	Hud.setRightTop(board.AbsolutePosition.Y + board.AbsoluteSize.Y + 10)
end

return Leaderboard
