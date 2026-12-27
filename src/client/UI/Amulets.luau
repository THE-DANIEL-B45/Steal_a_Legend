--!strict
-- Loja de amuletos, aberta no balcão dela no spawn: compra com diamantes e equipa.
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local AmuletConfig = require(Shared.Config.AmuletConfig)
local Format = require(Shared.Format)
local Types = require(Shared.Types)

local Kit = require(script.Parent.Kit)
local request = require(script.Parent.request)

local EFFECTS = { money = "de dinheiro das criaturas", treadmill = "de Velocidade na esteira" }

type Row = { amulet: AmuletConfig.Amulet, button: TextButton }

local Amulets = {}

local window: Kit.Window
local balance: TextLabel
local rows: { Row } = {}
local current: Types.PlayerState?
local waiting = false

local function draw()
	local state = current
	if not state or not window.isOpen() then
		return
	end
	balance.Text = `Você tem {Format.number(state.diamonds)} diamantes`
	for _, row in rows do
		local amulet, button = row.amulet, row.button
		if state.equippedAmulets[amulet.kind] == amulet.id then
			button.Text = "Equipado"
			button.BackgroundColor3 = Kit.colors.buy
		elseif state.amulets[amulet.id] then
			button.Text = "Equipar"
			button.BackgroundColor3 = Kit.colors.button
		else
			button.Text = `{Format.number(amulet.price)} diamantes`
			button.BackgroundColor3 = if state.diamonds >= amulet.price then Kit.colors.bonus else Kit.colors.disabled
		end
	end
end

local function press(amulet: AmuletConfig.Amulet)
	local state = current
	if not state or waiting then
		return
	end
	waiting = true
	request(if state.amulets[amulet.id] then "EquipAmulet" else "BuyAmulet", amulet.id)
	waiting = false
end

-- `openStore` leva aos pacotes de diamantes.
function Amulets.start(openStore: () -> ())
	window = Kit.window("Amuletos")
	balance = Kit.text(window.body, "", Kit.textSize.large)
	Kit.text(
		window.body,
		"Um de cada tipo por vez. Multiplicam com o rebirth, e ele não os tira.\n"
			.. "Suas criaturas nos slots encontram diamantes enquanto você joga.",
		Kit.textSize.small
	)
	Kit.button(window.body, "Comprar diamantes", UDim2.new(1, 0, 0, 40), Kit.colors.button, openStore)
	for _, amulet in AmuletConfig.amulets do
		local multiplier = string.gsub(tostring(amulet.multiplier), "%.", ",")
		local _, buttons = Kit.row(
			window.body,
			`{AmuletConfig.names[amulet.kind]} {multiplier}x`,
			`{multiplier}x {EFFECTS[amulet.kind]}`,
			{
				{
					text = "",
					color = Kit.colors.button,
					onActivated = function()
						press(amulet)
					end,
				},
			}
		)
		table.insert(rows, { amulet = amulet, button = buttons[1] })
	end
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		if prompt.Name == "AmuletPrompt" then
			window.open()
			draw()
		end
	end)
end

function Amulets.update(state: Types.PlayerState)
	current = state
	draw()
end

return Amulets
