--!strict
-- Compras com Robux. Único dono de receipts, starterPack e regionPacks.
--
-- Passes: a posse é sempre perguntada ao Roblox e nunca vai para o save.
-- Produtos: o recibo só é confirmado depois que a entrega está salva. Se algo falhar antes disso,
-- o Roblox manda o recibo de novo, e a lista `receipts` impede entregar duas vezes.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local StoreConfig = require(Shared.Config.StoreConfig)
local Types = require(Shared.Types)
local showVipTag = require(script.Parent.VipTag)

local CHECK_ATTEMPTS = 3
local PURCHASE_ATTEMPTS = 15 -- a posse pode demorar a aparecer depois da compra
local RECHECK_SECONDS = 60 -- para compras feitas fora do jogo
local WAIT_SECONDS = 15

-- `owned`: true, false ou nil = o Roblox ainda não respondeu. `checked`: todas as respostas chegaram ou falharam.
type State = { owned: { [string]: boolean }, checked: boolean, characterAdded: RBXScriptConnection }

local StoreService = {}

local services: Contracts.Services
local states: { [Player]: State } = {}

local function notify(player: Player, message: string, look: string?)
	Remotes.event("Notify"):FireClient(player, message, look)
end

-- Nos testes sem save todos entram sem passes; o dono do jogo teria todos. Use Dev:Invoke("setPass").
local function isTest(): boolean
	return RunService:IsStudio() and not services.DataService.isPersistent()
end

-- O Roblox diz que o criador tem todos os passes, mesmo sem comprar: para ele, vale como não ter nenhum.
local function isCreator(player: Player): boolean
	return game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId
end

local function apply(player: Player, key: string, owned: boolean)
	local state = states[player]
	if not state or state.owned[key] == owned then
		return
	end
	state.owned[key] = owned
	if key == "vip" then
		player:SetAttribute("VIP", owned)
		if owned then
			task.spawn(showVipTag, player)
		end
	elseif key == "extraSlots" then
		services.TempleService.refreshSlots(player)
	end
	services.DataService.markChanged(player)
end

-- Uma vez confirmado, o passe vale até o fim da visita.
local function check(player: Player, pass: StoreConfig.Pass, attempts: number, untilOwned: boolean): boolean
	for attempt = 1, attempts do
		local ok, owned = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, pass.id)
		if not states[player] then
			return false
		end
		if ok and (owned or not untilOwned) then
			apply(player, pass.key, owned)
			return owned
		end
		if attempt < attempts then
			task.wait(1)
		end
	end
	return false
end

local function checkAll(player: Player)
	local waiting = #StoreConfig.passes
	for _, pass in StoreConfig.passes do
		task.spawn(function()
			local state = states[player]
			if isTest() or pass.id == 0 then
				apply(player, pass.key, false)
			elseif isCreator(player) then
				-- Só na entrada: não desfaz o que o Dev:Invoke("setPass") ligou depois.
				if state and state.owned[pass.key] == nil then
					apply(player, pass.key, false)
				end
			elseif state and not state.owned[pass.key] then
				check(player, pass, CHECK_ATTEMPTS, false)
			end
			waiting -= 1
		end)
	end
	while waiting > 0 do
		task.wait()
	end
	local state = states[player]
	if state then
		state.checked = true
	end
end

local function findProduct(id: number): StoreConfig.Product?
	for _, product in StoreConfig.products do
		if product.id == id then
			return product
		end
	end
	return nil
end

-- Entrega o conteúdo. Sem yield: o save leva a entrega e o recibo juntos.
local function give(player: Player, data: Types.PlayerData, product: StoreConfig.Product)
	if not product.regionPack then
		services.RewardService.givePrize(player, product.prize, "store", product.key)
		data.starterPack = data.starterPack or product.once == true
		return
	end
	-- Com todos já comprados, um recibo atrasado ainda entrega o da região mais distante.
	local regionId = Formulas.nextRegionPack(data.regionPacks, data.regionReached) or data.regionReached
	services.RewardService.giveRegionPack(player, regionId)
	data.regionPacks[tostring(regionId)] = true
end

type Receipt = { PlayerId: number, ProductId: number, PurchaseId: string }

