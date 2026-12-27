--!strict
-- Roleta de qualidade, à direita da criatura que nasceu. O servidor já sorteou: ela só revela.
-- As faixas passam em ordem fixa, cada qualidade com a sua ilustração (tools/desenhar_roleta.mjs).
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EggConfig = require(Shared.Config.EggConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local HatchShowConfig = require(Shared.Config:WaitForChild("HatchShowConfig"))
local ItemText = require(Shared.ItemText)
local NameTagConfig = require(Shared.Config.NameTagConfig)
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared.Types)

local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Kit = require(script.Parent.Kit)
local StudUI = require(script.Parent:WaitForChild("StudUI"))

-- Medidas em uma tela com 980 de altura.
local SIDE = Vector2.new(620, 940)
local PANEL = Vector2.new(490, 570)
local TOP = 172 -- onde a moldura começa
local BORDER = 20 -- metal em volta
local STRIP = Vector2.new(434, 104)
local STEP = 92
local GAP = 40 -- espaço a mais em volta da faixa do meio, para a moldura dourada
local SMALL = 0.8 -- faixas fora do meio
-- Moldura dourada: aberta enquanto a roleta gira, abre mais um pouco e fecha justa na faixa sorteada.
local OPEN = UDim2.fromOffset(STRIP.X + 50, STRIP.Y + 50)
local WIDER = UDim2.fromOffset(STRIP.X + 84, STRIP.Y + 84)
local SHUT = UDim2.fromOffset(STRIP.X, STRIP.Y)
local WIDEN = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SNAP = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local LAST = 3 -- faixas depois da sorteada, para a roleta não acabar no vazio
local TICK_SOUND = "rbxasset://sounds/volume_slider.ogg"

local rgb = Color3.fromRGB
local DARK = NameTagConfig.outline
local NIGHT = rgb(15, 17, 30)
local POP = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local CLOSE = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

type Strip = { frame: Frame, shade: Frame, scale: UIScale, name: UIScale, quality: EggConfig.Quality }

local QualityReel = {}

local screen: ScreenGui
local side: Frame
local sideScale: UIScale -- entrada e saída
local panel: Frame
local reel: Frame
local panelScale: UIScale
local selector: Frame
local selectorScale: UIScale
local halo: UIStroke
local flash: Frame -- clarão na faixa, no encaixe
local rays: ImageLabel
local effects: Frame
local multiplierLabel: TextLabel
local multiplierScale: UIScale
local skipLabel: TextLabel
local info: Frame
local rarityLabel: TextLabel
local nameLabel: TextLabel
local oddsLabel: TextLabel
local incomeLabel: TextLabel
local newLabel: TextLabel
local cheer: Frame
local cheerScale: UIScale
local cheerTop: TextLabel
local cheerName: TextLabel
local cheerOdds: TextLabel
local tick: Sound
local lockSounds: { Sound } = {}

local strips: { Strip } = {}
local current: Types.Creature?
local skipped = false

local function getQuality(id: string): EggConfig.Quality
	for _, quality in EggConfig.qualities do
		if quality.id == id then
			return quality
		end
	end
	error(`qualidade desconhecida: {id}`)
end

local function corner(object: GuiObject, pixels: number)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, pixels)
	round.Parent = object
end

local function stroke(object: GuiObject, color: Color3, thickness: number): UIStroke
	local line = Instance.new("UIStroke")
	line.Color = color
	line.Thickness = thickness
	line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	line.Parent = object
	return line
end

local function newFrame(parent: Instance, name: string, size: UDim2, position: UDim2): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Size = size
	frame.Position = position
	frame.Parent = parent
	return frame
end

local function newScale(object: GuiObject): UIScale
	local scale = Instance.new("UIScale")
	scale.Parent = object
	return scale
end

local function centeredText(parent: Instance, text: string, size: number, colors: { Color3 }, position: UDim2): TextLabel
	local label = HudKit.text(parent, text, size, colors)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = position
	return label
end

local function setGradient(object: GuiObject, colors: { Color3 }, rotation: number): UIGradient
	local gradient = Instance.new("UIGradient")
	gradient.Color = if #colors == 2
		then ColorSequence.new(colors[1], colors[2])
		else ColorSequence.new({
			ColorSequenceKeypoint.new(0, colors[1]),
			ColorSequenceKeypoint.new(0.5, colors[2]),
			ColorSequenceKeypoint.new(1, colors[3]),
		})
	gradient.Rotation = rotation
	object.BackgroundColor3 = Color3.new(1, 1, 1)
	object.BackgroundTransparency = 0
	gradient.Parent = object
	return gradient
