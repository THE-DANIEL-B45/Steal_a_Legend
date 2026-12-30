--!strict
-- Tela principal, solta sobre o jogo: evento no topo, botões dos dois lados, recursos embaixo à
-- esquerda e o tempo até a noite embaixo à direita.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Formulas = require(Shared.Formulas)
local NightConfig = require(Shared.Config.NightConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local RewardConfig = require(Shared.Config.RewardConfig)
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared.Types)

local Format = require(ReplicatedStorage.Shared.Format)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local MultiplierBadge = require(script.Parent:WaitForChild("MultiplierBadge"))
local StoreConfig = require(Shared.Config.StoreConfig)
local StudUI = require(script.Parent:WaitForChild("StudUI"))

local EDGE = 10 -- da borda da tela, em pixels
local TOPBAR_LEFT = 60 -- depois dos ícones do Roblox: o botão das configurações (Settings)
local NARROW = 600 -- telas mais estreitas não têm espaço para o evento entre os botões do Roblox
local EVENT_SIZE = 32
local NIGHT_SPACE = 44 -- em pixels, para o tempo até a noite
local COLUMN_TOP = 4 -- a coluna da esquerda nunca passa da barra do Roblox
local COLUMN_SPACE = 50 -- entre os botões da esquerda e o que fica embaixo
local DRAWER_GAP = 8
local PUSH = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) -- os botões subindo para dar lugar a um cartão
local JUMP_SPACE = 90 -- e para o botão de pular, no celular

export type MenuEntry = { text: string, icon: string, open: () -> () }

local Hud = {}

local top: Frame
local topRight: Frame
local leftColumn: Frame
local rightColumn: Frame
local moneyLabel: TextLabel
local incomeLabel: TextLabel
local pendingLabel: TextLabel
local velocidadeLabel: TextLabel
local diamondLabel: TextLabel
local pendingDiamondLabel: TextLabel
local multiplierBadge: MultiplierBadge.Badge
local timedRow: Frame -- bônus de dinheiro que acabam
local boostLabel: TextLabel
local deerLabel: TextLabel -- tempo do Cervo Celestial
local chaseAlert: HudKit.Alert
local nightDrawer: HudKit.Drawer
local nightGroup: Frame
local nightLabel: TextLabel
local objectiveDrawer: HudKit.Drawer
local drawers: Frame -- passo do tutorial e, embaixo, a noite caindo
local drawersScale: UIScale
local leftSpace: Frame
local drawersHeight = 0 -- para onde a altura dos cartões está indo, na escala da coluna
local eventGroup: Frame
local eventEmoji: TextLabel
local eventLabel: TextLabel
local bossBar: Frame
local boostEndsAt: number?
local deerEndsAt: number?
local baseLabel: TextLabel -- a Velocidade sem a criatura seguidora
local permanentMultiplier = 1
local party: Types.Party?
local menuButtons: { [string]: HudKit.IconButton } = {}
local nightChangesAt: number?
local isNight = false
local rightTop = 0

