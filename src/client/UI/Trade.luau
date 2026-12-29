--!strict
-- Pedido de troca e a tela dela: as duas ofertas, as criaturas do jogador e a confirmação.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local RegionConfig = require(Shared.Config.RegionConfig)
local TradeConfig = require(Shared.Config:WaitForChild("TradeConfig"))
local TradeRules = require(Shared:WaitForChild("TradeRules"))
local Types = require(Shared.Types)

local Kit = require(script.Parent.Kit)
local Toast = require(script.Parent.Toast)
local Translate = require(script.Parent:WaitForChild("Translate"))
local itemTile = require(script.Parent:WaitForChild("itemTile"))
local createPhoto = require(script.Parent:WaitForChild("createPhoto"))
local listCreatures = require(script.Parent.listCreatures)
local request = require(script.Parent.request)

local COLUMNS = 3
local CELL_HEIGHT = 132
local PHOTO_HEIGHT = 58
local CELL_TEXT = 13
local TILE = 84 -- foto na lista
local FOOTER_HEIGHT = 92
local BUTTON_HEIGHT = 46
local WARNING = "Cuidado: a troca é irreversível"

local Trade = {}

local window: Kit.Window
local offers: Frame -- as duas ofertas, lado a lado
local list: Frame
local statusLabel: TextLabel
local confirmButton: TextButton
local requestPanel: Frame
local requestLabel: TextLabel

local state: Types.PlayerState?
local status: Types.TradeStatus?
local drawnOffers, drawnList = "", ""
local waiting = false

local function ask(name: string, ...: any)
	if waiting then
		return
	end
	waiting = true
	request(name, ...)
	waiting = false
end

local function getIncome(creature: Types.Creature): number
	return Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
end

local function cellText(parent: Instance, text: string)
	local label = Kit.text(parent, text, CELL_TEXT)
	label.AutomaticSize = Enum.AutomaticSize.None
	label.Size = UDim2.new(1, 0, 0, CELL_TEXT + 2)
	label.TextWrapped = false
	label.TextTruncate = Enum.TextTruncate.AtEnd
end

local function drawCell(grid: Frame, creature: Types.Creature?)
	local cell = Kit.panel(grid, UDim2.new())
	cell.BackgroundColor3 = Kit.colors.row
	if not creature then
		cell.BackgroundTransparency = 0.6
		return
	end
	Kit.pad(cell, 4)
	Kit.stack(cell, 1)
	createPhoto(cell, creature.creatureId, PHOTO_HEIGHT, creature.modifier)
	cellText(cell, ItemText.title(creature))
	cellText(cell, if creature.modifier == "Nenhum" then "—" else creature.modifier)
	cellText(cell, creature.quality)
	cellText(cell, `${Format.number(getIncome(creature))}/s`)
end

local function drawSide(name: string, creatures: { Types.Creature }, confirmed: boolean)
	local side = Kit.panel(offers, UDim2.new(0.5, -Kit.gap / 2, 0, 0))
	side.AutomaticSize = Enum.AutomaticSize.Y
	side.BackgroundColor3 = if confirmed then Kit.colors.buy else Kit.colors.panel
	Kit.pad(side, 6)
	Kit.stack(side, 4)
	local total = 0
	for _, creature in creatures do
		total += getIncome(creature)
	end
	Kit.text(side, name, Kit.textSize.normal)
	Kit.text(
		side,
		if confirmed then `Confirmou · ${Format.number(total)}/s` else `Renda somada: ${Format.number(total)}/s`,
		Kit.textSize.small
	)
	local grid = Kit.grid(side, COLUMNS, CELL_HEIGHT)
	for index = 1, TradeConfig.maxOffer do
		drawCell(grid, creatures[index])
	end
end

local function drawOffers(current: Types.TradeStatus)
	local description = `{current.revision}|{current.myConfirmed}|{current.theirConfirmed}|{current.partnerId}`
	if description == drawnOffers then
		return
	end
	drawnOffers = description
	Kit.clear(offers)
	drawSide("Você dá", current.mine, current.myConfirmed)
	drawSide(`{current.partnerName} dá`, current.theirs, current.theirConfirmed)
