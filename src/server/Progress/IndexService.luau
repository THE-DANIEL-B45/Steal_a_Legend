--!strict
-- Único dono de indexClaimed. Quem marca a descoberta é o TempleService, ao chocar.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local RewardConfig = require(ReplicatedStorage.Shared.Config.RewardConfig)
local Types = require(ReplicatedStorage.Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)

local IndexService = {}

local services: Contracts.Services

local function claim(player: Player, creatureId: any): Types.Result
	local data = services.DataService.get(player)
	if not data or type(creatureId) ~= "string" then
		return { ok = false }
	end
	-- O dinheiro do prêmio pularia o passo de coletar.
	if services.TutorialService.isActive(player) then
		return { ok = false, message = "Termine o tutorial para resgatar." }
	end
	if not Formulas.canClaimDiscovery(data, creatureId) then
		return { ok = false, message = "Esse prêmio não está disponível." }
	end
	data.indexClaimed[creatureId] = true
	local amount = services.RewardService.giveMoney(player, RewardConfig.discoverySeconds)
	Remotes.event("Notify"):FireClient(player, `Prêmio do Índice: +${Format.number(amount)}`)
	return { ok = true }
end

function IndexService.init(given: Contracts.Services)
	services = given
end

function IndexService.start()
	bindRemote("ClaimDiscovery", claim)
end

return IndexService
