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

local HudKit = {}

-- Degradês, de cima para baixo.
HudKit.colors = table.freeze({
	white = { rgb(255, 255, 255), rgb(225, 230, 240) },
	money = { rgb(165, 255, 130), rgb(45, 205, 80) },
	diamond = { rgb(150, 240, 255), rgb(50, 170, 245) },
	bonus = { rgb(255, 235, 130), rgb(255, 175, 40) },
	event = { rgb(190, 255, 170), rgb(90, 225, 120) },
	night = { rgb(255, 255, 255), rgb(195, 210, 255) },
	warning = { rgb(255, 205, 120), rgb(255, 120, 50) },
})

function HudKit.getScale(): number
	local camera = Workspace.CurrentCamera
	local view = if camera then camera.ViewportSize else DESIGN_SIZE
	return math.clamp(math.min(view.X / DESIGN_SIZE.X, view.Y / DESIGN_SIZE.Y), MIN_SCALE, MAX_SCALE)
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
function HudKit.card(name: string, size: Vector2, gradient: string | ColorSequence): Card
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(size.X, size.Y)
	frame.Visible = false
	HudKit.scale(frame, CARD_MIN_SCALE, size.X)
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

-- Aviso de uma ou duas linhas, com o ícone saindo pela esquerda. `outline` é um tom escuro da cor do fundo.
function HudKit.alert(name: string, icon: string, gradient: string | ColorSequence, outline: Color3): Alert
	local card = HudKit.card(name, ALERT_SIZE, gradient)
	StudUI.Image(card.panel, icon, {
		Size = UDim2.fromOffset(86, 86),
		Position = UDim2.fromOffset(34, 34),
		Rotation = -10,
	})
	local label = StudUI.Text(card.panel, "", {
		Max = 26, -- encolhe para o texto caber
		Size = UDim2.fromOffset(ALERT_SIZE.X - 104, ALERT_SIZE.Y - 12),
		Position = UDim2.fromOffset(86, ALERT_SIZE.Y / 2),
		AnchorPoint = Vector2.new(0, 0.5),
		Stroke = outline,
		Thickness = 3,
	})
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

return HudKit
