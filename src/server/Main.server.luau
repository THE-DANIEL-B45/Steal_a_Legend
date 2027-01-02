--!strict
-- Único script do servidor: carrega os serviços e controla entrada e saída de jogadores.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)

local DevTools = require(script.Parent.DevTools)

-- Ordem de inicialização: { pasta, módulo }.
local SERVICES = {
	{ "World", "WorldService" },
	{ "World", "ModelService" },
	{ "Data", "DataService" },
	{ "Progress", "StatsService" }, -- logo depois dos dados: na saída, é o último a fechar as contas
	{ "Base", "EconomyService" },
	{ "Chase", "CombatService" }, -- antes do templo: o bastão ocupa a tecla 1 da mochila
	{ "Base", "TempleService" },
	{ "Base", "SpeedService" },
	{ "Chase", "EggService" },
	{ "Chase", "GuardianService" },
	{ "Chase", "NightService" },
	{ "Chase", "CrateService" },
	{ "Boss", "BossService" },
	{ "Event", "EventService" },
	{ "Progress", "RewardService" },
	{ "Progress", "TutorialService" },
	{ "Progress", "TradeService" },
	{ "Progress", "IndexService" },
	{ "Progress", "BoostService" },
	{ "Progress", "RebirthService" },
	{ "Progress", "StoreService" },
	{ "Progress", "DeerService" },
	{ "Progress", "GiftService" },
	{ "Progress", "BaihuService" },
	{ "Progress", "FriendService" },
	{ "Progress", "DiamondService" },
	{ "Progress", "AmuletService" },
	{ "Progress", "TrailService" },
	{ "Progress", "PlaytimeService" },
	{ "Progress", "DailyService" },
	{ "Progress", "OfflineService" },
	{ "Progress", "SettingsService" },
	{ "Progress", "LeaderboardService" },
}

Remotes.create()

local services: { [string]: any } = {}
local loaded: { any } = {}
for _, entry in SERVICES do
	local folder = script.Parent:FindFirstChild(entry[1])
	local module = folder and folder:FindFirstChild(entry[2])
	if module then
		local service = (require :: any)(module)
		services[entry[2]] = service
		table.insert(loaded, service)
	else
		print(`[Servidor] {entry[2]} ainda não existe`)
	end
end

for _, service in loaded do
	if service.init then
		service.init(services)
	end
end
for _, service in loaded do
	if service.start then
		service.start()
	end
end

DevTools.create(services)

local ready: { [Player]: boolean } = {}
local releasing: { [Player]: boolean } = {}

local function onPlayerAdded(player: Player)
	local data = services.DataService
	if data and not data.load(player) then
		player:Kick("Couldn't load your progress. Please rejoin in a moment.")
		return
	end
	if player.Parent ~= Players then
		-- Saiu durante o carregamento.
		if data then
			data.release(player)
		end
		return
	end
	ready[player] = true
	for _, service in loaded do
		if service.playerReady then
			service.playerReady(player)
		end
	end
end

local function onPlayerRemoving(player: Player)
	if not ready[player] then
		return
	end
	ready[player] = nil
	releasing[player] = true
	for index = #loaded, 1, -1 do
		local callback = loaded[index].playerRemoving
		if callback then
			-- Um erro aqui não pode impedir o salvamento.
			local ok, message = pcall(callback, player)
			if not ok then
				warn(`[Servidor] erro na saída de {player.Name}: {message}`)
			end
		end
	end
	if services.DataService then
		services.DataService.release(player)
	end
	releasing[player] = nil
end

Players.PlayerRemoving:Connect(onPlayerRemoving)
Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

-- Ao fechar o servidor, salva todos em paralelo e espera terminar.
game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerRemoving, player)
	end
	while next(ready) or next(releasing) do
		task.wait()
	end
end)

print(`[Servidor] iniciado com {#loaded} de {#SERVICES} serviços`)
