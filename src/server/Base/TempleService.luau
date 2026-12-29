--!strict
-- Único dono de items, slotCount e followerId.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local CreatureConfig = require(Shared.Config.CreatureConfig)
local CreatureMeshConfig = require(Shared.Config.CreatureMeshConfig)
local EconomyConfig = require(Shared.Config.EconomyConfig)
local EggOpenConfig = require(Shared.Config.EggOpenConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local PlayerConfig = require(Shared.Config.PlayerConfig)
local Remotes = require(Shared.Remotes)
local StoreConfig = require(Shared.Config.StoreConfig)
local TutorialConfig = require(Shared.Config.TutorialConfig)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.bindRemote)
local FollowerModel = require(script.Parent.FollowerModel)
local InventoryTools = require(script.Parent.InventoryTools)
local isNear = require(script.Parent.isNear)
local NameTag = require(script.Parent.Parent.World.NameTag)

-- O que está desenhado em um slot. Só ovos que ainda não estão prontos têm timer.
type Display = { itemId: string, model: Model, timer: TextLabel? }

-- No destaque: a criatura e desde quando outra mais rara espera a vez.
type Showcase = { id: string?, model: Model?, waiting: string?, since: number }

local SHOWCASE_SCALE = 1.25 -- [TESTAR] em relação ao slot
local SHOWCASE_TITLE = "★ MELHOR CRIATURA ★"
local SHOWCASE_DELAY = 11.5 -- da criatura saindo do ovo até o fim da roleta: só depois o destaque mostra a qualidade

local TempleService = {}

local services: Contracts.Services
local displays: { [Player]: { [number]: Display } } = {}
local showcases: { [Player]: Showcase } = {}
local characterAdded: { [Player]: RBXScriptConnection } = {}
local fighters: { [Player]: Types.Creature } = {} -- quem luta com o chefe leva esta no lugar da seguidora
local folder: Folder
local rng = Random.new()

local function fail(message: string): Types.Result
	return { ok = false, message = message }
end

-- Comprados com dinheiro mais os do passe.
local function getOpenSlots(player: Player, data: Types.PlayerData): number
	return data.slotCount + services.StoreService.getExtraSlots(player)
end

-- Os slots mudam de lugar conforme o templo e o passe, e o que está neles vai junto.
local function showTemple(player: Player, data: Types.PlayerData)
	services.WorldService.setTemple(player, data.slotCount, getOpenSlots(player, data))
	for slot, display in displays[player] or {} do
		local cframe = services.WorldService.getSlotCFrame(player, slot)
		if cframe then
			display.model:PivotTo(cframe)
		end
	end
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
	local timer = display.timer
	if not timer or not egg.hatchAt then
		return
	end
	local remaining = math.max(0, math.ceil(egg.hatchAt - os.time()))
	if remaining > 0 then
		-- O anel que acelerou o ovo aparece no tempo dele.
		timer.Text = Format.duration(remaining) .. (if egg.sped then ` ({egg.sped}x)` else "")
	else
		display.timer = nil
		NameTag.setReady(display.model, egg.rarity, egg.modifier)
	end
end

local function createModel(item: Types.Item): Model
	return if item.kind == "egg"
		then services.ModelService.createEgg(item.regionId, item.rarity, item.modifier, false)
		else services.ModelService.createCreature(item.creatureId, item.modifier)
end

local function syncTools(player: Player, data: Types.PlayerData)
	InventoryTools.sync(player, data.items, createModel)
end

local function getSlotScale(item: Types.Item, model: Model): number
	local mesh = if item.kind == "creature" then CreatureMeshConfig[item.creatureId] else nil
	return if mesh and mesh.slotScale then mesh.slotScale else model:GetScale()
end

-- A de menor chance; no empate, a de maior renda. As exclusivas da loja não têm chance: só entram se não houver outra.
local function findRarest(data: Types.PlayerData): Types.Creature?
	local best: Types.Creature? = nil
	local bestChance, bestIncome = math.huge, 0
	for _, item in data.items do
		if item.kind == "creature" then
			local chance = Formulas.creatureChance(item) or 1
			local income = Formulas.incomePerSecond(item.regionId, item.rarity, item.modifier, item.quality)
			if chance < bestChance or (chance == bestChance and income > bestIncome) then
				best, bestChance, bestIncome = item, chance, income
			end
		end
	end
	return best
