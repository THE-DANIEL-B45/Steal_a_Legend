--!strict
-- Peças básicas da interface. Todas as telas usam só o que está aqui.
local Players = game:GetService("Players")

local FONT = Enum.Font.GothamBold
local HEADER_HEIGHT = 48
local ROW_BUTTON = Vector2.new(112, 48)

export type Window = {
	title: TextLabel,
	body: ScrollingFrame,
	open: () -> (),
	close: () -> (),
	isOpen: () -> boolean,
	footer: Frame?, -- fixo embaixo, com footerHeight
}
export type WindowOptions = {
	maxSize: Vector2?,
	footerHeight: number?,
	onClose: (() -> ())?, -- pelo X, por outra janela ou pelo código
}

local Kit = {}

Kit.colors = table.freeze({
	panel = Color3.fromRGB(35, 38, 48),
	row = Color3.fromRGB(56, 61, 78),
	disabled = Color3.fromRGB(90, 93, 102),
	button = Color3.fromRGB(65, 110, 190),
	buy = Color3.fromRGB(50, 160, 75),
	danger = Color3.fromRGB(190, 55, 55),
	bonus = Color3.fromRGB(235, 160, 40),
	diamond = Color3.fromRGB(110, 215, 255),
	ready = Color3.fromRGB(255, 215, 40), -- amarelo: pede letra escura
	lose = Color3.fromRGB(255, 125, 115), -- texto do que se perde
	text = Color3.new(1, 1, 1),
	darkText = Color3.fromRGB(40, 35, 20),
	money = Color3.fromRGB(120, 235, 130),
})
Kit.textSize = table.freeze({ small = 15, normal = 18, large = 24 })
Kit.gap = 8

local windowScreen: ScreenGui?
local openWindow: Window?

local created = 0

-- A ordem de criação define a ordem na tela.
local function attach(object: GuiObject, parent: Instance)
	created += 1
	object.LayoutOrder = created
	object.Parent = parent
end

local function round(object: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = object
end

function Kit.pad(object: GuiObject, amount: number)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, amount)
	padding.PaddingBottom = UDim.new(0, amount)
	padding.PaddingLeft = UDim.new(0, amount)
	padding.PaddingRight = UDim.new(0, amount)
	padding.Parent = object
end

-- Empilha os filhos de cima para baixo, na ordem em que foram criados.
function Kit.stack(object: GuiObject, gap: number)
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, gap)
	layout.Parent = object
end

