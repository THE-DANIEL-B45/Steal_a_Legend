--!strict
-- Botão de coletar da própria base: o texto em cima dele, com o que há para coletar, e a plaquinha que vende
-- a Coleta Automática. Só o dono vê os dois.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AmuletConfig = require(Shared.Config:WaitForChild("AmuletConfig"))
local Format = require(Shared:WaitForChild("Format"))
local Formulas = require(Shared.Formulas)
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared.Types)

local UI = script.Parent.Parent:WaitForChild("UI")
local GameSounds = require(UI:WaitForChild("GameSounds"))
local HudKit = require(UI:WaitForChild("HudKit"))
local Icons = require(UI:WaitForChild("Icons"))
local MenuKit = require(UI:WaitForChild("MenuKit"))
local Store = require(UI:WaitForChild("Store"))
local findBase = require(UI:WaitForChild("findBase"))
local MoneyBurst = require(script.Parent:WaitForChild("MoneyBurst"))
local WoodSign = require(script.Parent:WaitForChild("WoodSign"))

local PASS_KEY = "autoCollect"

-- Texto, em studs
local BOARD_SIZE = Vector2.new(12, 2.9)
local BOARD_POSITION = Vector3.new(1, 7.4, -1) -- acima de quem está no botão, sem tapar a placa do templo
local BOARD_DISTANCE = 70
-- Parte da altura do quadro
local MONEY_ROW, DIAMOND_ROW, HINT_ROW = 0.4, 0.33, 0.27

-- Plaquinha, a partir do centro do botão: do lado de fora da base, virada para quem chega.
local SIGN_OFFSET = CFrame.new(5.9, -0.35, -2.6) * CFrame.Angles(0, math.rad(32), 0)
local SIGN_SIZE = Vector2.new(3.8, 2.3)
local SIGN_HEIGHT = 1.3 -- do chão à borda de baixo
local SIGN_PIXELS = 100 -- por stud
local SIGN_DISTANCE = 45

type Row = { frame: Frame, label: TextLabel, extra: TextLabel?, ring: ImageLabel?, amulet: TextLabel? }

local CollectSpot = {}

local player = Players.LocalPlayer
local current: Types.PlayerState?
local boardGui: BillboardGui
local moneyRow: Row
local diamondRow: Row
local hintRow: Row
local sign: Model
local signGui: SurfaceGui
local signButton: MenuKit.Button

-- `size` em parte da altura do quadro: o texto acompanha a distância da câmera.
local function addText(parent: Instance, order: number, size: number, colors: { Color3 }): TextLabel
	local label = Instance.new("TextLabel")
	label.LayoutOrder = order
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Size = UDim2.fromScale(0, 1)
	label.TextWrapped = false
	label.Text = ""
	TextStyle.apply(label, colors)
	boardGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		label.TextSize = math.clamp(math.round(boardGui.AbsoluteSize.Y * size), 1, 100)
	end)
	label.Parent = parent
	return label
end

local function addRow(order: number, height: number, colors: { Color3 }, icon: string?): Row
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.LayoutOrder = order
	frame.Size = UDim2.fromScale(1, height)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0.012, 0)
	layout.Parent = frame
	if icon then
		local image = HudKit.icon(frame, icon, 0)
		image.SizeConstraint = Enum.SizeConstraint.RelativeYY
		image.Size = UDim2.fromScale(1.05, 1.05)
	end
	local row: Row = { frame = frame, label = addText(frame, 1, height * 0.92, colors), extra = nil }
	frame.Parent = boardGui
	return row
end

-- O anel em uso e o multiplicador dele, no fim da linha.
local function addAmulet(row: Row, height: number)
	local ring = HudKit.icon(row.frame, "", 3)
	ring.LayoutOrder = 3
	ring.SizeConstraint = Enum.SizeConstraint.RelativeYY
	ring.Size = UDim2.fromScale(1.3, 1.3)
	row.ring = ring
	row.amulet = addText(row.frame, 4, height * 0.65, HudKit.colors.diamond)
end

local function drawAmulet(row: Row, state: Types.PlayerState, kind: AmuletConfig.Kind)
	local amulet = Formulas.equippedAmulet(state.equippedAmulets, kind)
	local ring, label = row.ring :: ImageLabel, row.amulet :: TextLabel
	ring.Visible, label.Visible = amulet ~= nil, amulet ~= nil
	if amulet then
		ring.Image = MenuKit.amuletImage(amulet)
		label.Text = `{amulet.multiplier}x`
	end
end

local function createBoard()
	boardGui = Instance.new("BillboardGui")
	boardGui.Name = "CollectBoard"
	boardGui.Size = UDim2.fromScale(BOARD_SIZE.X, BOARD_SIZE.Y)
	boardGui.StudsOffsetWorldSpace = BOARD_POSITION
	boardGui.MaxDistance = BOARD_DISTANCE
	boardGui.LightInfluence = 0
	boardGui.ClipsDescendants = false
	boardGui.ResetOnSpawn = false
	boardGui.Enabled = false
	local layout = Instance.new("UIListLayout")
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = boardGui
	moneyRow = addRow(1, MONEY_ROW, HudKit.colors.money, Icons.money)
	moneyRow.extra = addText(moneyRow.frame, 2, MONEY_ROW * 0.6, HudKit.colors.bonus)
	diamondRow = addRow(2, DIAMOND_ROW, HudKit.colors.diamond, Icons.diamond)
	addAmulet(moneyRow, MONEY_ROW)
	addAmulet(diamondRow, DIAMOND_ROW)
	hintRow = addRow(3, HINT_ROW, HudKit.colors.white)
	boardGui.Parent = player:WaitForChild("PlayerGui")
