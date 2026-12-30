--!strict
-- Botão de defender: redondo, com o escudo e, na recarga, um relógio que vai se abrindo até poder defender de novo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local TextStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TextStyle"))

local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Kit = require(script.Parent:WaitForChild("Kit"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local StudUI = require(script.Parent:WaitForChild("StudUI"))

local rgb = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local SHIELD = "rbxassetid://116965577082727" -- CheckUIIcons, Item/Shield
local MENU_WIDTH = 224 -- os botões da direita (Hud), antes da escala da tela
local SIZE = 124 -- pixels do desenho
local MIN_SCALE = 0.74 -- menor que isso, fica pequeno para o dedo
local LIP = 7 -- espessura do botão
local SHADE = rgb(8, 12, 34)
local SHADE_TRANSPARENCY = 0.3
local RESTING = rgb(150, 160, 190) -- escudo durante a recarga
local READY = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local PRESS = TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local WAVE = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local ParryButton = {}

local button: ImageButton
local body: Frame
local scale: UIScale
local shield: ImageLabel
local rays: ImageLabel
local dial: Frame
local halves: { UIGradient } = {} -- direita e esquerda
local hand: Frame
local wave: Frame
local waveStroke: UIStroke
local mouseHint: Frame
local padHint: Frame
local resting = false

local function circle(parent: Instance, name: string, size: UDim2, z: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = size
	frame.BorderSizePixel = 0
	frame.ZIndex = z
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame
	frame.Parent = parent
	return frame
end

local function addGradient(parent: GuiObject, top: Color3, bottom: Color3)
	parent.BackgroundColor3 = WHITE
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(top, bottom)
	gradient.Rotation = 90
	gradient.Parent = parent
end

-- Metade da sombra do relógio: um círculo inteiro, cortado ao meio, cujo degradê gira.
local function addHalf(right: boolean)
	local clip = Instance.new("Frame")
	clip.Name = if right then "Right" else "Left"
	clip.BackgroundTransparency = 1
	clip.ClipsDescendants = true
	clip.Position = UDim2.fromScale(if right then 0.5 else 0, 0)
	clip.Size = UDim2.fromScale(0.5, 1)
	clip.Parent = dial
	local disc = circle(clip, "Shade", UDim2.fromScale(2, 1), 1)
	disc.Position = UDim2.fromScale(if right then 0 else 1, 0.5)
	disc.BackgroundColor3 = SHADE
	local gradient = Instance.new("UIGradient")
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.499, 1),
		NumberSequenceKeypoint.new(0.501, SHADE_TRANSPARENCY),
		NumberSequenceKeypoint.new(1, SHADE_TRANSPARENCY),
	})
	gradient.Parent = disc
	table.insert(halves, gradient)
end

-- `progress`: de 0 (acabou de defender) a 1 (pronto). A sombra se abre no sentido do relógio, a partir do alto.
local function setDial(progress: number)
	local angle = progress * 360
	halves[1].Rotation = math.min(angle, 180)
	halves[2].Rotation = math.max(angle, 180)
	hand.Rotation = angle
end

local function newHint(name: string, size: Vector2): Frame
	local hint = Instance.new("Frame")
	hint.Name = name
	hint.AnchorPoint = Vector2.new(0.5, 0.5)
	hint.Position = UDim2.new(1, -14, 0, 14)
	hint.Size = UDim2.fromOffset(size.X, size.Y)
	hint.ZIndex = 12
	hint.Visible = false
	MenuKit.corner(hint, 14)
	MenuKit.stroke(hint, MenuKit.outline, 3)
	addGradient(hint, WHITE, rgb(205, 215, 235))
	hint.Parent = body
	return hint
end

-- Um mouse com o botão direito aceso: dispensa explicar por escrito.
local function addMouseHint()
	mouseHint = newHint("Mouse", Vector2.new(32, 44))
	local key = Instance.new("Frame")
	key.BackgroundColor3 = rgb(255, 130, 35)
	key.BorderSizePixel = 0
	key.Position = UDim2.new(0.5, 1, 0, 2)
	key.Size = UDim2.new(0.5, -3, 0.42, 0)
	key.ZIndex = 13
	MenuKit.corner(key, 9)
	key.Parent = mouseHint
	for _, line in { { UDim2.new(0.5, -1, 0, 0), UDim2.new(0, 2, 0.46, 0) }, { UDim2.fromScale(0, 0.46), UDim2.new(1, 0, 0, 2) } } do
		local part = Instance.new("Frame")
		part.BackgroundColor3 = MenuKit.outline
		part.BorderSizePixel = 0
		part.Position, part.Size = line[1], line[2]
		part.ZIndex = 14
		part.Parent = mouseHint
	end
end

local function addText(parent: GuiObject, text: string, size: number, z: number): TextLabel
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.Text = text
	label.TextSize = size
	label.ZIndex = z
	TextStyle.apply(label, HudKit.colors.white)
	label.Parent = parent
	return label
end

local function celebrate()
	scale.Scale = 1.18
	TweenService:Create(scale, READY, { Scale = 1 }):Play()
	wave.Size = UDim2.fromScale(1, 1)
	waveStroke.Transparency = 0
	TweenService:Create(wave, WAVE, { Size = UDim2.fromScale(1.5, 1.5) }):Play()
	TweenService:Create(waveStroke, WAVE, { Transparency = 1 }):Play()