end

local function newImage(parent: Instance, name: string, image: string, size: UDim2, position: UDim2): ImageLabel
	local label = Instance.new("ImageLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Image = image
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Size = size
	label.Position = position
	label.Parent = parent
	return label
end

-- Escurece as pontas da roleta.
local function addFade(rotation: number, y: number)
	local fade = newFrame(reel, "Fade", UDim2.new(1, 0, 0.34, 0), UDim2.fromScale(0.5, y))
	fade.BackgroundColor3 = NIGHT
	fade.BackgroundTransparency = 0
	fade.ZIndex = 5
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = rotation
	gradient.Transparency = NumberSequence.new(0.1, 1)
	gradient.Parent = fade
end

-- Moldura de metal: contorno escuro, borda clara com reflexo e fundo de vidro escuro.
local function createFrame()
	panel = newFrame(side, "Panel", UDim2.fromOffset(PANEL.X, PANEL.Y), UDim2.new(0.5, 0, 0, TOP + PANEL.Y / 2))
	setGradient(panel, { rgb(255, 255, 255), rgb(214, 220, 238), rgb(255, 255, 255) }, 90)
	corner(panel, 56)
	stroke(panel, DARK, 8)
	panelScale = newScale(panel)

	local lip = newFrame(panel, "Lip", UDim2.new(1, -BORDER * 2 + 12, 1, -BORDER * 2 + 12), UDim2.fromScale(0.5, 0.5))
	setGradient(lip, { rgb(120, 130, 164), rgb(178, 186, 214) }, 90)
	corner(lip, 44)

	local back = newFrame(panel, "Back", UDim2.new(1, -BORDER * 2, 1, -BORDER * 2), UDim2.fromScale(0.5, 0.5))
	setGradient(back, { rgb(74, 82, 112), rgb(28, 31, 50), rgb(58, 65, 92) }, 90)
	corner(back, 38)
	stroke(back, DARK, 5)

	reel = newFrame(back, "Reel", UDim2.new(1, -8, 1, -16), UDim2.fromScale(0.5, 0.5))
	reel.ClipsDescendants = true
	addFade(90, 0.17)
	addFade(-90, 0.83)
end

-- Moldura dourada vazada, com uma seta de cada lado. O tamanho é o do buraco: o metal fica todo para fora.
local function createSelector()
	selector = newFrame(panel, "Selector", OPEN, UDim2.fromScale(0.5, 0.5))
	selector.ZIndex = 6
	selectorScale = newScale(selector)
	-- Um contorno em volta do buraco, a `distance` dele.
	local function ring(name: string, distance: number, thickness: number, color: Color3): UIStroke
		local frame = newFrame(selector, name, UDim2.new(1, distance * 2, 1, distance * 2), UDim2.fromScale(0.5, 0.5))
		corner(frame, 12 + distance)
		return stroke(frame, color, thickness)
	end
	halo = ring("Halo", 24, 16, Color3.new(1, 1, 1))
	ring("Outline", 0, 27, DARK)
	local gold = Instance.new("UIGradient")
	gold.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(255, 240, 110)),
		ColorSequenceKeypoint.new(0.5, rgb(255, 208, 25)),
		ColorSequenceKeypoint.new(1, rgb(244, 156, 0)),
	})
	gold.Rotation = 90
	gold.Parent = ring("Gold", 4, 18, Color3.new(1, 1, 1))
	ring("Shine", 14, 3, rgb(255, 252, 205)).Transparency = 0.15

	flash = newFrame(selector, "Flash", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	corner(flash, 12)
	for _, x in { 0, 1 } do
		local arrow = newImage(
			selector,
			"Arrow",
			HatchShowConfig.images.arrow,
			UDim2.fromOffset(92, 92),
			UDim2.new(x, if x == 0 then -40 else 40, 0.5, 0)
		)
		arrow.Rotation = x * 180
		arrow.ZIndex = 8
	end
	effects = newFrame(panel, "Effects", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
	effects.ZIndex = 9
end

local function createSkip()
	local button = Instance.new("ImageButton")
	button.Name = "Skip"
	button.AutoButtonColor = false
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Size = UDim2.fromOffset(290, 92)
	button.Position = UDim2.new(0.5, 0, 0, TOP + PANEL.Y + 86)
	button.BorderSizePixel = 0
	setGradient(button, { rgb(255, 255, 255), rgb(176, 186, 214) }, 90)
	corner(button, 24)
	stroke(button, DARK, 6)
	local face = newFrame(button, "Face", UDim2.new(1, -14, 1, -14), UDim2.fromScale(0.5, 0.5))
	setGradient(face, { rgb(82, 92, 132), rgb(40, 45, 72) }, 90)
	corner(face, 17)
	stroke(face, DARK, 3)
	local gloss = newFrame(face, "Gloss", UDim2.new(1, -14, 0, 22), UDim2.new(0.5, 0, 0, 17))
	gloss.BackgroundColor3 = Color3.new(1, 1, 1)
	gloss.BackgroundTransparency = 0.84
	corner(gloss, 11)
	skipLabel = centeredText(face, "PULAR", 46, HudKit.colors.white, UDim2.fromScale(0.5, 0.5))
	skipLabel.ZIndex = 2
	button.Parent = side
	HudKit.bounce(button, button)
	button.Activated:Connect(function()
		skipped = true
	end)
end

local function createInfo()
	info = HudKit.group(screen, "Info", Enum.FillDirection.Vertical, 2)
	info.AnchorPoint = Vector2.new(0.5, 0);
	(info:FindFirstChildOfClass("UIListLayout") :: UIListLayout).HorizontalAlignment = Enum.HorizontalAlignment.Center
	HudKit.scale(info)
	local function add(order: number, size: number, colors: { Color3 }): TextLabel
		local label = HudKit.text(info, "", size, colors)
		label.LayoutOrder = order
		return label
	end
	rarityLabel = add(1, 78, HudKit.colors.white)
	nameLabel = add(2, 66, HudKit.colors.white)
	oddsLabel = add(3, 50, HudKit.colors.white)
	incomeLabel = add(4, 46, NameTagConfig.income)
	newLabel = add(5, 38, HudKit.colors.bonus)
	newLabel.Text = "Nova no Índice!"
end

local function createCheer()
	cheer = newFrame(side, "Cheer", UDim2.fromOffset(340, 210), UDim2.fromScale(0, 0))
	cheer.Rotation = -6
	cheer.ZIndex = 10
	cheerScale = newScale(cheer)
	cheerTop = centeredText(cheer, "", 50, HudKit.colors.white, UDim2.fromScale(0.5, 0.16))
	cheerName = centeredText(cheer, "", 74, HudKit.colors.white, UDim2.fromScale(0.5, 0.5))
	cheerOdds = centeredText(cheer, "", 46, HudKit.colors.white, UDim2.fromScale(0.5, 0.84))
end

-- Deitada, a tela tem a criatura à esquerda e a roleta à direita; em pé, a roleta fica embaixo.
local function place()
	local camera = Workspace.CurrentCamera
	local view = if camera then camera.ViewportSize else Vector2.new(1000, 980)
	local wide = view.X > view.Y
	side.AnchorPoint = if wide then Vector2.new(0.5, 0.5) else Vector2.new(0.5, 1)
	side.Position = if wide then UDim2.fromScale(0.74, 0.5) else UDim2.fromScale(0.5, 0.99)
	info.Position = if wide then UDim2.fromScale(0.27, 0.05) else UDim2.fromScale(0.5, 0.03)
	cheer.Position = if wide then UDim2.new(0, -112, 0, TOP + PANEL.Y / 2) else UDim2.new(0.5, 0, 0, 40)
end

function QualityReel.start()
	screen = Kit.screen("QualityReel", 15) -- acima das janelas
	screen.IgnoreGuiInset = true
	screen.Enabled = false
	local holder = newFrame(screen, "Side", UDim2.fromOffset(SIDE.X, SIDE.Y), UDim2.fromScale(0.74, 0.5))
	HudKit.scale(holder)
	side = holder
	local content = newFrame(holder, "Content", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
	sideScale = newScale(content)

	-- Os filhos vão no conteúdo, que tem a própria escala de entrada.
	side = content
	rays = StudUI.Sunburst(side, UDim2.fromOffset(1150, 1150), {
		Position = UDim2.new(0.5, 0, 0, TOP + PANEL.Y / 2),
		Transparency = 1,
		ZIndex = 0,
	})
	multiplierLabel = centeredText(side, "", 100, HudKit.colors.white, UDim2.new(0.5, 0, 0, 62))
	multiplierScale = newScale(multiplierLabel)
	centeredText(side, "Multiplicador de renda", 36, HudKit.colors.white, UDim2.new(0.5, 0, 0, 134))
	createFrame()
	createSelector()
	createCheer()
	createSkip()
	side = holder
	createInfo()
	HudKit.onResize(place)

	tick = Instance.new("Sound")
	tick.Name = "ReelTick"
	tick.SoundId = TICK_SOUND
	tick.Volume = 0.35
	tick.Parent = SoundService

	-- O "tchim" do encaixe: um clique de metal e um toque agudo por cima.
	for _, config in HatchShowConfig.lockSounds do
		local sound = Instance.new("Sound")
		sound.Name = "ReelLock"
		sound.SoundId = config.id
		sound.Volume = config.volume
		sound.PlaybackSpeed = config.speed
		sound.Parent = SoundService
		table.insert(lockSounds, sound)
	end

	-- Baixa os sons e as ilustrações antes do primeiro ovo.
	task.spawn(function()
		local images: { any } = { tick, table.unpack(lockSounds) }
		for _, group in { HatchShowConfig.images, HatchShowConfig.strips } :: { { [string]: string } } do
			for _, image in group do
				table.insert(images, image)
			end
		end
		ContentProvider:PreloadAsync(images)
	end)
end

local function addStrip(index: number, quality: EggConfig.Quality)
	local frame = newFrame(reel, `Strip{index}`, UDim2.fromOffset(STRIP.X, STRIP.Y), UDim2.fromScale(0.5, 0.5))
	-- A cor aparece enquanto a ilustração não chega.
	frame.BackgroundColor3 = NameTagConfig.qualities[quality.id][2]
	frame.BackgroundTransparency = 0
	corner(frame, 10)
	stroke(frame, DARK, 4)
	local art = newImage(frame, "Art", HatchShowConfig.strips[quality.id], UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
	corner(art, 10)
	local label = centeredText(frame, quality.id, 58, HudKit.colors.white, UDim2.fromScale(0.5, 0.5))
	label.ZIndex = 2
	local shade = newFrame(frame, "Shade", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
	shade.BackgroundColor3 = NIGHT
	shade.ZIndex = 4
	corner(shade, 10)
	strips[index] = { frame = frame, shade = shade, scale = newScale(frame), name = newScale(label), quality = quality }
end

-- `position`: a faixa que está no meio, com casas decimais.
local function draw(position: number)
	for index, strip in strips do
		local offset = index - position
		local distance = math.abs(offset)
		strip.frame.Visible = distance < 3.4
		if strip.frame.Visible then
			local far = math.min(distance, 1)
			strip.frame.Position = UDim2.new(0.5, 0, 0.5, offset * STEP + math.sign(offset) * far * GAP)
			strip.scale.Scale = 1 - (1 - SMALL) * far
			strip.shade.BackgroundTransparency = 1 - 0.42 * far
			strip.frame.ZIndex = if distance < 0.5 then 2 else 1
		end
	end
end

local function pop(scale: UIScale, from: number)
	scale.Scale = from
	TweenService:Create(scale, POP, { Scale = 1 }):Play()
end

local function setMultiplier(quality: EggConfig.Quality)
	multiplierLabel.Text = `x{quality.multiplier}`
	TextStyle.setColors(multiplierLabel, NameTagConfig.qualities[quality.id])
	pop(multiplierScale, 1.25)
end

local function setOdds(text: string, colors: { Color3 })
	oddsLabel.Text = text
	TextStyle.setColors(oddsLabel, colors)
end

-- Mostra tudo, com a qualidade ainda em segredo.
function QualityReel.open(creature: Types.Creature)
	current = creature
	skipped = false
	for _, strip in strips do
		strip.frame:Destroy()
	end
	table.clear(strips)
	effects:ClearAllChildren()

	local qualities = EggConfig.qualities
	local target = 1
	for index, quality in qualities do
		if quality.id == creature.quality then
			target = index
		end
	end
	for index = 1, HatchShowConfig.reelLaps * #qualities + target + LAST do
		addStrip(index, qualities[(index - 1) % #qualities + 1])
	end
	draw(1)
	setMultiplier(qualities[1])

	local rarity = ItemText.rarity(creature.creatureId, creature.rarity)
	rarityLabel.Text = string.upper(rarity)
	-- string.upper não muda as letras com acento.
	rarityLabel.Text = string.gsub(string.gsub(string.gsub(rarityLabel.Text, "é", "É"), "á", "Á"), "í", "Í")
	TextStyle.setColors(rarityLabel, NameTagConfig.rarities[rarity])
	local look = NameTagConfig.modifiers[creature.modifier]
	nameLabel.Text = ItemText.title(creature) .. (if look then ` {look.text}` else "")
	TextStyle.setColors(nameLabel, if look then look.colors else HudKit.colors.white)
	local chance = Formulas.chanceBeforeQuality(creature)
	setOdds(if chance then `1 em {Format.full(1 / chance)}` else "", HudKit.colors.white)
	incomeLabel.Visible = false
	newLabel.Visible = false
	cheer.Visible = false
	halo.Transparency = 1
	selector.Size = OPEN
	rays.ImageTransparency = 1
	skipLabel.Text = "PULAR"

	screen.Enabled = true
	pop(sideScale, 0.6)
end

-- Brilhos que piscam em volta da faixa sorteada.
local function twinkle(colors: { Color3 }, count: number)
	local random = Random.new()
	for index = 1, count do
		local position = UDim2.new(random:NextNumber(-0.08, 1.08), 0, 0.5, random:NextNumber(-150, 150))
		local star = newImage(effects, "Star", HatchShowConfig.images.sparkle, UDim2.new(), position)
		star.ImageColor3 = if index % 2 == 0 then Color3.new(1, 1, 1) else colors[1]
		star.Rotation = random:NextNumber(-20, 20)
		local size = random:NextInteger(50, 110)
		local grow = TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true, random:NextNumber(0, 1.6))
		local tween = TweenService:Create(star, grow, { Size = UDim2.fromOffset(size, size), Rotation = star.Rotation + 40 })
		tween.Completed:Once(function()
			star:Destroy()
		end)
		tween:Play()
	end
end

local function burst(colors: { Color3 }, result: HatchShowConfig.Result)
	local center = UDim2.fromScale(0.5, 0.5)
	local tint = colors[1]:Lerp(Color3.new(1, 1, 1), 0.15)
	-- O primeiro anel para em volta da roleta e some devagar; os outros abrem e passam.
	for index = 1, result.rings + 1 do
		local ring = newImage(effects, "Ring", HatchShowConfig.images.ring, UDim2.fromOffset(180, 180), center)
		ring.ImageColor3 = tint
		local stays = index == 1
		local size = if stays then 690 else 800 + index * 130
		local delay = (index - 1) * 0.14
		local open = TweenInfo.new(
			if stays then 0.45 else 0.85,
			if stays then Enum.EasingStyle.Back else Enum.EasingStyle.Quart,
			Enum.EasingDirection.Out,
			0,
			false,
			delay
		)
		ring.ImageTransparency = if stays then 0.05 else 0.4
		TweenService:Create(ring, open, { Size = UDim2.fromOffset(size, size) }):Play()
		local fade = TweenService:Create(
			ring,
			if stays then TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.7) else open,
			{ ImageTransparency = 1 }
		)
		fade.Completed:Once(function()
			ring:Destroy()
		end)
		fade:Play()
	end
	twinkle(colors, 6 + result.rings * 4)
	local random = Random.new()
	for index = 1, result.confetti do
		local bit = newFrame(effects, "Confetti", UDim2.fromOffset(random:NextInteger(12, 24), random:NextInteger(12, 24)), center)
		bit.BackgroundTransparency = 0
		bit.BackgroundColor3 = if index % 4 == 0 then Color3.new(1, 1, 1) else colors[index % #colors + 1]
		bit.Rotation = random:NextNumber(0, 360)
		stroke(bit, DARK, 2)
		local angle = random:NextNumber(0, math.pi * 2)
		local reach = random:NextNumber(200, 460)
		local seconds = random:NextNumber(0.8, 1.5)
		local move = TweenService:Create(bit, TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = center + UDim2.fromOffset(math.cos(angle) * reach, math.sin(angle) * reach * 0.8 + 60),
			Rotation = bit.Rotation + random:NextNumber(-360, 360),
		})
		move:Play()
		local shrink = TweenService:Create(bit, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, seconds - 0.35), {
			Size = UDim2.new(),
		})
		shrink.Completed:Once(function()
			bit:Destroy()
		end)
		shrink:Play()
	end
end

local function land(creature: Types.Creature, isNew: boolean)
	local quality = getQuality(creature.quality)
	local colors = NameTagConfig.qualities[quality.id]
	local result = HatchShowConfig.results[quality.id]
	setMultiplier(quality)
	pop(multiplierScale, 1.6)
	halo.Color = colors[1]
	halo.Transparency = 0
	TweenService:Create(halo, TweenInfo.new(0.6), { Transparency = 0.45 }):Play()
	rays.ImageColor3 = colors[1]
	TweenService:Create(rays, TweenInfo.new(0.4), { ImageTransparency = 0.45 }):Play()
	pop(strips[#strips - LAST].name, 1.45)
	pop(selectorScale, 0.93) -- aperta e volta
	pop(panelScale, 1.05)
	flash.BackgroundTransparency = 0
	TweenService:Create(flash, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
	for _, sound in lockSounds do
		sound:Play()
	end
	burst(colors, result)

	cheerTop.Text = result.cheer
	cheerName.Text = `{quality.id}!`
	TextStyle.setColors(cheerName, colors)
	-- "1 em 4", e "1 em 1.7" na mais comum.
	cheerOdds.Text = `1 em {string.gsub(string.format("%.1f", 1 / quality.chance), "%.0$", "")}`
	cheer.Visible = true
	pop(cheerScale, 0.2)

	setOdds(ItemText.odds(creature), colors)
	local income = Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
	incomeLabel.Text = `${Format.number(income)}/s`
	incomeLabel.Visible = true
	newLabel.Visible = isNew
	skipLabel.Text = "CONTINUAR"
end

-- Gira até a qualidade sorteada. Espera acabar; `isCancelled` interrompe.
function QualityReel.spin(isNew: boolean, isCancelled: () -> boolean)
	local creature = current :: Types.Creature
	local goal = #strips - LAST
	local total = HatchShowConfig.reelSeconds
	local elapsed, from, last = 0, 1, 1
	local position = from
	skipped = false
	while elapsed < total do
		elapsed += RunService.RenderStepped:Wait()
		if isCancelled() then
			return
		end
		if skipped then
			-- Recomeça daqui, com pouco tempo e poucas faixas até o fim.
			skipped = false
			from = math.max(position, goal - 5)
			elapsed, total = 0, math.min(HatchShowConfig.skipSeconds, total - elapsed)
		end
		local progress = math.clamp(elapsed / math.max(total, 1e-3), 0, 1)
		rays.Rotation = elapsed * 25 % 360
		position = from + (goal - from) * (1 - (1 - progress) ^ 4)
		draw(position)
		local middle = math.round(position)
		if middle ~= last then
			last = middle
			setMultiplier(strips[middle].quality)
			selectorScale.Scale = 1.03
			TweenService:Create(selectorScale, POP, { Scale = 1 }):Play()
			tick.PlaybackSpeed = 0.9 + 0.7 * progress -- mais agudo perto do fim
			tick:Play()
		end
	end
	draw(goal)
	-- Abre um pouco mais e fecha de uma vez.
	for _, step in { { info = WIDEN, size = WIDER }, { info = SNAP, size = SHUT } } do
		TweenService:Create(selector, step.info, { Size = step.size }):Play()
		task.wait(step.info.Time)
		if isCancelled() then
			return
		end
	end
	skipped = false
	land(creature, isNew)
end

-- Resultado na tela, até o tempo acabar ou o jogador apertar o botão.
function QualityReel.hold(isCancelled: () -> boolean)
	local untilTime = os.clock() + HatchShowConfig.resultSeconds
	while os.clock() < untilTime and not skipped and not isCancelled() do
		rays.Rotation += RunService.RenderStepped:Wait() * 25
	end
end

function QualityReel.close()
	current = nil
	if not screen.Enabled then
		return
	end
	local tween = TweenService:Create(sideScale, CLOSE, { Scale = 0 })
	tween.Completed:Once(function()
		if not current then
			screen.Enabled = false
		end
	end)
	tween:Play()
end

return QualityReel
