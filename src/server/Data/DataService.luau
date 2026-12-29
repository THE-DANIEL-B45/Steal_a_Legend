--!strict
-- Perfil dos jogadores: carregar, salvar e enviar o estado ao cliente.
--
-- Cada registro guarda uma trava com o id da sessão que está usando os dados.
-- Só grava quem ainda tem a trava, então dois servidores nunca sobrescrevem um ao outro.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local DataConfig = require(Shared.Config.DataConfig)
local Formulas = require(Shared.Formulas)
local Profile = require(script.Parent.Profile)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)

local STATE_INTERVAL = 0.2 -- no máximo 5 envios por segundo para cada jogador

type Lock = { id: string, renewedAt: number }
type Record = { data: Types.PlayerData, unknownItems: { [string]: any }, lock: Lock? }

type Session = {
	key: string,
	userId: number,
	lockId: string,
	data: Types.PlayerData,
	unknownItems: { [string]: any },
	saving: boolean,
	lost: boolean, -- outra sessão assumiu os dados
	frozen: Types.PlayerData?, -- modo de teste: é isto que vai para o save, no lugar de `data`
	stateQueued: boolean,
	stateSentAt: number,
}

local DataService = {}

local services: Contracts.Services
local sessions: { [Player]: Session } = {}
local loadingCount = 0
local closing = false

-- Só no Studio, quando o DataStore não está disponível.
local useMemory = false
local memory: { [string]: any } = {}
local memoryTrades: { [string]: string } = {}

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, entry in value do
		copy[key] = deepCopy(entry)
	end
	return copy
end

local function newLock(id: string): Lock
	return { id = id, renewedAt = os.time() }
end

local function retryDelay(attempt: number): number
	return 2 ^ (attempt - 1)
end

-- `transform` devolve o novo registro, ou nil para não gravar. Pode ser chamada mais de uma vez.
local function update(key: string, userId: number, transform: (stored: any) -> Record?)
	if useMemory then
		local record = transform(deepCopy(memory[key]))
		if record then
			memory[key] = deepCopy(record)
		end
		return
	end
	DataStoreService:GetDataStore(DataConfig.storeName):UpdateAsync(key, function(stored: any): ...any
		local record = transform(stored)
		if not record then
			return nil
		end
		return record, { userId }
	end)
end

-- A primeira decisão vale para sempre: quem chegar depois recebe a mesma. nil = não deu para saber.
local function decideTrade(id: string, committed: boolean): boolean?
	local wanted = if committed then "committed" else "aborted"
	if useMemory then
		memoryTrades[id] = memoryTrades[id] or wanted
		return memoryTrades[id] == "committed"
	end
	local decision = wanted
	local ok, message = pcall(function()
		DataStoreService:GetDataStore(DataConfig.tradeStoreName):UpdateAsync(id, function(stored: any): ...any
			decision = stored or wanted
			return if stored then nil else wanted
		end)
	end)
	if not ok then
		warn(`[DataService] falha ao decidir a troca {id}: {message}`)
		return nil
	end
	return decision == "committed"
end

local function isAccessError(message: string): boolean
	for _, text in { "StudioAccessToApisNotAllowed", "API access", "must publish this place" } do
		if string.find(message, text, 1, true) then
			return true
		end
	end
	return false
end

local function switchToMemory(reason: string)
	useMemory = true
	warn(`[DataService] {reason}: o progresso fica só na memória e NÃO será salvo`)
end

