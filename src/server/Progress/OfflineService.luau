--!strict
-- Único dono de offlineMoney: o que as criaturas geraram com o jogador fora, até ele resgatar.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)

local OfflineService = {}

local services: Contracts.Services

local function claim(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data or data.offlineMoney <= 0 then
		return { ok = false }
	end
	-- O dinheiro pularia o passo de coletar.
	if services.TutorialService.isActive(player) then
		return { ok = false, message = "Termine o tutorial para resgatar." }
	end
	local amount = data.offlineMoney
	data.offlineMoney = 0
	services.EconomyService.addMoney(player, amount)
	Remotes.event("Notify"):FireClient(player, `Você recebeu: ${Format.number(amount)}`)
	return { ok = true }
end

function OfflineService.init(given: Contracts.Services)
	services = given
end

function OfflineService.start()
	bindRemote("ClaimOffline", claim)
end

-- Uma vez por visita: lastSeenAt continua sendo o da visita anterior até o próximo carregamento.
function OfflineService.playerReady(player: Player)
	local data = services.DataService.get(player)
	if data and data.lastSeenAt then
		-- Soma ao que ficou sem resgatar.
		data.offlineMoney +=
			Formulas.offlineMoney(services.EconomyService.getIncome(player), os.time() - data.lastSeenAt)
		services.DataService.markChanged(player)
	end
end

return OfflineService
