--!strict
-- Máquina de fusão, aberta no balcão dela no spawn. Uma linha por grupo de criaturas iguais, da mochila e dos slots.
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local EggConfig = require(Shared.Config.EggConfig)
local NameTagConfig = require(Shared.Config.NameTagConfig)
local Types = require(Shared.Types)

local FusionShow = require(script.Parent:WaitForChild("FusionShow"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local itemTile = require(script.Parent:WaitForChild("itemTile"))
local listCreatures = require(script.Parent.listCreatures)
local request = require(script.Parent.request)

local SIZE = Vector2.new(900, 610)
local ROW_HEIGHT = 200
local TILE = 104
local TILE_BIG = 124 -- o resultado

-- `best` e `worst` são a maior e a menor qualidade do grupo: juntá-las não gasta duas boas.
type Pair = { best: Types.Creature, worst: Types.Creature, result: Types.Creature, count: number, inTemple: number }

local Fusion = {}

local window: Kit.Window
local state: Types.PlayerState?
local lastResult: Types.Creature?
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
	MenuKit.text(plate, creature.quality, {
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
		MenuKit.sticker(plate, creature.modifier, {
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
	MenuKit.text(plate, `Você tem {pair.count}` .. (if pair.inTemple > 0 then ` ({pair.inTemple} no templo)` else ""), {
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
		text = "FUNDIR",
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

function draw()
	local current = state
	if not current or waiting or not window.isOpen() then
		return
	end
	local found = listPairs(current)
	local ids = { "aberta" }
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
		MenuKit.text(plate, "NOVA CRIATURA!", { size = Vector2.new(width - 220, 60), at = Vector2.new(200, 24), max = 48 })
		MenuKit.text(plate, `{ItemText.title(lastResult)} está na sua mão`, {
			size = Vector2.new(width - 220, 44),
			at = Vector2.new(200, 90),
			max = 32,
			color = MenuKit.colors.gold,
		})
	end
	drawLadder()
	if #found == 0 then
		local page, width = Kit.page(window, 230)
		MenuKit.image(page, MenuKit.icons.fusion, { size = Vector2.new(120, 120), at = Vector2.new(width / 2 - 60, 20) })
		MenuKit.text(page, "Junte 2 criaturas iguais!", {
			size = Vector2.new(width, 60),
			at = Vector2.new(0, 150),
			max = 42,
		})
	end
	for _, pair in found do
		drawPair(pair)
	end
end

function Fusion.start()
	window = Kit.window("Fusão", {
		maxSize = SIZE,
		icon = MenuKit.icons.fusion,
		theme = "purple",
		drawn = true,
		scroll = true,
		onClose = FusionShow.cancel,
	})
	MenuKit.text(window.header, "2 iguais viram 1 melhor. É grátis!", {
		size = Vector2.new(430, 40),
		at = Vector2.new(SIZE.X - 524, 22),
		max = 26,
		align = Enum.TextXAlignment.Right,
	})
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		if prompt.Name == "FusionPrompt" then
			lastResult = nil
			drawn = ""
			window.open()
			draw()
		end
	end)
end

function Fusion.update(newState: Types.PlayerState)
	state = newState
	draw()
end

return Fusion