-- Grade com colunas iguais, que cresce conforme os filhos.
function Kit.grid(parent: Instance, columns: number, cellHeight: number): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	local layout = Instance.new("UIGridLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.CellPadding = UDim2.fromOffset(Kit.gap, Kit.gap)
	layout.CellSize = UDim2.new(1 / columns, -Kit.gap, 0, cellHeight)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = frame
	attach(frame, parent)
	return frame
end

function Kit.screen(name: string, displayOrder: number): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = name
	screen.ResetOnSpawn = false
	screen.DisplayOrder = displayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return screen
end

function Kit.panel(parent: Instance, size: UDim2): Frame
	local frame = Instance.new("Frame")
	frame.Size = size
	frame.BackgroundColor3 = Kit.colors.panel
	frame.BackgroundTransparency = 0.2
	frame.BorderSizePixel = 0
	round(frame)
	attach(frame, parent)
	return frame
end

-- Ocupa a largura do pai e cresce conforme o texto.
function Kit.text(parent: Instance, text: string, size: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Font = FONT
	label.TextSize = size
	label.TextColor3 = Kit.colors.text
	label.TextWrapped = true
	label.Text = text
	attach(label, parent)
	return label
end

-- Texto com fundo colorido, para avisos.
function Kit.banner(parent: Instance, text: string, color: Color3): TextLabel
	local label = Kit.text(parent, text, Kit.textSize.normal)
	label.BackgroundTransparency = 0.1
	label.BackgroundColor3 = color
	Kit.pad(label, 6)
	round(label)
	return label
end

function Kit.button(parent: Instance, text: string, size: UDim2, color: Color3, onActivated: () -> ()): TextButton
	local button = Instance.new("TextButton")
	button.Size = size
	button.BackgroundColor3 = color
	button.BorderSizePixel = 0
	button.Font = FONT
	button.TextSize = Kit.textSize.normal
	button.TextColor3 = Kit.colors.text
	button.TextWrapped = true
	button.Text = text
	round(button)
	button.Activated:Connect(onActivated)
	attach(button, parent)
	return button
end

export type RowButton = { text: string, color: Color3, onActivated: (TextButton) -> () }

-- Linha de lista: textos à esquerda e ações empilhadas à direita. Devolve o texto de detalhes e os botões.
function Kit.row(parent: Instance, title: string, details: string, buttons: { RowButton }): (TextLabel, { TextButton })
	local row = Kit.panel(parent, UDim2.fromScale(1, 0))
	row.BackgroundColor3 = Kit.colors.row
	row.AutomaticSize = Enum.AutomaticSize.Y
	Kit.pad(row, Kit.gap)

	local texts = Instance.new("Frame")
	texts.BackgroundTransparency = 1
	texts.Size = UDim2.new(1, if #buttons > 0 then -ROW_BUTTON.X - Kit.gap else 0, 0, ROW_BUTTON.Y)
	texts.AutomaticSize = Enum.AutomaticSize.Y
	Kit.stack(texts, 2)
	texts.Parent = row
	local titleLabel = Kit.text(texts, title, Kit.textSize.normal)
	local detailsLabel = Kit.text(texts, details, Kit.textSize.small)
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	detailsLabel.TextXAlignment = Enum.TextXAlignment.Left

	local actions: { TextButton } = {}
	for index, info in buttons do
		local action: TextButton
		action = Kit.button(row, info.text, UDim2.fromOffset(ROW_BUTTON.X, ROW_BUTTON.Y), info.color, function()
			info.onActivated(action)
		end)
		action.AnchorPoint = Vector2.new(1, 0)
		action.Position = UDim2.new(1, 0, 0, (index - 1) * (ROW_BUTTON.Y + Kit.gap))
		action.TextSize = Kit.textSize.small
		actions[index] = action
	end
	return detailsLabel, actions
end

-- Destrói o conteúdo criado, mantendo layout e margens.
function Kit.clear(container: GuiObject)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- Janela central com título e conteúdo rolável. Abrir uma fecha a outra.
function Kit.window(titleText: string, options: WindowOptions?): Window
	local settings: WindowOptions = options or {}
	local footerHeight = settings.footerHeight or 0
	local screen = windowScreen or Kit.screen("Windows", 10)
	windowScreen = screen

	local frame = Kit.panel(screen, UDim2.fromScale(0.94, 0.94))
	frame.Name = titleText
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.BackgroundTransparency = 0.05
	frame.Active = true -- toques na janela não chegam ao jogo
	frame.Visible = false
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = settings.maxSize or Vector2.new(440, 520)
	limit.Parent = frame

	local title = Kit.text(frame, titleText, Kit.textSize.normal)
	title.AutomaticSize = Enum.AutomaticSize.None
	title.Position = UDim2.fromOffset(Kit.gap * 2, 0)
	title.Size = UDim2.new(1, -HEADER_HEIGHT - Kit.gap * 3, 0, HEADER_HEIGHT)
	title.TextXAlignment = Enum.TextXAlignment.Left

	local body = Instance.new("ScrollingFrame")
	body.Position = UDim2.fromOffset(0, HEADER_HEIGHT)
	body.Size = UDim2.new(1, 0, 1, -HEADER_HEIGHT - footerHeight)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.ScrollBarThickness = 6
	body.ScrollingDirection = Enum.ScrollingDirection.Y
	body.CanvasSize = UDim2.new()
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Kit.pad(body, Kit.gap)
	Kit.stack(body, Kit.gap)
	body.Parent = frame

	local window = {} :: Window
	window.title = title
	window.body = body
	if footerHeight > 0 then
		local footer = Instance.new("Frame")
		footer.BackgroundTransparency = 1
		footer.AnchorPoint = Vector2.new(0, 1)
		footer.Position = UDim2.fromScale(0, 1)
		footer.Size = UDim2.new(1, 0, 0, footerHeight)
		Kit.pad(footer, Kit.gap)
		footer.Parent = frame
		window.footer = footer
	end
	function window.open()
		if openWindow and openWindow ~= window then
			openWindow.close()
		end
		openWindow = window
		frame.Visible = true
	end
	function window.close()
		if openWindow == window then
			openWindow = nil
		end
		local wasOpen = frame.Visible
		frame.Visible = false
		if wasOpen and settings.onClose then
			settings.onClose()
		end
	end
	function window.isOpen(): boolean
		return frame.Visible
	end

	local close = Kit.button(
		frame,
		"X",
		UDim2.fromOffset(HEADER_HEIGHT - 4, HEADER_HEIGHT - 4),
		Kit.colors.danger,
		window.close
	)
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -2, 0, 2)
	return window
end

return Kit
