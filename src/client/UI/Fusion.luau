--!strict
-- Máquina de fusão, aberta no aro dela no spawn (World/ShopRings). Fundir: uma linha por grupo de criaturas iguais, da mochila e dos
-- slots. Polir: uma linha por criatura, que sobe um nível de qualidade por diamantes, sempre com sucesso.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local Label = require(Shared.Label)
local EggConfig = require(Shared.Config.EggConfig)
local NameTagConfig = require(Shared.Config.NameTagConfig)
local Types = require(Shared.Types)

local FusionShow = require(script.Parent:WaitForChild("FusionShow"))
local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local Kit = require(script.Parent.Kit)
local MenuFx = require(script.Parent:WaitForChild("MenuFx"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local burst = require(script.Parent:WaitForChild("burst"))
local itemTile = require(script.Parent:WaitForChild("itemTile"))
local listCreatures = require(script.Parent.listCreatures)
local request = require(script.Parent.request)

local SIZE = Vector2.new(900, 610)
local ROW_HEIGHT = 200
local TILE = 104
local TILE_BIG = 124 -- o resultado

-- `best` e `worst` são a maior e a menor qualidade do grupo: juntá-las não gasta duas boas.
type Mode = "fuse" | "polish"
type Pair = { best: Types.Creature, worst: Types.Creature, result: Types.Creature, count: number, inTemple: number }

local MODES: { { mode: Mode, text: string, icon: string } } = {
	{ mode = "fuse", text = "Fuse", icon = MenuKit.icons.fusion },
	{ mode = "polish", text = "Polish", icon = MenuKit.icons.star },
}

local Fusion = { window = {} :: Kit.Handle }

local window: Kit.Window
local state: Types.PlayerState?
local lastResult: Types.Creature?
local mode: Mode = "fuse"
local modeButtons: { MenuKit.Button } = {}
local openStore: (section: string) -> ()
local drawn = ""
local waiting = false -- do pedido até a cena acabar; a lista só é refeita depois

local function getIncome(creature: Types.Creature): number
	return Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
end

local function listPairs(current: Types.PlayerState): { Pair }
	local groups: { [string]: { Types.Creature } } = {}
	local order: { string } = {}
	-- Já vêm da maior renda para a menor, que dentro de um grupo é a ordem da qualidade.
	for _, creature in listCreatures(current) do
		local key = `{creature.creatureId}|{creature.modifier}`
		if not groups[key] then
			groups[key] = {}
			table.insert(order, key)
		end
		table.insert(groups[key], creature)
	end
	local pairsFound: { Pair } = {}
	for _, key in order do
		local group = groups[key]
		local best, worst = group[1], group[#group]
		local result = Formulas.fuse(best, worst)
		if result then
			local inTemple = 0
			for _, creature in group do
				inTemple += if creature.slot then 1 else 0
			end
			table.insert(
				pairsFound,
				{ best = best, worst = worst, result = result, count = #group, inTemple = inTemple }
			)
		end
	end
	return pairsFound
end

local draw: () -> ()

local function fuse(pair: Pair)
	if waiting then
		return
	end
	waiting = true
	local ok = request("FuseCreatures", pair.best.id, pair.worst.id)
	if ok then
		lastResult = pair.result
		if window.isOpen() then
			FusionShow.play(window, pair.best, pair.worst, pair.result)
		end
		window.body.CanvasPosition = Vector2.zero -- a criatura nova aparece no alto da lista
	end
	waiting = false
	drawn = ""
	draw()
end

-- Foto, qualidade e renda de uma das três criaturas da conta.
local function drawCreature(plate: Frame, creature: Types.Creature, x: number, pixels: number)
	itemTile(plate, creature, pixels, Vector2.new(x, 12 + (TILE_BIG - pixels) / 2))
	MenuKit.text(plate, Label.of(creature.quality), {
		size = Vector2.new(pixels + 20, 26),
		at = Vector2.new(x - 10, TILE_BIG + 14),
		max = 22,
		colors = NameTagConfig.qualities[creature.quality],
	})
	MenuKit.text(plate, `${Format.number(getIncome(creature))}/s`, {
		size = Vector2.new(pixels + 20, 28),
		at = Vector2.new(x - 10, TILE_BIG + 38),
		max = 24,
		color = MenuKit.colors.money,
	})
	local modifier = NameTagConfig.modifiers[creature.modifier]
	if modifier then
		MenuKit.sticker(plate, Label.of(creature.modifier), {
			size = Vector2.new(104, 32),
			at = Vector2.new(x + pixels / 2 - 52, 4),
			theme = modifier.colors,
			rotation = 0,
		})
	end
end

local function addSymbol(plate: Frame, text: string, x: number)
	MenuKit.text(plate, text, { size = Vector2.new(44, 60), at = Vector2.new(x, 40), max = 52 })
end

local function drawPair(pair: Pair)
	local page, width = Kit.page(window, ROW_HEIGHT)
	local plate = MenuKit.plate(page, { size = Vector2.new(width, ROW_HEIGHT), theme = "slate" })
	drawCreature(plate, pair.best, 22, TILE)
	addSymbol(plate, "+", 136)
	drawCreature(plate, pair.worst, 190, TILE)
	MenuKit.image(plate, MenuKit.icons.arrow, { size = Vector2.new(70, 70), at = Vector2.new(310, 36) })
	drawCreature(plate, pair.result, 398, TILE_BIG)
	MenuKit.text(plate, ItemText.title(pair.result), {
		size = Vector2.new(width - 562, 40),
		at = Vector2.new(550, 10),
		max = 32,
		colors = NameTagConfig.rarities[ItemText.rarity(pair.result.creatureId, pair.result.rarity)],
	})
	MenuKit.text(plate, `You have {pair.count}` .. (if pair.inTemple > 0 then ` ({pair.inTemple} in the temple)` else ""), {
		size = Vector2.new(width - 562, 28),
		at = Vector2.new(550, 52),
		max = 22,
		color = MenuKit.colors.soft,
	})
	-- As duas somem na fusão.
	MenuKit.confirmButton(plate, {
		name = "Fuse",
		size = Vector2.new(width - 582, 72),
		at = Vector2.new(560, 96),
		theme = "purple",
		text = "FUSE",
		icon = MenuKit.icons.fusion,
		max = 36,
		onActivated = function()
			fuse(pair)
		end,
	})
end

-- A ordem dos modificadores: cada fusão sobe um.
local function drawLadder()
	local page, width = Kit.page(window, 52)
	local steps = EggConfig.modifiers
	local step = width / #steps
	for index, entry in steps do
		local modifier = NameTagConfig.modifiers[entry.id]
		MenuKit.chip(page, entry.id, {
			size = Vector2.new(step - 44, 46),
			at = Vector2.new((index - 1) * step + 4, 3),
			theme = if modifier then modifier.colors else "gray",
			max = 24,
		})
		if index < #steps then
			MenuKit.image(page, MenuKit.icons.arrow, {
				size = Vector2.new(32, 32),
				at = Vector2.new(index * step - 36, 10),
			})
		end
	end
end

-- Clarão, anéis e brilhos sobre a criatura que acabou de ser polida.
local function celebrate(result: Types.Creature)
	local effects = Instance.new("Frame")
	effects.Name = "PolishEffects"
	effects.BackgroundTransparency = 1
	effects.AnchorPoint = Vector2.new(0.5, 0.5)
	effects.Position = UDim2.new(0, 116, 0, window.body.Position.Y.Offset + 14 + ROW_HEIGHT / 2)
	effects.Size = UDim2.fromOffset(490, 570)
	effects.ZIndex = 20
	local scale = Instance.new("UIScale")
	scale.Scale = 0.6
	scale.Parent = effects
	effects.Parent = window.body.Parent
	burst(effects, NameTagConfig.qualities[result.quality], 2, 36)
	GameSounds.play("hatchResult")
	task.delay(2.5, effects.Destroy, effects)
end

local function polish(creature: Types.Creature, result: Types.Creature)
	if waiting then
		return
	end
	waiting = true
	local ok = request("PolishCreature", creature.id)
	waiting = false
	drawn = ""
	if ok then
		lastResult = result
		window.body.CanvasPosition = Vector2.zero
	end
	draw()
	if ok and window.isOpen() then
		celebrate(result)
	end
end

local function drawPolish(creature: Types.Creature, result: Types.Creature, price: number, diamonds: number)
	local page, width = Kit.page(window, ROW_HEIGHT)
	local plate = MenuKit.plate(page, { size = Vector2.new(width, ROW_HEIGHT), theme = "slate" })
	drawCreature(plate, creature, 22, TILE)
	MenuKit.image(plate, MenuKit.icons.arrow, { size = Vector2.new(74, 74), at = Vector2.new(150, 34) })
	drawCreature(plate, result, 246, TILE_BIG)
	MenuKit.sparkles(plate, Vector2.new(246 + TILE_BIG / 2, 12 + TILE_BIG / 2), 66)
	MenuKit.text(plate, ItemText.title(result), {
		size = Vector2.new(width - 412, 40),
		at = Vector2.new(400, 10),
		max = 32,
		colors = NameTagConfig.rarities[ItemText.rarity(result.creatureId, result.rarity)],
	})
	local more = getIncome(result) / getIncome(creature)
	MenuKit.text(plate, `Earns {Format.gain(more * 100 - 100)}% more` .. (if creature.slot then " (in the temple)" else ""), {
		size = Vector2.new(width - 412, 28),
		at = Vector2.new(400, 52),
		max = 22,
		color = MenuKit.colors.money,
	})
	local button = MenuKit.confirmButton(plate, {
		name = "Polish",
		size = Vector2.new(width - 452, 72),
		at = Vector2.new(420, 96),
		theme = if diamonds >= price then "green" else "gray",
		text = Format.number(price),
		icon = MenuKit.icons.diamond,
		max = 38,
		onActivated = function()
			polish(creature, result)
		end,
	})
	MenuFx.gleam(button.frame, 12, 3)
end

local function drawPolishList(current: Types.PlayerState)
	local top, width = Kit.page(window, 56)
	MenuKit.text(top, "Raises quality by one level. It always works!", {
		size = Vector2.new(width - 290, 44),
		at = Vector2.new(8, 6),
		max = 26,
		color = MenuKit.colors.gold,
		align = Enum.TextXAlignment.Left,
	})
	MenuKit.chip(top, Format.number(current.diamonds), {
		size = Vector2.new(190, 50),
		at = Vector2.new(width - 256, 3),
		theme = "night",
		icon = MenuKit.icons.diamond,
		max = 30,
	})
	MenuKit.button(top, {
		name = "BuyDiamonds",
		size = Vector2.new(56, 52),
		at = Vector2.new(width - 60, 2),
		theme = "green",
		text = "+",
		max = 42,
		onActivated = function()
			openStore("diamonds")
		end,
	})
	local found = false
	for _, creature in listCreatures(current) do
		local result, price = Formulas.polish(creature)
		if result then
			found = true
			drawPolish(creature, result, price, current.diamonds)
		end
	end
	if not found then
		local page = Kit.page(window, 200)
		MenuKit.image(page, MenuKit.icons.star, { size = Vector2.new(120, 120), at = Vector2.new(width / 2 - 60, 10) })
		MenuKit.text(page, "No creatures to polish.", { size = Vector2.new(width, 50), at = Vector2.new(0, 140), max = 38 })
	end
end

function draw()
	local current = state
	if not current or waiting or not window.isOpen() then
		return
	end
	for index, entry in MODES do
		modeButtons[index].set(entry.text, if entry.mode == mode then "orange" else "slate", entry.mode ~= mode, entry.icon)
	end
	local found = if mode == "fuse" then listPairs(current) else {}
	local ids = { mode :: string }
	if mode == "polish" then
		table.insert(ids, tostring(current.diamonds))
		for _, creature in listCreatures(current) do
			table.insert(ids, `{creature.id}{creature.slot}`)
		end
	end
	for _, pair in found do
		table.insert(ids, `{pair.best.id}+{pair.worst.id}+{pair.count}+{pair.inTemple}`)
	end
	local description = table.concat(ids, "|")
	if description == drawn then
		return
	end
	drawn = description

	Kit.clear(window.body)
	if lastResult then
		local page, width = Kit.page(window, ROW_HEIGHT)
		local plate = MenuKit.plate(page, { size = Vector2.new(width, ROW_HEIGHT), theme = "cosmic", rays = true })
		drawCreature(plate, lastResult, 40, TILE_BIG)
		MenuFx.gleam(plate, 12, 2)
		MenuFx.edge(plate, 12, MenuKit.colors.gold, 2.6)
		MenuKit.text(plate, if mode == "fuse" then "NEW CREATURE!" else "SHINING!", { size = Vector2.new(width - 220, 60), at = Vector2.new(200, 24), max = 48 })
		MenuKit.text(plate, if mode == "fuse" then `{ItemText.title(lastResult)} is in your hand` else ItemText.title(lastResult), {
			size = Vector2.new(width - 220, 44),
			at = Vector2.new(200, 90),
			max = 32,
			color = MenuKit.colors.gold,
		})
	end
	if mode == "polish" then
		drawPolishList(current)
		return
	end
	local hint, hintWidth = Kit.page(window, 30)
	MenuKit.text(hint, "2 of the same become 1 better. It's free!", { size = Vector2.new(hintWidth, 30), max = 26 })
	drawLadder()
	if #found == 0 then
		local page, width = Kit.page(window, 230)
		MenuKit.image(page, MenuKit.icons.fusion, { size = Vector2.new(120, 120), at = Vector2.new(width / 2 - 60, 20) })
		MenuKit.text(page, "Get 2 matching creatures!", {
			size = Vector2.new(width, 60),
			at = Vector2.new(0, 150),
			max = 42,
		})
	end
	for _, pair in found do
		drawPair(pair)
	end
end

-- `open` abre a loja de Robux em uma seção.
function Fusion.start(open: (section: string) -> ())
	openStore = open
	window = Kit.window("Fusion", {
		maxSize = SIZE,
		icon = MenuKit.icons.fusion,
		theme = "purple",
		drawn = true,
		scroll = true,
		onClose = FusionShow.cancel,
	})
	for index, entry in MODES do
		modeButtons[index] = MenuKit.button(window.header, {
			name = entry.text,
			size = Vector2.new(200, 56),
			at = Vector2.new(SIZE.X - 94 - (#MODES - index + 1) * 210, 13),
			theme = "slate",
			text = entry.text,
			icon = entry.icon,
			max = 28,
			onActivated = function()
				mode = entry.mode
				lastResult = nil
				window.body.CanvasPosition = Vector2.zero
				draw()
			end,
		})
	end
	Fusion.window.isOpen, Fusion.window.close = window.isOpen, window.close
	Fusion.window.open = function()
		lastResult = nil
		drawn = ""
		window.open()
		draw()
	end
end

function Fusion.update(newState: Types.PlayerState)
	state = newState
	draw()
end

return Fusion
