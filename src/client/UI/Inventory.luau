--!strict
-- Lista do inventário e escolha do slot para o item tocado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EggConfig = require(Shared.Config.EggConfig)
local PlayerConfig = require(Shared.Config.PlayerConfig)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)

local Format = require(script.Parent.Format)
local ItemText = require(script.Parent.ItemText)
local Kit = require(script.Parent.Kit)
local Toast = require(script.Parent.Toast)

local Inventory = {}

local window: Kit.Window
local state: Types.PlayerState?
local selectedId: string? -- item à espera de um slot
local waiting = false -- pedido em andamento
local drawn: string? -- o que está desenhado, para não recriar botões à toa
local timers: { { label: TextButton, text: string, hatchAt: number } } = {}

local rarityRank: { [string]: number } = {}
for index, rarity in EggConfig.rarities do
	rarityRank[rarity.id] = index
end

-- Ovos primeiro; depois região e raridade, das melhores para as piores.
local function comesBefore(a: Types.Item, b: Types.Item): boolean
	if a.kind ~= b.kind then
		return a.kind == "egg"
	elseif a.regionId ~= b.regionId then
		return a.regionId > b.regionId
	elseif a.rarity ~= b.rarity then
		return rarityRank[a.rarity] > rarityRank[b.rarity]
	end
	return a.id < b.id
end

-- Muda só quando a tela precisa ser refeita. O dinheiro não conta.
local function signature(current: Types.PlayerState): string
	local parts = {}
	for id, item in current.items do
		local hatchAt = if item.kind == "egg" then item.hatchAt else nil
		table.insert(parts, `{id}/{item.kind}/{item.slot}/{hatchAt}`)
	end
	table.sort(parts)
	return `{selectedId}|{current.slotCount}|{table.concat(parts, ",")}`
end

-- nil volta para a lista.
local function selectItem(itemId: string?)
	selectedId = itemId
	window.body.CanvasPosition = Vector2.zero
	Inventory.draw()
end

local function place(slot: number)
	local itemId = selectedId
	if waiting or not itemId then
		return
	end
	waiting = true
	local ok, result = pcall(function(): Types.Result
		return Remotes.func("PlaceItem"):InvokeServer(itemId, slot)
	end)
	waiting = false
	if ok and result.ok then
		if selectedId == itemId then
			selectItem(nil)
		end
	else
		Toast.show(ok and result.message or "Não foi possível colocar o item. Tente de novo.")
	end
end

local function hatchText(hatchAt: number): string
	-- hatchAt vem de os.time() do servidor. GetServerTimeNow está na mesma contagem
	-- e não depende do relógio do aparelho do jogador.
	local left = hatchAt - Workspace:GetServerTimeNow()
	return if left > 0 then `Choca em {Format.duration(left)}` else "Pronto para chocar"
end

local function drawItems(current: Types.PlayerState)
	local items: { Types.Item } = {}
	for _, item in current.items do
		if not item.slot then
			table.insert(items, item)
		end
	end
	table.sort(items, comesBefore)

	window.title.Text = `Inventário ({#items}/{PlayerConfig.inventoryLimit})`
	if #items == 0 then
		Kit.text(window.body, "Vazio. Roube um ovo no corredor e traga até a zona segura.", Kit.textSize.normal)
		return
	end
	Kit.text(window.body, "Toque em um item para colocar no templo.", Kit.textSize.small)
	for _, item in items do
		Kit.row(window.body, `{ItemText.title(item)}\n{ItemText.details(item)}`, function()
			selectItem(item.id)
		end)
	end
end

local function drawSlots(current: Types.PlayerState, selected: Types.Item)
	local bySlot: { [number]: Types.Item } = {}
	for _, item in current.items do
		if item.slot then
			bySlot[item.slot] = item
		end
	end

	window.title.Text = "Escolha um slot"
	Kit.button(window.body, "Voltar", UDim2.new(1, 0, 0, 48), Kit.colors.button, function()
		selectItem(nil)
	end)
	Kit.text(window.body, `{ItemText.title(selected)}\n{ItemText.details(selected)}`, Kit.textSize.small)
	for slot = 1, current.slotCount do
		local occupant = bySlot[slot]
		local text = `Slot {slot}: vazio`
		if occupant then
			text = `Slot {slot}: {ItemText.title(occupant)}\n{ItemText.details(occupant)}`
			if occupant.kind == "creature" then
				text ..= "\nEsta criatura vai para o inventário."
			end
		end
		local row = Kit.row(window.body, text, function()
			place(slot)
		end)
		if occupant and occupant.kind == "egg" and occupant.hatchAt then
			table.insert(timers, { label = row, text = text, hatchAt = occupant.hatchAt })
		end
	end
end

function Inventory.start()
	window = Kit.window("Inventário")
end

function Inventory.open()
	window.open()
	selectItem(nil)
end

function Inventory.update(newState: Types.PlayerState)
	state = newState
	Inventory.draw()
end

function Inventory.draw()
	local current = state
	if not current or not window.isOpen() then
		return
	end
	local selected = if selectedId then current.items[selectedId] else nil
	if not selected or selected.slot then
		selected = nil
		selectedId = nil
	end

	local wanted = signature(current)
	if wanted == drawn then
		return
	end
	drawn = wanted
	table.clear(timers)
	Kit.clear(window.body)
	if selected then
		drawSlots(current, selected)
	else
		drawItems(current)
	end
	Inventory.tick()
end

function Inventory.tick()
	for _, timer in timers do
		timer.label.Text = `{timer.text}\n{hatchText(timer.hatchAt)}`
	end
end

return Inventory