end

-- Só para ver: sem ItemId nem prompt, ninguém interage com ela.
local function refreshShowcase(player: Player, data: Types.PlayerData, now: boolean)
	local showcase = showcases[player]
	local rarest = findRarest(data)
	local id = if rarest then rarest.id else nil
	if not showcase or showcase.id == id then
		return
	end
	if showcase.waiting ~= id then
		showcase.waiting, showcase.since = id, os.clock()
	end
	local gone = showcase.id ~= nil and data.items[showcase.id] == nil
	if gone and showcase.model then
		showcase.model:Destroy()
		showcase.model = nil
	end
	if id and not now and rarest and os.clock() - showcase.since < SHOWCASE_DELAY + EggOpenConfig.acts[rarest.rarity].seconds then
		return
	end
	if showcase.model then
		showcase.model:Destroy()
		showcase.model = nil
	end
	showcase.id = id
	local cframe = services.WorldService.getShowcaseCFrame(player)
	if rarest and cframe then
		local model = createModel(rarest)
		model.Name = "Showcase"
		model:ScaleTo(getSlotScale(rarest, model) * SHOWCASE_SCALE)
		model:PivotTo(cframe)
		NameTag.addToSlot(model, rarest, SHOWCASE_TITLE)
		model.Parent = folder
		showcase.model = model
	end
end

local function countParts(model: Model): number
	local count = 0
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			count += 1
		end
	end
	return count
end

local function showItem(player: Player, item: Types.Item)
	local slot = item.slot
	local slots = displays[player]
	local cframe = slot and services.WorldService.getSlotCFrame(player, slot)
	if not slot or not slots or not cframe then
		return
	end
	clearSlot(player, slot)

	local model = createModel(item)
	model:ScaleTo(getSlotScale(item, model))
	model:PivotTo(cframe)
	model:SetAttribute("ItemId", item.id) -- client/World/HatchShow
	-- A revelação muda o tamanho do modelo: uma peça que chegasse no meio dela ficaria gigante.
	model:SetAttribute("PartCount", countParts(model))
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local display: Display = { itemId = item.id, model = model }
	slots[slot] = display

	if item.kind == "egg" then
		display.timer = NameTag.addToHatchingEgg(model, item.rarity, item.modifier)
		refreshEgg(display, item)
	else
		NameTag.addToSlot(model, item)
	end
	model.Parent = folder
end

local function showFollower(player: Player, data: Types.PlayerData)
	local item: Types.Item? = fighters[player] or (data.followerId and data.items[data.followerId]) or nil
	if item then
		local model = createModel(item)
		FollowerModel.show(player, model)
		if item.kind == "creature" then
			NameTag.addToFollower(model, item) -- depois de mudar o tamanho do modelo
		end
	else
		FollowerModel.clear(player)
	end
end

-- `id` nil = nenhum seguidor.
local function changeFollower(player: Player, data: Types.PlayerData, id: string?)
	data.followerId = id
	showFollower(player, data)
end

-- Volta para o inventário. Uma criatura fora do slot não pode seguir o jogador.
local function removeFromSlot(player: Player, data: Types.PlayerData, item: Types.Item)
	if item.slot then
		clearSlot(player, item.slot)
		item.slot = nil
	end
	if data.followerId == item.id then
		changeFollower(player, data, nil)
	end
end

local function getIncome(creature: Types.Creature): number
	return Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
end

local function isNearSlot(player: Player, slot: number): boolean
	local cframe = services.WorldService.getSlotCFrame(player, slot)
	return cframe ~= nil and isNear(player, cframe.Position, EconomyConfig.slotDistance + EconomyConfig.slotTolerance)
end

-- Dados do jogador, se ele puder usar esse slot agora; senão, o motivo.
local function checkSlot(player: Player, slot: any): (Types.PlayerData?, Types.Result)
	local data = services.DataService.get(player)
	if not data or not displays[player] then
		return nil, fail("Seu progresso ainda está carregando.")
	end
	if type(slot) ~= "number" or slot % 1 ~= 0 then
		return nil, fail("Pedido inválido.")
	end
	if slot < 1 or slot > getOpenSlots(player, data) then
		return nil, fail("Esse slot ainda não está liberado.")
	end
	if not isNearSlot(player, slot) then
		return nil, fail("Chegue mais perto do slot.")
	end
	return data, { ok = true }
