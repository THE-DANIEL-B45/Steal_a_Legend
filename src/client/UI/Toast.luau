--!strict
-- Avisos curtos que somem sozinhos. Os de ganho têm a cor e o ícone do que o jogador ganhou; os outros são escuros e sem ícone.
local TweenService = game:GetService("TweenService")

local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local Translate = require(script.Parent:WaitForChild("Translate"))

local VISIBLE_SECONDS = 4
local MAX_VISIBLE = 3
local WIDTH = 380
local ICON = 46
local EDGE = 8
local CORNER = 14
local SCALE = 0.75 -- do aviso inteiro
local OPEN = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local CLOSE = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

-- O segundo valor de `Notify` (Remotes). `gift`: vários prêmios juntos.
local LOOKS: { [string]: { theme: string, icon: string } } = {
	money = { theme = "green", icon = MenuKit.icons.money },
	diamonds = { theme = "teal", icon = MenuKit.icons.diamond },
	velocidade = { theme = "blue", icon = MenuKit.icons.velocidade },
	egg = { theme = "orange", icon = MenuKit.icons.egg },
	creature = { theme = "pink", icon = MenuKit.icons.paw },
	boost = { theme = "orange", icon = MenuKit.icons.boost },
	party = { theme = "cosmic", icon = MenuKit.icons.star },
	gift = { theme = "purple", icon = MenuKit.icons.gift },
	rebirth = { theme = "pink", icon = Icons.rebirth },
	done = { theme = "green", icon = MenuKit.icons.check },
}

local Toast = {}

local container: Frame
local visible: { Frame } = {}

local function remove(frame: Frame)
	local index = table.find(visible, frame)
	if index then
		table.remove(visible, index)
		local tween = TweenService:Create(frame:FindFirstChildOfClass("UIScale") :: UIScale, CLOSE, { Scale = 0 })
		tween.Completed:Once(function()
			frame:Destroy()
		end)
		tween:Play()
	end
end

function Toast.start()
	container = Instance.new("Frame")
	container.Name = "Toasts"
	container.BackgroundTransparency = 1
	container.AnchorPoint = Vector2.new(0.5, 1)
	-- Acima do botão de pular e da barra de itens.
	container.Position = UDim2.new(0.5, 0, 1, -100)
	container.Size = UDim2.fromScale(0.9, 0)
	container.AutomaticSize = Enum.AutomaticSize.Y
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(WIDTH, math.huge)
	limit.Parent = container
	Kit.stack(container, Kit.gap)
	container.Parent = Kit.screen("Toasts", 20)
end

-- `lookName`: uma chave de LOOKS, para o que o jogador ganhou.
function Toast.show(message: string, lookName: string?)
	if #visible >= MAX_VISIBLE then
		remove(visible[1])
	end
	local look = if lookName then LOOKS[lookName] else nil
	local frame = Instance.new("Frame")
	frame.Name = "Toast"
	frame.Size = UDim2.fromScale(1, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = if look then 0 else 0.1
	MenuKit.corner(frame, CORNER)
	MenuKit.stroke(frame, MenuKit.outline, 3)
	local fill = Instance.new("UIGradient")
	fill.Name = "Fill"
	fill.Rotation = 90
	fill.Parent = frame
	MenuKit.setTheme(frame, if look then look.theme else "night")
	Kit.pad(frame, EDGE)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, EDGE)
	layout.Parent = frame

	if look then
		local icon = MenuKit.image(frame, look.icon, { size = Vector2.new(ICON, ICON), rotation = -8 })
		icon.LayoutOrder = 0
	end
	local label = Kit.text(frame, "", Kit.textSize.normal)
	label.Size = UDim2.new(1, if look then -ICON - EDGE else 0, 0, 0)
	Translate.set(label, message)

	local scale = Instance.new("UIScale")
	scale.Scale = SCALE * 0.6
	scale.Parent = frame
	Kit.attach(frame, container)
	TweenService:Create(scale, OPEN, { Scale = SCALE }):Play()
	table.insert(visible, frame)
	task.delay(VISIBLE_SECONDS, remove, frame)
end

return Toast
