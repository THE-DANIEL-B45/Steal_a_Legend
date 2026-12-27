--!strict
-- Máquina de fusão, aberta no balcão dela no spawn. Uma linha por grupo de criaturas iguais, da mochila e dos slots.
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local Types = require(Shared.Types)

local FusionView = require(script.Parent.Parent.World:WaitForChild("FusionView"))
local Kit = require(script.Parent.Kit)
local listCreatures = require(script.Parent.listCreatures)
local request = require(script.Parent.request)

local CONFIRM_SECONDS = 3

-- `best` e `worst` são a maior e a menor qualidade do grupo: juntá-las não gasta duas boas.
type Pair = { best: Types.Creature, worst: Types.Creature, result: Types.Creature, count: number, inTemple: number }

local Fusion = {}

local window: Kit.Window
local state: Types.PlayerState?
local lastResult: Types.Creature?
local drawn = ""
local waiting = false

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
	waiting = false
	if ok then
		lastResult = pair.result
		FusionView.play(pair.result.creatureId, pair.best.modifier, pair.result.modifier)
	end
	drawn = ""
	draw()
end

local function describe(creature: Types.Creature): string
	local text = if creature.modifier == "Nenhum" then creature.quality else `{creature.modifier} {creature.quality}`
	return if creature.slot then `{text} (slot {creature.slot})` else text
end

local function drawPair(pair: Pair)
	local best, worst, result = pair.best, pair.worst, pair.result
	local details = `{pair.count} iguais, {pair.inTemple} no templo\n`
		.. `{describe(best)} + {describe(worst)}\nvira {describe(result)}\n`
		.. `${Format.number(getIncome(best))}/s + ${Format.number(getIncome(worst))}/s → ${Format.number(getIncome(result))}/s`
	local confirming = false
	Kit.row(window.body, ItemText.title(result), details, {
		{
			text = "Fundir",
			color = Kit.colors.button,
			-- As duas somem: pede um segundo toque.
			onActivated = function(button: TextButton)
				if confirming then
					fuse(pair)
					return
				end
				confirming = true
				button.Text = "Confirmar?"
				button.BackgroundColor3 = Kit.colors.danger
				task.delay(CONFIRM_SECONDS, function()
					confirming = false
					button.Text = "Fundir"
					button.BackgroundColor3 = Kit.colors.button
				end)
			end,
		},
	})
end

function draw()
	local current = state
	if not current or not window.isOpen() then
		return
	end
	local found = listPairs(current)
	local ids = { "aberta" }
	for _, pair in found do
		table.insert(ids, `{pair.best.id}+{pair.worst.id}+{pair.count}+{pair.inTemple}+{pair.result.slot}`)
	end
	local description = table.concat(ids, "|")
	if description == drawn then
		return
	end
	drawn = description

	Kit.clear(window.body)
	if lastResult then
		local label = Kit.text(
			window.body,
			`Nova: {ItemText.title(lastResult)}\n{ItemText.details(lastResult)}`,
			Kit.textSize.normal
		)
		label.TextColor3 = Kit.colors.money
	end
	Kit.text(
		window.body,
		"Duas criaturas iguais viram uma com o próximo modificador e a melhor qualidade das duas.\n"
			.. "Nenhum → Secreto → Diamante → Cósmico → Divino. É de graça.\n"
			.. "Valem as da mochila e as dos slots. Se uma está em um slot, a nova fica nele.",
		Kit.textSize.small
	)
	if #found == 0 then
		Kit.text(window.body, "Nenhum par igual na mochila nem no templo.", Kit.textSize.normal)
	end
	for _, pair in found do
		drawPair(pair)
	end
end

function Fusion.start()
	window = Kit.window("Máquina de fusão")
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
