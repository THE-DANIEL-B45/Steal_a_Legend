--!strict
-- Placares. No mapa e na lista de jogadores: só este servidor. Nas abas Amigos e Global do Roblox:
-- o jogo inteiro, lido por ele do OrderedDataStore gravado aqui e cadastrado no Creator Hub.
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Format = require(Shared.Format)
local LeaderboardConfig = require(Shared.Config.LeaderboardConfig)
local Board = require(script.Parent.Board)

type State = {
	stat: IntValue, -- lista de jogadores do Roblox
	savedVelocidade: number?, -- último valor no placar global
	saving: boolean,
}

local LeaderboardService = {}

local services: Contracts.Services
local states: { [Player]: State } = {}
local drawIncome: (entries: { Board.Entry }) -> ()
local drawVelocidade: (entries: { Board.Entry }) -> ()

local function rank(getValue: (player: Player) -> number): { Board.Entry }
	local entries: { Board.Entry } = {}
	for player in states do
		table.insert(entries, { name = player.DisplayName, value = getValue(player) })
	end
	table.sort(entries, function(a, b)
		return if a.value == b.value then a.name < b.name else a.value > b.value
	end)
	return entries
end

local function refresh()
	drawIncome(rank(services.EconomyService.getIncome))
	drawVelocidade(rank(services.SpeedService.getVelocidade))
	for player, state in states do
		state.stat.Value = math.floor(services.SpeedService.getVelocidade(player))
	end
end

-- Uma falha só atrasa o placar: a próxima gravação tenta de novo.
local function saveGlobal(player: Player, state: State)
	if player.UserId <= 0 then
		return -- jogador de mentira do teste local do Studio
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
	drawIncome = Board.create(services.WorldService.getBoard("Income"), "MAIORES RENDAS", function(value)
		return `${Format.number(value)}/s`
	end)
	drawVelocidade = Board.create(services.WorldService.getBoard("Velocidade"), "MAIORES VELOCIDADES", Format.number)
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
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats" -- nome exigido pelo Roblox
	local stat = Instance.new("IntValue")
	stat.Name = "Velocidade"
	stat.Value = math.floor(services.SpeedService.getVelocidade(player))
	stat.Parent = leaderstats
	leaderstats.Parent = player

	local state: State = { stat = stat, saving = false }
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
