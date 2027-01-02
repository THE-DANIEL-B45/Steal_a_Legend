--!strict
-- Janelas e listas simples. As telas mais desenhadas montam o conteúdo com o MenuKit.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Hotbar = require(script.Parent:WaitForChild("Hotbar"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local StudUI = require(script.Parent:WaitForChild("StudUI"))

local FONT: Font = StudUI.Fonts.Heavy
local HEADER_HEIGHT = 84
local MARGIN = 0.95 -- parte da tela que uma janela pode ocupar
local MAX_SCALE = 1.25
local LIST_MIN_SCALE = 0.75 -- as janelas de lista param aqui e ficam mais baixas, para a letra não sumir
local OPEN = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local ROW_BUTTON = Vector2.new(112, 48)

export type Window = {
	title: TextLabel,
	header: Frame, -- espaço livre à direita do título
	size: Vector2, -- do conteúdo, no desenho
	body: ScrollingFrame,
	open: () -> (),
	close: () -> (),
	isOpen: () -> boolean,
	footer: Frame?, -- fixo embaixo, com footerHeight
}
-- O que outro módulo precisa para abrir e fechar uma janela.
export type Handle = { open: () -> (), close: () -> (), isOpen: () -> boolean }
export type WindowOptions = {
	maxSize: Vector2?,
	icon: string?,
	theme: MenuKit.Theme?, -- do cabeçalho
	drawn: boolean?, -- tamanho fixo e conteúdo posicionado por quem chama; encolhe inteira para caber
	scroll: boolean?, -- com `drawn`: o conteúdo rola
	bare: boolean?, -- sem cabeçalho nem fundo: só o X, por cima do conteúdo, que ocupa tudo
	footerHeight: number?,
	onClose: (() -> ())?, -- pelo X, por outra janela ou pelo código
}

local Kit = {}

Kit.colors = table.freeze({
	panel = Color3.fromRGB(35, 38, 52),
	row = Color3.fromRGB(62, 67, 92),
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
-- Fundo escuro. O quadro, e não a tela dele: no fim de uma cena de câmera, Cinema liga de novo as telas que escondeu,
-- mesmo que a janela tenha fechado durante a cena.
local shadeOf: Frame?
local openWindow: Window?

local created = 0

-- A ordem de criação define a ordem na tela.
function Kit.attach(object: GuiObject, parent: Instance)
	created += 1
	object.LayoutOrder = created
	object.Parent = parent
end

local function round(object: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = object
end

local function outlineText(object: GuiObject)
	local stroke = Instance.new("UIStroke")
	stroke.Color = MenuKit.outline
	stroke.Thickness = 2
	stroke.Parent = object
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
	Kit.attach(frame, parent)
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
	Kit.attach(frame, parent)
	return frame
end

-- Ocupa a largura do pai e cresce conforme o texto.
function Kit.text(parent: Instance, text: string, size: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.FontFace = FONT
	label.TextSize = size
	label.TextColor3 = Kit.colors.text
	label.TextWrapped = true
	label.Text = text
	outlineText(label)
	Kit.attach(label, parent)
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
	button.FontFace = FONT
	button.TextSize = Kit.textSize.normal
	button.TextColor3 = Kit.colors.text
	button.TextWrapped = true
	button.Text = text
	round(button)
	outlineText(button)
	MenuKit.stroke(button, MenuKit.outline, 3)
	local shade = Instance.new("UIGradient")
	shade.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(190, 190, 205))
	shade.Rotation = 90
	shade.Parent = button
	button.Activated:Connect(onActivated)
	Kit.attach(button, parent)
	return button
end

export type RowButton = { text: string, color: Color3, onActivated: (TextButton) -> () }

-- Linha de lista: textos à esquerda, depois de `leftSpace` pixels, e ações empilhadas à direita. Devolve o
-- texto de detalhes e a linha.
function Kit.row(
	parent: Instance,
	title: string,
	details: string,
	buttons: { RowButton },
	leftSpace: number
): (TextLabel, Frame)
	local row = Kit.panel(parent, UDim2.fromScale(1, 0))
	row.BackgroundColor3 = Kit.colors.row
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.BackgroundTransparency = 0
	MenuKit.stroke(row, MenuKit.outline, 3)
	Kit.pad(row, Kit.gap)

	local texts = Instance.new("Frame")
	texts.BackgroundTransparency = 1
	texts.Position = UDim2.fromOffset(leftSpace, 0)
	texts.Size = UDim2.new(1, -leftSpace - (if #buttons > 0 then ROW_BUTTON.X + Kit.gap else 0), 0, ROW_BUTTON.Y)
	texts.AutomaticSize = Enum.AutomaticSize.Y
	Kit.stack(texts, 2)
	texts.Parent = row
	local titleLabel = Kit.text(texts, title, Kit.textSize.normal)
	local detailsLabel = Kit.text(texts, details, Kit.textSize.small)
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	detailsLabel.TextXAlignment = Enum.TextXAlignment.Left

	for index, info in buttons do
		local action: TextButton
		action = Kit.button(row, info.text, UDim2.fromOffset(ROW_BUTTON.X, ROW_BUTTON.Y), info.color, function()
			info.onActivated(action)
		end)
		action.AnchorPoint = Vector2.new(1, 0)
		action.Position = UDim2.new(1, 0, 0, (index - 1) * (ROW_BUTTON.Y + Kit.gap))
		action.TextSize = Kit.textSize.small
	end
	return detailsLabel, row
end

-- Destrói o conteúdo criado, mantendo layout e margens.
function Kit.clear(container: GuiObject)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- Com uma janela aberta, escurece o jogo e esconde a barra de itens.
local function setBackdrop(visible: boolean)
	if shadeOf then
		shadeOf.Visible = visible
	end
	Hotbar.setVisible(not visible)
end

-- A tela das janelas, com um fundo escuro atrás de todas elas.
local function getScreen(): ScreenGui
	if windowScreen then
		return windowScreen
	end
	local shadeScreen = Kit.screen("WindowShade", 9)
	shadeScreen.IgnoreGuiInset = true
	local shade = Instance.new("Frame")
	shade.BackgroundColor3 = Color3.fromRGB(10, 8, 25)
	shade.BackgroundTransparency = 0.45
	shade.BorderSizePixel = 0
	shade.Size = UDim2.fromScale(1, 1)
	shade.Visible = false
	shade.Parent = shadeScreen
	shadeOf = shade
	local screen = Kit.screen("Windows", 10)
	screen.IgnoreGuiInset = true -- a altura toda: no celular, a letra fica maior
	windowScreen = screen
	return screen
end

local function createHeader(frame: Frame, titleText: string, settings: WindowOptions): (Frame, TextLabel)
	local width = frame.Size.X.Offset
	local header = MenuKit.plate(frame, {
		name = "Header",
		size = Vector2.new(100, HEADER_HEIGHT),
		at = Vector2.zero,
		theme = settings.theme or "blue",
		corner = 16,
	})
	header.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
	local left = 22
	if settings.icon then
		MenuKit.image(header, settings.icon, {
			size = Vector2.new(98, 98),
			at = Vector2.new(-8, -14),
			rotation = -8,
			z = 7,
		})
		left = 98
	end
	local title = MenuKit.text(header, titleText, {
		name = "Title",
		size = Vector2.new(math.max(width - left - HEADER_HEIGHT - 10, 100), HEADER_HEIGHT - 14),
		at = Vector2.new(left, 5),
		max = 42,
		align = Enum.TextXAlignment.Left,
	})
	return header, title
end

function Kit.hasOpenWindow(): boolean
	return openWindow ~= nil
end

-- Janela central com título e conteúdo rolável. Abrir uma fecha a outra.
function Kit.window(titleText: string, options: WindowOptions?): Window
	local settings: WindowOptions = options or {}
	local footerHeight = settings.footerHeight or 0
	local size = settings.maxSize or Vector2.new(500, 580)
	local screen = getScreen()

	-- O de fora ajusta à tela; o de dentro salta ao abrir. Cada objeto aceita um UIScale só.
	local holder = Instance.new("Frame")
	holder.Name = titleText
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(size.X, size.Y)
	holder.Visible = false
	local fitScale = Instance.new("UIScale")
	fitScale.Parent = holder

	local frame = Instance.new("Frame")
	frame.Name = "Frame"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(43, 46, 64)
	frame.BorderSizePixel = 0
	frame.Active = true -- toques na janela não chegam ao jogo
	MenuKit.corner(frame, 16)
	MenuKit.stroke(frame, MenuKit.outline, 6)
	MenuKit.addStuds(frame, 16, 0.94)
	local popScale = Instance.new("UIScale")
	popScale.Parent = frame
	frame.Parent = holder

	local header, title = createHeader(holder, titleText, settings)
	if settings.bare then
		local corner = Instance.new("Frame")
		corner.Name = "Header"
		corner.BackgroundTransparency = 1
		corner.Size = header.Size
		corner.ZIndex = 20
		header:Destroy()
		header = corner
	end
	local headerHeight = if settings.bare then 0 else HEADER_HEIGHT + 4
	header.Parent = frame

	local body = Instance.new("ScrollingFrame")
	body.Position = UDim2.fromOffset(0, headerHeight)
	body.Size = UDim2.new(1, 0, 1, -headerHeight - footerHeight)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.ScrollBarThickness = 10
	body.ScrollBarImageColor3 = Color3.fromRGB(130, 138, 170)
	body.ScrollingDirection = Enum.ScrollingDirection.Y
	body.CanvasSize = UDim2.new()
	body.ZIndex = 2
	if settings.drawn and not settings.scroll then
		body.ScrollingEnabled = false
		body.ScrollBarThickness = 0
		body.ClipsDescendants = false -- selos e botões podem passar da borda
	else
		body.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Kit.pad(body, 14)
		Kit.stack(body, 12)
	end
	body.Parent = frame

	local window = {} :: Window
	window.title = title
	window.header = header
	window.size = Vector2.new(size.X, size.Y - headerHeight - footerHeight)
	window.body = body
	if footerHeight > 0 then
		local footer = Instance.new("Frame")
		footer.BackgroundTransparency = 1
		footer.AnchorPoint = Vector2.new(0, 1)
		footer.Position = UDim2.fromScale(0, 1)
		footer.Size = UDim2.new(1, 0, 0, footerHeight)
		footer.ZIndex = 3
		if not settings.drawn then
			Kit.pad(footer, Kit.gap)
		end
		footer.Parent = frame
		window.footer = footer
	end

	local function fit()
		local available = screen.AbsoluteSize * MARGIN
		local scale = math.min(available.X / size.X, available.Y / size.Y, MAX_SCALE)
		if not settings.drawn then
			scale = math.max(scale, LIST_MIN_SCALE)
			holder.Size = UDim2.fromOffset(math.min(size.X, available.X / scale), math.min(size.Y, available.Y / scale))
		end
		fitScale.Scale = scale
	end
	fit()
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	function window.open()
		if openWindow and openWindow ~= window then
			openWindow.close()
		end
		openWindow = window
		if not holder.Visible then
			popScale.Scale = 0.8
			TweenService:Create(popScale, OPEN, { Scale = 1 }):Play()
		end
		holder.Visible = true
		setBackdrop(true)
	end
	function window.close()
		if openWindow == window then
			openWindow = nil
			setBackdrop(false)
		end
		local wasOpen = holder.Visible
		holder.Visible = false
		if wasOpen and settings.onClose then
			settings.onClose()
		end
	end
	function window.isOpen(): boolean
		return holder.Visible
	end

	local close = MenuKit.button(header, {
		name = "Close",
		size = Vector2.new(62, 62),
		theme = "red",
		text = "X",
		max = 40,
		z = 8,
		onActivated = window.close,
	})
	close.frame.Position = UDim2.new(1, -44, 0.5, 0)
	holder.Parent = screen
	return window
end

-- Espaço de altura fixa em uma janela que rola, para posicionar peças do MenuKit dentro.
function Kit.page(window: Window, height: number): (Frame, number)
	local width = window.size.X - 28
	local page = Instance.new("Frame")
	page.BackgroundTransparency = 1
	page.Size = UDim2.fromOffset(width, height)
	page.ZIndex = 2
	Kit.attach(page, window.body)
	return page, width
end

return Kit