local function isTouch(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

-- Perto do meio, mas abaixo do placar e acima do que fica no canto de baixo.
local function placeRightColumn()
	local screenHeight = (rightColumn.Parent :: ScreenGui).AbsoluteSize.Y
	local height = rightColumn.AbsoluteSize.Y
	local lowest = screenHeight - height - (if isTouch() then JUMP_SPACE else NIGHT_SPACE)
	local y = math.max(screenHeight * 0.44 - height / 2, rightTop)
	rightColumn.Position = UDim2.new(1, -EDGE, 0, math.max(4, math.min(y, lowest)))
	rightColumn.Visible = lowest >= rightTop -- sem espaço, o placar aberto fica no lugar dela
end

local function addMenu(column: Frame, name: string, columns: number, entries: { MenuEntry })
	local menu = HudKit.menu(column, name, columns)
	menu.LayoutOrder = 1
	for index, entry in entries do
		menuButtons[entry.text] = HudKit.iconButton(menu, entry.icon, entry.text, entry.open)
		local button = menu:FindFirstChild(entry.text) :: GuiObject
		button.LayoutOrder = index
	end
end

-- Ícone, valor e um texto menor ao lado.
local function addResource(parent: Frame, order: number, icon: string, colors: { Color3 }): (TextLabel, Frame)
	local row = HudKit.group(parent, "Resource", Enum.FillDirection.Horizontal, 12)
	row.LayoutOrder = order
	HudKit.icon(row, icon, 60)
	return HudKit.text(row, "0", 46, colors), row
end

-- Ícone e tempo de um bônus que acaba.
local function addTimed(icon: string, colors: { Color3 }): TextLabel
	local group = HudKit.group(timedRow, "Bonus", Enum.FillDirection.Horizontal, 6)
	HudKit.icon(group, icon, 40)
	return HudKit.text(group, "", 28, colors)
end

-- Tudo o que multiplica o dinheiro agora, junto.
local function getMoneyMultiplier(): (number, number)
	local timed = Formulas.boostMultiplier(boostEndsAt, party, Workspace:GetServerTimeNow())
	timed *= if deerEndsAt and deerEndsAt > Workspace:GetServerTimeNow() then StoreConfig.moneyMultiplier else 1
	return permanentMultiplier * timed, timed
end

-- `text` recebe o tempo que resta.
local function setTimed(label: TextLabel, endsAt: number?, text: string): boolean
	local left = if endsAt then endsAt - Workspace:GetServerTimeNow() else 0
	(label.Parent :: Frame).Visible = left > 0
	if left > 0 then
		label.Text = `{text} {Format.duration(left)}`
	end
	return left > 0
end

local function createColumns(screen: ScreenGui, left: { MenuEntry }, right: { MenuEntry })
	leftColumn = HudKit.group(screen, "Left", Enum.FillDirection.Vertical, 6)
	leftColumn.AnchorPoint = Vector2.new(0, 1)
	leftColumn.Position = UDim2.new(0, EDGE, 1, -EDGE)
	HudKit.scale(leftColumn)
	addMenu(leftColumn, "Menu", 2, left)
	leftSpace = Instance.new("Frame")
	leftSpace.Name = "Space"
	leftSpace.BackgroundTransparency = 1
	leftSpace.LayoutOrder = 3
	leftSpace.Parent = leftColumn

	-- 2: os cartões, no celular deitado. 4: a festa (PartyView). 6: o bônus de amigos (Friends).
	timedRow = HudKit.group(leftColumn, "Timed", Enum.FillDirection.Horizontal, 16)
	timedRow.LayoutOrder = 5
	boostLabel = addTimed(MenuKit.icons.boost, HudKit.colors.warning)
	deerLabel = addTimed(MenuKit.icons.paw, HudKit.colors.money)

	local diamondRow, moneyRow
	diamondLabel, diamondRow = addResource(leftColumn, 7, Icons.diamond, HudKit.colors.diamond)
	pendingDiamondLabel = HudKit.text(diamondRow, "", 28, HudKit.colors.bonus)
	local velocidadeRow
	velocidadeLabel, velocidadeRow = addResource(leftColumn, 8, Icons.velocidade, HudKit.colors.white)
	baseLabel = HudKit.text(velocidadeRow, "", 28, HudKit.colors.white)
	moneyLabel, moneyRow = addResource(leftColumn, 9, Icons.money, HudKit.colors.money)
	multiplierBadge = MultiplierBadge.create(moneyRow)
	incomeLabel = HudKit.text(moneyRow, "", 28, HudKit.colors.bonus)
	pendingLabel = HudKit.text(leftColumn, "", 26, HudKit.colors.white)
	pendingLabel.LayoutOrder = 10

	rightColumn = HudKit.group(screen, "Right", Enum.FillDirection.Vertical, 10)
	rightColumn.AnchorPoint = Vector2.new(1, 0);
	(rightColumn:FindFirstChildOfClass("UIListLayout") :: UIListLayout).HorizontalAlignment = Enum.HorizontalAlignment.Right
	HudKit.scale(rightColumn)
	addMenu(rightColumn, "Menu", 1, right)
end

local function createNight(screen: ScreenGui)
	nightGroup = HudKit.group(screen, "Night", Enum.FillDirection.Horizontal, 8)
	nightGroup.Visible = false
	HudKit.scale(nightGroup)
	HudKit.text(nightGroup, "🌙", 52, HudKit.colors.white)
	nightLabel = HudKit.text(nightGroup, "", 34, HudKit.colors.night)
	local function place()
		-- No celular, o canto de baixo é do botão de pular.
		nightGroup.Parent = if isTouch() then topRight else screen
		nightGroup.AnchorPoint = Vector2.new(1, 1)
		nightGroup.Position = UDim2.new(1, -EDGE, 1, -EDGE)
		placeRightColumn()
	end
	place()
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(place)
end

-- No centro da barra do Roblox ou, em telas estreitas, logo abaixo dela.
local function createEvent()
	local screen = Kit.screen("HudTop", 0)
	screen.IgnoreGuiInset = true
	topRight = HudKit.group(screen, "TopRight", Enum.FillDirection.Horizontal, 8)
	topRight.AnchorPoint = Vector2.new(1, 0.5)
	local function placeTopRight()
		local bar = GuiService.TopbarInset
		topRight.Position = UDim2.new(0, bar.Max.X - EDGE, 0, GuiService:GetGuiInset().Y / 2)
	end
	placeTopRight()
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(placeTopRight)
	eventGroup = HudKit.group(screen, "Event", Enum.FillDirection.Horizontal, 8)
	eventGroup.AnchorPoint = Vector2.new(0.5, 0.5)
	eventGroup.Visible = false
	HudKit.scale(eventGroup)
	-- Separado do texto, para o degradê não pintar o emoji.
	eventEmoji = HudKit.text(eventGroup, "", EVENT_SIZE, HudKit.colors.white)
	eventLabel = HudKit.text(eventGroup, "", EVENT_SIZE, HudKit.colors.event)
	local function placeEvent()
		local width = screen.AbsoluteSize.X
		local narrow = width < NARROW
		local bar = GuiService:GetGuiInset().Y
		-- No centro, ou mais à direita se encostar nos botões do topo.
		local least = GuiService.TopbarInset.Min.X + TOPBAR_LEFT + eventGroup.AbsoluteSize.X / 2
		local x = if narrow then width / 2 else math.max(width / 2, least)
		eventGroup.Position = UDim2.fromOffset(x, if narrow then bar + 14 else bar / 2)
		top.Position = UDim2.fromOffset(0, if narrow then 34 else 4)
	end
	placeEvent()
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeEvent)
	eventGroup:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeEvent)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(placeEvent)
