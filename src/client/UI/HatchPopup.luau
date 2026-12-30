--!strict
-- Janela com a foto da criatura ganha: prêmios, que vão para a mochila, e quem nasce longe do jogador.
-- As que nascem em um slot perto dele têm a revelação (World/HatchShow).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local Label = require(Shared.Label)
local NameTagConfig = require(Shared.Config.NameTagConfig)
local Types = require(Shared.Types)

local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuFx = require(script.Parent:WaitForChild("MenuFx"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))

local SIZE = Vector2.new(580, 610)
local EDGE = 16
local CARD = Vector2.new(SIZE.X - EDGE * 2, 412)
local PHOTO = 236
local CHIP_HEIGHT = 46
local GAP = 12
local NO_MODIFIER = "Nenhum"

type Chip = { text: string, theme: MenuKit.Theme, icon: string? }

local HatchPopup = {}

local window: Kit.Window

-- Etiquetas de mesma largura, lado a lado.
local function addChips(card: Frame, top: number, chips: { Chip })
	local width = (CARD.X - GAP * (#chips + 1)) / #chips
	for index, chip in chips do
		MenuKit.chip(card, chip.text, {
			size = Vector2.new(width, CHIP_HEIGHT),
			at = Vector2.new(GAP + (index - 1) * (width + GAP), top),
			theme = chip.theme,
			icon = chip.icon,
			max = 30,
		})
	end
end

function HatchPopup.start()
	window = Kit.window("New creature!", { maxSize = SIZE, icon = Icons.creatures, theme = "orange", drawn = true })
end

function HatchPopup.show(creature: Types.Creature, isNew: boolean)
	Kit.clear(window.body)
	local rarity = ItemText.rarity(creature.creatureId, creature.rarity)
	local theme = MenuKit.rarityThemes[rarity]
	local card = MenuKit.plate(window.body, {
		name = "Card",
		size = CARD,
		at = Vector2.new(EDGE, 12),
		theme = theme,
		corner = 16,
	})
	local center = Vector2.new(CARD.X / 2, PHOTO / 2 + 4)
	MenuFx.halo(card, center, 150, theme[1])
	MenuFx.gleam(card, 16, 2.6)
	MenuKit.sparkles(card, center, 130)
	local photo = Instance.new("ViewportFrame")
	photo.Name = "Photo"
	photo.BackgroundTransparency = 1
	photo.Size = UDim2.fromOffset(PHOTO, PHOTO)
	photo.Position = UDim2.fromOffset(center.X - PHOTO / 2, center.Y - PHOTO / 2)
	photo.ZIndex = 4
	photo.Parent = card
	fillPhoto(photo, creature.creatureId, creature.modifier, 1.2)
	MenuFx.float(photo, 5, 2.4)
	MenuFx.wave(card, ItemText.title(creature), {
		size = Vector2.new(CARD.X - 30, 58),
		at = Vector2.new(15, PHOTO + 2),
		max = 48,
		colors = MenuFx.flow.gold,
	})
	if isNew then
		MenuKit.sticker(card, "NEW!", { size = Vector2.new(120, 46), at = Vector2.new(CARD.X - 112, 14), theme = "pink" })
	end

	local kinds: { Chip } = {
		{ text = Label.of(rarity), theme = theme },
		{ text = Label.of(creature.quality), theme = NameTagConfig.qualities[creature.quality] },
	}
	if creature.modifier ~= NO_MODIFIER then
		table.insert(kinds, { text = Label.of(creature.modifier), theme = NameTagConfig.modifiers[creature.modifier].colors })
	end
	local top = CARD.Y - 2 * (CHIP_HEIGHT + GAP)
	addChips(card, top, kinds)
	local income = Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
	addChips(card, top + CHIP_HEIGHT + GAP, {
		{ text = `${Format.number(income)}/s`, theme = "green", icon = MenuKit.icons.money },
		{ text = Format.number(Formulas.creatureDamage(creature)), theme = "red", icon = MenuKit.icons.damage },
	})

	MenuKit.button(window.body, {
		size = Vector2.new(CARD.X, 74),
		at = Vector2.new(EDGE, CARD.Y + 24),
		theme = "green",
		text = "CONTINUE",
		max = 40,
		onActivated = window.close,
	})
	window.open()
end

return HatchPopup
