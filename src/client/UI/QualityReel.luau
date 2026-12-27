--!strict
-- Roleta de qualidade, à direita da criatura que nasceu. O servidor já sorteou: ela só revela.
-- As faixas passam em ordem fixa, com a chance real de cada qualidade escrita nelas.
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
local SIDE = Vector2.new(600, 920)
local PANEL = Vector2.new(500, 540)
local INSET = 16
local STRIP = 100
local STEP = STRIP + 10
local LAST = 3 -- faixas depois da sorteada, para a roleta não acabar no vazio
local TICK_SOUND = "rbxasset://sounds/volume_slider.ogg"

local rgb = Color3.fromRGB
local DARK = NameTagConfig.outline
local GOLD = rgb(255, 208, 40)
local POP = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local CLOSE = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

type Strip = { frame: Frame, shade: Frame, scale: UIScale, quality: EggConfig.Quality }

local QualityReel = {}

local screen: ScreenGui
local side: Frame
local sideScale: UIScale -- entrada e saída
local panel: Frame
local reel: Frame
local selector: Frame
local selectorScale: UIScale
local selectorStroke: UIStroke
local effects: Frame
local multiplierLabel: TextLabel
local multiplierScale: UIScale
local skipButton: ImageButton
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

-- Escurece as pontas da roleta.
local function addFade(rotation: number, y: number)
	local fade = newFrame(reel, "Fade", UDim2.new(1, 0, 0.3, 0), UDim2.fromScale(0.5, y))
	fade.BackgroundColor3 = rgb(16, 18, 30)
	fade.BackgroundTransparency = 0
	fade.ZIndex = 5
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = rotation
	gradient.Transparency = NumberSequence.new(0, 1)
	gradient.Parent = fade
end