end

-- Tudo se apoia embaixo, com os botões logo acima dos bônus e recursos. Na tela baixa (celular deitado), os cartões entram
-- entre os dois e empurram os botões para cima; se não couber, a sobra diminui e depois a coluna encolhe.
local function fitLeftColumn()
	local scale = leftColumn:FindFirstChildOfClass("UIScale") :: UIScale
	local normal = HudKit.getScale()
	if not HudKit.isShort() then
		scale.Scale = normal
		leftSpace.Size = UDim2.fromOffset(0, COLUMN_SPACE)
		return
	end
	local layout = leftColumn:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	local needed = -layout.Padding.Offset
	for _, child in leftColumn:GetChildren() do
		if child:IsA("GuiObject") and child.Visible then
			needed += layout.Padding.Offset
			if child ~= leftSpace and child ~= drawers then
				needed += child.AbsoluteSize.Y / scale.Scale
			end
		end
	end
	local cards = 0
	for _, drawer in { objectiveDrawer, nightDrawer } do
		if drawer and drawer.frame.Visible then
			cards += drawer.frame.AbsoluteSize.Y / scale.Scale + (if cards > 0 then DRAWER_GAP * drawersScale.Scale else 0)
		end
	end
	needed += cards
	if drawers and math.abs(cards - drawersHeight) > 1 then
		drawersHeight = cards
		TweenService:Create(drawers, PUSH, { Size = UDim2.fromOffset(0, cards / drawersScale.Scale) }):Play()
	end
	local height = (leftColumn.Parent :: ScreenGui).AbsoluteSize.Y - EDGE - COLUMN_TOP
	local fitted = math.min(normal, height / needed)
	leftSpace.Size = UDim2.fromOffset(0, math.clamp(height / fitted - needed, 0, COLUMN_SPACE))
	scale.Scale = fitted
end

