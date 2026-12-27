--!strict
-- O que há em cada slot do templo, inclusive ovos e slots vazios, e as criaturas da mochila.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local RegionConfig = require(Shared.Config.RegionConfig)
local StoreConfig = require(Shared.Config.StoreConfig)
local Types = require(Shared.Types)

local Kit = require(script.Parent.Kit)
local listCreatures = require(script.Parent.listCreatures)
local request = require(script.Parent.request)

local Creatures = {}

local window: Kit.Window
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

local function describeCreature(creature: Types.Creature): string
	local move = string.gsub(tostring(RegionConfig[creature.regionId].moveMultiplier), "%.", ",")
	return `{ItemText.details(creature)}\nMovimento {move}x`
end

local function describeEgg(egg: Types.Egg): string
	-- hatchAt vem do relógio do servidor, não do aparelho do jogador.
	local left = (egg.hatchAt or 0) - Workspace:GetServerTimeNow()
	local progress = if left > 0 then `Choca em {Format.duration(left)}` else "Pronto! Vá até ele para chocar"
	return `{ItemText.details(egg)}\n{progress}`
end

local function addSlot(slot: number, item: Types.Item?, followerId: string?)
	if not item then
		Kit.row(window.body, `Slot {slot}: vazio`, "Equipe um ovo ou uma criatura e chegue perto dele.", {})
	elseif item.kind == "egg" then
		local label = Kit.row(window.body, `Slot {slot}: {ItemText.title(item)}`, describeEgg(item), {})
		table.insert(eggLabels, { label = label, egg = item })
	else
		local following = followerId == item.id
		Kit.row(
			window.body,
			`Slot {slot}: {ItemText.title(item)}`,
			describeCreature(item) .. (if following then "\nSeguindo você" else ""),
			{
				{
					text = if following then "Parar de seguir" else "Seguir",
					color = if following then Kit.colors.danger else Kit.colors.button,
					onActivated = function()
						request("SetFollower", if following then nil else item.id)
					end,
				},
				{
					text = "Guardar",
					color = Kit.colors.button,
					onActivated = function()
						request("StoreCreature", item.id)
					end,
				},
			}
		)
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
	-- As linhas de cada criatura mostram a renda sem os multiplicadores do jogador.
	local multiplier = Formulas.rebirthMultipliers(current.rebirths)
	if current.passes.doubleMoney then
		multiplier *= StoreConfig.moneyMultiplier
	end
	local note = if multiplier > 1 then ` (já com {multiplier}x)` else ""
	local openSlots = current.slotCount + current.extraSlots
	Kit.text(
		window.body,
		`Slots: {usedSlots} de {openSlots} · Renda: ${Format.number(current.incomePerSecond)}/s{note}`,
		Kit.textSize.normal
	)
	Kit.button(window.body, "Equipar melhores", UDim2.new(1, 0, 0, 48), Kit.colors.button, function()
		request("EquipBest")
	end)
	for slot = 1, openSlots do
		addSlot(slot, bySlot[slot], current.followerId)
	end

	Kit.text(window.body, "Na mochila (não geram renda)", Kit.textSize.normal)
	local stored = 0
	for _, creature in listCreatures(current) do
		if not creature.slot then
			stored += 1
			Kit.row(window.body, ItemText.title(creature), describeCreature(creature), {})
		end
	end
	if stored == 0 then
		Kit.text(window.body, "Nenhuma criatura.", Kit.textSize.small)
	end
end

function Creatures.start()
	window = Kit.window("Criaturas")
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