-- Devolve true só com a compra entregue e salva.
local function deliver(receipt: Receipt, product: StoreConfig.Product): boolean
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player then
		return false
	end
	-- Um prêmio no tutorial pularia passos dele. O recibo pode esperar enquanto o jogador estiver no jogo.
	while not states[player] or not states[player].checked or services.TutorialService.isActive(player) do
		task.wait(0.5)
		if player.Parent ~= Players then
			return false
		end
	end
	local data = services.DataService.get(player)
	if not data then
		return false
	end
	-- Daqui até a gravação, sem yield: o save leva a entrega e o recibo juntos.
	if not table.find(data.receipts, receipt.PurchaseId) then
		give(player, data, product)
		table.insert(data.receipts, receipt.PurchaseId)
		if #data.receipts > StoreConfig.receiptsKept then
			table.remove(data.receipts, 1)
		end
		Remotes.event("Purchased"):FireClient(player)
		services.DataService.markChanged(player)
	end
	return services.DataService.save(player)
end

local function process(receipt: Receipt, product: StoreConfig.Product): Enum.ProductPurchaseDecision
	local ok, delivered = pcall(deliver, receipt, product)
	if not ok then
		warn(`[StoreService] erro na compra {receipt.PurchaseId}: {delivered}`)
	end
	return if ok and delivered
		then Enum.ProductPurchaseDecision.PurchaseGranted
		else Enum.ProductPurchaseDecision.NotProcessedYet
end

local function processReceipt(receipt: Receipt): Enum.ProductPurchaseDecision
	local product = findProduct(receipt.ProductId)
	if not product then
		warn(`[StoreService] produto desconhecido: {receipt.ProductId}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	return process(receipt, product)
end

function StoreService.init(given: Contracts.Services)
	services = given
end

function StoreService.start()
	MarketplaceService.ProcessReceipt = processReceipt :: any
	-- O aviso pode ser forjado pelo cliente: só vale a resposta do Roblox.
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, passId: number, bought: boolean)
		for _, pass in StoreConfig.passes do
			if bought and pass.id == passId and check(player, pass, PURCHASE_ATTEMPTS, true) then
				if pass.key == "fastHatch" then
					services.TempleService.shortenEggs(player, StoreConfig.hatchScale) -- os que já estão chocando também
				end
				notify(player, `{pass.name}: purchase activated. Thank you!`, "done")
				Remotes.event("Purchased"):FireClient(player)
			end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(RECHECK_SECONDS)
			for player, state in states do
				if state.checked and not isTest() then
					task.spawn(checkAll, player)
				end
			end
		end
	end)
end

function StoreService.playerReady(player: Player)
	states[player] = {
		owned = {},
		checked = false,
		characterAdded = player.CharacterAdded:Connect(function()
			if StoreService.ownsPass(player, "vip") then
				showVipTag(player)
			end
		end),
	}
	task.spawn(checkAll, player)
end

function StoreService.playerRemoving(player: Player)
	local state = states[player]
	if state then
		state.characterAdded:Disconnect()
		states[player] = nil
	end
end

function StoreService.ownsPass(player: Player, key: string): boolean
	local state = states[player]
	return state ~= nil and state.owned[key] == true
end

function StoreService.getPasses(player: Player): { [string]: boolean }
	local passes = {}
	for _, pass in StoreConfig.passes do
		passes[pass.key] = StoreService.ownsPass(player, pass.key)
	end
	return passes
end

function StoreService.getExtraSlots(player: Player): number
	local state = states[player]
	local owned: boolean? = if state then state.owned.extraSlots else nil
	if owned == nil then
		-- Sem resposta do Roblox: quem já usava os slots extras continua com eles.
		local data = services.DataService.get(player)
		for _, item in if data then data.items else {} do
			if data and item.slot and item.slot > data.slotCount then
				return StoreConfig.extraSlots
			end
		end
	end
	return if owned then StoreConfig.extraSlots else 0
end

function StoreService.waitForPasses(player: Player)
	local limit = os.clock() + WAIT_SECONDS
	while os.clock() < limit and player.Parent == Players and not (states[player] and states[player].checked) do
		task.wait()
	end
end

function StoreService.setPassForTest(player: Player, key: string, owned: boolean)
	apply(player, key, owned)
end

function StoreService.buyForTest(player: Player, key: string, purchaseId: string): string
	for _, product in StoreConfig.products do
		if product.key == key then
			return process({ PlayerId = player.UserId, ProductId = product.id, PurchaseId = purchaseId }, product).Name
		end
	end
	error(`produto desconhecido: {key}`)
end

return StoreService
