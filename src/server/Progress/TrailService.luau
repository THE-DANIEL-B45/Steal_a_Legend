--!strict
-- Único dono de trails e equippedTrail: rastros comprados com diamantes na loja do spawn.
-- O atributo `Trail` do jogador diz a todos os clientes qual desenhar (client/World/TrailView).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local EconomyConfig = require(Shared.Config.EconomyConfig)
local TrailConfig = require(Shared.Config.TrailConfig)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)
local isNear = require(script.Parent.Parent.Base.isNear)

local TrailService = {}

local services: Contracts.Services
local byId: { [string]: TrailConfig.Trail } = {}
for _, trail in TrailConfig.trails do
	byId[trail.id] = trail
end

local function fail(message: string): Types.Result
	return { ok = false, message = message }
end

local function setEquipped(player: Player, data: Types.PlayerData, id: string?)
	data.equippedTrail = id
	player:SetAttribute("Trail", id)
	services.DataService.markChanged(player)
end

-- Dados do jogador e o rastro pedido, se ele puder usar a loja agora; senão, o motivo.
local function check(player: Player, id: any): (Types.PlayerData?, TrailConfig.Trail?, Types.Result)
	local data = services.DataService.get(player)
	local trail = if type(id) == "string" then byId[id] else nil
	if not data then
		return nil, nil, fail("Seu progresso ainda está carregando.")
	elseif not trail then
		return nil, nil, fail("Pedido inválido.")
	elseif services.TutorialService.isActive(player) then
		return nil, nil, fail("Termine o tutorial para usar rastros.")
	end
	local counter = services.WorldService.getShopCounter().Position
	if not isNear(player, counter, EconomyConfig.shopDistance + EconomyConfig.shopTolerance) then
		return nil, nil, fail("Chegue mais perto da loja.")
	end
	return data, trail, { ok = true }
end

-- Já entra equipado.
local function buy(player: Player, id: any): Types.Result
	local data, trail, result = check(player, id)
	if not data or not trail then
		return result
	end
	if data.trails[trail.id] then
		return fail("Você já tem esse rastro.")
	end
	if not services.DiamondService.trySpend(player, trail.price) then
		return { ok = false, missing = { kind = "diamonds", amount = trail.price - data.diamonds } }
	end
	data.trails[trail.id] = true
	setEquipped(player, data, trail.id)
	return result
end

-- Um por vez. Pedir o que já está equipado o tira.
local function equip(player: Player, id: any): Types.Result
	local data, trail, result = check(player, id)
	if not data or not trail then
		return result
	end
	if not data.trails[trail.id] then
		return fail("Você ainda não tem esse rastro.")
	end
	setEquipped(player, data, if data.equippedTrail == trail.id then nil else trail.id)
	return result
end

function TrailService.init(given: Contracts.Services)
	services = given
end

function TrailService.start()
	bindRemote("BuyTrail", buy)
	bindRemote("EquipTrail", equip)
end

function TrailService.playerReady(player: Player)
	local data = services.DataService.get(player)
	if data then
		player:SetAttribute("Trail", data.equippedTrail)
	end
end

return TrailService
