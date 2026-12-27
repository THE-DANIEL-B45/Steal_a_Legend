--!strict
-- O que há em cada slot do templo, inclusive ovos e slots vazios, e as criaturas da mochila.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local NameTagConfig = require(Shared.Config.NameTagConfig)
local Types = require(Shared.Types)

local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local itemTile = require(script.Parent:WaitForChild("itemTile"))
local listCreatures = require(script.Parent.listCreatures)
local request = require(script.Parent.request)

local SIZE = Vector2.new(900, 620)
local ROW_HEIGHT = 110

local Creatures = {}

local window: Kit.Window
local slotsLabel: TextLabel
local incomeLabel: TextLabel
local state: Types.PlayerState?
local drawn = "" -- o que está na tela; a renda chega a cada segundo e não deve refazer a lista
local eggLabels: { { label: TextLabel, egg: Types.Egg } } = {}

local function describe(current: Types.PlayerState): string
	local parts = {}
	for id, item in current.items do
		if item.slot or item.kind == "creature" then
			table.insert(parts, `{id}:{item.kind}:{item.slot}`)
		end
	end
	table.sort(parts)
	return `{current.followerId}|{current.slotCount}|{current.extraSlots}|{current.incomePerSecond}|{table.concat(parts, "|")}`
end

local function addRow(theme: MenuKit.Theme, item: Types.Item?): Frame
	local page, width = Kit.page(window, ROW_HEIGHT)
	local plate = MenuKit.plate(page, { size = Vector2.new(width, ROW_HEIGHT), theme = theme })
	if item then
		itemTile(plate, item, ROW_HEIGHT - 16, Vector2.new(8, 8))
		MenuKit.text(plate, ItemText.title(item), {
			size = Vector2.new(330, 44),
			at = Vector2.new(116, 6),
			max = 36,
			colors = NameTagConfig.rarities[if item.kind == "creature"
				then ItemText.rarity(item.creatureId, item.rarity)
				else item.rarity],
			align = Enum.TextXAlignment.Left,
		})
	end
	return plate
end

local function addChips(plate: Frame, creature: Types.Creature)
	local income = Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
	local chips = {
		{ text = `${Format.number(income)}/s`, icon = MenuKit.icons.money, theme = "night", width = 146 },
		{ text = `x{Formulas.followerMultiplier(creature)}`, icon = MenuKit.icons.velocidade, theme = "night", width = 104 },
		{ text = creature.quality, theme = NameTagConfig.qualities[creature.quality], width = 122 },
	}
	local modifier = NameTagConfig.modifiers[creature.modifier]
	if modifier then
		table.insert(chips, { text = creature.modifier, theme = modifier.colors, width = 122 })
	end
	local left = 116
	for _, chip in chips :: { any } do
		MenuKit.chip(plate, chip.text, {
			size = Vector2.new(chip.width, 38),
			at = Vector2.new(left, 58),
			theme = chip.theme,
			icon = chip.icon,
			max = 22,
		})
		left += chip.width + 8
	end
end

local function describeEgg(egg: Types.Egg): string
	-- hatchAt vem do relógio do servidor, não do aparelho do jogador.
	local left = (egg.hatchAt or 0) - Workspace:GetServerTimeNow()
	return if left > 0 then Format.duration(left) else "Pronto!"
end