-- Acima dos botões da esquerda; na tela baixa, logo abaixo deles, dentro da coluna.
local function createDrawers(screen: ScreenGui)
	drawers = HudKit.group(screen, "Drawers", Enum.FillDirection.Vertical, DRAWER_GAP)
	drawers.LayoutOrder = 2
	drawersScale = Instance.new("UIScale")
	drawersScale.Parent = drawers
	local layout = drawers:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	local rgb = Color3.fromRGB
	objectiveDrawer = HudKit.drawer("Objective", "blue", rgb(5, 25, 75), true)
	nightDrawer = HudKit.drawer("NightFalling", "amber", rgb(75, 30, 0), false)
	for index, drawer in { objectiveDrawer, nightDrawer } do
		drawer.frame.LayoutOrder = index
		drawer.frame.Parent = drawers
		drawer.frame:GetPropertyChangedSignal("Visible"):Connect(fitLeftColumn)
	end
	local menu = leftColumn:FindFirstChild("Menu") :: Frame
	local function place()
		local short = HudKit.isShort()
		drawers.Parent = if short then leftColumn else screen
		drawers.AutomaticSize = Enum.AutomaticSize.None
		if not short then
			drawersHeight = 0
			drawers.Size = UDim2.new()
		end
		layout.VerticalAlignment = if short then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Bottom
		-- Na coluna, o cartão segue só a escala dela, sem a mínima que ele tem sozinho.
		local own = objectiveDrawer.frame:FindFirstChildOfClass("UIScale") :: UIScale
		drawersScale.Scale = if short then 1 / own.Scale else 1
		if not short then
			drawers.Position = UDim2.fromOffset(EDGE, menu.AbsolutePosition.Y - screen.AbsolutePosition.Y - 14)
		end
	end
	local function update()
		place()
		fitLeftColumn()
	end
	update()
	menu:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	HudKit.onResize(update)
end

function Hud.start(left: { MenuEntry }, right: { MenuEntry })
	local screen = Kit.screen("Hud", 0)

	top = Instance.new("Frame")
	top.Name = "Top"
	top.BackgroundTransparency = 1
	top.Size = UDim2.fromScale(1, 0)
	top.AutomaticSize = Enum.AutomaticSize.Y
	Kit.stack(top, 6)
	top.Parent = screen

	-- Só o que exige atenção agora.
	local rgb = Color3.fromRGB
	chaseAlert = HudKit.alert("Chase", Icons.danger, StudUI.seq(rgb(255, 70, 100), rgb(200, 10, 40)), rgb(65, 0, 15))
	Hud.addToTop(chaseAlert.frame)

	bossBar = StudUI.ProgressBar(nil, {
		Name = "BossBar",
		Size = UDim2.fromOffset(560, 46),
		Progress = 1,
		Fill = StudUI.seq(rgb(255, 80, 110), rgb(205, 10, 45)),
		Max = 25,
	})
	bossBar.Visible = false
	HudKit.scale(bossBar, 0.62, 560)
	Hud.addToTop(bossBar)

	createEvent()
	createColumns(screen, left, right)
	createNight(screen)
	createDrawers(screen)
	placeRightColumn()
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeRightColumn)
	rightColumn:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeRightColumn)
end

-- Abaixo dos avisos do topo, na ordem em que chegam.
function Hud.addToTop(object: GuiObject)
	object.LayoutOrder = #top:GetChildren()
	object.Parent = top
end

-- Na barra do Roblox, à direita.
function Hud.addToTopRight(object: GuiObject)
	object.LayoutOrder = 2
	object.Parent = topRight
end

-- Os botões da direita ficam abaixo desta altura, em pixels: é onde o placar acaba.
function Hud.setRightTop(y: number)
	if y ~= rightTop then
		rightTop = y
		placeRightColumn()
	end
end

-- Acima dos recursos.
function Hud.addToResources(object: GuiObject)
	object.LayoutOrder = 6
	object.Parent = leftColumn
end

-- Em uma linha própria, acima dos bônus com tempo: ao lado deles, chegaria ao meio da tela do celular.
function Hud.addToTimed(object: GuiObject)
	object.LayoutOrder = 4
	object.Parent = leftColumn
end

-- Um "+" ao lado do dinheiro e dos diamantes, que abre a loja nos pacotes deles.
function Hud.addBuyButtons(open: (section: string) -> ())
	for section, label in { money = moneyLabel, diamonds = diamondLabel } do
		local button = Instance.new("ImageButton")
		button.Name = "Buy"
		button.BackgroundTransparency = 1
		button.Size = UDim2.fromOffset(40, 40)
		button.LayoutOrder = 10
		button.Activated:Connect(function()
			open(section)
		end)
		HudKit.bounce(button, HudKit.icon(button, Icons.plus, 40))
		button.Parent = label.Parent
	end
end

-- Abaixo dos botões da direita.
function Hud.addToRightMenu(object: GuiObject)
	object.LayoutOrder = 2
	object.Parent = rightColumn
end