end

local function createSign()
	sign, signGui = WoodSign.create("AutoCollectSign", SIGN_SIZE, SIGN_HEIGHT, SIGN_PIXELS)
	signGui.MaxDistance = SIGN_DISTANCE
	signGui.Enabled = false
	local width = SIGN_SIZE.X * SIGN_PIXELS
	MenuKit.text(signGui, "COLETA", { size = Vector2.new(width - 40, 56), at = Vector2.new(20, 14), max = 52 })
	MenuKit.text(signGui, "AUTOMÁTICA", { size = Vector2.new(width - 40, 56), at = Vector2.new(20, 64), max = 52 })
	signButton = MenuKit.button(signGui, {
		name = "Buy",
		size = Vector2.new(width - 70, 76),
		at = Vector2.new(35, 134),
		theme = "gray",
		text = "...",
		max = 50,
		onActivated = function()
			Store.buy(PASS_KEY)
		end,
	})
	-- No PlayerGui, preso por Adornee: é assim que botões no mundo recebem cliques.
	signGui.Parent = player:WaitForChild("PlayerGui")
end

local function getBoost(state: Types.PlayerState): number
	return Formulas.boostMultiplier(state.boostEndsAt, state.party, Workspace:GetServerTimeNow())
end

-- Tudo o que multiplica a renda: rebirth, amigos, amuleto, passe e o bônus de tempo.
local function getMultiplier(state: Types.PlayerState): number
	local base = 0
	for _, item in state.items do
		if item.kind == "creature" and item.slot then
			base += Formulas.incomePerSecond(item.regionId, item.rarity, item.modifier, item.quality)
		end
	end
	return if base > 0 then state.incomePerSecond / base * getBoost(state) else 1
end

local function drawBoard(state: Types.PlayerState, automatic: boolean)
	local multiplier = getMultiplier(state)
	local extra = moneyRow.extra :: TextLabel
	extra.Visible = multiplier > 1.005
	extra.Text = `({math.round(multiplier * 100) / 100}x)`
	-- Na coleta automática nada fica pendente: mostra a renda.
	moneyRow.label.Text = if automatic
		then `+${Format.number(state.incomePerSecond * getBoost(state))}/s`
		else `${Format.number(math.floor(state.pendingMoney))}`
	drawAmulet(moneyRow, state, "money")
	drawAmulet(diamondRow, state, "diamonds")
	diamondRow.frame.Visible = not automatic
	diamondRow.label.Text = Format.number(state.pendingDiamonds)
	hintRow.label.Text = if automatic then "Coleta automática" else "Fique aqui para coletar"
end

function CollectSpot.start()
	createBoard()
	createSign()
end

-- O que estava pendente virou dinheiro: a coleta. No rebirth o pendente também some, mas o dinheiro não sobe.
local function celebrate(before: Types.PlayerState, state: Types.PlayerState)
	local automatic = Formulas.collectsAlone(state.passes[PASS_KEY] == true, state.tutorialStep)
	local base = findBase()
	local button = base and base:FindFirstChild("CollectButton")
	if
		not automatic
		and state.pendingMoney < before.pendingMoney
		and state.money > before.money
		and button
		and button:IsA("BasePart")
	then
		GameSounds.play("collect")
		MoneyBurst.play(button, before.pendingMoney / math.max(state.incomePerSecond, 1))
	end
end

function CollectSpot.update(state: Types.PlayerState)
	if current then
		celebrate(current, state)
	end
	current = state
	CollectSpot.tick()
end

-- A base pode sumir e voltar com o streaming, e o preço chega depois.
function CollectSpot.tick()
	local state = current
	local base = findBase()
	local button = base and base:FindFirstChild("CollectButton")
	if not state or not button or not button:IsA("BasePart") then
		boardGui.Enabled = false
		signGui.Enabled = false
		sign.Parent = nil
		return
	end
	local inTutorial = state.tutorialStep ~= "done"
	local owned = state.passes[PASS_KEY] == true
	boardGui.Adornee = button
	boardGui.Enabled = true
	drawBoard(state, Formulas.collectsAlone(owned, state.tutorialStep))

	local forSale = not owned and not inTutorial
	signGui.Enabled = forSale
	if not forSale then
		sign.Parent = nil
		return
	end
	if not sign.Parent then
		sign:PivotTo(button.CFrame * SIGN_OFFSET)
		sign.Parent = Workspace
	end
	local price, loaded = Store.getPrice(PASS_KEY)
	if price then
		signButton.set(tostring(price), "purple", true, MenuKit.icons.robux)
	else
		signButton.set(if loaded then "Em breve" else "...", "gray", false)
	end
end

return CollectSpot