-- "retry": trava de outra sessão ou falha de rede. "refused": tentar de novo não resolve.
local function acquire(player: Player, lockId: string): ("ok" | "retry" | "refused", Session?)
	local key = `User_{player.UserId}`
	local record: Record?
	local locked, refusal = false, nil :: string?

	local ok, message = pcall(update, key, player.UserId, function(stored: any): Record?
		record, locked, refusal = nil, false, nil
		local data, unknownItems
		if stored == nil then
			data, unknownItems = Profile.new(), {}
		else
			if type(stored) ~= "table" or type(stored.data) ~= "table" or type(stored.data.version) ~= "number" then
				refusal = "registro em formato desconhecido"
				return nil
			end
			if stored.data.version > DataConfig.version then
				refusal = `dados da versão {stored.data.version}, mais nova que a do servidor`
				return nil
			end
			local lock = stored.lock
			if lock and lock.id ~= lockId and os.time() - lock.renewedAt < DataConfig.lockExpireSeconds then
				locked = true
				return nil
			end
			data, unknownItems = Profile.read(stored.data, stored.unknownItems)
		end
		record = { data = data, unknownItems = unknownItems, lock = newLock(lockId) }
		return record
	end)

	if not ok then
		if RunService:IsStudio() and not useMemory and isAccessError(tostring(message)) then
			switchToMemory("DataStore indisponível no Studio")
			return acquire(player, lockId)
		end
		warn(`[DataService] falha ao carregar {key}: {message}`)
		return "retry", nil
	end
	if refusal then
		warn(`[DataService] {key} recusado: {refusal}`)
		return "refused", nil
	end
	if locked or not record then
		return "retry", nil
	end
	if next(record.unknownItems) then
		warn(`[DataService] {key} tem itens não reconhecidos; foram mantidos no save, fora do jogo`)
	end
	return "ok",
		{
			key = key,
			userId = player.UserId,
			lockId = lockId,
			data = record.data,
			unknownItems = record.unknownItems,
			saving = false,
			lost = false,
			stateQueued = false,
			stateSentAt = 0,
		}
end

-- Uma tentativa de gravação. Quem chama garante que não há outra em andamento.
local function write(session: Session, unlock: boolean): boolean
	local snapshot = deepCopy(session.frozen or session.data)
	snapshot.lastSeenAt = os.time() -- só no save: em jogo continua valendo a visita anterior
	local owned = false
	session.saving = true
	local ok, message = pcall(update, session.key, session.userId, function(stored: any): Record?
		owned = type(stored) == "table" and stored.lock ~= nil and stored.lock.id == session.lockId
		if not owned then
			return nil
		end
		return {
			data = snapshot,
			unknownItems = session.unknownItems,
			lock = if unlock then nil else newLock(session.lockId),
		}
	end)
	session.saving = false
	if not ok then
		warn(`[DataService] falha ao salvar {session.key}: {message}`)
		return false
	end
	if not owned then
		session.lost = true
	end
	return true
end

local function releaseSession(session: Session)
	while session.saving do
		task.wait()
	end
	for attempt = 1, DataConfig.maxAttempts do
		-- Trava perdida: ou outra sessão assumiu, ou uma tentativa anterior gravou e só a resposta falhou.
		if session.lost or write(session, true) then
			if session.lost then
				warn(`[DataService] {session.key} já não pertencia a esta sessão; nada foi sobrescrito`)
			end
			return
		end
		if attempt < DataConfig.maxAttempts then
			task.wait(retryDelay(attempt))
		end
	end
	warn(`[DataService] {session.key} NÃO foi salvo na saída`)
end

local function autosave(player: Player, session: Session)
	if session.saving or session.lost then
		return
	end
	write(session, false)
	if session.lost and sessions[player] == session then
		player:Kick("Seu progresso foi aberto em outro servidor. Entre de novo.")
	end
end

local function tryLoad(player: Player): boolean
	-- Um id por sessão: quem volta ao mesmo servidor também espera o salvamento anterior terminar.
	local lockId = `{game.JobId}/{HttpService:GenerateGUID(false)}`
	for attempt = 1, DataConfig.maxAttempts do
		if closing or player.Parent ~= Players then
			return false
		end
		local outcome, session = acquire(player, lockId)
		if session and not closing and session.data.pendingTrade then
			-- Saiu ou caiu durante uma troca: se ela não valeu até agora, não vale mais.
			local committed = decideTrade(session.data.pendingTrade.id, false)
			if committed == nil then
				session = nil -- tenta de novo; a trava já é desta sessão
			else
				Profile.finishTrade(session.data, session.unknownItems, committed)
			end
		end
		if session then
			if closing then
				releaseSession(session)
				return false
			end
			sessions[player] = session
			return true
		end
		if outcome == "refused" then
			return false
		end
		if attempt < DataConfig.maxAttempts then
			task.wait(retryDelay(attempt))
		end
	end
	return false