local function createReel()
	panel = newFrame(side, "Panel", UDim2.fromOffset(PANEL.X, PANEL.Y), UDim2.new(0.5, 0, 0, 180 + PANEL.Y / 2))
	panel.BackgroundColor3 = Color3.new(1, 1, 1)
	panel.BackgroundTransparency = 0
	corner(panel, 38)
	stroke(panel, DARK, 7)
	local metal = Instance.new("UIGradient")
	metal.Color = ColorSequence.new(rgb(255, 255, 255), rgb(190, 198, 222))
	metal.Rotation = 90
	metal.Parent = panel

	local back = newFrame(panel, "Back", UDim2.new(1, -INSET * 2, 1, -INSET * 2), UDim2.fromScale(0.5, 0.5))
	back.BackgroundColor3 = rgb(16, 18, 30)
	back.BackgroundTransparency = 0
	corner(back, 24)
	stroke(back, DARK, 4)

	reel = newFrame(back, "Reel", UDim2.new(1, -20, 1, -20), UDim2.fromScale(0.5, 0.5))
	reel.ClipsDescendants = true
	addFade(90, 0.15)
	addFade(-90, 0.85)

	selector = newFrame(panel, "Selector", UDim2.new(1, 34, 0, STRIP + 22), UDim2.fromScale(0.5, 0.5))
	selector.ZIndex = 6
	corner(selector, 18)
	selectorStroke = stroke(selector, GOLD, 9)
	selectorScale = newScale(selector)
	local edge = newFrame(selector, "Edge", UDim2.new(1, 18, 1, 18), UDim2.fromScale(0.5, 0.5))
	corner(edge, 26)
	stroke(edge, DARK, 4)
	for _, x in { 0, 1 } do
		-- Metade do losango fica para fora: vira uma seta.
		local arrow = newFrame(selector, "Arrow", UDim2.fromOffset(34, 34), UDim2.new(x, if x == 0 then -14 else 14, 0.5, 0))
		arrow.Rotation = 45
		arrow.BackgroundColor3 = GOLD
		arrow.BackgroundTransparency = 0
		arrow.ZIndex = 7
		stroke(arrow, DARK, 4)
	end
	effects = newFrame(panel, "Effects", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
	effects.ZIndex = 8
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
	cheer.ZIndex = 9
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
	cheer.Position = if wide then UDim2.new(0, -90, 0, 180 + PANEL.Y / 2) else UDim2.new(0.5, 0, 0, 40)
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
	multiplierLabel = centeredText(side, "", 100, HudKit.colors.white, UDim2.new(0.5, 0, 0, 62))
	multiplierScale = newScale(multiplierLabel)
	centeredText(side, "Multiplicador de renda", 36, HudKit.colors.white, UDim2.new(0.5, 0, 0, 134))
	createReel()
	createCheer()
	skipButton = StudUI.Button(side, {
		Theme = "gray",
		Style = "Chunky",
		Size = Vector2.new(270, 92),
		Position = UDim2.new(0.5, 0, 0, 180 + PANEL.Y + 96),
		Text = "PULAR",
		FixedTextSize = 44,
	})
	HudKit.bounce(skipButton, skipButton)
	skipButton.Activated:Connect(function()
		skipped = true
	end)
	side = holder
	createInfo()
	HudKit.onResize(place)

	tick = Instance.new("Sound")
	tick.Name = "ReelTick"
	tick.SoundId = TICK_SOUND
	tick.Volume = 0.35
	tick.Parent = SoundService
end

local function addStrip(index: number, quality: EggConfig.Quality)
	local frame = newFrame(reel, `Strip{index}`, UDim2.new(1, 0, 0, STRIP), UDim2.fromScale(0.5, 0.5))
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = 0
	corner(frame, 12)
	local colors = NameTagConfig.qualities[quality.id]
	local fill = Instance.new("UIGradient")
	fill.Color = ColorSequence.new(colors[1], colors[#colors])
	fill.Rotation = 90
	fill.Parent = frame
	-- Brilho na metade de cima.
	local gloss = newFrame(frame, "Gloss", UDim2.new(1, -12, 0.36, 0), UDim2.fromScale(0.5, 0.25))
	gloss.BackgroundColor3 = Color3.new(1, 1, 1)
	gloss.BackgroundTransparency = 0.72
	corner(gloss, 10)
	centeredText(frame, quality.id, 52, HudKit.colors.white, UDim2.fromScale(0.5, 0.42))
	centeredText(frame, Format.percent(quality.chance), 24, HudKit.colors.white, UDim2.fromScale(0.5, 0.82))
	local shade = newFrame(frame, "Shade", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
	shade.BackgroundColor3 = rgb(16, 18, 30)
	shade.ZIndex = 4
	corner(shade, 12)
	strips[index] = { frame = frame, shade = shade, scale = newScale(frame), quality = quality }
end

-- `position`: a faixa que está no meio, com casas decimais.
local function draw(position: number)
	for index, strip in strips do
		local offset = index - position
		local distance = math.abs(offset)
		strip.frame.Visible = distance < 3.2
		if strip.frame.Visible then
			strip.frame.Position = UDim2.new(0.5, 0, 0.5, offset * STEP)
			local far = math.min(distance, 1)
			strip.scale.Scale = 1 - 0.14 * far
			strip.shade.BackgroundTransparency = 1 - 0.5 * far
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
	selectorStroke.Color = GOLD
	StudUI.SetButtonText(skipButton, "PULAR")

	screen.Enabled = true
	pop(sideScale, 0.6)
end

local function burst(colors: { Color3 }, result: HatchShowConfig.Result)
	local center = UDim2.fromScale(0.5, 0.5)
	for index = 1, result.rings do
		local ring = newFrame(effects, "Ring", UDim2.fromOffset(260, 260), center)
		corner(ring, 1000)
		local line = stroke(ring, colors[1]:Lerp(Color3.new(1, 1, 1), 0.25), 26)
		local size = 620 + index * 90
		local info2 = TweenInfo.new(0.75, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0, false, (index - 1) * 0.13)
		line.Transparency = if index == 1 then 0 else 0.35
		TweenService:Create(ring, info2, { Size = UDim2.fromOffset(size, size) }):Play()
		local fade = TweenService:Create(line, info2, { Transparency = 1, Thickness = 3 })
		fade.Completed:Once(function()
			ring:Destroy()
		end)
		fade:Play()
	end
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
	selectorStroke.Color = colors[1]
	pop(selectorScale, 1.18)
	burst(colors, result)

	cheerTop.Text = result.cheer
	cheerName.Text = `{quality.id}!`
	TextStyle.setColors(cheerName, colors)
	cheerOdds.Text = Format.percent(quality.chance)
	cheer.Visible = true
	pop(cheerScale, 0.2)

	setOdds(ItemText.odds(creature), colors)
	local income = Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
	incomeLabel.Text = `${Format.number(income)}/s`
	incomeLabel.Visible = true
	newLabel.Visible = isNew
	StudUI.SetButtonText(skipButton, "CONTINUAR")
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
	skipped = false
	land(creature, isNew)
end

-- Resultado na tela, até o tempo acabar ou o jogador apertar o botão.
function QualityReel.hold(isCancelled: () -> boolean)
	local untilTime = os.clock() + HatchShowConfig.resultSeconds
	while os.clock() < untilTime and not skipped and not isCancelled() do
		RunService.RenderStepped:Wait()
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
