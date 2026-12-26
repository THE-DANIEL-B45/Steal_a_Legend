--!strict
-- Venda das criaturas da mochila, aberta no balcão da loja.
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

local Shop = {}

local window: Kit.Window
local state: Types.PlayerState?
local drawn = ""

local function draw(force: boolean)
	local current = state
	if not current or not window.isOpen() then
		return
	end
	local creatures: { Types.Creature } = {}
	local ids = {}
	for _, creature in listCreatures(current) do
		if not creature.slot and not Formulas.isExclusive(creature.creatureId) then
			table.insert(creatures, creature)
			table.insert(ids, creature.id)
		end
	end
	local description = table.concat(ids, "|")
	if description == drawn and not force then
		return
	end
	drawn = description

	Kit.clear(window.body)
	Kit.text(window.body, "Só as criaturas da mochila podem ser vendidas.", Kit.textSize.small)
	if #creatures == 0 then
		Kit.text(window.body, "Nenhuma criatura na mochila.", Kit.textSize.normal)
	end
	for _, creature in creatures do
		local price = Formulas.sellValue(
			Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
		)
		local text = `Vender ${Format.number(price)}`
		local confirming = false
		Kit.row(window.body, ItemText.title(creature), ItemText.details(creature), {
			{
				text = text,
				color = Kit.colors.button,
				-- A venda não tem volta: pede um segundo toque.
				onActivated = function(button: TextButton)
					if confirming then
						request("SellCreature", creature.id)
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
end

function Shop.start()
	window = Kit.window("Loja: vender criaturas")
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