end

-- Devolve o botão, para o toque ser ligado à ação.
function ParryButton.create(): GuiButton
	button = Instance.new("ImageButton")
	button.Name = "Parry"
	button.BackgroundTransparency = 1
	button.AutoButtonColor = false
	button.Size = UDim2.fromOffset(SIZE, SIZE)
	-- À esquerda do botão de pular e dos botões do menu, e acima do tempo até a noite.
	button.AnchorPoint = Vector2.new(1, 1)
	HudKit.onResize(function()
		button.Position = UDim2.new(1, -math.max(126, MENU_WIDTH * HudKit.getScale() + 26), 1, -76)
	end)
	button.Visible = false
	HudKit.scale(button, MIN_SCALE)

	body = Instance.new("Frame")
	body.Name = "Body"
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.Size = UDim2.fromScale(1, 1)
	body.Parent = button
	scale = Instance.new("UIScale")
	scale.Parent = body

	local base = circle(body, "Lip", UDim2.fromScale(1, 1), 1)
	base.Position = UDim2.new(0.5, 0, 0.5, LIP)
	addGradient(base, rgb(20, 70, 170), rgb(12, 36, 105))
	MenuKit.stroke(base, MenuKit.outline, 4)
	local face = circle(body, "Face", UDim2.fromScale(1, 1), 2)
	addGradient(face, rgb(120, 215, 255), rgb(35, 105, 240))
	MenuKit.stroke(face, MenuKit.outline, 4)
	local ring = circle(body, "Ring", UDim2.new(1, -12, 1, -12), 4)
	ring.BackgroundTransparency = 1
	MenuKit.stroke(ring, WHITE, 4, 0.25)

	rays = StudUI.Sunburst(body, SIZE * 0.92, { Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3, Transparency = 0.6 })
	shield = HudKit.icon(body, SHIELD, 84)
	shield.AnchorPoint = Vector2.new(0.5, 0.5)
	shield.Position = UDim2.new(0.5, 0, 0.5, -7)
	shield.Rotation = -8
	shield.ZIndex = 5

	dial = Instance.new("Frame")
	dial.Name = "Dial"
	dial.AnchorPoint = Vector2.new(0.5, 0.5)
	dial.BackgroundTransparency = 1
	dial.Position = UDim2.fromScale(0.5, 0.5)
	dial.Size = UDim2.fromScale(1, 1)
	dial.Visible = false
	dial.ZIndex = 6
	dial.Parent = body
	addHalf(true)
	addHalf(false)
	hand = Instance.new("Frame")
	hand.Name = "Hand"
	hand.AnchorPoint = Vector2.new(0.5, 0.5)
	hand.BackgroundTransparency = 1
	hand.Position = UDim2.fromScale(0.5, 0.5)
	hand.Size = UDim2.fromScale(1, 1)
	hand.ZIndex = 3
	hand.Parent = dial
	local pointer = Instance.new("Frame")
	pointer.AnchorPoint = Vector2.new(0.5, 0)
	pointer.BackgroundColor3 = WHITE
	pointer.BorderSizePixel = 0
	pointer.Position = UDim2.fromScale(0.5, 0.02)
	pointer.Size = UDim2.new(0, 5, 0.48, 0)
	MenuKit.corner(pointer, 3)
	pointer.Parent = hand

	wave = circle(body, "Wave", UDim2.fromScale(1, 1), 1)
	wave.BackgroundTransparency = 1
	waveStroke = MenuKit.stroke(wave, rgb(170, 230, 255), 6, 1)

	local label = addText(body, "PARRY", 32, 10)
	label.Position = UDim2.new(0.5, 0, 1, -8)
	addMouseHint()
	padHint = newHint("Gamepad", Vector2.new(46, 36))
	addText(padHint, "L2", 24, 13).Position = UDim2.fromScale(0.5, 0.5)

	button.MouseEnter:Connect(function()
		TweenService:Create(scale, PRESS, { Scale = 1.06 }):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(scale, PRESS, { Scale = 1 }):Play()
	end)
	button.Parent = Kit.screen("Parry", 5)
	return button
end

-- `progress`: parte da recarga que já passou; 1 = pronto.
function ParryButton.update(visible: boolean, progress: number)
	button.Visible = visible
	local waiting = progress < 1
	if waiting ~= resting then
		resting = waiting
		dial.Visible = waiting
		shield.ImageColor3 = if waiting then RESTING else WHITE
		rays.Visible = not waiting
		if waiting then
			scale.Scale = 0.86
			TweenService:Create(scale, READY, { Scale = 1 }):Play()
		elseif visible then
			celebrate()
		end
	end
	if not visible then
		return
	end
	if waiting then
		setDial(progress)
	else
		rays.Rotation = os.clock() * 25 % 360
	end
	local input = UserInputService.PreferredInput
	mouseHint.Visible = input == Enum.PreferredInput.KeyboardAndMouse
	padHint.Visible = input == Enum.PreferredInput.Gamepad
end

return ParryButton
