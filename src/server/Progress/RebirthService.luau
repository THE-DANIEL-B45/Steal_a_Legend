--!strict
-- Único dono de rebirths. Reinicia dinheiro, Velocidade e esteira, nunca o templo, em troca de multiplicadores permanentes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local CombatConfig = require(Shared.Config.CombatConfig)
local Formulas = require(Shared.Formulas)
local RebirthConfig = require(Shared.Config.RebirthConfig)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)

local RebirthService = {}

local services: Contracts.Services

local function fail(message: string): Types.Result
	return { ok = false, message = message }
end

local function rebirth(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return fail("Seu progresso ainda está carregando.")
	elseif services.TutorialService.isActive(player) then
		return fail("Termine o tutorial para fazer rebirth.")
	elseif services.BossService.isFighting(player) then
		return fail("Termine a luta para fazer rebirth.")
	elseif services.EggService.getEggState(player) then
		return fail("Leve o ovo roubado à base antes de fazer rebirth.")
	end
	local nextRebirth = RebirthConfig.rebirths[data.rebirths + 1]
	if not nextRebirth then
		return fail("Você já fez todos os rebirths.")
	elseif data.money < nextRebirth.price then
		return { ok = false, missing = { kind = "money", amount = nextRebirth.price - data.money } }
	end
	-- Tudo sem yield: o save nunca pega um rebirth pela metade.
	data.rebirths += 1
	data.offlineMoney = 0
	services.EconomyService.reset(player)
	services.SpeedService.reset(player)
	services.DataService.markChanged(player)
	services.CombatService.giveBat(player)
	services.WorldService.sendToBase(player)
	local bat = CombatConfig.bats[data.rebirths + 1]
	Remotes.event("Notify"):FireClient(
		player,
		`Rebirth {data.rebirths}! {nextRebirth.money}x dinheiro, {nextRebirth.treadmill}x esteira e {bat.name}`,
		"rebirth"
	)
	return { ok = true }
end

function RebirthService.init(given: Contracts.Services)
	services = given
end

function RebirthService.start()
	bindRemote("Rebirth", rebirth)
end

function RebirthService.getMultipliers(player: Player): (number, number)
	local data = services.DataService.get(player)
	return Formulas.rebirthMultipliers(if data then data.rebirths else 0)
end

return RebirthService