end

local function isReady(item: Types.Item): boolean
	return item.kind == "egg" and item.slot ~= nil and item.hatchAt ~= nil and item.hatchAt <= os.time()
end

-- `egg` pode ser um ovo do jogador ou um que nunca existiu, no caso de criatura dada como prêmio (`isPrize`),
-- que não conta para a garantia de sorte.
local function hatch(player: Player, data: Types.PlayerData, egg: Types.Egg, isPrize: boolean?)
	local opened = if isPrize then nil else data.luck + 1
	local lucky = Formulas.isLucky(opened)
	if opened then
		data.luck = if lucky then 0 else opened
	end
	local creature: Types.Creature = {
		kind = "creature",
		id = egg.id, -- o mesmo item, agora chocado: o ovo deixa de existir
		creatureId = Formulas.rollCreature(egg.regionId, egg.rarity, rng:NextNumber()),
		regionId = egg.regionId,
		rarity = egg.rarity,
		modifier = egg.modifier,
		quality = Formulas.rollQuality(rng:NextNumber(), lucky),
		slot = egg.slot,
	}
	data.items[egg.id] = creature
	local isNew = not data.discovered[creature.creatureId]
	data.discovered[creature.creatureId] = true
	services.DataService.markChanged(player)
	Remotes.event("EggHatched"):FireClient(player, creature, isNew, opened)
	showItem(player, creature)
end

local function hatchEgg(player: Player, slot: any): Types.Result
	local data, result = checkSlot(player, slot)
	if not data then
		return result
	end
	local egg = findInSlot(data, slot)
	if not egg or egg.kind ~= "egg" or not isReady(egg) then
		return fail("Esse ovo ainda não está pronto.")
	end
	hatch(player, data, egg)
	return result
end

local function hurryEgg(player: Player, slot: any): Types.Result
	local data, result = checkSlot(player, slot)
	if not data then
		return result
	end
	local egg = findInSlot(data, slot)
	if not egg or egg.kind ~= "egg" or not egg.hatchAt or isReady(egg) then
		return fail("Esse ovo não precisa ser acelerado.")
	end
	if services.TutorialService.isActive(player) then
		return fail("Termine o tutorial para acelerar ovos.")
	end
	local price = Formulas.hurryPrice(egg.hatchAt - os.time())
	if not services.DiamondService.trySpend(player, price) then
		return { ok = false, missing = { kind = "diamonds", amount = price - data.diamonds } }
	end
	egg.hatchAt = os.time()
	services.DataService.markChanged(player)
	local display = displays[player][slot]
	if display then
		refreshEgg(display, egg)
	end
	return result
end

-- Coloca no slot o item que está na mão do jogador.
local function placeItem(player: Player, slot: any): Types.Result
	local data, result = checkSlot(player, slot)
	if not data then
		return result
	end
	local heldId = InventoryTools.getHeldId(player)
	local item = heldId and data.items[heldId]
	if not item or item.slot then
		return fail("Equipe um ovo ou uma criatura primeiro.")
	end

	local previous = findInSlot(data, slot)
	if previous then
		if previous.kind == "egg" then
			return fail("Já há um ovo nesse slot. Espere ele chocar.")
		end
		removeFromSlot(player, data, previous)
	end
	item.slot = slot
	if item.kind == "egg" then
		local seconds = Formulas.hatchSeconds(item.regionId, item.rarity, item.modifier)
		local amulet = services.AmuletService.getMultiplier(player, "hatch")
		seconds /= amulet
		item.sped = if amulet > 1 then amulet else nil
		if services.StoreService.ownsPass(player, "fastHatch") then
			seconds *= StoreConfig.hatchScale
		end
		seconds = math.ceil(seconds)
		if services.TutorialService.isActive(player) then
			seconds = math.min(seconds, TutorialConfig.hatchSeconds)
		end
		item.hatchAt = os.time() + seconds
	end
	services.DataService.markChanged(player)
	showItem(player, item)
	syncTools(player, data)
	return result
end

