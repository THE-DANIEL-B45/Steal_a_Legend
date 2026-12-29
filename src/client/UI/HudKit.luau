--!strict
-- Peças da tela principal: textos com contorno, soltos sobre o jogo, e botões que são só o ícone.
-- As medidas são de uma tela com 980 de altura; HudKit.scale encolhe tudo junto nas menores.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local TextStyle = require(ReplicatedStorage.Shared:WaitForChild("TextStyle"))

local StudUI = require(script.Parent:WaitForChild("StudUI"))

local DESIGN_SIZE = Vector2.new(1000, 980)
local MIN_SCALE, MAX_SCALE = 0.5, 1.2 -- abaixo disso, os botões ficam pequenos para o dedo
local CELL = Vector2.new(112, 126)
local ICON_PIXELS = 92
local BADGE_PIXELS = 40
local CARD_MIN_SCALE = 0.62 -- menor que isso, os botões e as letras ficam pequenos no celular
local ALERT_SIZE = Vector2.new(560, 72)
local REMINDER_SIZE = Vector2.new(430, 56) -- aviso que fica muito tempo na tela
local REMINDER_MIN_SCALE = 0.5
local CARD_ICON = 86
local SHORT_SCREEN = 620 -- em pixels: celular deitado
local DRAWER_SIZE = Vector2.new(460, 92)
local DRAWER_CLOSED = UDim2.new(0.5, -760, 0.5, 0) -- fora da tela, à esquerda
local DRAWER_IN = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local DRAWER_OUT = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local NOTE_WIDTH = 62 -- texto curto no canto direito, como "2/7"
local OPEN = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local PRESS = TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local rgb = Color3.fromRGB

export type IconButton = {
	setBadge: (text: string?) -> (), -- nil esconde
}

-- Cartão colorido do topo da tela, que aparece com um salto.
export type Card = {
	frame: Frame, -- o que se posiciona
	panel: Frame, -- onde vai o conteúdo
	setVisible: (visible: boolean) -> (),
}
export type Alert = {
	frame: Frame,
	set: (text: string?) -> (), -- nil esconde
}
export type DrawerContent = { icon: string, text: string, note: string? }
export type Drawer = {
	frame: Frame,
	set: (content: DrawerContent?) -> (), -- nil fecha
}

local HudKit = {}

-- Degradês, de cima para baixo.
HudKit.colors = table.freeze({
	white = { rgb(255, 255, 255), rgb(225, 230, 240) },
	money = { rgb(165, 255, 130), rgb(45, 205, 80) },
	diamond = { rgb(150, 240, 255), rgb(50, 170, 245) },
	bonus = { rgb(255, 235, 130), rgb(255, 175, 40) },
	event = { rgb(190, 255, 170), rgb(90, 225, 120) },
	night = { rgb(255, 255, 255), rgb(195, 210, 255) },
	followed = { rgb(255, 190, 90), rgb(255, 90, 30) }, -- a Velocidade com a criatura seguidora
	warning = { rgb(255, 205, 120), rgb(255, 120, 50) },
})

function HudKit.getScale(): number
	local camera = Workspace.CurrentCamera
	local view = if camera then camera.ViewportSize else DESIGN_SIZE
	return math.clamp(math.min(view.X / DESIGN_SIZE.X, view.Y / DESIGN_SIZE.Y), MIN_SCALE, MAX_SCALE)
end

-- Celular deitado: falta altura, e nada pode ficar no meio da tela.
function HudKit.isShort(): boolean
	local camera = Workspace.CurrentCamera
	return camera ~= nil and camera.ViewportSize.Y < SHORT_SCREEN
end

-- Chama `callback` agora e sempre que a tela mudar de tamanho.
function HudKit.onResize(callback: () -> ())
	callback()
	local camera = Workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(callback)
	end
end

-- `minimum`: para o que não pode encolher tanto. `width`: nunca passa da largura da tela.
function HudKit.scale(object: GuiObject, minimum: number?, width: number?)
	local scale = Instance.new("UIScale")
	scale.Parent = object
	HudKit.onResize(function()
		local value = math.max(HudKit.getScale(), minimum or 0)
		local camera = Workspace.CurrentCamera
		if width and camera then
			value = math.min(value, (camera.ViewportSize.X - 20) / width)
		end
		scale.Scale = value
	end)