local function addSlot(slot: number, item: Types.Item?, followerId: string?)
	if not item then
		local plate = addRow("night")
		MenuKit.image(plate, MenuKit.icons.egg, {
			size = Vector2.new(64, 64),
			at = Vector2.new(26, 22),
			color = Color3.fromRGB(70, 74, 100),
		})
		MenuKit.text(plate, `Slot {slot} vazio`, {
			size = Vector2.new(500, 48),
			at = Vector2.new(116, 30),
			max = 32,
			color = MenuKit.colors.soft,
			align = Enum.TextXAlignment.Left,
		})
	elseif item.kind == "egg" then
		local plate = addRow("slate", item)
		local label = MenuKit.chip(plate, describeEgg(item), {
			size = Vector2.new(190, 38),
			at = Vector2.new(116, 58),
			theme = "night",
			icon = MenuKit.icons.clock,
			max = 26,
		})
		table.insert(eggLabels, { label = label, egg = item })
	else
		local following = followerId == item.id
		local plate = addRow(if following then "teal" else "slate", item)
		addChips(plate, item)
		local width = plate.Size.X.Offset
		MenuKit.button(plate, {
			name = "Follow",
			size = Vector2.new(168, 48),
			at = Vector2.new(width - 180, 7),
			theme = if following then "red" else "green",
			text = if following then "Parar" else "Seguir",
			onActivated = function()
				request("SetFollower", if following then nil else item.id)
			end,
		})
		MenuKit.button(plate, {
			name = "Store",
			size = Vector2.new(168, 42),
			at = Vector2.new(width - 180, 61),
			theme = "blue",
			text = "Guardar",
			max = 24,
			onActivated = function()
				request("StoreCreature", item.id)
			end,
		})
	end
end

local function draw(force: boolean)
	local current = state
	if not current or not window.isOpen() then
		return
	end
	local description = describe(current)
	if description == drawn and not force then
		return
	end
	drawn = description

	Kit.clear(window.body)
	table.clear(eggLabels)
	local bySlot: { [number]: Types.Item } = {}
	local usedSlots = 0
	for _, item in current.items do
		if item.slot then
			bySlot[item.slot] = item
			usedSlots += 1
		end
	end
	local openSlots = current.slotCount + current.extraSlots
	slotsLabel.Text = `{usedSlots} / {openSlots}`
	-- A renda total tem os multiplicadores do jogador; a de cada criatura, não.
	incomeLabel.Text = `${Format.number(current.incomePerSecond)}/s`
	for slot = 1, openSlots do
		addSlot(slot, bySlot[slot], current.followerId)
	end

	local stored = {}
	for _, creature in listCreatures(current) do
		if not creature.slot then
			table.insert(stored, creature)
		end
	end
	if #stored > 0 then
		local page = Kit.page(window, 46)
		MenuKit.text(page, "NA MOCHILA: não geram renda", {
			size = Vector2.new(600, 42),
			at = Vector2.new(4, 2),
			max = 30,
			color = MenuKit.colors.gold,
			align = Enum.TextXAlignment.Left,
		})
	end
	for _, creature in stored do
		addChips(addRow("night", creature), creature)
	end
end

function Creatures.start()
	window = Kit.window("Criaturas", {
		maxSize = SIZE,
		icon = Icons.creatures,
		theme = "orange",
		drawn = true,
		scroll = true,
		footerHeight = 84,
	})
	slotsLabel = MenuKit.chip(window.header, "", {
		size = Vector2.new(150, 50),
		at = Vector2.new(SIZE.X - 244, 17),
		theme = "night",
		icon = MenuKit.icons.house,
		max = 28,
	})
	local footer = window.footer :: Frame
	incomeLabel = MenuKit.chip(footer, "", {
		size = Vector2.new(330, 60),
		at = Vector2.new(16, 12),
		theme = "night",
		icon = MenuKit.icons.money,
		max = 34,
	})
	MenuKit.button(footer, {
		name = "EquipBest",
		size = Vector2.new(SIZE.X - 378, 64),
		at = Vector2.new(362, 10),
		theme = "green",
		text = "Equipar melhores",
		icon = MenuKit.icons.treadmill,
		max = 34,
		onActivated = function()
			request("EquipBest")
		end,
	})
end

function Creatures.open()
	window.open()
	draw(true)
end

function Creatures.update(newState: Types.PlayerState)
	state = newState
	draw(false)
end

function Creatures.tick()
	if window.isOpen() then
		for _, entry in eggLabels do
			entry.label.Text = describeEgg(entry.egg)
		end
	end
end

return Creatures
