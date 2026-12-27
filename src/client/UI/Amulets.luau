--!strict
-- Loja de amuletos, aberta no balcão dela no spawn: compra com diamantes e equipa.
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local AmuletConfig = require(Shared.Config.AmuletConfig)
local Format = require(Shared.Format)
local Types = require(Shared.Types)

local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local request = require(script.Parent.request)

type Look = { title: string, icon: string, theme: string }
local LOOKS: { [string]: Look } = {
	money = { title = "Mais dinheiro", icon = MenuKit.icons.money, theme = "green" },
	treadmill = { title = "Mais Velocidade", icon = MenuKit.icons.velocidade, theme = "blue" },
}
local SIZE = Vector2.new(900, 616)
local ROW_HEIGHT = 76

type Row = { amulet: AmuletConfig.Amulet, button: MenuKit.Button, equipped: Frame }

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
	balance.Text = Format.number(state.diamonds)
	for _, row in rows do
		local amulet, button = row.amulet, row.button
		local equipped = state.equippedAmulets[amulet.kind] == amulet.id
		row.equipped.Visible = equipped
		if equipped then
			button.set("Equipado", "gray", false)
		elseif state.amulets[amulet.id] then
			button.set("Equipar", "blue", true)
		else
			local canPay = state.diamonds >= amulet.price
			button.set(Format.number(amulet.price), if canPay then "green" else "gray", canPay, MenuKit.icons.diamond)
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

local function addAmulet(amulet: AmuletConfig.Amulet, look: Look, at: Vector2, width: number)
	local plate = MenuKit.plate(window.body, {
		name = amulet.id,
		size = Vector2.new(width, ROW_HEIGHT),
		at = at,
		theme = look.theme,
		rays = true,
	})
	local equipped = Instance.new("Frame")
	equipped.Name = "Equipped"
	equipped.BackgroundTransparency = 1
	equipped.Position = UDim2.fromOffset(3, 3)
	equipped.Size = UDim2.new(1, -6, 1, -6)
	equipped.ZIndex = 7
	MenuKit.corner(equipped, 9)
	MenuKit.stroke(equipped, MenuKit.colors.gold, 5)
	equipped.Parent = plate
	MenuKit.image(plate, MenuKit.icons.medal, { size = Vector2.new(70, 70), at = Vector2.new(10, 3), rotation = -8 })
	MenuKit.text(plate, `{amulet.multiplier}x`, {
		size = Vector2.new(120, 60),
		at = Vector2.new(88, 7),
		max = 46,
		align = Enum.TextXAlignment.Left,
	})
	local button = MenuKit.button(plate, {
		name = "Buy",
		size = Vector2.new(176, 54),
		at = Vector2.new(width - 188, 10),
		theme = "gray",
		text = "",
		max = 30,
		onActivated = function()
			press(amulet)
		end,
	})
	table.insert(rows, { amulet = amulet, button = button, equipped = equipped })
end

-- `openStore` leva aos pacotes de diamantes.
function Amulets.start(openStore: () -> ())
	window = Kit.window("Amuletos", { maxSize = SIZE, icon = MenuKit.icons.medal, theme = "purple", drawn = true })
	balance = MenuKit.chip(window.header, "", {
		size = Vector2.new(190, 54),
		at = Vector2.new(SIZE.X - 354, 15),
		theme = "night",
		icon = MenuKit.icons.diamond,
		max = 32,
	})
	MenuKit.button(window.header, {
		name = "BuyDiamonds",
		size = Vector2.new(58, 56),
		at = Vector2.new(SIZE.X - 154, 14),
		theme = "green",
		text = "+",
		max = 44,
		onActivated = openStore,
	})
	local width = (SIZE.X - 48) / 2
	for column, kind in AmuletConfig.kinds do
		local look = LOOKS[kind]
		local left = 16 + (column - 1) * (width + 16)
		MenuKit.image(window.body, look.icon, { size = Vector2.new(46, 46), at = Vector2.new(left + 4, 4), rotation = -8 })
		MenuKit.text(window.body, look.title, {
			size = Vector2.new(width - 64, 40),
			at = Vector2.new(left + 58, 7),
			max = 30,
			align = Enum.TextXAlignment.Left,
		})
		local line = 0
		for _, amulet in AmuletConfig.amulets do
			if amulet.kind == kind then
				addAmulet(amulet, look, Vector2.new(left, 56 + line * (ROW_HEIGHT + 10)), width)
				line += 1
			end
		end
	end
	MenuKit.text(window.body, "Um de cada tipo por vez. O rebirth não tira!", {
		size = Vector2.new(SIZE.X - 40, 32),
		at = Vector2.new(20, SIZE.Y - 130),
		max = 24,
		color = MenuKit.colors.gold,
	})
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
