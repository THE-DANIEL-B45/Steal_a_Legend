--!strict
-- Tela principal, solta sobre o jogo: evento no topo, botões dos dois lados, recursos embaixo à
-- esquerda e o tempo até a noite embaixo à direita.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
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
local StoreConfig = require(Shared.Config.StoreConfig)
local StudUI = require(script.Parent:WaitForChild("StudUI"))

local EDGE = 10 -- da borda da tela, em pixels
local TOPBAR_LEFT = 60 -- depois dos ícones do Roblox: o botão das configurações (Settings)
local NARROW = 600 -- telas mais estreitas não têm espaço para o evento entre os botões do Roblox
local EVENT_SIZE = 32
local NIGHT_SPACE = 44 -- em pixels, para o tempo até a noite
local DRAWERS_BELOW_ALERTS = 56 -- ao lado dos botões, abaixo do primeiro aviso do topo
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
local boostLabel: TextLabel
local deerLabel: TextLabel -- tempo do Cervo Celestial
local chaseAlert: HudKit.Alert
local nightDrawer: HudKit.Drawer
local nightGroup: Frame
local nightLabel: TextLabel
local objectiveDrawer: HudKit.Drawer
local drawers: Frame -- passo do tutorial e, embaixo, a noite caindo
local eventGroup: Frame
local eventEmoji: TextLabel
local eventLabel: TextLabel
local bossBar: Frame
local boostEndsAt: number?
local deerEndsAt: number?
local followerLabel: TextLabel -- multiplicador da criatura seguidora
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

local function createColumns(screen: ScreenGui, left: { MenuEntry }, right: { MenuEntry })
	leftColumn = HudKit.group(screen, "Left", Enum.FillDirection.Vertical, 6)
	leftColumn.AnchorPoint = Vector2.new(0, 1)
	leftColumn.Position = UDim2.new(0, EDGE, 1, -EDGE)
	HudKit.scale(leftColumn)
	addMenu(leftColumn, "Menu", 2, left)
	local space = Instance.new("Frame")
	space.BackgroundTransparency = 1
	space.Size = UDim2.fromOffset(0, 50)
	space.LayoutOrder = 2
	space.Parent = leftColumn

	-- 3 fica para o bônus de amigos (Friends).
	local diamondRow, moneyRow
	diamondLabel, diamondRow = addResource(leftColumn, 4, Icons.diamond, HudKit.colors.diamond)
	pendingDiamondLabel = HudKit.text(diamondRow, "", 28, HudKit.colors.bonus)
	local velocidadeRow
	velocidadeLabel, velocidadeRow = addResource(leftColumn, 5, Icons.velocidade, HudKit.colors.white)
	followerLabel = HudKit.text(velocidadeRow, "", 34, HudKit.colors.bonus)
	moneyLabel, moneyRow = addResource(leftColumn, 6, Icons.money, HudKit.colors.money)
	incomeLabel = HudKit.text(moneyRow, "", 28, HudKit.colors.bonus)
	boostLabel = HudKit.text(moneyRow, "", 28, HudKit.colors.warning)
	boostLabel.Visible = false
	deerLabel = HudKit.text(moneyRow, "", 28, HudKit.colors.money)
	deerLabel.Visible = false
	pendingLabel = HudKit.text(leftColumn, "", 26, HudKit.colors.white)
	pendingLabel.LayoutOrder = 7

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

-- Acima dos botões da esquerda. Sem altura para dois cartões ali (celular), ao lado dos botões.
local function createDrawers(screen: ScreenGui)
	drawers = HudKit.group(screen, "Drawers", Enum.FillDirection.Vertical, 8)
	drawers.AutomaticSize = Enum.AutomaticSize.None
	drawers.Size = UDim2.fromOffset(0, 0)
	local layout = drawers:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	local rgb = Color3.fromRGB
	objectiveDrawer = HudKit.drawer("Objective", "blue", rgb(5, 25, 75), true)
	nightDrawer = HudKit.drawer("NightFalling", "amber", rgb(75, 30, 0), false)
	for index, drawer in { objectiveDrawer, nightDrawer } do
		drawer.frame.LayoutOrder = index
		drawer.frame.Parent = drawers
	end
	local menu = leftColumn:FindFirstChild("Menu") :: Frame
	local function place()
		local corner = menu.AbsolutePosition - screen.AbsolutePosition
		local card = objectiveDrawer.frame
		local scale = (card:FindFirstChildOfClass("UIScale") :: UIScale).Scale
		local needed = 2 * (card.Size.Y.Offset * scale + 8) + 8
		local above = corner.Y >= needed
		layout.VerticalAlignment = if above then Enum.VerticalAlignment.Bottom else Enum.VerticalAlignment.Top
		drawers.Position = if above
			then UDim2.fromOffset(EDGE, corner.Y - 14)
			else UDim2.fromOffset(corner.X + menu.AbsoluteSize.X + 14, DRAWERS_BELOW_ALERTS)
	end
	place()
	menu:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
	menu:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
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
	object.LayoutOrder = 3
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
	local multiplier = Formulas.boostMultiplier(boostEndsAt, state.party, Workspace:GetServerTimeNow())
	multiplier *= if deerEndsAt then StoreConfig.moneyMultiplier else 1
	incomeLabel.Text = `+${Format.number(state.incomePerSecond * multiplier)}/s`
	pendingLabel.Visible = not Formulas.collectsAlone(state.passes.autoCollect == true, state.tutorialStep)
	pendingLabel.Text = `A coletar: ${Format.number(math.floor(state.pendingMoney))}`
	velocidadeLabel.Text = Format.number(state.velocidade)
	local follower = if state.followerId then state.items[state.followerId] else nil
	followerLabel.Visible = follower ~= nil
	followerLabel.Text = `x{Formulas.followerMultiplier(follower)}`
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
	local boostLeft = if boostEndsAt then boostEndsAt - Workspace:GetServerTimeNow() else 0
	boostLabel.Visible = boostLeft > 0
	if boostLeft > 0 then
		boostLabel.Text = `{RewardConfig.boostMultiplier}x {Format.duration(boostLeft)}`
	end
	local deerLeft = if deerEndsAt then deerEndsAt - Workspace:GetServerTimeNow() else 0
	deerLabel.Visible = deerLeft > 0
	if deerLeft > 0 then
		deerLabel.Text = `Cervo {StoreConfig.moneyMultiplier}x {Format.duration(deerLeft)}`
	end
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
