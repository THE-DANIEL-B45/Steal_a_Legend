--!strict
-- O que há em cada slot do templo, inclusive ovos e slots vazios, e as criaturas da mochila.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local Label = require(Shared.Label)
local NameTagConfig = require(Shared.Config.NameTagConfig)
local RegionArtConfig = require(Shared.Config.RegionArtConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local Types = require(Shared.Types)

local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local itemTile = require(script.Parent:WaitForChild("itemTile"))
local listCreatures = require(script.Parent.listCreatures)
local request = require(script.Parent.request)

local SIZE = Vector2.new(900, 620)
local ROW_HEIGHT = 138
local EMPTY_HEIGHT = 84
local LEFT = 142 -- do texto, depois da foto

local Creatures = {}

local window: Kit.Window
local slotsLabel: TextLabel
local incomeLabel: TextLabel
local followBest: MenuKit.Button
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
	local height = if item then ROW_HEIGHT else EMPTY_HEIGHT
	local page, width = Kit.page(window, height)
	local plate = MenuKit.plate(page, { size = Vector2.new(width, height), theme = theme })
	if item then
		-- O cenário e o nome da região de onde ela veio.
		local exclusive = item.kind == "creature" and Formulas.isExclusive(item.creatureId)
		MenuKit.scene(plate, if exclusive then RegionArtConfig.exclusive else RegionArtConfig.regions[item.regionId], 0.3)
		MenuKit.text(plate, if exclusive then "Exclusive" else RegionConfig[item.regionId].name, {
			name = "Region",
			size = Vector2.new(520, 34),
			at = Vector2.new(LEFT, 98),
			max = 28,
			outline = 4,
			align = Enum.TextXAlignment.Left,
		})
		itemTile(plate, item, ROW_HEIGHT - 16, Vector2.new(8, 8))
		MenuKit.text(plate, ItemText.title(item), {
			size = Vector2.new(294, 44),
			at = Vector2.new(LEFT, 5),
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
	local left = LEFT
	local function add(text: string, icon: string, width: number)
		MenuKit.chip(plate, text, {
			size = Vector2.new(width, 40),
			at = Vector2.new(left, 53),
			theme = "night",
			icon = icon,
			max = 26,
		})
		left += width + 8
	end
	add(`${Format.number(income)}/s`, MenuKit.icons.money, 190)
	add(Format.number(Formulas.creatureDamage(creature)), MenuKit.icons.damage, 160)
	add(`x{Formulas.followerMultiplier(creature)}`, MenuKit.icons.velocidade, 152)

	-- Qualidade e modificador ao lado do nome.
	MenuKit.chip(plate, Label.of(creature.quality), {
		size = Vector2.new(112, 36),
		at = Vector2.new(442, 12),
		theme = NameTagConfig.qualities[creature.quality],
		max = 21,
	})
	local modifier = NameTagConfig.modifiers[creature.modifier]
	if modifier then
		MenuKit.chip(plate, Label.of(creature.modifier), {
			size = Vector2.new(108, 36),
			at = Vector2.new(562, 12),
			theme = modifier.colors,
			max = 21,
		})
	end
end

local function describeEgg(egg: Types.Egg): string
	-- hatchAt vem do relógio do servidor, não do aparelho do jogador.
	local left = (egg.hatchAt or 0) - Workspace:GetServerTimeNow()
	return if left > 0 then Format.duration(left) else "Ready!"
end

local function addSlot(slot: number, item: Types.Item?, followerId: string?)
	if not item then
		local plate = addRow("night")
		MenuKit.image(plate, MenuKit.icons.egg, {
			size = Vector2.new(64, 64),
			at = Vector2.new(38, 10),
			color = Color3.fromRGB(70, 74, 100),
		})
		MenuKit.text(plate, `Slot {slot} empty`, {
			size = Vector2.new(500, 48),
			at = Vector2.new(LEFT, 18),
			max = 32,
			color = MenuKit.colors.soft,
			align = Enum.TextXAlignment.Left,
		})
	elseif item.kind == "egg" then
		local plate = addRow("slate", item)
		local label = MenuKit.chip(plate, describeEgg(item), {
			size = Vector2.new(190, 38),
			at = Vector2.new(LEFT, 54),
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
			size = Vector2.new(168, 54),
			at = Vector2.new(width - 180, 14),
			theme = if following then "red" else "green",
			text = if following then "Stop" else "Follow",
			onActivated = function()
				request("SetFollower", if following then nil else item.id)
			end,
		})
		MenuKit.button(plate, {
			name = "Store",
			size = Vector2.new(168, 48),
			at = Vector2.new(width - 180, 77),
			theme = "blue",
			text = "Store",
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
	local best = Formulas.bestFollower(current.items, current.followerId)
	local alreadyBest = best ~= nil and best.id == current.followerId
	followBest.set(
		"Best follower",
		if best and not alreadyBest then "teal" else "gray",
		best ~= nil and not alreadyBest,
		if alreadyBest then MenuKit.icons.check else MenuKit.icons.paw
	)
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
		MenuKit.text(page, "IN BACKPACK: no income", {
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
	window = Kit.window("Creatures", {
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
	incomeLabel = MenuKit.chip(window.header, "", {
		size = Vector2.new(210, 50),
		at = Vector2.new(SIZE.X - 464, 17),
		theme = "night",
		icon = MenuKit.icons.money,
		max = 28,
	})
	local footer = window.footer :: Frame
	local buttonSize = Vector2.new((SIZE.X - 48) / 2, 64)
	MenuKit.button(footer, {
		name = "EquipBest",
		size = buttonSize,
		at = Vector2.new(16, 10),
		theme = "green",
		text = "Equip best",
		icon = MenuKit.icons.treadmill,
		max = 34,
		onActivated = function()
			request("EquipBest")
		end,
	})
	followBest = MenuKit.button(footer, {
		name = "FollowBest",
		size = buttonSize,
		at = Vector2.new(32 + buttonSize.X, 10),
		theme = "teal",
		text = "Best follower",
		icon = MenuKit.icons.paw,
		max = 34,
		onActivated = function()
			request("FollowBest")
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
