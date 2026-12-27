--!strict
-- Venda dos ovos e das criaturas da mochila, aberta no balcão da loja.
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local Types = require(Shared.Types)

local Kit = require(script.Parent.Kit)
local listCreatures = require(script.Parent.listCreatures)
local request = require(script.Parent.request)

local CONFIRM_SECONDS = 3
local TAB_HEIGHT = 48

type Kind = "creature" | "egg"
local TABS: { { kind: Kind, text: string, empty: string } } = {
	{ kind = "creature", text = "Criaturas", empty = "Nenhuma criatura na mochila." },
	{ kind = "egg", text = "Ovos", empty = "Nenhum ovo na mochila." },
}

local Shop = {}

local window: Kit.Window
local state: Types.PlayerState?
local selected = TABS[1]
local drawn = ""

-- Do mais valioso para o menos.
local function listItems(current: Types.PlayerState): { Types.Item }
	local items: { Types.Item } = {}
	if selected.kind == "creature" then
		for _, creature in listCreatures(current) do
			if not creature.slot and not Formulas.isExclusive(creature.creatureId) then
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

local function drawItem(item: Types.Item)
	local text = `Vender ${Format.number(Formulas.itemSellValue(item))}`
	local confirming = false
	Kit.row(window.body, ItemText.title(item), ItemText.details(item), {
		{
			text = text,
			color = Kit.colors.button,
			-- A venda não tem volta: pede um segundo toque.
			onActivated = function(button: TextButton)
				if confirming then
					request("SellItem", item.id)
					return
				end
				confirming = true
				button.Text = "Confirmar?"
				button.BackgroundColor3 = Kit.colors.danger
				task.delay(CONFIRM_SECONDS, function()
					confirming = false
					button.Text = text
					button.BackgroundColor3 = Kit.colors.button
				end)
			end,
		},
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
	local tabs = Kit.grid(window.body, #TABS, TAB_HEIGHT)
	for _, tab in TABS do
		local color = if tab == selected then Kit.colors.button else Kit.colors.row
		Kit.button(tabs, tab.text, UDim2.new(), color, function()
			selected = tab
			draw(false)
		end)
	end
	Kit.text(window.body, "Só dá para vender o que está na mochila.", Kit.textSize.small)
	if #items == 0 then
		Kit.text(window.body, selected.empty, Kit.textSize.normal)
	end
	for _, item in items do
		drawItem(item)
	end
end

function Shop.start()
	window = Kit.window("Loja: vender")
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
