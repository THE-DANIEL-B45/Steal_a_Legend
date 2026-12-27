--!strict
-- Tela principal, solta sobre o jogo: evento no topo, botões dos dois lados, recursos embaixo à
-- esquerda e o tempo até a noite embaixo à direita.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local NightConfig = require(Shared.Config.NightConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local RewardConfig = require(Shared.Config.RewardConfig)
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared.Types)

local Format = require(ReplicatedStorage.Shared.Format)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)

local EDGE = 10 -- da borda da tela, em pixels
local NARROW = 600 -- telas mais estreitas não têm espaço para o evento entre os botões do Roblox
local EVENT_SIZE = 32

export type MenuEntry = { text: string, icon: string, open: () -> () }

local Hud = {}

local alerts: Frame
local leftColumn: Frame
local rightColumn: Frame
local moneyLabel: TextLabel
local incomeLabel: TextLabel
local pendingLabel: TextLabel
local velocidadeLabel: TextLabel
local diamondLabel: TextLabel
local pendingDiamondLabel: TextLabel
local boostLabel: TextLabel
local chaseLabel: TextLabel
local nightAlert: TextLabel
local nightGroup: Frame
local nightLabel: TextLabel
local objectiveLabel: TextLabel
local eventGroup: Frame
local eventEmoji: TextLabel
local eventLabel: TextLabel
local bossBar: Frame
local bossFill: Frame
local bossText: TextLabel
local boostEndsAt: number?
local menuButtons: { [string]: HudKit.IconButton } = {}
local nightChangesAt: number?
local isNight = false

local function addMenu(column: Frame, name: string, entries: { MenuEntry })
	local menu = HudKit.menu(column, name)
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
	addMenu(leftColumn, "Menu", left)
	local space = Instance.new("Frame")
	space.BackgroundTransparency = 1
	space.Size = UDim2.fromOffset(0, 50)
	space.LayoutOrder = 2
	space.Parent = leftColumn

	-- 3 fica para o bônus de amigos (Friends).
	local diamondRow, moneyRow
	diamondLabel, diamondRow = addResource(leftColumn, 4, Icons.diamond, HudKit.colors.diamond)
	pendingDiamondLabel = HudKit.text(diamondRow, "", 28, HudKit.colors.bonus)
	velocidadeLabel = addResource(leftColumn, 5, Icons.velocidade, HudKit.colors.white)
	moneyLabel, moneyRow = addResource(leftColumn, 6, Icons.money, HudKit.colors.money)
	incomeLabel = HudKit.text(moneyRow, "", 28, HudKit.colors.bonus)
	boostLabel = HudKit.text(moneyRow, "", 28, HudKit.colors.warning)
	boostLabel.Visible = false
	pendingLabel = HudKit.text(leftColumn, "", 26, HudKit.colors.white)
	pendingLabel.LayoutOrder = 7

	rightColumn = HudKit.group(screen, "Right", Enum.FillDirection.Vertical, 10)
	rightColumn.AnchorPoint = Vector2.new(1, 0.5)
	rightColumn.Position = UDim2.new(1, -EDGE, 0.44, 0)
	HudKit.scale(rightColumn)
	addMenu(rightColumn, "Menu", right)
end

