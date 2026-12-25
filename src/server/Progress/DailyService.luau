--!strict
-- Único dono de daily: um prêmio de DailyConfig por dia. Quem falta continua de onde parou.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local DailyConfig = require(Shared.Config.DailyConfig)
local Formulas = require(Shared.Formulas)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)

local DailyService = {}

local services: Contracts.Services

local function claim(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return { ok = false, message = "Seu progresso ainda está carregando." }
	end
	local today = Formulas.dayNumber(Workspace:GetServerTimeNow())
	if not Formulas.canClaimDaily(data.daily, today) then
		return { ok = false, message = "Você já pegou o prêmio de hoje." }
	end
	local step = data.daily.nextStep
	return services.RewardService.claimPrize(player, DailyConfig.prizes[step], function()
		data.daily = { nextStep = step % #DailyConfig.prizes + 1, claimedOn = today }
	end)
end

function DailyService.init(given: Contracts.Services)
	services = given
end

function DailyService.start()
	bindRemote("ClaimDaily", claim)
end

return DailyService
