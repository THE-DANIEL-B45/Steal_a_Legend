--!strict
-- Trocas de criaturas entre dois jogadores na zona segura. Único dono de regionReached.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Remotes = require(Shared.Remotes)
local TradeConfig = require(Shared.Config.TradeConfig)
local TradeRules = require(Shared.TradeRules)
local Types = require(Shared.Types)
local Settlement = require(script.Parent.Parent.Data.Settlement)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)
local isNear = require(script.Parent.Parent.Base.isNear)

local CHECK_SECONDS = 0.25
local MAX_RETRY_SECONDS = 30

type Trade = {
	players: { Player }, -- sempre 2
	offers: { [Player]: { string } }, -- ids, na ordem em que entraram
	confirmed: { [Player]: boolean },
	revision: number, -- muda com as ofertas: ninguém confirma uma oferta que não viu
	finishAt: number?,
	settling: boolean, -- gravando: não dá mais para mudar nem cancelar
}
type Request = { from: Player }

local TradeService = {}

local services: Contracts.Services
local trades: { [Player]: Trade } = {}
local requests: { [Player]: Request } = {} -- por quem recebe
local paidTrading: { [Player]: boolean } = {} -- o país dele deixa trocar o que foi melhorado com diamantes
local refusedUntil: { [Player]: { [Player]: number } } = {} -- [quem pediu][quem recusou]

local function fail(message: string): Types.Result
	return { ok = false, message = message }
end

local function notify(player: Player, message: string, look: string?)
	Remotes.event("Notify"):FireClient(player, message, look)
end

local function getPartner(trade: Trade, player: Player): Player
	return if trade.players[1] == player then trade.players[2] else trade.players[1]
end