end

-- Grupo invisível que cresce conforme os filhos.
function HudKit.group(parent: Instance, name: string, direction: Enum.FillDirection, gap: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.AutomaticSize = Enum.AutomaticSize.XY
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = direction
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, gap)
	if direction == Enum.FillDirection.Horizontal then
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
	end
	layout.Parent = frame
	frame.Parent = parent
	return frame
end

function HudKit.text(parent: Instance, text: string, size: number, colors: { Color3 }): TextLabel
	local label = Instance.new("TextLabel")
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.TextSize = size
	label.Text = text
	TextStyle.apply(label, colors)
	label.Parent = parent
	return label
end

function HudKit.icon(parent: Instance, image: string, pixels: number): ImageLabel
	local icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Image = image
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Size = UDim2.fromOffset(pixels, pixels)
	icon.Parent = parent
	return icon
end

-- Cresce com o mouse em cima e afunda ao apertar.
function HudKit.bounce(button: GuiButton, target: GuiObject)
	local scale = target:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent = target
	local function to(value: number)
		return function()
			TweenService:Create(scale, PRESS, { Scale = value }):Play()
		end
	end
	button.MouseEnter:Connect(to(1.08))
	button.MouseLeave:Connect(to(1))
	button.MouseButton1Down:Connect(to(0.9))
	button.MouseButton1Up:Connect(to(1))
end

function HudKit.menu(parent: Instance, name: string, columns: number): Frame
	local menu = Instance.new("Frame")
	menu.Name = name
	menu.BackgroundTransparency = 1
	menu.AutomaticSize = Enum.AutomaticSize.Y
	menu.Size = UDim2.fromOffset(CELL.X * columns, 0)
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(CELL.X, CELL.Y)
	grid.CellPadding = UDim2.new()
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = menu
	menu.Parent = parent
	return menu
end

-- Ícone com o nome embaixo e um círculo de aviso no canto. O toque vale na célula inteira.
function HudKit.iconButton(parent: Instance, image: string, text: string, onActivated: () -> ()): IconButton
	local button = Instance.new("ImageButton")
	button.Name = text
	button.BackgroundTransparency = 1
	button.Activated:Connect(onActivated)

	local icon = HudKit.icon(button, image, ICON_PIXELS)
	icon.AnchorPoint = Vector2.new(0.5, 0)
	icon.Position = UDim2.new(0.5, 0, 0, 2)
	HudKit.bounce(button, icon)

	local label = HudKit.text(button, text, 23, HudKit.colors.white)
	label.AnchorPoint = Vector2.new(0.5, 1)
	label.Position = UDim2.new(0.5, 0, 1, -2)

	local badge = Instance.new("Frame")
	badge.Name = "Badge"
	badge.AnchorPoint = Vector2.new(0.5, 0.5)
	badge.Position = UDim2.new(1, -20, 0, 18)
	badge.Size = UDim2.fromOffset(BADGE_PIXELS, BADGE_PIXELS)
	badge.BackgroundColor3 = rgb(45, 175, 85)
	badge.Visible = false
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = badge
	local border = Instance.new("UIStroke")
	border.Color = rgb(20, 60, 35)
	border.Thickness = 3
	border.Parent = badge
	local count = HudKit.text(badge, "", 24, HudKit.colors.white)
	count.AnchorPoint = Vector2.new(0.5, 0.5)
	count.Position = UDim2.fromScale(0.5, 0.5)
	badge.Parent = button

	button.Parent = parent
	return {
		setBadge = function(value: string?)
			badge.Visible = value ~= nil
			count.Text = value or ""
		end,
	}
end

-- `gradient`: nome de StudUI.PanelThemes ou um ColorSequence.
function HudKit.card(name: string, size: Vector2, gradient: string | ColorSequence, minimum: number?): Card
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(size.X, size.Y)
	frame.Visible = false
	HudKit.scale(frame, minimum or CARD_MIN_SCALE, size.X)
	local panel: Frame = StudUI.StudPanel(frame, {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Gradient = gradient,
	})
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	return {
		frame = frame,
		panel = panel,
		setVisible = function(visible: boolean)
			if visible and not frame.Visible then
				scale.Scale = 0.8
				TweenService:Create(scale, OPEN, { Scale = 1 }):Play()
			end
			frame.Visible = visible
		end,
	}
