--!strict
-- Venda dos ovos e das criaturas da mochila, aberta no balcão da loja.
-- As exclusivas aparecem com um aviso no lugar do preço; o servidor também recusa a venda delas.
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local NameTagConfig = require(Shared.Config.NameTagConfig)
local Types = require(Shared.Types)

local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local Translate = require(script.Parent:WaitForChild("Translate"))
local itemTile = require(script.Parent:WaitForChild("itemTile"))
local listCreatures = require(script.Parent.listCreatures)
local request = require(script.Parent.request)

local SIZE = Vector2.new(900, 610)
local COLUMNS = 4
local GAP = 14
local CARD = Vector2.new(206, 328)

type Kind = "creature" | "egg"
local TABS: { { kind: Kind, text: string, icon: string, empty: string } } = {
	{ kind = "creature", text = "Criaturas", icon = MenuKit.icons.paw, empty = "Nenhuma criatura na mochila." },
	{ kind = "egg", text = "Ovos", icon = MenuKit.icons.egg, empty = "Nenhum ovo na mochila." },
}

local Shop = {}

local window: Kit.Window
local tabButtons: { MenuKit.Button } = {}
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
		table.insert(details, item.modifier)
	end
	if item.kind == "creature" then
		table.insert(details, item.quality)
	end
	local detailsLabel = MenuKit.text(card, "", {
		size = Vector2.new(CARD.X - 12, 26),
		at = Vector2.new(6, CARD.X + 28),
		max = 20,
		colors = if modifier then modifier.colors else nil,
	})
	Translate.set(detailsLabel, table.concat(details, " · "))
	if exclusive then
		MenuKit.chip(card, "Exclusiva: não\npode ser vendida", {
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

local function draw(force: boolean)
	local current = state
	if not current or not window.isOpen() then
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

	Kit.clear(window.body)
	for index, tab in TABS do
		tabButtons[index].set(tab.text, if tab == selected then "orange" else "slate", tab ~= selected, tab.icon)
	end
	local page, width = Kit.page(window, math.max(math.ceil(#items / COLUMNS) * (CARD.Y + GAP), 200))
	if #items == 0 then
		MenuKit.text(page, selected.empty, { size = Vector2.new(width, 60), at = Vector2.new(0, 80), max = 36 })
	end
	for index, item in items do
		local column, line = (index - 1) % COLUMNS, (index - 1) // COLUMNS
		drawItem(page, item, Vector2.new(4 + column * (CARD.X + GAP), 2 + line * (CARD.Y + GAP)))
	end
end

function Shop.start()
	window = Kit.window("Vender", {
		maxSize = SIZE,
		icon = Icons.money,
		theme = "green",
		drawn = true,
		scroll = true,
	})
	for index, tab in TABS do
		tabButtons[index] = MenuKit.button(window.header, {
			name = tab.text,
			size = Vector2.new(200, 56),
			at = Vector2.new(SIZE.X - 94 - (#TABS - index + 1) * 210, 13),
			theme = "slate",
			text = tab.text,
			icon = tab.icon,
			max = 28,
			onActivated = function()
				selected = tab
				draw(false)
			end,
		})
	end
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		if prompt.Name == "ShopPrompt" then
			window.open()
			draw(true)
		end
	end)
end

function Shop.update(newState: Types.PlayerState)
	state = newState
	draw(false)
end

return Shop
