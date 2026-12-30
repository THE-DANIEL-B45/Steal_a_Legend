--!strict
-- Loja do spawn, aberta no aro dela (World/ShopRings): vende os ovos e as criaturas da mochila e compra rastros com diamantes.
-- As exclusivas aparecem com um aviso no lugar do preço; o servidor também recusa a venda delas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local Label = require(Shared.Label)
local TrailConfig = require(Shared.Config:WaitForChild("TrailConfig"))
local NameTagConfig = require(Shared.Config.NameTagConfig)
local Types = require(Shared.Types)

local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuFx = require(script.Parent:WaitForChild("MenuFx"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local Translate = require(script.Parent:WaitForChild("Translate"))
local itemTile = require(script.Parent:WaitForChild("itemTile"))
local listCreatures = require(script.Parent.listCreatures)
local request = require(script.Parent.request)

local SIZE = Vector2.new(900, 610)
local COLUMNS = 4
local GAP = 14
local CARD = Vector2.new(206, 328)
local TRAIL_CARD = Vector2.new(206, 252)
local PREVIEW = Vector2.new(186, 124)

type Mode = "sell" | "buy"
local MODES: { { mode: Mode, text: string, icon: string } } = {
	{ mode = "buy", text = "Buy", icon = "rbxassetid://114764547154418" },
	{ mode = "sell", text = "Sell", icon = Icons.money },
}
type Kind = "creature" | "egg"
local TABS: { { kind: Kind, text: string, icon: string, empty: string } } = {
	{ kind = "creature", text = "Creatures", icon = MenuKit.icons.paw, empty = "No creatures in your backpack." },
	{ kind = "egg", text = "Eggs", icon = MenuKit.icons.egg, empty = "No eggs in your backpack." },
}

local SELL_ALL_WIDTH = 324
local TIERS = { "slate", "teal", "blue", "purple", "orange", "cosmic" }

local Shop = { window = {} :: Kit.Handle }

local window: Kit.Window
local modeButtons: { MenuKit.Button } = {}
local mode: Mode = "buy"
local trailButtons: { { trail: TrailConfig.Trail, button: MenuKit.Button, equipped: Frame } } = {}
local balance: TextLabel?
local openStore: (section: string) -> ()
local waiting = false
local state: Types.PlayerState?
local selected = TABS[1]
local drawn = ""

-- Do mais valioso para o menos.
local function listItems(current: Types.PlayerState): { Types.Item }
	local items: { Types.Item } = {}
	if selected.kind == "creature" then
		for _, creature in listCreatures(current) do
			if not creature.slot then
				table.insert(items, creature)
			end
		end
		return items
	end
	for _, item in current.items do
		if item.kind == "egg" and not item.slot then
			table.insert(items, item)
		end
	end
	table.sort(items, function(a, b)
		local valueA, valueB = Formulas.itemSellValue(a), Formulas.itemSellValue(b)
		return if valueA ~= valueB then valueA > valueB else a.id < b.id
	end)
	return items
end

local draw: (force: boolean) -> ()

local function drawItem(page: Frame, item: Types.Item, at: Vector2)
	local exclusive = item.kind == "creature" and Formulas.isExclusive(item.creatureId)
	local card = MenuKit.plate(page, { size = CARD, at = at, theme = if exclusive then "exclusive" else "slate" })
	itemTile(card, item, CARD.X - 20, Vector2.new(10, 10))
	MenuKit.text(card, ItemText.title(item), {
		size = Vector2.new(CARD.X - 12, 34),
		at = Vector2.new(6, CARD.X - 6),
		max = 26,
		colors = NameTagConfig.rarities[if item.kind == "creature"
			then ItemText.rarity(item.creatureId, item.rarity)
			else item.rarity],
	})
	local modifier = NameTagConfig.modifiers[item.modifier]
	local details = {}
	if modifier then
		table.insert(details, Label.of(item.modifier))
	end
	if item.kind == "creature" then
		table.insert(details, Label.of(item.quality))
	end
	local detailsLabel = MenuKit.text(card, "", {
		size = Vector2.new(CARD.X - 12, 26),
		at = Vector2.new(6, CARD.X + 28),
		max = 20,
		colors = if modifier then modifier.colors else nil,
	})
	Translate.set(detailsLabel, table.concat(details, " · "))
	if exclusive then
		MenuKit.chip(card, "Exclusive:\ncan't be sold", {
			name = "NotForSale",
			size = Vector2.new(CARD.X - 20, 54),
			at = Vector2.new(10, CARD.Y - 64),
			theme = "night",
			max = 21,
		})
		return
	end
	-- A venda não tem volta.
	MenuKit.confirmButton(card, {
		name = "Sell",
		size = Vector2.new(CARD.X - 20, 54),
		at = Vector2.new(10, CARD.Y - 64),
		theme = "green",
		text = `${Format.number(Formulas.itemSellValue(item))}`,
		icon = MenuKit.icons.money,
		max = 28,
		onActivated = function()
			request("SellItem", item.id)
		end,
	})
end

local function refreshTrails(current: Types.PlayerState)
	if balance then
		balance.Text = Format.number(current.diamonds)
	end
	for _, entry in trailButtons do
		local trail, button = entry.trail, entry.button
		local equipped = current.equippedTrail == trail.id
		entry.equipped.Visible = equipped
		if equipped then
			button.set("Remove", "gray", true)
		elseif current.trails[trail.id] then
			button.set("Equip", "blue", true)
		else
			button.set(Format.number(trail.price), if current.diamonds >= trail.price then "green" else "gray", true, MenuKit.icons.diamond)
		end
	end
end

local function pressTrail(trail: TrailConfig.Trail)
	local current = state
	if not current or waiting then
		return
	end
	waiting = true
	request(if current.trails[trail.id] then "EquipTrail" else "BuyTrail", trail.id)
	waiting = false
end

local function drawTrail(page: Frame, trail: TrailConfig.Trail, index: number, at: Vector2)
	-- A cor da placa sobe com o preço, como a raridade das criaturas.
	local tier = math.ceil(index / #TrailConfig.trails * #TIERS)
	local card = MenuKit.plate(page, { name = trail.id, size = TRAIL_CARD, at = at, theme = TIERS[tier] })
	MenuFx.gleam(card, 12, 4.4, 4.4 - index * 0.27)
	MenuFx.edge(card, 12, trail.colors[1], 3.6, index * 0.4)
	local preview = MenuKit.plate(card, { name = "Preview", size = PREVIEW, at = Vector2.new(10, 10), theme = "night", studs = false })
	preview.ClipsDescendants = true
	local photo = Instance.new("ImageLabel")
	photo.Name = "Photo"
	photo.BackgroundTransparency = 1
	photo.Size = UDim2.fromScale(1, 1)
	photo.Image = trail.image
	photo.ScaleType = Enum.ScaleType.Crop
	photo.ZIndex = 3
	photo.Parent = preview
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = photo
	MenuFx.wave(card, trail.name, {
		size = Vector2.new(TRAIL_CARD.X - 16, 34),
		at = Vector2.new(8, PREVIEW.Y + 16),
		max = 24,
		colors = MenuFx.flow.gold,
	})
	local equipped = Instance.new("Frame")
	equipped.Name = "Equipped"
	equipped.BackgroundTransparency = 1
	equipped.Size = UDim2.fromScale(1, 1)
	equipped.Visible = false
	equipped.ZIndex = 8
	equipped.Parent = card
	MenuKit.sticker(equipped, "IN USE", { size = Vector2.new(104, 36), at = Vector2.new(TRAIL_CARD.X - 100, 4), theme = "red" })
	local button = MenuKit.button(card, {
		name = "Buy",
		size = Vector2.new(TRAIL_CARD.X - 20, 56),
		at = Vector2.new(10, TRAIL_CARD.Y - 66),
		theme = "gray",
		text = "",
		max = 28,
		onActivated = function()
			pressTrail(trail)
		end,
	})
	MenuFx.gleam(button.frame, 12, 3, index % 4 * 0.5)
	table.insert(trailButtons, { trail = trail, button = button, equipped = equipped })
end

local function drawTrails(current: Types.PlayerState)
	local top, width = Kit.page(window, 62)
	MenuFx.wave(top, "TRAILS", {
		size = Vector2.new(300, 54),
		at = Vector2.new(8, 2),
		max = 44,
		colors = MenuFx.flow.offer,
		align = Enum.HorizontalAlignment.Left,
	})
	MenuKit.text(top, "Everyone sees it when you run!", {
		size = Vector2.new(286, 34),
		at = Vector2.new(306, 13),
		max = 22,
		color = MenuKit.colors.soft,
	})
	balance = MenuKit.chip(top, "", {
		size = Vector2.new(190, 52),
		at = Vector2.new(width - 256, 4),
		theme = "night",
		icon = MenuKit.icons.diamond,
		max = 30,
	})
	MenuKit.button(top, {
		name = "BuyDiamonds",
		size = Vector2.new(56, 54),
		at = Vector2.new(width - 60, 3),
		theme = "green",
		text = "+",
		max = 42,
		onActivated = function()
			openStore("diamonds")
		end,
	})
	local count = #TrailConfig.trails
	local page = Kit.page(window, math.ceil(count / COLUMNS) * (TRAIL_CARD.Y + GAP))
	for index, trail in TrailConfig.trails do
		local column, line = (index - 1) % COLUMNS, (index - 1) // COLUMNS
		drawTrail(page, trail, index, Vector2.new(4 + column * (TRAIL_CARD.X + GAP), 2 + line * (TRAIL_CARD.Y + GAP)))
	end
	refreshTrails(current)
end

-- As abas e, à direita, a venda de tudo o que está na aba, menos as exclusivas.
local function addTabs(items: { Types.Item })
	local page, width = Kit.page(window, 60)
	for index, tab in TABS do
		MenuKit.button(page, {
			name = tab.text,
			size = Vector2.new(210, 52),
			at = Vector2.new(4 + (index - 1) * 222, 2),
			theme = if tab == selected then "orange" else "slate",
			text = tab.text,
			icon = tab.icon,
			max = 26,
			onActivated = function()
				selected = tab
				draw(false)
			end,
		})
	end
	local ids, value = {}, 0
	for _, item in items do
		if Formulas.canSell(item) then
			table.insert(ids, item.id)
			value += Formulas.itemSellValue(item)
		end
	end
	if #ids < 2 then
		return
	end
	-- A venda não tem volta: o segundo toque confirma.
	local button = MenuKit.confirmButton(page, {
		name = "SellAll",
		size = Vector2.new(SELL_ALL_WIDTH, 56),
		at = Vector2.new(width - SELL_ALL_WIDTH - 4, 0),
		theme = "green",
		text = "SELL ALL",
		confirmText = "ARE YOU SURE?",
		icon = MenuKit.icons.money,
		max = 28,
		onActivated = function()
			request("SellItems", ids)
		end,
	})
	MenuFx.gleam(button.frame, 12, 3)
	MenuKit.sticker(page, `${Format.number(value)}`, { size = Vector2.new(108, 40), at = Vector2.new(width - SELL_ALL_WIDTH - 98, 8), theme = "gold", rotation = -6 })
end

function draw(force: boolean)
	local current = state
	if not current or not window.isOpen() then
		return
	end
	for index, entry in MODES do
		modeButtons[index].set(entry.text, if entry.mode == mode then "orange" else "slate", entry.mode ~= mode, entry.icon)
	end
	if mode == "buy" then
		if drawn ~= "buy" or force then
			drawn = "buy"
			trailButtons = {}
			Kit.clear(window.body)
			drawTrails(current)
		end
		refreshTrails(current)
		return
	end
	local items = listItems(current)
	local ids = { selected.kind :: string }
	for _, item in items do
		table.insert(ids, item.id)
	end
	local description = table.concat(ids, "|")
	if description == drawn and not force then
		return
	end
	drawn = description

	trailButtons, balance = {}, nil
	Kit.clear(window.body)
	addTabs(items)
	local page, width = Kit.page(window, math.max(math.ceil(#items / COLUMNS) * (CARD.Y + GAP), 200))
	if #items == 0 then
		MenuKit.text(page, selected.empty, { size = Vector2.new(width, 60), at = Vector2.new(0, 80), max = 36 })
	end
	for index, item in items do
		local column, line = (index - 1) % COLUMNS, (index - 1) // COLUMNS
		drawItem(page, item, Vector2.new(4 + column * (CARD.X + GAP), 2 + line * (CARD.Y + GAP)))
	end
end

-- `open` abre a loja de Robux em uma seção.
function Shop.start(open: (section: string) -> ())
	openStore = open
	window = Kit.window("Market", {
		maxSize = SIZE,
		icon = Icons.money,
		theme = "green",
		drawn = true,
		scroll = true,
	})
	for index, entry in MODES do
		modeButtons[index] = MenuKit.button(window.header, {
			name = entry.text,
			size = Vector2.new(200, 56),
			at = Vector2.new(SIZE.X - 94 - (#MODES - index + 1) * 210, 13),
			theme = "slate",
			text = entry.text,
			icon = entry.icon,
			max = 28,
			onActivated = function()
				mode = entry.mode
				window.body.CanvasPosition = Vector2.zero
				draw(false)
			end,
		})
	end
	Shop.window.isOpen, Shop.window.close = window.isOpen, window.close
	Shop.window.open = function()
		mode = "buy" -- sempre abre em Comprar
		window.body.CanvasPosition = Vector2.zero
		window.open()
		draw(true)
	end
end

function Shop.update(newState: Types.PlayerState)
	state = newState
	draw(false)
end

return Shop