local function isTouch(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function createNight(screen: ScreenGui)
	nightGroup = HudKit.group(screen, "Night", Enum.FillDirection.Horizontal, 8)
	nightGroup.Visible = false
	HudKit.scale(nightGroup)
	HudKit.text(nightGroup, "🌙", 52, HudKit.colors.white)
	nightLabel = HudKit.text(nightGroup, "", 34, HudKit.colors.night)
	local function place()
		-- No celular, o canto de baixo é do botão de pular.
		local touch = isTouch()
		nightGroup.AnchorPoint = Vector2.new(1, if touch then 0 else 1)
		nightGroup.Position = UDim2.new(1, -EDGE, if touch then 0 else 1, if touch then EDGE else -EDGE)
	end
	place()
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(place)
end

-- No centro da barra do Roblox ou, em telas estreitas, logo abaixo dela.
local function createEvent()
	local screen = Kit.screen("HudTop", 0)
	screen.IgnoreGuiInset = true
	eventGroup = HudKit.group(screen, "Event", Enum.FillDirection.Horizontal, 8)
	eventGroup.AnchorPoint = Vector2.new(0.5, 0.5)
	eventGroup.Visible = false
	HudKit.scale(eventGroup)
	-- Separado do texto, para o degradê não pintar o emoji.
	eventEmoji = HudKit.text(eventGroup, "", EVENT_SIZE, HudKit.colors.white)
	eventLabel = HudKit.text(eventGroup, "", EVENT_SIZE, HudKit.colors.event)
	HudKit.onResize(function()
		local camera = Workspace.CurrentCamera
		local narrow = camera ~= nil and camera.ViewportSize.X < NARROW
		local bar = GuiService:GetGuiInset().Y
		eventGroup.Position = UDim2.new(0.5, 0, 0, if narrow then bar + 14 else bar / 2)
		alerts.Position = UDim2.new(0.5, 0, 0, if narrow then 34 else 4)
	end)
end

function Hud.start(left: { MenuEntry }, right: { MenuEntry })
	local screen = Kit.screen("Hud", 0)

	-- Só o que exige atenção agora.
	alerts = Instance.new("Frame")
	alerts.Name = "Alerts"
	alerts.BackgroundTransparency = 1
	alerts.AnchorPoint = Vector2.new(0.5, 0)
	alerts.Size = UDim2.fromScale(0.5, 0)
	alerts.AutomaticSize = Enum.AutomaticSize.Y
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(320, math.huge)
	limit.Parent = alerts
	Kit.stack(alerts, 4)
	alerts.Parent = screen
	nightAlert = Kit.banner(alerts, "", Kit.colors.bonus)
	nightAlert.Visible = false
	chaseLabel = Kit.banner(alerts, "", Kit.colors.danger)
	chaseLabel.Visible = false
	objectiveLabel = Kit.banner(alerts, "", Kit.colors.button)
	objectiveLabel.Visible = false

	bossBar = Kit.panel(alerts, UDim2.new(1, 0, 0, 34))
	bossBar.Name = "BossBar"
	bossBar.ClipsDescendants = true
	bossBar.Visible = false
	bossFill = Kit.panel(bossBar, UDim2.fromScale(1, 1))
	bossFill.BackgroundColor3 = Kit.colors.danger
	bossText = Kit.text(bossBar, "", Kit.textSize.normal)
	bossText.AutomaticSize = Enum.AutomaticSize.None
	bossText.Size = UDim2.fromScale(1, 1)
	bossText.ZIndex = 2

	createEvent()
	createColumns(screen, left, right)
	createNight(screen)
end

-- Acima dos recursos.
function Hud.addToResources(object: GuiObject)
	object.LayoutOrder = 3
	object.Parent = leftColumn
end

-- Abaixo dos botões da direita.
function Hud.addToRightMenu(object: GuiObject)
	object.LayoutOrder = 2
	object.Parent = rightColumn
end

function Hud.update(state: Types.PlayerState)
	moneyLabel.Text = `${Format.number(state.money)}`
	boostEndsAt = state.boostEndsAt
	local multiplier = if boostEndsAt then RewardConfig.boostMultiplier else 1
	incomeLabel.Text = `+${Format.number(state.incomePerSecond * multiplier)}/s`
	pendingLabel.Text = `A coletar: ${Format.number(math.floor(state.pendingMoney))}`
	velocidadeLabel.Text = Format.number(state.velocidade)
	diamondLabel.Text = Format.number(state.diamonds)
	pendingDiamondLabel.Visible = state.pendingDiamonds > 0
	pendingDiamondLabel.Text = `+{Format.number(state.pendingDiamonds)} a coletar`
end

-- Fim dos avisos do topo, em pixels.
function Hud.getAlertsBottom(): number
	return alerts.AbsolutePosition.Y + alerts.AbsoluteSize.Y
end

function Hud.setChase(regionId: number?)
	chaseLabel.Visible = regionId ~= nil
	if regionId then
		chaseLabel.Text = `{RegionConfig[regionId].guardian} está atrás de você!`
	end
end

-- Mostra em um botão do menu quantos prêmios esperam nele.
function Hud.setButtonCount(text: string, count: number)
	menuButtons[text].setBadge(if count > 0 then tostring(count) else nil)
end

-- Um "!" quando a ação do botão está disponível.
function Hud.setButtonReady(text: string, ready: boolean)
	menuButtons[text].setBadge(if ready then "!" else nil)
end

-- Passo do tutorial; nil esconde.
function Hud.setObjective(text: string?)
	objectiveLabel.Visible = text ~= nil
	objectiveLabel.Text = text or ""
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
	bossFill.Size = UDim2.fromScale(fraction or 0, 1)
	bossText.Text = text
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
	if nightChangesAt then
		local seconds = nightChangesAt - Workspace:GetServerTimeNow()
		-- Curto no celular, onde divide o topo com os avisos.
		local left = if isTouch() then Format.duration(seconds) else Format.longDuration(seconds)
		local warning = not isNight and seconds <= NightConfig.warningSeconds
		nightLabel.Text = if isNight then `acaba em {left}` else `em {left}`
		TextStyle.setColors(nightLabel, if warning then HudKit.colors.warning else HudKit.colors.night)
		nightAlert.Visible = warning
		nightAlert.Text = "A noite está caindo! Volte com seu ovo."
	end
end

return Hud