end

-- Linha da lista, com a foto da criatura.
local function addRow(creature: Types.Creature, details: string, buttons: { Kit.RowButton }): TextLabel
	local label, row = Kit.row(list, ItemText.title(creature), details, buttons, TILE + Kit.gap * 2)
	Translate.set(label, details)
	itemTile(row, creature, TILE)
	return label
end

local function drawList(current: Types.TradeStatus, data: Types.PlayerState)
	local offered: { [string]: boolean } = {}
	for _, creature in current.mine do
		offered[creature.id] = true
	end
	-- As que não podem ir ficam no fim.
	local creatures: { Types.Creature } = {}
	local blocked: { Types.Creature } = {}
	for _, creature in listCreatures(data) do
		table.insert(if TradeRules.getBlock(creature, current.partnerLimit, current.paidAllowed) then blocked else creatures, creature)
	end
	table.move(blocked, 1, #blocked, #creatures + 1, creatures)
	local ids = { tostring(current.partnerLimit), current.partnerName, tostring(current.paidAllowed) }
	for _, creature in creatures do
		table.insert(ids, `{creature.id}{offered[creature.id]}{creature.slot}{creature.quality}`)
	end
	local description = table.concat(ids, "|")
	if description == drawnList then
		return
	end
	drawnList = description

	Kit.clear(list)
	Kit.text(list, "Suas criaturas", Kit.textSize.normal)
	if #creatures == 0 then
		Kit.text(list, "Você ainda não tem nenhuma.", Kit.textSize.small)
	end
	for _, creature in creatures do
		local place = if creature.slot then `No slot {creature.slot}` else "Na mochila"
		local details = `{ItemText.details(creature)}\n{place}`
		local block = TradeRules.getBlock(creature, current.partnerLimit, current.paidAllowed)
		if block then
			local reason = if block == "exclusive"
				then "Criatura exclusiva: não pode ser trocada."
				elseif block == "polished" then "Criatura polida: não pode ser trocada no país de um de vocês."
				else `{current.partnerName} só pode receber até a região {current.partnerLimit}, `
					.. `{RegionConfig[current.partnerLimit].name}.`
			local label = addRow(creature, `{details}\n{reason}`, {})
			label.TextColor3 = Kit.colors.lose
			continue
		end
		local isOffered = offered[creature.id] == true
		addRow(creature, details, {
			{
				text = if isOffered then "Tirar" else "Oferecer",
				color = if isOffered then Kit.colors.danger else Kit.colors.button,
				onActivated = function()
					ask("OfferCreature", creature.id, not isOffered)
				end,
			},
		})
	end
end

local function drawFooter(current: Types.TradeStatus)
	local empty = #current.mine + #current.theirs == 0
	statusLabel.TextColor3 = if current.finishAt then Kit.colors.ready else Kit.colors.text
	if current.settling then
		statusLabel.Text = "Salvando a troca..."
	elseif current.finishAt then
		local left = math.max(0, math.ceil(current.finishAt - Workspace:GetServerTimeNow()))
		statusLabel.Text = `{WARNING}. Trocando em {left} s`
	elseif current.myConfirmed then
		statusLabel.Text = `Esperando {current.partnerName} confirmar.`
	elseif not empty and #current.theirs == 0 then
		statusLabel.Text = `Atenção: {current.partnerName} não está dando nada em troca.`
	elseif current.theirConfirmed then
		statusLabel.Text = `{current.partnerName} confirmou. Confira e decida.`
	else
		statusLabel.Text = `Escolham até {TradeConfig.maxOffer} criaturas cada um e confirmem.`
	end
	local active = not current.settling and not empty
	confirmButton.Active = active
	confirmButton.AutoButtonColor = active
	confirmButton.Text = if current.myConfirmed then "Desfazer" else "Confirmar"
	confirmButton.BackgroundColor3 = if not active
		then Kit.colors.disabled
		elseif current.myConfirmed then Kit.colors.button
		else Kit.colors.buy
end

local function draw()
	local current, data = status, state
	if current and data and window.isOpen() then
		drawOffers(current)
		drawList(current, data)
		drawFooter(current)
	end
end

local function createRequestPanel()
	requestPanel = Kit.panel(Kit.screen("TradeRequest", 11), UDim2.fromOffset(320, 0))
	requestPanel.AutomaticSize = Enum.AutomaticSize.Y
	requestPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	requestPanel.Position = UDim2.fromScale(0.5, 0.5)
	requestPanel.BackgroundTransparency = 0.05
	requestPanel.Active = true
	requestPanel.Visible = false
	Kit.pad(requestPanel, Kit.gap)
	Kit.stack(requestPanel, Kit.gap)
	requestLabel = Kit.text(requestPanel, "", Kit.textSize.normal)
	local buttons = Kit.grid(requestPanel, 2, BUTTON_HEIGHT)
	Kit.button(buttons, "Aceitar", UDim2.new(), Kit.colors.buy, function()
		ask("AnswerTrade", true)
	end)
	Kit.button(buttons, "Recusar", UDim2.new(), Kit.colors.danger, function()
		ask("AnswerTrade", false)
	end)
end

function Trade.start()
	window = Kit.window("Troca", {
		icon = "rbxassetid://91526512763195",
		theme = "teal",
		maxSize = Vector2.new(760, 640),
		footerHeight = FOOTER_HEIGHT,
		onClose = function()
			-- Fechada pelo jogador ou por outra janela. Se o servidor já encerrou, não há o que cancelar.
			if status and not status.settling then
				status = nil
				request("CancelTrade")
			end
		end,
	})
	offers = Instance.new("Frame")
	offers.BackgroundTransparency = 1
	offers.Size = UDim2.fromScale(1, 0)
	offers.AutomaticSize = Enum.AutomaticSize.Y
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, Kit.gap)
	layout.Parent = offers
	offers.LayoutOrder = 1
	offers.Parent = window.body
	list = Instance.new("Frame")
	list.BackgroundTransparency = 1
	list.Size = UDim2.fromScale(1, 0)
	list.AutomaticSize = Enum.AutomaticSize.Y
	Kit.stack(list, Kit.gap)
	list.LayoutOrder = 2
	list.Parent = window.body

	local footer = window.footer :: Frame
	Kit.stack(footer, 4)
	statusLabel = Kit.text(footer, "", Kit.textSize.small)
	statusLabel.AutomaticSize = Enum.AutomaticSize.None
	statusLabel.Size = UDim2.new(1, 0, 0, FOOTER_HEIGHT - BUTTON_HEIGHT - Kit.gap * 2 - 4)
	local buttons = Kit.grid(footer, 2, BUTTON_HEIGHT)
	confirmButton = Kit.button(buttons, "Confirmar", UDim2.new(), Kit.colors.buy, function()
		if status and confirmButton.Active then
			ask("ConfirmTrade", status.revision, not status.myConfirmed)
		end
	end)
	Kit.button(buttons, "Cancelar troca", UDim2.new(), Kit.colors.danger, function()
		ask("CancelTrade")
	end)
	createRequestPanel()
end

-- `userId` nil = o pedido acabou.
function Trade.requested(userId: number?, name: string?)
	requestPanel.Visible = userId ~= nil
	if name then
		requestLabel.Text = `{name} quer trocar criaturas com você.`
	end
end

-- nil = a troca acabou.
function Trade.set(new: Types.TradeStatus?)
	local old = status
	status = new
	if not new then
		drawnOffers, drawnList = "", ""
		window.close()
		return
	end
	if not old then
		window.title.Text = `Troca com {new.partnerName}`
		window.body.CanvasPosition = Vector2.zero
		window.open()
	elseif old.revision ~= new.revision and old.myConfirmed then
		Toast.show("A oferta mudou. Confira e confirme de novo.")
	end
	draw()
end

function Trade.isActive(): boolean
	return status ~= nil
end

function Trade.update(newState: Types.PlayerState)
	state = newState
	draw()
end

function Trade.tick()
	if status and window.isOpen() then
		drawFooter(status)
	end
end

return Trade