end

-- Ícone saindo pela esquerda, texto que encolhe para caber e, no canto direito, espaço para um texto curto.
local function fillCard(panel: Frame, size: Vector2, icon: string, noteWidth: number, outline: Color3): (ImageLabel, TextLabel, TextLabel)
	local pixels = math.min(CARD_ICON, size.Y * 1.2)
	local image = StudUI.Image(panel, icon, {
		Size = UDim2.fromOffset(pixels, pixels),
		Position = UDim2.fromOffset(34, size.Y / 2 - 2),
		Rotation = -10,
	})
	local label = StudUI.Text(panel, "", {
		Max = 26,
		Size = UDim2.fromOffset(size.X - 104 - noteWidth, size.Y - 12),
		Position = UDim2.fromOffset(86, size.Y / 2),
		AnchorPoint = Vector2.new(0, 0.5),
		Stroke = outline,
		Thickness = 3,
	})
	local note = StudUI.Text(panel, "", {
		Max = 30,
		Size = UDim2.fromOffset(NOTE_WIDTH, size.Y - 12),
		Position = UDim2.fromOffset(size.X - 12, size.Y / 2),
		AnchorPoint = Vector2.new(1, 0.5),
		Stroke = outline,
		Thickness = 3,
	})
	return image, label, note
end

-- Aviso de uma ou duas linhas no topo da tela. `outline` é um tom escuro da cor do fundo.
-- `reminder`: menor, para o que fica muito tempo na tela.
function HudKit.alert(name: string, icon: string, gradient: string | ColorSequence, outline: Color3, reminder: boolean?): Alert
	local size = if reminder then REMINDER_SIZE else ALERT_SIZE
	local card = HudKit.card(name, size, gradient, if reminder then REMINDER_MIN_SCALE else nil)
	local _, label = fillCard(card.panel, size, icon, 0, outline)
	return {
		frame = card.frame,
		set = function(text: string?)
			if text then
				label.Text = text
			end
			card.setVisible(text ~= nil)
		end,
	}
end

-- Aviso que entra da esquerda como uma gaveta e sai de volta. Quando o conteúdo muda, o cartão sai e outro entra,
-- para o jogador perceber. Espera a tela estar visível, para a troca nunca acontecer escondida.
function HudKit.drawer(name: string, gradient: string | ColorSequence, outline: Color3, hasNote: boolean): Drawer
	local card = HudKit.card(name, DRAWER_SIZE, gradient)
	local frame, panel = card.frame, card.panel
	local image, label, note = fillCard(panel, DRAWER_SIZE, "", if hasNote then NOTE_WIDTH + 16 else 0, outline)
	panel.Position = DRAWER_CLOSED

	local wanted: DrawerContent?, shown: DrawerContent? = nil, nil
	local moving = false

	local function slide(info: TweenInfo, position: UDim2)
		local tween = TweenService:Create(panel, info, { Position = position })
		tween:Play()
		tween.Completed:Wait()
	end

	local function move()
		moving = true
		while shown ~= wanted do
			local screen = frame:FindFirstAncestorOfClass("ScreenGui")
			while screen and not screen.Enabled do
				screen:GetPropertyChangedSignal("Enabled"):Wait()
			end
			if shown then
				slide(DRAWER_OUT, DRAWER_CLOSED)
			end
			local content = wanted
			shown = content
			frame.Visible = content ~= nil
			if content then
				image.Image, label.Text, note.Text = content.icon, content.text, content.note or ""
				slide(DRAWER_IN, UDim2.fromScale(0.5, 0.5))
			end
		end
		moving = false
	end

	return {
		frame = frame,
		set = function(content: DrawerContent?)
			local old = wanted
			if old and content and old.text == content.text and old.icon == content.icon and old.note == content.note then
				return
			end
			wanted = content
			if not moving then
				task.spawn(move)
			end
		end,
	}
end

return HudKit
