--!strict
-- Tela com todas as chances dos ovos, lidas da configuração.
-- Desligada por decisão do dono (29/12/2026): as do ovo aparecem no EggCard. Para voltar: Odds.start() e um botão em Main.client.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local EggConfig = require(Shared.Config.EggConfig)
local Format = require(Shared.Format)
local Label = require(Shared.Label)
local NameTagConfig = require(Shared.Config.NameTagConfig)

local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))

local SIZE = Vector2.new(900, 616)
local GAP = 14
local PANEL = Vector2.new((SIZE.X - GAP * 4) / 3, 420)
local ROW_HEIGHT = 50

type Entry = { id: string, multiplier: number, chance: number }

local Odds = {}

local window: Kit.Window

local function addPanel(
	column: number,
	title: string,
	note: string,
	icon: string,
	entries: { Entry },
	getTheme: (id: string) -> MenuKit.Theme
)
	local panel = MenuKit.plate(window.body, {
		name = title,
		size = PANEL,
		at = Vector2.new(GAP + (column - 1) * (PANEL.X + GAP), 12),
		theme = "slate",
	})
	MenuKit.image(panel, icon, { size = Vector2.new(58, 58), at = Vector2.new(6, 2), rotation = -8 })
	local width = PANEL.X - 76
	MenuKit.text(panel, title, { size = Vector2.new(width, 34), at = Vector2.new(68, 4), max = 30 })
	MenuKit.text(panel, note, {
		size = Vector2.new(width, 24),
		at = Vector2.new(68, 38),
		max = 20,
		color = MenuKit.colors.soft,
	})
	for index, entry in entries do
		local row = MenuKit.plate(panel, {
			name = entry.id,
			size = Vector2.new(PANEL.X - 20, ROW_HEIGHT),
			at = Vector2.new(10, 72 + (index - 1) * (ROW_HEIGHT + 7)),
			theme = getTheme(entry.id),
			studs = false,
			corner = 9,
			outline = 3,
		})
		MenuKit.text(row, Label.of(entry.id), {
			size = Vector2.new(112, 40),
			at = Vector2.new(10, 5),
			max = 26,
			align = Enum.TextXAlignment.Left,
		})
		MenuKit.text(row, `{entry.multiplier}x`, {
			size = Vector2.new(60, 40),
			at = Vector2.new(124, 5),
			max = 26,
			color = MenuKit.colors.money,
		})
		MenuKit.text(row, Format.percent(entry.chance), {
			size = Vector2.new(70, 40),
			at = Vector2.new(PANEL.X - 98, 5),
			max = 26,
			align = Enum.TextXAlignment.Right,
		})
	end
end

function Odds.start()
	window = Kit.window("Odds", { maxSize = SIZE, icon = Icons.odds, theme = "teal", drawn = true })
	addPanel(1, "Rarity", "in the nest", MenuKit.icons.egg, EggConfig.rarities :: any, function(id)
		return MenuKit.rarityThemes[id]
	end)
	addPanel(2, "Modifier", "in the nest", MenuKit.icons.star, EggConfig.modifiers :: any, function(id)
		local modifier = NameTagConfig.modifiers[id]
		return if modifier then modifier.colors else "gray"
	end)
	addPanel(3, "Quality", "when hatching", MenuKit.icons.medal, EggConfig.qualities :: any, function(id)
		return NameTagConfig.qualities[id]
	end)
	MenuKit.text(window.body, "Income = region x rarity x modifier x quality", {
		size = Vector2.new(SIZE.X - 40, 36),
		at = Vector2.new(20, 444),
		max = 26,
		color = MenuKit.colors.money,
	})
	local luck = EggConfig.luck
	MenuKit.text(window.body, `Guaranteed luck: every {luck.eggs} eggs, 1 is {Label.of(luck.quality)} or better`, {
		size = Vector2.new(SIZE.X - 40, 36),
		at = Vector2.new(20, 480),
		max = 26,
		color = MenuKit.colors.gold,
	})
end

function Odds.open()
	window.open()
end

return Odds
