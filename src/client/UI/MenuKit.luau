--!strict
-- Peças das janelas: placas coloridas com relevo, raios girando, botões grandes, etiquetas e barras.
-- As medidas são em pixels do desenho, a partir do canto de cima; Kit.window encolhe a janela inteira.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local AmuletConfig = require(ReplicatedStorage.Shared.Config.AmuletConfig)
local HatchShowConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("HatchShowConfig"))

local StudUI = require(script.Parent:WaitForChild("StudUI"))

local rgb = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local PRESS = TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local LETTER_WIDTH = 0.72 -- parte do tamanho da letra; maiúscula larga, para sobrar espaço
local VISIBLE_CHECK_SECONDS = 0.1
local CONFIRM_SECONDS = 3

export type Place = {
	name: string?,
	size: Vector2,
	at: Vector2?, -- canto de cima, à esquerda; sem isto, quem posiciona é o layout do pai
	z: number?,
}
export type PlateOptions = Place & {
	theme: Theme,
	corner: number?,
	outline: number?,
	studs: boolean?, -- padrão: true
	rays: boolean?,
}
export type Theme = string | { Color3 }
export type TextOptions = Place & {
	max: number, -- encolhe para caber
	color: Color3?,
	colors: { Color3 }?, -- degradê, de cima para baixo
	align: Enum.TextXAlignment?,
	rotation: number?,
	rich: boolean?,
	outline: number?,
}
export type ButtonOptions = Place & {
	theme: Theme,
	text: string,
	max: number?,
	icon: string?,
	confirmText: string?, -- só em confirmButton
	onActivated: () -> (),
}
export type Button = {
	frame: ImageButton,
	set: (text: string, theme: Theme, enabled: boolean, icon: string?) -> (),
	setPulse: (pulse: boolean) -> (),
}

local MenuKit = {}

MenuKit.outline = rgb(18, 17, 28)
MenuKit.dark = { rgb(37, 40, 56), rgb(27, 29, 42) } -- fundo dentro das janelas
MenuKit.themes = table.freeze({
	green = { rgb(150, 235, 95), rgb(50, 175, 65) },
	blue = { rgb(95, 195, 255), rgb(40, 115, 235) },
	purple = { rgb(205, 140, 255), rgb(125, 60, 225) },
	orange = { rgb(255, 210, 80), rgb(240, 130, 35) },
	pink = { rgb(255, 150, 205), rgb(225, 60, 135) },
	red = { rgb(255, 120, 110), rgb(210, 40, 55) },
	teal = { rgb(120, 240, 215), rgb(25, 160, 155) },
	gray = { rgb(135, 140, 160), rgb(82, 86, 106) },
	slate = { rgb(74, 80, 108), rgb(52, 56, 80) },
	night = { rgb(37, 40, 56), rgb(27, 29, 42) },
	gold = { rgb(255, 238, 110), rgb(255, 165, 20) },
	cosmic = { rgb(120, 60, 255), rgb(240, 60, 190), rgb(255, 160, 50) },
	exclusive = { rgb(70, 215, 235), rgb(120, 110, 250), rgb(240, 100, 195) },
	storm = { rgb(90, 130, 255), rgb(60, 45, 170) },
	eclipse = { rgb(150, 35, 70), rgb(45, 15, 60) },
}) :: { [string]: { Color3 } }
MenuKit.rarityThemes = table.freeze({
	["Comum"] = { rgb(175, 182, 200), rgb(110, 116, 138) },
	["Incomum"] = { rgb(120, 230, 110), rgb(35, 160, 75) },
	["Raro"] = { rgb(85, 160, 255), rgb(35, 80, 215) },
	["Épico"] = { rgb(225, 105, 255), rgb(135, 40, 215) },
	["Lendário"] = { rgb(255, 220, 65), rgb(245, 135, 20) },
	["Mítico"] = { rgb(255, 115, 95), rgb(205, 25, 85) },
	["Exclusiva"] = { rgb(70, 215, 235), rgb(120, 110, 250), rgb(240, 100, 195) },
}) :: { [string]: { Color3 } }
MenuKit.colors = table.freeze({
	white = WHITE,
	money = rgb(150, 255, 125),
	diamond = rgb(140, 225, 255),
	gold = rgb(255, 225, 90),
	velocidade = rgb(200, 195, 255),
	warning = rgb(255, 135, 120),
	soft = rgb(205, 210, 228),
})
-- Biblioteca CheckUIIcons.
MenuKit.icons = table.freeze({
	robux = StudUI.Assets.RobuxIcon,
	check = StudUI.Assets.Check,
	lock = StudUI.Assets.Lock,
	money = "rbxassetid://88694661500877",
	moneyGold = "rbxassetid://89267825858001",
	diamond = "rbxassetid://75464478896141",
	velocidade = "rbxassetid://98292714980053",
	egg = "rbxassetid://95204264322969",
	boost = "rbxassetid://127328968787687",
	vip = "rbxassetid://87880162965828",
	crown = "rbxassetid://99075977473111",
	house = "rbxassetid://74689490942212",
	paw = "rbxassetid://133801403773046",
	medal = "rbxassetid://101110170593107",
	treadmill = "rbxassetid://140548642217127", -- seta para cima
	star = "rbxassetid://105103627769338",
	fusion = "rbxassetid://118252360438374",
	clock = "rbxassetid://77081812380832",
	skull = "rbxassetid://72630628697267",
	storm = "rbxassetid://103129368324258",
	trade = "rbxassetid://91526512763195",
	gift = "rbxassetid://117389287600152",
	damage = "rbxassetid://115124820780410", -- espada
	arrow = HatchShowConfig.images.arrow,
	sparkle = HatchShowConfig.images.sparkle,
})

