--!strict
-- Mostra a quem voltou as criaturas que mudaram no jogo e as melhores que ele recebeu no lugar
-- (Formulas.replaceCreature). Abre depois da janela do ganho com o jogador fora. As novas já estão com
-- ele; se sair sem fechar, a janela volta na próxima visita.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local Label = require(Shared.Label)
local Types = require(Shared.Types)

local Entrance = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("Entrance"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local OfflinePopup = require(script.Parent.OfflinePopup)
local Translate = require(script.Parent:WaitForChild("Translate"))
local itemTile = require(script.Parent:WaitForChild("itemTile"))
local request = require(script.Parent.request)

local SIZE = Vector2.new(720, 640)
local FOOTER = 92
local NO_MODIFIER = "Nenhum"
local ROW = 192
local TILE = 108
local NEW_TILE = 128
local SIDE = 250 -- largura da coluna de cada criatura

local ReplacedPopup = {}

local window: Kit.Window
local shown = false

local function getIncome(creature: Types.Creature): number
	return Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
end

local function addSide(row: Frame, creature: Types.Creature, left: number, pixels: number, isNew: boolean)
	itemTile(row, creature, pixels, Vector2.new(left + (SIDE - pixels) / 2, 10 + (NEW_TILE - pixels) / 2))
	local details = if creature.modifier == NO_MODIFIER then Label.of(creature.quality) else `{Label.of(creature.modifier)} · {Label.of(creature.quality)}`
	MenuKit.text(row, ItemText.title(creature), {
		size = Vector2.new(SIDE, 30),
		at = Vector2.new(left, NEW_TILE + 10),
		max = 28,
		color = if isNew then MenuKit.colors.gold else MenuKit.colors.soft,
	})
	local detailsLabel = MenuKit.text(row, "", {
		size = Vector2.new(SIDE, 22),
		at = Vector2.new(left, NEW_TILE + 38),
		max = 20,
		color = MenuKit.colors.soft,
	})
	Translate.set(detailsLabel, details)
end

local function addRow(replacement: Types.Replacement)
	local page, width = Kit.page(window, ROW)
	local row = MenuKit.plate(page, {
		name = "Row",
		size = Vector2.new(width, ROW),
		at = Vector2.zero,
		theme = "slate",
	})
	local old, new = replacement.old, replacement.new
	local right = width - SIDE - 8
	MenuKit.sparkles(row, Vector2.new(right + SIDE / 2, 10 + NEW_TILE / 2), 84)
	addSide(row, old, 8, TILE, false)
	addSide(row, new, right, NEW_TILE, true)
	local middle = width / 2
	MenuKit.image(row, MenuKit.icons.arrow, {
		size = Vector2.new(70, 70),
		at = Vector2.new(middle - 35, 28),
	})
	MenuKit.chip(row, `x{Format.gain(getIncome(new) / getIncome(old))}`, {
		size = Vector2.new(116, 42),
		at = Vector2.new(middle - 58, 104),
		theme = "green",
		icon = MenuKit.icons.money,
		max = 26,
	})
end

local function open(replaced: { Types.Replacement })
	local page, width = Kit.page(window, 34)
	MenuKit.text(page, "These creatures changed in the game, so you got others instead:", {
		size = Vector2.new(width, 32),
		at = Vector2.new(0, 0),
		max = 24,
		color = MenuKit.colors.soft,
	})
	for _, replacement in replaced do
		addRow(replacement)
	end
	window.open()
end

function ReplacedPopup.start()
	window = Kit.window("You got better ones!", {
		maxSize = SIZE,
		icon = MenuKit.icons.gift,
		theme = "purple",
		drawn = true,
		scroll = true,
		footerHeight = FOOTER,
		onClose = function()
			request("ClaimReplaced")
		end,
	})
	MenuKit.button(window.footer :: Frame, {
		size = Vector2.new(SIZE.X - 32, 70),
		at = Vector2.new(16, 10),
		theme = "green",
		text = "CLAIM!",
		max = 38,
		onActivated = window.close,
	})
end

function ReplacedPopup.update(state: Types.PlayerState)
	if not shown and #state.replaced > 0 and state.tutorialStep == "done" then
		shown = true
		local replaced = state.replaced
		OfflinePopup.whenDone(function()
			Entrance.whenDone(function()
				open(replaced)
			end)
		end)
	end
end

return ReplacedPopup
