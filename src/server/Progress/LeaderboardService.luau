--!strict
-- Placares. No mapa e na tela: só este servidor. O do jogo inteiro é o OrderedDataStore gravado aqui e
-- cadastrado no Creator Hub.
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Format = require(Shared.Format)
local LeaderboardConfig = require(Shared.Config.LeaderboardConfig)
local Board = require(script.Parent.Board)
local Podium = require(script.Parent.Podium)

type State = {
	velocidade: number,
	savedVelocidade: number?, -- último valor no placar global
	saving: boolean,
}

local LeaderboardService = {}

local services: Contracts.Services
local states: { [Player]: State } = {}
local drawBoard: (entries: { Board.Entry }) -> ()
local drawPodium: (ranked: { Player }) -> ()

-- O placar da tela (client/UI/Leaderboard) lê estes atributos.
local function publish(player: Player, state: State)
	local data = services.DataService.get(player)
	if not data then
		return
	end
	state.velocidade = math.floor(services.SpeedService.getVelocidade(player))
	player:SetAttribute("Velocidade", state.velocidade)
	player:SetAttribute("Income", services.EconomyService.getIncome(player))
	player:SetAttribute("Rebirths", data.rebirths)
end

local function refresh()
	local ranked: { Player } = {}
	for player, state in states do
		publish(player, state)
		table.insert(ranked, player)
	end
	table.sort(ranked, function(a, b)
		local valueA, valueB = states[a].velocidade, states[b].velocidade
		return if valueA == valueB then a.UserId < b.UserId else valueA > valueB
	end)
	local entries: { Board.Entry } = {}
	for index, player in ranked do
		entries[index] = { userId = player.UserId, name = player.DisplayName, value = states[player].velocidade }
	end
	drawBoard(entries)
	drawPodium(ranked)
end

-- Uma falha só atrasa o placar: a próxima gravação tenta de novo.
local function saveGlobal(player: Player, state: State)
	if player.UserId <= 0 or services.DataService.isTest(player) then
		return -- jogador de mentira do teste local do Studio, ou no modo de teste
	end
	local velocidade = math.floor(services.SpeedService.getVelocidade(player))
	if state.saving or velocidade == state.savedVelocidade or not services.DataService.isPersistent() then
		return
	end
	state.saving = true
	local ok, message = pcall(function()
		DataStoreService:GetOrderedDataStore(LeaderboardConfig.globalStoreName)
			:SetAsync(tostring(player.UserId), velocidade)
	end)
	state.saving = false
	if ok then
		state.savedVelocidade = velocidade
	else
		warn(`[LeaderboardService] placar global de {player.UserId} não foi gravado: {message}`)
	end
end

function LeaderboardService.init(given: Contracts.Services)
	services = given
end

function LeaderboardService.start()
	drawBoard = Board.create(services.WorldService.getBoard(), "MAIORES VELOCISTAS", LeaderboardConfig.velocidadeIcon, Format.number)
	drawPodium = Podium.create(services.WorldService.getPodium())
	task.spawn(function()
		while true do
			task.wait(LeaderboardConfig.refreshSeconds)
			refresh()
		end
	end)
	task.spawn(function()
		while true do
			task.wait(LeaderboardConfig.globalSaveSeconds)
			for player, state in states do
				task.spawn(saveGlobal, player, state)
			end
		end
	end)
end

function LeaderboardService.playerReady(player: Player)
	local state: State = { velocidade = 0, saving = false }
	publish(player, state)
	states[player] = state
	task.spawn(saveGlobal, player, state)
end

function LeaderboardService.playerRemoving(player: Player)
	local state = states[player]
	states[player] = nil
	if state then
		-- Em paralelo, para não atrasar o salvamento do progresso.
		task.spawn(saveGlobal, player, state)
	end
end

return LeaderboardService
