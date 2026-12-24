--!strict
-- Único dono de items, slotCount e followerId.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(Shared.Formulas)
local PlayerConfig = require(Shared.Config.PlayerConfig)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.bindRemote)

-- O que está desenhado em um slot. Os campos de ovo são nil em criaturas.
type Display = { itemId: string, model: Model, timer: TextLabel?, prompt: ProximityPrompt? }

local TempleService = {}

local services: Contracts.Services
local displays: { [Player]: { [number]: Display } } = {}
local folder: Folder
local rng = Random.new()

local function fail(message: string): Types.Result
	return { ok = false, message = message }
end

local function findInSlot(data: Types.PlayerData, slot: number): Types.Item?
	for _, item in data.items do
		if item.slot == slot then
			return item
		end
	end
	return nil
end

local function clearSlot(player: Player, slot: number)
	local slots = displays[player]
	local display = slots and slots[slot]
	if display then
		display.model:Destroy()
		slots[slot] = nil
	end
end

local function refreshEgg(display: Display, egg: Types.Egg)
	local timer, prompt = display.timer, display.prompt
	if not timer or not prompt or not egg.hatchAt then
		return
	end
	local remaining = math.max(0, math.ceil(egg.hatchAt - os.time()))
	timer.Text = if remaining > 0
		then string.format("%d:%02d", remaining // 60, remaining % 60)
		else "Pronto!"
	prompt.Enabled = remaining == 0
end

local function createTimer(model: Model): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Name = "HatchTimer"
	gui.Adornee = model.PrimaryPart
	gui.Size = UDim2.fromScale(4, 1.2)
	gui.StudsOffsetWorldSpace = Vector3.new(0, model:GetExtentsSize().Y / 2 + 1, 0)
	gui.MaxDistance = 80
	gui.Parent = model
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Parent = gui
	return label
end

local showItem: (player: Player, item: Types.Item) -> ()

local function hatch(player: Player, itemId: string)
	local data = services.DataService.get(player)
	local egg = data and data.items[itemId]
	if not data or not egg or egg.kind ~= "egg" or not egg.slot or not egg.hatchAt or egg.hatchAt > os.time() then
		return
	end
	local creature: Types.Creature = {
		kind = "creature",
		id = egg.id, -- o mesmo item, agora chocado: o ovo deixa de existir
		creatureId = Formulas.rollCreature(egg.regionId, egg.rarity, rng:NextNumber()),
		regionId = egg.regionId,
		rarity = egg.rarity,
		modifier = egg.modifier,
		quality = Formulas.rollQuality(rng:NextNumber()),
		slot = egg.slot,
	}
	data.items[itemId] = creature
	services.DataService.markChanged(player)
	Remotes.event("EggHatched"):FireClient(player, creature)
	showItem(player, creature)
end

function showItem(player: Player, item: Types.Item)
	local slot = item.slot
	local slots = displays[player]
	local cframe = slot and services.WorldService.getSlotCFrame(player, slot)
	if not slot or not slots or not cframe then
		return
	end
	clearSlot(player, slot)

	local model = if item.kind == "egg"
		then services.ModelService.createEgg(item.regionId, item.rarity, item.modifier)
		else services.ModelService.createCreature(item.creatureId)
	model:PivotTo(cframe)
	local display: Display = { itemId = item.id, model = model }
	slots[slot] = display

	if item.kind == "egg" then
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText = "Ovo"
		prompt.ActionText = "Chocar"
		prompt.RequiresLineOfSight = false
		prompt.Parent = model.PrimaryPart
		prompt.Triggered:Connect(function(triggeredBy: Player)
			if triggeredBy == player then
				hatch(player, item.id)
			end
		end)
		display.prompt = prompt
		display.timer = createTimer(model)
		refreshEgg(display, item)
	end
	model.Parent = folder
end

local function placeItem(player: Player, itemId: any, slot: any): Types.Result
	local data = services.DataService.get(player)
	if not data or not displays[player] then
		return fail("Seu progresso ainda está carregando.")
	end
	if type(itemId) ~= "string" or type(slot) ~= "number" or slot % 1 ~= 0 then
		return fail("Pedido inválido.")
	end
	if slot < 1 or slot > data.slotCount then
		return fail("Esse slot ainda não está liberado.")
	end
	local item = data.items[itemId]
	if not item then
		return fail("Item não encontrado.")
	end
	if item.slot then
		return fail("Esse item já está em um slot.")
	end

	local previous = findInSlot(data, slot)
	if previous then
		if previous.kind == "egg" then
			return fail("Já há um ovo nesse slot. Espere ele chocar.")
		end
		previous.slot = nil
		if data.followerId == previous.id then
			data.followerId = nil
			services.SpeedService.refreshWalkSpeed(player)
		end
	end
	item.slot = slot
	if item.kind == "egg" then
		item.hatchAt = os.time() + Formulas.hatchSeconds(item.rarity, item.modifier)
	end
	services.DataService.markChanged(player)
	showItem(player, item)
	return { ok = true }
end

function TempleService.init(given: Contracts.Services)
	services = given
	folder = Instance.new("Folder")
	folder.Name = "TempleItems"
	folder.Parent = Workspace
end

function TempleService.start()
	bindRemote("PlaceItem", placeItem)
	task.spawn(function()
		while true do
			task.wait(1)
			for player, slots in displays do
				local data = services.DataService.get(player)
				if data then
					for _, display in slots do
						local item = data.items[display.itemId]
						if item and item.kind == "egg" then
							refreshEgg(display, item)
						end
					end
				end
			end
		end
	end)
end

function TempleService.playerReady(player: Player)
	local data = services.DataService.get(player)
	if not data then
		return
	end
	displays[player] = {}
	services.WorldService.setOpenSlots(player, data.slotCount)
	for _, item in data.items do
		showItem(player, item)
	end
end

function TempleService.playerRemoving(player: Player)
	local slots = displays[player]
	displays[player] = nil
	if slots then
		for _, display in slots do
			display.model:Destroy()
		end
	end
end

function TempleService.addEgg(player: Player, regionId: number, rarity: string, modifier: string): boolean
	local data = services.DataService.get(player)
	if not data or not TempleService.hasInventorySpace(player) then
		return false
	end
	local id = HttpService:GenerateGUID(false)
	data.items[id] = { kind = "egg", id = id, regionId = regionId, rarity = rarity, modifier = modifier }
	services.DataService.markChanged(player)
	return true
end

function TempleService.hasInventorySpace(player: Player): boolean
	local data = services.DataService.get(player)
	if not data then
		return false
	end
	local count = 0
	for _, item in data.items do
		if not item.slot then
			count += 1
		end
	end
	return count < PlayerConfig.inventoryLimit
end

function TempleService.getFollowerRegion(player: Player): number?
	local data = services.DataService.get(player)
	local follower = data and data.followerId and data.items[data.followerId]
	return if follower and follower.kind == "creature" and follower.slot then follower.regionId else nil
end

return TempleService
