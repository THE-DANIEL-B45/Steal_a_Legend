--!strict
-- Único dono de boostSeconds: o bônus temporário de dinheiro e Velocidade.
-- O tempo só corre com o jogador no jogo; quem sai continua de onde parou.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Contracts = require(script.Parent.Parent.Contracts)
local RewardConfig = require(ReplicatedStorage.Shared.Config.RewardConfig)

local TICK_SECONDS = 1

local BoostService = {}

local services: Contracts.Services
local countedAt: { [Player]: number } = {} -- até quando boostSeconds já foi descontado

local function step(player: Player)
	local now = Workspace:GetServerTimeNow()
	local elapsed = math.max(0, now - countedAt[player])
	countedAt[player] = now
	local data = services.DataService.get(player)
	if data and data.boostSeconds > 0 then
		data.boostSeconds = math.max(0, data.boostSeconds - elapsed)
		if data.boostSeconds == 0 then
			services.DataService.markChanged(player)
		end
	end
end

function BoostService.init(given: Contracts.Services)
	services = given
end

function BoostService.start()
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			for player in countedAt do
				step(player)
			end
		end
	end)
end

function BoostService.playerReady(player: Player)
	countedAt[player] = Workspace:GetServerTimeNow()
	services.DataService.markChanged(player)
end

function BoostService.playerRemoving(player: Player)
	step(player)
	countedAt[player] = nil
end

-- Soma ao tempo que ainda houver.
function BoostService.add(player: Player, seconds: number)
	local data = services.DataService.get(player)
	if data and countedAt[player] then
		step(player)
		data.boostSeconds += seconds
		services.DataService.markChanged(player)
	end
end

function BoostService.getEndsAt(player: Player): number?
	local data = services.DataService.get(player)
	local from = countedAt[player]
	return if data and from and data.boostSeconds > 0 then from + data.boostSeconds else nil
end

function BoostService.getMultiplier(player: Player): number
	local endsAt = BoostService.getEndsAt(player)
	return if endsAt and endsAt > Workspace:GetServerTimeNow() then RewardConfig.boostMultiplier else 1
end

return BoostService
