--!strict
-- Único dono de playtime: conta o tempo jogado no dia e entrega os prêmios de PlaytimeConfig.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(Shared.Formulas)
local PlaytimeConfig = require(Shared.Config.PlaytimeConfig)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)

local TICK_SECONDS = 1

local PlaytimeService = {}

local services: Contracts.Services
local countedAt: { [Player]: number } = {} -- até quando o tempo já foi somado

local function step(player: Player)
	local now = Workspace:GetServerTimeNow()
	local elapsed = math.max(0, now - countedAt[player])
	countedAt[player] = now
	local data = services.DataService.get(player)
	if not data then
		return
	end
	local today = Formulas.dayNumber(now)
	if data.playtime.day ~= today then
		data.playtime = { day = today, seconds = 0, claimed = {} }
		services.DataService.markChanged(player)
	else
		data.playtime.seconds += elapsed
	end
end

local function claim(player: Player, minutes: any): Types.Result
	local data = services.DataService.get(player)
	if not data or not countedAt[player] then
		return { ok = false, message = "Your progress is still loading." }
	end
	step(player)
	for _, prize in PlaytimeConfig.prizes do
		if prize.minutes == minutes then
			if not Formulas.canClaimPlaytime(data.playtime, prize.minutes, data.playtime.seconds) then
				break
			end
			return services.RewardService.claimPrize(player, prize, "playtime", tostring(prize.minutes), function()
				data.playtime.claimed[tostring(prize.minutes)] = true
			end)
		end
	end
	return { ok = false, message = "That prize isn't available." }
end

function PlaytimeService.init(given: Contracts.Services)
	services = given
end

function PlaytimeService.start()
	bindRemote("ClaimPlaytime", claim)
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			for player in countedAt do
				step(player)
			end
		end
	end)
end

function PlaytimeService.playerReady(player: Player)
	countedAt[player] = Workspace:GetServerTimeNow()
	step(player)
	services.DataService.markChanged(player)
end

function PlaytimeService.playerRemoving(player: Player)
	step(player)
	countedAt[player] = nil
end

-- Como se todo o tempo de hoje fosse seguido, para o cliente contar sozinho.
function PlaytimeService.getStartedAt(player: Player): number?
	local data = services.DataService.get(player)
	local from = countedAt[player]
	return if data and from then from - data.playtime.seconds else nil
end

return PlaytimeService
