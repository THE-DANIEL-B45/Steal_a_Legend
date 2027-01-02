--!strict
-- O que o jogador encontra ao voltar. Único dono de offlineMoney, o que as criaturas geraram com ele fora,
-- e de replaced, as criaturas trocadas porque mudaram no jogo (Profile), até ele ver.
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
local waiting: { [Player]: boolean } = {} -- ganho desta visita ainda não calculado
local joinedAt: { [Player]: number } = {} -- os.time()

local function claim(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data or data.offlineMoney <= 0 then
		return { ok = false }
	end
	-- O dinheiro pularia o passo de coletar.
	if services.TutorialService.isActive(player) then
		return { ok = false, message = "Finish the tutorial to claim." }
	end
	local amount = data.offlineMoney
	data.offlineMoney = 0
	services.EconomyService.addMoney(player, amount, "offline")
	Remotes.event("Notify"):FireClient(player, `You received: ${Format.number(amount)}`, "money")
	return { ok = true }
end

local function claimReplaced(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data or #data.replaced == 0 then
		return { ok = false }
	end
	data.replaced = {}
	services.DataService.markChanged(player)
	return { ok = true }
end

function OfflineService.init(given: Contracts.Services)
	services = given
end

function OfflineService.start()
	bindRemote("ClaimOffline", claim)
	bindRemote("ClaimReplaced", claimReplaced)
end

-- Uma vez por visita: lastSeenAt continua sendo o da visita anterior até o próximo carregamento.
local function count(player: Player)
	if not waiting[player] then
		return
	end
	waiting[player] = nil
	local data = services.DataService.get(player)
	if data and data.lastSeenAt then
		local away = joinedAt[player] - data.lastSeenAt
		local isVip = services.StoreService.ownsPass(player, "vip")
		-- Soma ao que ficou sem resgatar.
		data.offlineMoney += Formulas.offlineMoney(services.EconomyService.getIncome(player), away, isVip)
	end
	-- client/UI/OfflinePopup espera por isto para saber se há o que resgatar.
	player:SetAttribute("OfflineCounted", true)
	services.DataService.markChanged(player)
end

-- Os passes mudam a conta, e o Roblox demora um instante para dizer quais o jogador tem.
function OfflineService.playerReady(player: Player)
	waiting[player] = true
	joinedAt[player] = os.time()
	task.spawn(function()
		services.StoreService.waitForPasses(player)
		count(player)
	end)
end

-- Quem sai antes da resposta não perde o ganho.
function OfflineService.playerRemoving(player: Player)
	count(player)
	joinedAt[player] = nil
end

return OfflineService