function Hud.update(state: Types.PlayerState)
	moneyLabel.Text = `${Format.number(state.money)}`
	boostEndsAt = state.boostEndsAt
	deerEndsAt = state.deerEndsAt
	party = state.party
	permanentMultiplier = state.moneyMultiplier
	local total, timed = getMoneyMultiplier()
	multiplierBadge.set(total)
	incomeLabel.Text = `+${Format.number(state.incomePerSecond * timed)}/s`
	pendingLabel.Visible = not Formulas.collectsAlone(state.passes.autoCollect == true, state.tutorialStep)
	pendingLabel.Text = `A coletar: ${Format.number(math.floor(state.pendingMoney))}`
	-- Com uma seguidora, o total já pronto e, ao lado, o que sobra sem ela.
	local follower = if state.followerId then state.items[state.followerId] else nil
	velocidadeLabel.Text = Format.number(state.velocidade * Formulas.followerMultiplier(follower))
	TextStyle.setColors(velocidadeLabel, if follower then HudKit.colors.followed else HudKit.colors.white)
	baseLabel.Visible = follower ~= nil
	baseLabel.Text = `({Format.number(state.velocidade)})`
	diamondLabel.Text = Format.number(state.diamonds)
	pendingDiamondLabel.Visible = state.pendingDiamonds > 0
	pendingDiamondLabel.Text = `+{Format.number(state.pendingDiamonds)} a coletar`
end

-- Fim dos avisos do topo, em pixels.
function Hud.getAlertsBottom(): number
	return top.AbsolutePosition.Y + top.AbsoluteSize.Y
end

function Hud.setChase(regionId: number?)
	chaseAlert.set(if regionId then `{RegionConfig[regionId].guardian} está atrás de você!` else nil)
end

-- Mostra em um botão do menu quantos prêmios esperam nele.
function Hud.setButtonCount(text: string, count: number)
	menuButtons[text].setBadge(if count > 0 then tostring(count) else nil)
end

-- Um "!" quando a ação do botão está disponível.
function Hud.setButtonReady(text: string, ready: boolean)
	menuButtons[text].setBadge(if ready then "!" else nil)
end

-- Passo do tutorial, com o número dele no canto; nil fecha.
function Hud.setObjective(content: HudKit.DrawerContent?)
	objectiveDrawer.set(content)
end

function Hud.hideEvent()
	eventGroup.Visible = false
end

-- Contagem do evento.
function Hud.setEvent(emoji: string, text: string, highlight: boolean)
	eventGroup.Visible = true
	eventEmoji.Text = emoji
	eventLabel.Text = text
	TextStyle.setColors(eventLabel, if highlight then HudKit.colors.warning else HudKit.colors.event)
end

-- Vida do chefe, de 0 a 1; nil esconde.
function Hud.setBossHealth(fraction: number?, text: string)
	bossBar.Visible = fraction ~= nil
	-- Nomes do kit: a parte cheia e o texto.
	local fill = bossBar:FindFirstChild("Remplissage") :: Frame
	fill.Size = UDim2.fromScale(fraction or 0, 1)
	local label = bossBar:FindFirstChild("Valeur") :: TextLabel
	label.Text = text
end

function Hud.setNight(night: boolean, changesAt: number)
	isNight = night
	nightChangesAt = changesAt
	nightGroup.Visible = true
	Hud.tick()
end

function Hud.tick()
	local boosted = setTimed(boostLabel, boostEndsAt, `{RewardConfig.boostMultiplier}x dinheiro`)
	local deer = setTimed(deerLabel, deerEndsAt, `Cervo: {StoreConfig.moneyMultiplier}x dinheiro`)
	timedRow.Visible = boosted or deer
	fitLeftColumn()
	multiplierBadge.set((getMoneyMultiplier()))
	if nightChangesAt then
		local seconds = nightChangesAt - Workspace:GetServerTimeNow()
		-- Curto no celular, onde divide o topo com os avisos.
		local left = if isTouch() then Format.duration(seconds) else Format.longDuration(seconds)
		local warning = not isNight and seconds <= NightConfig.warningSeconds
		nightLabel.Text = if isNight then `acaba em {left}` else `em {left}`
		TextStyle.setColors(nightLabel, if warning then HudKit.colors.warning else HudKit.colors.night)
		nightDrawer.set(if warning then { icon = Icons.warning, text = "A noite está caindo! Volte com seu ovo." } else nil)
	end
end

return Hud