local function canTrade(player: Player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return services.DataService.get(player) ~= nil
		and root ~= nil
		and root:IsA("BasePart")
		and services.WorldService.isInSafeZone(root.Position)
		and not services.TutorialService.isActive(player)
		and not services.BossService.isFighting(player)
		and not services.DataService.isTest(player) -- a criatura ficaria nos dois saves
end

local function getLimit(player: Player): number
	local data = services.DataService.get(player)
	return TradeRules.regionLimit(if data then data.regionReached else 1)
end

local function isPaidAllowed(trade: Trade): boolean
	return paidTrading[trade.players[1]] == true and paidTrading[trade.players[2]] == true
end

local function getOffered(trade: Trade, player: Player): { Types.Creature }
	local data = services.DataService.get(player)
	local creatures: { Types.Creature } = {}
	for _, id in trade.offers[player] do
		local item = data and data.items[id]
		if item and item.kind == "creature" then
			table.insert(creatures, item)
		end
	end
	return creatures
end

local function send(trade: Trade)
	for _, player in trade.players do
		local partner = getPartner(trade, player)
		local status: Types.TradeStatus = {
			partnerId = partner.UserId,
			partnerName = partner.DisplayName,
			partnerLimit = getLimit(partner),
			paidAllowed = isPaidAllowed(trade),
			mine = getOffered(trade, player),
			theirs = getOffered(trade, partner),
			myConfirmed = trade.confirmed[player] == true,
			theirConfirmed = trade.confirmed[partner] == true,
			finishAt = trade.finishAt,
			settling = trade.settling,
			revision = trade.revision,
		}
		Remotes.event("TradeChanged"):FireClient(player, status)
	end
end

local function offersChanged(trade: Trade)
	trade.revision += 1
	trade.confirmed = {}
	trade.finishAt = nil
	send(trade)
end

local function close(trade: Trade, message: string, look: string?)
	for _, player in trade.players do
		if trades[player] == trade then
			trades[player] = nil
			Remotes.event("TradeChanged"):FireClient(player, nil)
			notify(player, message, look)
		end
	end
end

-- Vendida, fundida ou perdida no meio da troca: sai da oferta. Devolve true se algo mudou.
local function dropMissing(trade: Trade): boolean
	local changed = false
	for player, offer in trade.offers do
		local data = services.DataService.get(player)
		for index = #offer, 1, -1 do
			if not data or not data.items[offer[index]] then
				table.remove(offer, index)
				changed = true
			end
		end
	end
	return changed
end

local function hasRoom(trade: Trade, player: Player): boolean
	local data = services.DataService.get(player)
	local received = #trade.offers[getPartner(trade, player)]
	return data ~= nil and TradeRules.fits(data.items, trade.offers[player], received)
end

local function createPending(trade: Trade, id: string, player: Player): Types.PendingTrade
	local receive: { Types.Creature } = {}
	for _, creature in getOffered(trade, getPartner(trade, player)) do
		local copy = table.clone(creature)
		copy.slot = nil
		table.insert(receive, copy)
	end
	return { id = id, give = table.clone(trade.offers[player]), receive = receive }
end

local function createSide(player: Player, pending: Types.PendingTrade): Settlement.Side
	local data = services.DataService.get(player) :: Types.PlayerData
	return {
		prepare = function()
			data.pendingTrade = pending
		end,
		save = function()
			return services.DataService.save(player)
		end,
		isPresent = function()
			return services.DataService.get(player) == data
		end,
		finish = function(committed: boolean)
			services.TempleService.finishTrade(player, committed)
		end,
	}
end

-- Confere tudo de novo e grava os dois.
local function settle(trade: Trade)
	if dropMissing(trade) then
		offersChanged(trade)
		return
	end
	for _, player in trade.players do
		local partner = getPartner(trade, player)
		local limit = getLimit(partner)
		for _, creature in getOffered(trade, player) do
			if TradeRules.getBlock(creature, limit, isPaidAllowed(trade)) then
				close(trade, "A troca foi cancelada: uma das criaturas não pode ser trocada.")
				return
			end
		end
		if not canTrade(player) or not hasRoom(trade, player) then
			close(trade, `A troca foi cancelada: {player.DisplayName} não pode recebê-la agora.`)
			return
		end
	end

	trade.settling = true
	send(trade)
	local id = HttpService:GenerateGUID(false)
	local first, second = trade.players[1], trade.players[2]
	-- As duas cópias antes de qualquer mudança nos dados.
	local pendingFirst, pendingSecond = createPending(trade, id, first), createPending(trade, id, second)
	local ok, committed = pcall(
		Settlement.run,
		{ createSide(first, pendingFirst), createSide(second, pendingSecond) },
		function(): boolean?
			return services.DataService.decideTrade(id, true)
		end,
		function()
			services.DataService.forgetTrade(id)
		end,
		function(attempt: number)
			task.wait(math.min(2 ^ (attempt - 1), MAX_RETRY_SECONDS))
		end
	)
	if not ok then
		-- O estado certo está nos saves; em jogo, não dá para saber.
		warn(`[TradeService] erro ao gravar a troca {id}: {committed}`)
		for _, player in trade.players do
			player:Kick("A troca não terminou direito. Entre de novo para conferir suas criaturas.")
		end
		return
	end
	close(trade, if committed then "Troca feita!" else "Não foi possível salvar a troca. Nada mudou.", if committed then "done" else nil)
end

local function begin(first: Player, second: Player)
	for receiver, entry in requests do
		if receiver == first or receiver == second or entry.from == first or entry.from == second then
			requests[receiver] = nil
			Remotes.event("TradeRequested"):FireClient(receiver, nil)
		end
	end
	local trade: Trade = {
		players = { first, second },
		offers = { [first] = {}, [second] = {} },
		confirmed = {},
		revision = 1,
		finishAt = nil,
		settling = false,
	}
	trades[first], trades[second] = trade, trade
	send(trade)
end

local function areNear(first: Player, second: Player): boolean
	local character = second.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root ~= nil
		and root:IsA("BasePart")
		and isNear(first, root.Position, TradeConfig.distance + TradeConfig.distanceTolerance)
end

local function requestTrade(player: Player, userId: any): Types.Result
	local target = if type(userId) == "number" then Players:GetPlayerByUserId(userId) else nil
	if not target or target == player then
		return fail("Esse jogador não está mais aqui.")
	elseif services.TutorialService.isActive(player) then
		return fail("Termine o tutorial para trocar.")
	elseif services.DataService.isTest(player) then
		return fail("Não dá para trocar no modo de teste.")
	elseif not canTrade(player) then
		return fail("Só dá para trocar na zona segura.")
	elseif trades[player] then
		return fail("Você já está em uma troca.")
	elseif not canTrade(target) then
		return fail(`{target.DisplayName} não pode trocar agora.`)
	elseif not areNear(player, target) then
		return fail(`Chegue mais perto de {target.DisplayName}.`)
	elseif trades[target] then
		return fail(`{target.DisplayName} já está em uma troca.`)
	end
	local reverse = requests[player]
	if reverse and reverse.from == target then
		-- Os dois pediram: já é um sim.
		begin(target, player)
		return { ok = true }
	end
	if requests[target] then
		return fail(`{target.DisplayName} já tem um pedido para responder.`)
	end
	local refused = refusedUntil[player]
	if refused and refused[target] and os.clock() < refused[target] then
		return fail(`{target.DisplayName} recusou há pouco. Espere para pedir de novo.`)
	end

	local entry: Request = { from = player }
	requests[target] = entry
	Remotes.event("TradeRequested"):FireClient(target, player.UserId, player.DisplayName)
	notify(player, `Pedido de troca enviado para {target.DisplayName}.`)
	task.delay(TradeConfig.answerSeconds, function()
		if requests[target] == entry then
			requests[target] = nil
			Remotes.event("TradeRequested"):FireClient(target, nil)
			notify(player, `{target.DisplayName} não respondeu.`)
		end
	end)
	return { ok = true }
end

local function answerTrade(player: Player, accepted: any): Types.Result
	local entry = requests[player]
	if not entry then
		return fail("Esse pedido já acabou.")
	end
	requests[player] = nil
	Remotes.event("TradeRequested"):FireClient(player, nil)
	local from = entry.from
	if accepted ~= true then
		local refused = refusedUntil[from] or {}
		refused[player] = os.clock() + TradeConfig.refusedSeconds
		refusedUntil[from] = refused
		notify(from, `{player.DisplayName} recusou a troca.`)
		return { ok = true }
	end
	if trades[from] or trades[player] or not canTrade(from) or not canTrade(player) then
		notify(from, "A troca não pôde começar.")
		return fail(
			if services.DataService.isTest(player)
				then "Não dá para trocar no modo de teste."
				else "A troca não pôde começar: os dois precisam estar na zona segura."
		)
	end
	begin(from, player)
	return { ok = true }
end

-- A troca do jogador, se ainda der para mudá-la.
local function getOpenTrade(player: Player): Trade?
	local trade = trades[player]
	return if trade and not trade.settling then trade else nil
end

local function offerCreature(player: Player, itemId: any, offered: any): Types.Result
	local trade = getOpenTrade(player)
	local data = services.DataService.get(player)
	if not trade or not data then
		return fail("Essa troca já acabou.")
	end
	local offer = trade.offers[player]
	local index = table.find(offer, itemId)
	if offered ~= true then
		if index then
			table.remove(offer, index)
			offersChanged(trade)
		end
		return { ok = true }
	end
	local item = if type(itemId) == "string" then data.items[itemId] else nil
	if not item or item.kind ~= "creature" then
		return fail("Só dá para trocar criaturas suas.")
	elseif index then
		return { ok = true }
	elseif #offer >= TradeConfig.maxOffer then
		return fail(`Dá para oferecer até {TradeConfig.maxOffer} criaturas.`)
	end
	local partner = getPartner(trade, player)
	local block = TradeRules.getBlock(item, getLimit(partner), isPaidAllowed(trade))
	if block == "exclusive" then
		return fail("Uma criatura exclusiva não pode ser trocada.")
	elseif block == "polished" then
		return fail("No país de um de vocês, uma criatura polida não pode ser trocada.")
	elseif block then
		return fail(`{partner.DisplayName} ainda não pode receber criaturas dessa região.`)
	end
	table.insert(offer, item.id)
	offersChanged(trade)
	return { ok = true }
end

local function confirmTrade(player: Player, revision: any, confirmed: any): Types.Result
	local trade = getOpenTrade(player)
	if not trade then
		return fail("Essa troca já acabou.")
	end
	if confirmed ~= true then
		trade.confirmed[player] = nil
		trade.finishAt = nil
		send(trade)
		return { ok = true }
	end
	if dropMissing(trade) then
		offersChanged(trade)
	end
	local partner = getPartner(trade, player)
	if revision ~= trade.revision then
		return fail("A oferta mudou. Confira de novo.")
	elseif #trade.offers[player] + #trade.offers[partner] == 0 then
		return fail("Ninguém ofereceu nada ainda.")
	elseif not hasRoom(trade, player) then
		return fail("Sua mochila não tem espaço para essa troca.")
	end
	trade.confirmed[player] = true
	if trade.confirmed[partner] and not trade.finishAt then
		local finishAt = Workspace:GetServerTimeNow() + TradeConfig.countdownSeconds
		trade.finishAt = finishAt
		task.delay(TradeConfig.countdownSeconds, function()
			-- Mudou, foi desfeita ou cancelada durante a contagem.
			if trades[player] == trade and trade.finishAt == finishAt then
				settle(trade)
			end
		end)
	end
	send(trade)
	return { ok = true }
end

local function cancelTrade(player: Player): Types.Result
	local trade = trades[player]
	if not trade then
		return { ok = true }
	elseif trade.settling then
		return fail("A troca já está sendo salva.")
	end
	close(trade, `{player.DisplayName} cancelou a troca.`)
	return { ok = true }
end

local function checkTrades()
	for player, trade in table.clone(trades) do
		if trades[player] ~= trade or trade.settling then
			continue
		end
		if services.DataService.isTest(player) then
			close(trade, `A troca acabou: {player.DisplayName} entrou no modo de teste.`)
		elseif not canTrade(player) then
			close(trade, `A troca acabou: {player.DisplayName} saiu da zona segura.`)
		elseif dropMissing(trade) then
			offersChanged(trade)
		end
	end
end

function TradeService.init(given: Contracts.Services)
	services = given
end

function TradeService.start()
	bindRemote("RequestTrade", requestTrade)
	bindRemote("AnswerTrade", answerTrade)
	bindRemote("OfferCreature", offerCreature)
	bindRemote("ConfirmTrade", confirmTrade)
	bindRemote("CancelTrade", cancelTrade)
	task.spawn(function()
		while true do
			task.wait(CHECK_SECONDS)
			checkTrades()
		end
	end)
end

function TradeService.playerReady(player: Player)
	task.spawn(function()
		-- Sem resposta, vale como proibido.
		local ok, policy = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
		if ok and player.Parent == Players then
			paidTrading[player] = policy.IsPaidItemTradingAllowed == true
		end
	end)
end

function TradeService.playerRemoving(player: Player)
	paidTrading[player] = nil
	refusedUntil[player] = nil
	for _, refused in refusedUntil do
		refused[player] = nil
	end
	requests[player] = nil
	for receiver, entry in requests do
		if entry.from == player then
			requests[receiver] = nil
			Remotes.event("TradeRequested"):FireClient(receiver, nil)
		end
	end
	local trade = trades[player]
	trades[player] = nil
	-- Durante a gravação, `Settlement` decide o que vale para quem ficou e para quem saiu.
	if trade and not trade.settling then
		close(trade, `A troca acabou: {player.DisplayName} saiu do jogo.`)
	end
end

function TradeService.isSettling(player: Player): boolean
	local trade = trades[player]
	return trade ~= nil and trade.settling
end

function TradeService.regionReached(player: Player, regionId: number)
	local data = services.DataService.get(player)
	if data and regionId > data.regionReached then
		data.regionReached = regionId
		services.DataService.markChanged(player)
	end
end

return TradeService