local function setFollower(player: Player, itemId: any): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return fail("Seu progresso ainda está carregando.")
	end
	if itemId ~= nil then
		local item = if type(itemId) == "string" then data.items[itemId] else nil
		if not item or item.kind ~= "creature" or not item.slot then
			return fail("Só uma criatura que está em um slot pode seguir você.")
		end
	end
	changeFollower(player, data, itemId)
	services.DataService.markChanged(player)
	return { ok = true }
end

local function storeCreature(player: Player, itemId: any): Types.Result
	local data = services.DataService.get(player)
	if not data or not displays[player] then
		return fail("Seu progresso ainda está carregando.")
	end
	local item = if type(itemId) == "string" then data.items[itemId] else nil
	if not item or item.kind ~= "creature" or not item.slot then
		return fail("Essa criatura não está em um slot.")
	end
	if not TempleService.hasInventorySpace(player) then
		return fail("Sua mochila está cheia.")
	end
	removeFromSlot(player, data, item)
	services.DataService.markChanged(player)
	syncTools(player, data)
	return { ok = true }
end

-- Põe nos slots as criaturas de maior renda. Slots com ovo não mudam.
local function equipBest(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data or not displays[player] then
		return fail("Seu progresso ainda está carregando.")
	end
	local creatures: { Types.Creature } = {}
	local available = getOpenSlots(player, data)
	for _, item in data.items do
		if item.kind == "creature" then
			table.insert(creatures, item)
		elseif item.slot then
			available -= 1
		end
	end
	table.sort(creatures, function(a, b)
		local incomeA, incomeB = getIncome(a), getIncome(b)
		if incomeA ~= incomeB then
			return incomeA > incomeB
		elseif (a.slot ~= nil) ~= (b.slot ~= nil) then
			return a.slot ~= nil -- no empate, fica quem já está no slot
		end
		return a.id < b.id
	end)
	for index = available + 1, #creatures do
		removeFromSlot(player, data, creatures[index])
	end
	local slot = 1
	for index = 1, math.min(available, #creatures) do
		local creature = creatures[index]
		if not creature.slot then
			while findInSlot(data, slot) do
				slot += 1
			end
			creature.slot = slot
			showItem(player, creature)
		end
	end
	services.DataService.markChanged(player)
	syncTools(player, data)
	return { ok = true }
end

-- A melhor seguidora passa a seguir. Da mochila, vai para um slot vazio ou troca com a de menor renda.
local function followBest(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data or not displays[player] then
		return fail("Seu progresso ainda está carregando.")
	end
	local best = Formulas.bestFollower(data.items, data.followerId)
	if not best then
		return fail("Você ainda não tem criaturas.")
	end
	if not best.slot then
		local slot: number? = nil
		for index = 1, getOpenSlots(player, data) do
			if not findInSlot(data, index) then
				slot = index
				break
			end
		end
		if not slot then
			local weakest: Types.Creature? = nil
			for _, item in data.items do
				if item.kind == "creature" and item.slot and (not weakest or getIncome(item) < getIncome(weakest)) then
					weakest = item
				end
			end
			if not weakest then
				return fail("Seus slots estão com ovos. Espere um chocar.")
			end
			slot = weakest.slot
			removeFromSlot(player, data, weakest)
		end
		best.slot = slot
		showItem(player, best)
	end
	if data.followerId ~= best.id then
		changeFollower(player, data, best.id)
	end
	services.DataService.markChanged(player)
	syncTools(player, data)
	return { ok = true }
end

-- Os dados do jogador, se ele puder vender agora; senão, o motivo.
local function checkSale(player: Player): (Types.PlayerData?, Types.Result)
	local data = services.DataService.get(player)
	if not data then
		return nil, fail("Seu progresso ainda está carregando.")
	end
	-- O dinheiro da venda pularia passos do tutorial.
	if services.TutorialService.isActive(player) then
		return nil, fail("Termine o tutorial para vender.")
	end
	if services.TradeService.isSettling(player) then
		return nil, fail("Espere a troca terminar.")
	end
	if not services.WorldService.isAtShop(player, "Shop") then
		return nil, fail("Chegue mais perto da loja.")
	end
	return data, { ok = true }
end

local function sellItem(player: Player, itemId: any): Types.Result
	local data, result = checkSale(player)
	if not data then
		return result
	end
	local item = if type(itemId) == "string" then data.items[itemId] else nil
	if not item or item.slot then
		return fail("Só dá para vender o que está na mochila.")
	end
	if not Formulas.canSell(item) then
		return fail("Uma criatura exclusiva não pode ser vendida.")
	end
	data.items[item.id] = nil
	syncTools(player, data)
	services.EconomyService.addMoney(player, Formulas.itemSellValue(item))
	return result
end

-- Só o que estava na lista do jogador quando ele confirmou: um item que chegou depois fica.
local function sellItems(player: Player, itemIds: any): Types.Result
	local data, result = checkSale(player)
	if not data then
		return result
	end
	if type(itemIds) ~= "table" then
		return fail("Pedido inválido.")
	end
	local count, value = 0, 0
	for _, id in itemIds do
		local item = if type(id) == "string" then data.items[id] else nil
		if item and Formulas.canSell(item) then
			data.items[item.id] = nil
			count += 1
			value += Formulas.itemSellValue(item)
		end
	end
	if count == 0 then
		return fail("Não há nada para vender.")
	end
	syncTools(player, data)
	services.EconomyService.addMoney(player, value)
	Remotes.event("Notify"):FireClient(player, `Vendeu {count} por ${Format.number(value)}!`, "money")
	return result
end

-- Duas iguais, da mochila ou dos slots, viram uma, sem yield: o save nunca pega uma fusão pela metade.
local function fuseCreatures(player: Player, firstId: any, secondId: any): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return fail("Seu progresso ainda está carregando.")
	end
	local first = if type(firstId) == "string" then data.items[firstId] else nil
	local second = if type(secondId) == "string" then data.items[secondId] else nil
	local result = if first and second then Formulas.fuse(first, second) else nil
	if not first or not second or not result then
		return fail("Essas duas não podem ser fundidas.")
	end
	if services.TutorialService.isActive(player) then
		return fail("Termine o tutorial para fundir.")
	end
	if services.TradeService.isSettling(player) then
		return fail("Espere a troca terminar.")
	end
	if not services.WorldService.isAtShop(player, "Fusion") then
		return fail("Chegue mais perto da máquina de fusão.")
	end
	-- Só ocupa um lugar novo se as duas estavam em slots.
	if first.slot and second.slot and not TempleService.hasInventorySpace(player) then
		return fail("Sua mochila está cheia.")
	end
	-- Id novo: a mochila troca as duas Tools por outra.
	result.id = HttpService:GenerateGUID(false)
	removeFromSlot(player, data, first)
	removeFromSlot(player, data, second)
	data.items[first.id] = nil
	data.items[second.id] = nil
	data.items[result.id] = result
	services.DataService.markChanged(player)
	syncTools(player, data)
	InventoryTools.equip(player, result.id)
	return { ok = true }
end

-- Sobe a qualidade em um nível, sempre. Id novo, como na fusão: a mochila refaz a Tool, uma troca aberta tira a
-- criatura da oferta e um toque repetido não acha mais a antiga.
local function polishCreature(player: Player, itemId: any): Types.Result
	local data = services.DataService.get(player)
	if not data or not displays[player] then
		return fail("Seu progresso ainda está carregando.")
	end
	local item = if type(itemId) == "string" then data.items[itemId] else nil
	if not item or item.kind ~= "creature" then
		return fail("Essa criatura mudou. Confira de novo.")
	end
	local result, price = Formulas.polish(item)
	if not result then
		return fail("Essa criatura não pode ser polida.")
	end
	if services.TutorialService.isActive(player) then
		return fail("Termine o tutorial para polir.")
	end
	if services.TradeService.isSettling(player) then
		return fail("Espere a troca terminar.")
	end
	if not services.WorldService.isAtShop(player, "Fusion") then
		return fail("Chegue mais perto da máquina de fusão.")
	end
	if not services.DiamondService.trySpend(player, price) then
		return { ok = false, missing = { kind = "diamonds", amount = price - data.diamonds } }
	end
	local held = InventoryTools.getHeldId(player) == item.id
	result.id = HttpService:GenerateGUID(false)
	data.items[item.id] = nil
	data.items[result.id] = result
	if data.followerId == item.id then
		data.followerId = result.id
	end
	services.DataService.markChanged(player)
	showItem(player, result)
	syncTools(player, data)
	if held then
		InventoryTools.equip(player, result.id)
	end
	refreshShowcase(player, data, true)
	return { ok = true }
end

local function buySlots(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return fail("Seu progresso ainda está carregando.")
	end
	local upgrade = Formulas.nextSlotUpgrade(data.slotCount)
	if not upgrade then
		return fail("Seu templo já tem todos os slots.")
	end
	if not services.EconomyService.trySpend(player, upgrade.price) then
		return { ok = false, missing = { kind = "money", amount = upgrade.price - data.money } }
	end
	data.slotCount = upgrade.slots
	showTemple(player, data)
	services.DataService.markChanged(player)
	return { ok = true }
end

function TempleService.init(given: Contracts.Services)
	services = given
	FollowerModel.init()
	folder = Instance.new("Folder")
	folder.Name = "TempleItems"
	folder.Parent = Workspace
end

function TempleService.start()
	bindRemote("PlaceItem", placeItem)
	bindRemote("HatchEgg", hatchEgg)
	bindRemote("HurryEgg", hurryEgg)
	bindRemote("PolishCreature", polishCreature)
	bindRemote("SetFollower", setFollower)
	bindRemote("StoreCreature", storeCreature)
	bindRemote("EquipBest", equipBest)
	bindRemote("FollowBest", followBest)
	bindRemote("SellItem", sellItem)
	bindRemote("SellItems", sellItems)
	bindRemote("FuseCreatures", fuseCreatures)
	bindRemote("BuySlots", buySlots)
	task.spawn(function()
		while true do
			task.wait(1)
			for player, slots in displays do
				local data = services.DataService.get(player)
				if data then
					refreshShowcase(player, data, false)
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
	showTemple(player, data)
	for _, item in data.items do
		showItem(player, item)
	end
	showcases[player] = { since = 0 }
	refreshShowcase(player, data, true)
	characterAdded[player] = player.CharacterAdded:Connect(function()
		InventoryTools.rebuild(player, data.items, createModel)
	end)
	changeFollower(player, data, data.followerId)
	InventoryTools.rebuild(player, data.items, createModel)
end

function TempleService.playerRemoving(player: Player)
	if characterAdded[player] then
		characterAdded[player]:Disconnect()
		characterAdded[player] = nil
	end
	InventoryTools.clear(player)
	fighters[player] = nil
	FollowerModel.clear(player)
	local showcase = showcases[player]
	showcases[player] = nil
	if showcase and showcase.model then
		showcase.model:Destroy()
	end
	local slots = displays[player]
	displays[player] = nil
	if slots then
		for _, display in slots do
			display.model:Destroy()
		end
	end
end

function TempleService.addEgg(
	player: Player,
	regionId: number,
	rarity: string,
	modifier: string,
	ignoreLimit: boolean?
): boolean
	local data = services.DataService.get(player)
	if not data or not (ignoreLimit or TempleService.hasInventorySpace(player)) then
		return false
	end
	local id = HttpService:GenerateGUID(false)
	data.items[id] = { kind = "egg", id = id, regionId = regionId, rarity = rarity, modifier = modifier }
	services.DataService.markChanged(player)
	syncTools(player, data)
	return true
end

function TempleService.addCreature(player: Player, regionId: number, rarity: string): boolean
	local data = services.DataService.get(player)
	if not data or not TempleService.hasInventorySpace(player) then
		return false
	end
	local id = HttpService:GenerateGUID(false)
	hatch(player, data, { kind = "egg", id = id, regionId = regionId, rarity = rarity, modifier = "Nenhum" }, true)
	syncTools(player, data)
	return true
end

local function findCreature(data: Types.PlayerData, creatureId: string): Types.Creature?
	for _, item in data.items do
		if item.kind == "creature" and item.creatureId == creatureId then
			return item
		end
	end
	return nil
end

-- Uma de cada basta: devolve a nova, ou nil se o jogador já tem essa.
local function putExclusive(player: Player, data: Types.PlayerData, creatureId: string): Types.Creature?
	if findCreature(data, creatureId) then
		return nil
	end
	for _, entry in CreatureConfig do
		if entry.id == creatureId and entry.exclusiveQuality then
			local creature: Types.Creature = {
				kind = "creature",
				id = HttpService:GenerateGUID(false),
				creatureId = creatureId,
				regionId = entry.regionId,
				rarity = entry.rarity,
				modifier = "Nenhum",
				quality = entry.exclusiveQuality,
			}
			data.items[creature.id] = creature
			services.DataService.markChanged(player)
			syncTools(player, data)
			return creature
		end
	end
	return nil
end

function TempleService.addExclusive(player: Player, creatureId: string)
	local data = services.DataService.get(player)
	if not data then
		return
	end
	local isNew = not data.discovered[creatureId]
	data.discovered[creatureId] = true
	services.DataService.markChanged(player)
	local creature = putExclusive(player, data, creatureId)
	if creature then
		Remotes.event("EggHatched"):FireClient(player, creature, isNew)
	end
end

function TempleService.lendExclusive(player: Player, creatureId: string)
	local data = services.DataService.get(player)
	if data then
		putExclusive(player, data, creatureId)
	end
end

function TempleService.takeCreature(player: Player, creatureId: string)
	local data = services.DataService.get(player)
	local creature = data and findCreature(data, creatureId)
	if data and creature then
		removeFromSlot(player, data, creature)
		data.items[creature.id] = nil
		services.DataService.markChanged(player)
		syncTools(player, data)
	end
end

function TempleService.finishTrade(player: Player, committed: boolean)
	local data = services.DataService.get(player)
	local pending = data and data.pendingTrade
	if not data or not pending then
		return
	end
	if committed then
		-- Primeiro os dados, sem yield; depois o que aparece no mundo.
		local given: { Types.Item } = {}
		for _, id in pending.give do
			table.insert(given, data.items[id])
			data.items[id] = nil
		end
		for _, creature in pending.receive do
			data.items[creature.id] = creature
		end
		data.pendingTrade = nil
		for _, item in given do
			removeFromSlot(player, data, item)
		end
		syncTools(player, data)
	end
	data.pendingTrade = nil
	services.DataService.markChanged(player)
end

function TempleService.shortenEggs(player: Player, scale: number, amulet: number?)
	local data = services.DataService.get(player)
	for _, item in if data then data.items else {} do
		if item.kind == "egg" and item.slot and item.hatchAt then
			local left = math.max(0, item.hatchAt - os.time())
			item.hatchAt = os.time() + math.ceil(left * scale)
			item.sped = amulet or item.sped
		end
	end
	services.DataService.markChanged(player)
end

function TempleService.refreshSlots(player: Player)
	local data = services.DataService.get(player)
	if not data or not displays[player] then
		return
	end
	local open = getOpenSlots(player, data)
	for _, item in data.items do
		if item.slot and item.slot > open then
			removeFromSlot(player, data, item)
			if item.kind == "egg" then
				item.hatchAt = nil
			end
		end
	end
	showTemple(player, data)
	syncTools(player, data)
end

function TempleService.hatchReady(player: Player, slot: number?)
	local data = services.DataService.get(player)
	if not data or not displays[player] then
		return
	end
	local ready: { Types.Egg } = {}
	for _, item in data.items do
		if item.kind == "egg" and isReady(item) and (not slot or item.slot == slot) then
			table.insert(ready, item)
		end
	end
	for _, egg in ready do
		hatch(player, data, egg)
	end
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

function TempleService.getFollower(player: Player): Types.Creature?
	local data = services.DataService.get(player)
	local follower = data and data.followerId and data.items[data.followerId]
	return if follower and follower.kind == "creature" and follower.slot then follower else nil
end

function TempleService.sendFollower(player: Player, target: CFrame)
	FollowerModel.send(player, target)
end

function TempleService.recallFollower(player: Player)
	FollowerModel.recall(player)
end

-- A de maior renda, no templo ou na mochila: é também a que causa mais dano.
function TempleService.getBestCreature(player: Player): Types.Creature?
	local data = services.DataService.get(player)
	local best: Types.Creature? = nil
	for _, item in if data then data.items else {} do
		if item.kind == "creature" and (not best or getIncome(item) > getIncome(best)) then
			best = item
		end
	end
	return best
end

function TempleService.setFighter(player: Player, creature: Types.Creature?)
	local data = services.DataService.get(player)
	if data and displays[player] then
		fighters[player] = creature
		showFollower(player, data)
	end
end

return TempleService