end

local function sendState(player: Player, session: Session)
	session.stateQueued = false
	if sessions[player] ~= session then
		return
	end
	session.stateSentAt = os.clock()
	local state = table.clone(session.data) :: any
	state.receipts = {} -- só interessam ao servidor
	state.pendingTrade = nil
	state.incomePerSecond = services.EconomyService.getIncome(player)
	state.moneyMultiplier = services.EconomyService.getMultiplier(player)
	state.velocidadePerSecond = services.SpeedService.getGainPerSecond(player)
	state.passes = services.StoreService.getPasses(player)
	state.extraSlots = services.StoreService.getExtraSlots(player)
	state.hasFriend = services.FriendService.hasFriend(player)
	state.boostEndsAt = services.BoostService.getEndsAt(player)
	state.deerEndsAt = services.DeerService.getEndsAt(player)
	state.party = services.BoostService.getParty()
	local packRegion = Formulas.nextRegionPack(session.data.regionPacks, session.data.regionReached)
	state.regionPack = if packRegion then services.RewardService.getRegionPack(player, packRegion) else nil
	state.playtimeStartedAt = services.PlaytimeService.getStartedAt(player)
	Remotes.event("StateChanged"):FireClient(player, state :: Types.PlayerState)
end

function DataService.init(given: Contracts.Services)
	services = given
	if RunService:IsStudio() then
		if game.GameId == 0 then
			switchToMemory("lugar não publicado")
		elseif ServerStorage:GetAttribute("TestData") then
			-- Entra como jogador novo, sem ler nem gravar o progresso real.
			switchToMemory("atributo TestData ligado em ServerStorage")
		end
	end
end

function DataService.start()
	task.spawn(function()
		while true do
			task.wait(DataConfig.autosaveSeconds)
			for player, session in sessions do
				task.spawn(autosave, player, session)
			end
		end
	end)
	-- Main salva quem já entrou; aqui só se espera quem ainda estava carregando.
	game:BindToClose(function()
		closing = true
		while loadingCount > 0 do
			task.wait()
		end
	end)
end

function DataService.playerReady(player: Player)
	DataService.markChanged(player)
end

function DataService.load(player: Player): boolean
	loadingCount += 1
	local loaded = tryLoad(player)
	loadingCount -= 1
	return loaded
end

function DataService.release(player: Player)
	local session = sessions[player]
	if session then
		-- A partir daqui ninguém mais altera estes dados.
		sessions[player] = nil
		releaseSession(session)
	end
end

function DataService.get(player: Player): Types.PlayerData?
	local session = sessions[player]
	return session and session.data
end

function DataService.save(player: Player): boolean
	local session = sessions[player]
	while session and session.saving do
		task.wait()
	end
	-- Quem saiu durante a espera já está sendo salvo por `release`.
	if not session or sessions[player] ~= session or session.lost then
		return false
	end
	return write(session, false) and not session.lost
end

DataService.decideTrade = decideTrade

function DataService.forgetTrade(id: string)
	if useMemory then
		memoryTrades[id] = nil
		return
	end
	-- Se falhar, sobra só um registro sem uso.
	pcall(function()
		DataStoreService:GetDataStore(DataConfig.tradeStoreName):RemoveAsync(id)
	end)
end

-- Daqui até sair, o save fica com o progresso deste momento.
function DataService.startTest(player: Player)
	local session = sessions[player]
	if session and not session.frozen then
		session.frozen = deepCopy(session.data)
		player:SetAttribute("TestMode", true) -- client/UI/Cheats
	end
end

function DataService.isTest(player: Player): boolean
	local session = sessions[player]
	return session ~= nil and session.frozen ~= nil
end

function DataService.isPersistent(): boolean
	return not useMemory
end

function DataService.markChanged(player: Player)
	local session = sessions[player]
	if not session or session.stateQueued then
		return
	end
	session.stateQueued = true
	local remaining = math.max(0, session.stateSentAt + STATE_INTERVAL - os.clock())
	task.delay(remaining, sendState, player, session)
end

return DataService