local waiting: { [GuiObject]: () -> () } = {}

local function toSequence(colors: { Color3 }): ColorSequence
	local keys = {}
	for index, color in colors do
		table.insert(keys, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color))
	end
	return ColorSequence.new(keys)
end

local function getColors(theme: Theme): { Color3 }
	return if type(theme) == "string" then MenuKit.themes[theme] else theme
end

local function place(object: GuiObject, options: Place)
	object.Size = UDim2.fromOffset(options.size.X, options.size.Y)
	if options.at then
		object.Position = UDim2.fromOffset(options.at.X, options.at.Y)
	end
	object.ZIndex = options.z or 3
	if options.name then
		object.Name = options.name
	end
	object.BorderSizePixel = 0
end

function MenuKit.corner(object: GuiObject, pixels: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, pixels)
	corner.Parent = object
end

function MenuKit.stroke(object: GuiObject, color: Color3, thickness: number, transparency: number?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = object
	return stroke
end

local function fill(object: GuiObject, theme: Theme): UIGradient
	object.BackgroundColor3 = WHITE
	object.BackgroundTransparency = 0
	local gradient = Instance.new("UIGradient")
	gradient.Name = "Fill"
	gradient.Color = toSequence(getColors(theme))
	gradient.Rotation = 90
	gradient.Parent = object
	return gradient
end

function MenuKit.setTheme(object: GuiObject, theme: Theme)
	(object:FindFirstChild("Fill") :: UIGradient).Color = toSequence(getColors(theme))
end

local function addStuds(parent: GuiObject, corner: number, transparency: number)
	local studs = Instance.new("ImageLabel")
	studs.Name = "Studs"
	studs.BackgroundTransparency = 1
	studs.Image = StudUI.Assets.Studs
	studs.ScaleType = Enum.ScaleType.Tile
	studs.TileSize = UDim2.fromOffset(44, 44)
	studs.ImageTransparency = transparency
	studs.Size = UDim2.fromScale(1, 1)
	studs.ZIndex = 1
	MenuKit.corner(studs, corner)
	studs.Parent = parent
end
MenuKit.addStuds = addStuds

-- Raios de luz girando, presos dentro de `parent`. `center`: de onde saem, em pixels; padrão: o meio.
function MenuKit.rays(parent: GuiObject, transparency: number?, color: Color3?, center: Vector2?)
	local clip = Instance.new("Frame")
	clip.Name = "Rays"
	clip.BackgroundTransparency = 1
	clip.Size = UDim2.new(1, -6, 1, -6)
	clip.Position = UDim2.fromOffset(3, 3)
	clip.ClipsDescendants = true
	clip.ZIndex = 1
	local size = math.max(parent.Size.X.Offset, parent.Size.Y.Offset) * (if center then 2.3 else 1.6)
	local rays: ImageLabel = StudUI.Sunburst(clip, UDim2.fromOffset(size, size), {
		Position = if center then UDim2.fromOffset(center.X - 3, center.Y - 3) else UDim2.fromScale(0.5, 0.48),
		Transparency = transparency or 0.55,
		Color = color,
		ZIndex = 1,
	})
	clip.Parent = parent
	TweenService:Create(rays, TweenInfo.new(24, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 }):Play()
end

function MenuKit.plate(parent: Instance, options: PlateOptions): Frame
	local frame = Instance.new("Frame")
	place(frame, options)
	fill(frame, options.theme)
	local corner = options.corner or 12
	MenuKit.corner(frame, corner)
	MenuKit.stroke(frame, MenuKit.outline, options.outline or 4)
	if options.studs ~= false then
		addStuds(frame, corner, 0.86)
	end
	if options.rays then
		MenuKit.rays(frame)
	end
	local line = Instance.new("Frame")
	line.Name = "Line"
	line.BackgroundTransparency = 1
	line.Position = UDim2.fromOffset(3, 3)
	line.Size = UDim2.new(1, -6, 1, -6)
	line.ZIndex = 2
	MenuKit.corner(line, corner - 3)
	MenuKit.stroke(line, WHITE, 2, 0.6)
	line.Parent = frame
	frame.Parent = parent
	return frame
end

function MenuKit.text(parent: Instance, text: string, options: TextOptions): TextLabel
	local size, at = options.size, options.at or Vector2.zero
	local label: TextLabel = StudUI.Text(parent, text, {
		Name = options.name or "Text",
		Size = UDim2.fromOffset(size.X, size.Y),
		Position = UDim2.fromOffset(at.X + size.X / 2, at.Y + size.Y / 2),
		Max = options.max,
		Color = options.color,
		Gradient = if options.colors then toSequence(options.colors) else nil,
		AlignX = options.align,
		Rotation = options.rotation,
		Rich = options.rich,
		Stroke = MenuKit.outline,
		Thickness = options.outline or math.clamp(options.max / 9, 2, 5),
		ZIndex = options.z or 6,
	})
	return label
end

function MenuKit.image(parent: Instance, image: string, options: Place & { rotation: number?, color: Color3? }): ImageLabel
	local at = options.at or Vector2.zero
	return StudUI.Image(parent, image, {
		Name = options.name or "Icon",
		Size = UDim2.fromOffset(options.size.X, options.size.Y),
		Position = UDim2.fromOffset(at.X + options.size.X / 2, at.Y + options.size.Y / 2),
		Rotation = options.rotation,
		Color = options.color,
		ZIndex = options.z or 5,
	})
end

-- Desenho do anel; enquanto não houver, uma medalha.
function MenuKit.amuletImage(amulet: AmuletConfig.Amulet): string
	return if amulet.image ~= "" then amulet.image else MenuKit.icons.medal
end

-- Cenário de uma região (RegionArtConfig) cobrindo o fundo de uma placa. `shade`: quanto escurece, para o texto aparecer.
function MenuKit.scene(plate: GuiObject, image: string, shade: number)
	local scene = Instance.new("ImageLabel")
	scene.BackgroundTransparency = 1
	scene.Image = image
	scene.ScaleType = Enum.ScaleType.Crop
	scene.Position = UDim2.fromOffset(2, 2)
	scene.Size = UDim2.new(1, -4, 1, -4)
	scene.Name = "Scene"
	scene.ZIndex = 1
	scene.ImageColor3 = WHITE:Lerp(Color3.fromRGB(20, 18, 48), shade)
	MenuKit.corner(scene, 10)
	scene.Parent = plate
end

-- Estrelinhas piscando em volta de um ícone.
function MenuKit.sparkles(parent: Instance, center: Vector2, radius: number)
	for index, point in { Vector2.new(-0.9, -0.55), Vector2.new(0.95, -0.7), Vector2.new(0.8, 0.6), Vector2.new(-0.75, 0.7) } do
		local pixels = radius * (if index % 2 == 0 then 0.5 else 0.34)
		local star = MenuKit.image(parent, MenuKit.icons.sparkle, {
			name = "Sparkle",
			size = Vector2.new(pixels, pixels),
			at = center + point * radius - Vector2.new(pixels, pixels) / 2,
			z = 6,
		})
		star.ImageTransparency = 0.1
		local info =
			TweenInfo.new(0.8 + index * 0.17, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, index * 0.2)
		TweenService:Create(star, info, { ImageTransparency = 0.85, Size = UDim2.fromOffset(pixels * 0.5, pixels * 0.5) }):Play()
	end
end

function MenuKit.button(parent: Instance, options: ButtonOptions): Button
	local size = options.size
	local max = options.max or 28
	local button = Instance.new("ImageButton")
	place(button, { name = options.name or "Button", size = size, z = options.z or 4 })
	-- Preso pelo centro, para crescer sem sair do lugar.
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	local at = options.at or Vector2.zero
	button.Position = UDim2.fromOffset(at.X + size.X / 2, at.Y + size.Y / 2)
	button.AutoButtonColor = false
	fill(button, options.theme)
	MenuKit.corner(button, 12)
	MenuKit.stroke(button, MenuKit.outline, 4)

	local lip = Instance.new("Frame")
	lip.Name = "Lip"
	lip.BackgroundColor3 = Color3.new()
	lip.BackgroundTransparency = 0.72
	lip.AnchorPoint = Vector2.new(0, 1)
	lip.Position = UDim2.fromScale(0, 1)
	lip.Size = UDim2.new(1, 0, 0, 7)
	lip.ZIndex = 1
	MenuKit.corner(lip, 6)
	lip.Parent = button
	local gloss = Instance.new("Frame")
	gloss.Name = "Gloss"
	gloss.BackgroundColor3 = WHITE
	gloss.BackgroundTransparency = 0.78
	gloss.Position = UDim2.fromOffset(6, 5)
	gloss.Size = UDim2.new(1, -12, 0.36, 0)
	gloss.ZIndex = 1
	MenuKit.corner(gloss, 8)
	gloss.Parent = button

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Size = UDim2.new(1, 0, 1, -5)
	content.ZIndex = 3
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 5)
	layout.Parent = content
	local icon = MenuKit.image(content, "", { size = Vector2.new(10, 10) })
	icon.LayoutOrder = 1
	local label: TextLabel = StudUI.Text(content, "", {
		TextSize = max,
		AutoX = true,
		Size = UDim2.fromScale(0, 1),
		Stroke = MenuKit.outline,
		Thickness = 3,
	})
	label.LayoutOrder = 2
	content.Parent = button

	local scale = Instance.new("UIScale")
	scale.Parent = button
	local pulse: Tween?
	local enabled = true
	local function to(value: number)
		return function()
			if enabled and not pulse then
				TweenService:Create(scale, PRESS, { Scale = value }):Play()
			end
		end
	end
	button.MouseEnter:Connect(to(1.05))
	button.MouseLeave:Connect(to(1))
	button.MouseButton1Down:Connect(to(0.93))
	button.MouseButton1Up:Connect(to(1))
	button.Activated:Connect(function()
		if enabled then
			options.onActivated()
		end
	end)

	local result = { frame = button } :: Button
	function result.set(text: string, theme: Theme, newEnabled: boolean, image: string?)
		enabled = newEnabled
		label.Text = text
		label.Visible = text ~= ""
		icon.Visible = image ~= nil
		icon.Image = image or ""
		local room = size.X - 18 - (if image then max * 1.2 + 5 else 0)
		local letters = math.max(utf8.len(text) or #text, 1)
		label.TextSize = math.floor(math.min(max, room / (letters * LETTER_WIDTH)))
		icon.Size = UDim2.fromOffset(max * 1.2, max * 1.2)
		MenuKit.setTheme(button, theme)
	end
	function result.setPulse(on: boolean)
		if on and not pulse then
			scale.Scale = 1
			local info = TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
			local tween = TweenService:Create(scale, info, { Scale = 1.06 })
			pulse = tween
			tween:Play()
		elseif not on and pulse then
			pulse:Cancel()
			pulse = nil
			scale.Scale = 1
		end
	end
	result.set(options.text, options.theme, true, options.icon)
	button.Parent = parent
	return result
end

-- Botão de ação sem volta: o primeiro toque pergunta, o segundo confirma.
function MenuKit.confirmButton(parent: Instance, options: ButtonOptions): Button
	local confirming = false
	local button: Button
	local onConfirmed = options.onActivated
	local copy = table.clone(options)
	copy.onActivated = function()
		if confirming then
			onConfirmed()
			return
		end
		confirming = true
		button.set(options.confirmText or "Confirmar?", "red", true)
		task.delay(CONFIRM_SECONDS, function()
			confirming = false
			if button.frame.Parent then -- a lista pode ter sido refeita
				button.set(options.text, options.theme, true, options.icon)
			end
		end)
	end
	button = MenuKit.button(parent, copy)
	return button
end

-- Etiqueta pequena com ícone e texto.
function MenuKit.chip(parent: Instance, text: string, options: Place & { theme: Theme, icon: string?, max: number?, colors: { Color3 }? }): TextLabel
	local size = options.size
	local chip = MenuKit.plate(parent, {
		name = options.name or "Chip",
		size = size,
		at = options.at,
		z = options.z,
		theme = options.theme,
		corner = 9,
		outline = 3,
		studs = false,
	})
	local left = 8
	if options.icon then
		local pixels = size.Y - 8
		MenuKit.image(chip, options.icon, { size = Vector2.new(pixels, pixels), at = Vector2.new(6, 4) })
		left = pixels + 10
	end
	return MenuKit.text(chip, text, {
		size = Vector2.new(size.X - left - 8, size.Y - 6),
		at = Vector2.new(left, 3),
		max = options.max or 22,
		colors = options.colors,
	})
end

-- Selo torto, por cima do canto de uma placa.
function MenuKit.sticker(parent: Instance, text: string, options: Place & { theme: Theme, rotation: number? }): Frame
	local plate = MenuKit.plate(parent, {
		name = "Sticker",
		size = options.size,
		at = options.at,
		z = options.z or 9,
		theme = options.theme,
		corner = 9,
		studs = false,
	})
	plate.Rotation = options.rotation or 8
	MenuKit.text(plate, text, {
		size = options.size - Vector2.new(12, 6),
		at = Vector2.new(6, 3),
		max = 24,
	})
	return plate
end

-- Círculo vermelho de aviso.
function MenuKit.badge(parent: Instance, at: Vector2): Frame
	local badge = MenuKit.plate(parent, {
		name = "Badge",
		size = Vector2.new(36, 36),
		at = at,
		z = 9,
		theme = "red",
		corner = 18,
		outline = 3,
		studs = false,
	})
	MenuKit.text(badge, "!", { size = Vector2.new(36, 32), at = Vector2.new(0, 2), max = 28 })
	return badge
end

-- Barra de progresso. Devolve a função que muda a fração e o texto.
function MenuKit.progress(parent: Instance, options: Place & { theme: Theme, icon: string? }): (number, string) -> ()
	local size = options.size
	local back = MenuKit.plate(parent, {
		name = options.name or "Progress",
		size = size,
		at = options.at,
		theme = { rgb(22, 23, 34), rgb(34, 36, 52) },
		studs = false,
	})
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.BorderSizePixel = 0
	bar.Position = UDim2.fromOffset(4, 4)
	bar.ZIndex = 2
	fill(bar, options.theme)
	MenuKit.corner(bar, 9)
	bar.Parent = back
	if options.icon then
		MenuKit.image(back, options.icon, { size = Vector2.new(size.Y, size.Y), at = Vector2.new(6, 0) })
	end
	local label = MenuKit.text(back, "", {
		size = Vector2.new(size.X - size.Y * 2, size.Y - 8),
		at = Vector2.new(size.Y, 3),
		max = 26,
	})
	return function(fraction: number, text: string)
		local width = (size.X - 8) * math.clamp(fraction, 0, 1)
		bar.Visible = width >= 1
		bar.Size = UDim2.fromOffset(math.max(width, 18), size.Y - 8)
		label.Text = text
	end
end

-- Chama `callback` quando `object` aparecer na tela: as fotos 3D só são montadas se alguém as vir.
function MenuKit.whenVisible(object: GuiObject, callback: () -> ())
	waiting[object] = callback
	object.Destroying:Once(function()
		waiting[object] = nil
	end)
end

function MenuKit.isVisible(object: GuiObject): boolean
	local top, bottom = object.AbsolutePosition.Y, object.AbsolutePosition.Y + object.AbsoluteSize.Y
	local parent: Instance? = object
	while parent and not parent:IsA("LayerCollector") do
		if parent:IsA("GuiObject") and not parent.Visible then
			return false
		end
		if parent:IsA("ScrollingFrame") then
			local from = parent.AbsolutePosition.Y
			if bottom < from or top > from + parent.AbsoluteSize.Y then
				return false
			end
		end
		parent = parent.Parent
	end
	return parent ~= nil and (parent :: LayerCollector).Enabled
end

local lastCheck = 0
RunService.Heartbeat:Connect(function()
	if next(waiting) == nil or os.clock() - lastCheck < VISIBLE_CHECK_SECONDS then
		return
	end
	lastCheck = os.clock()
	for object, callback in table.clone(waiting) do
		if MenuKit.isVisible(object) then
			waiting[object] = nil
			callback()
		end
	end
end)

return MenuKit
