--!strict
-- Único dono de amulets e equippedAmulets. Comprados com diamantes e equipados na loja do spawn.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local AmuletConfig = require(Shared.Config.AmuletConfig)
local Contracts = require(script.Parent.Parent.Contracts)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)

local AmuletService = {}

local services: Contracts.Services
local byId: { [string]: AmuletConfig.Amulet } = {}
for _, amulet in AmuletConfig.amulets do
	byId[amulet.id] = amulet
end

local function fail(message: string): Types.Result
	return { ok = false, message = message }
end

-- Dados do jogador e o amuleto pedido, se ele puder usar a loja agora; senão, o motivo.
local function check(player: Player, id: any): (Types.PlayerData?, AmuletConfig.Amulet?, Types.Result)
	local data = services.DataService.get(player)
	local amulet = if type(id) == "string" then byId[id] else nil
	if not data then
		return nil, nil, fail("Seu progresso ainda está carregando.")
	elseif not amulet then
		return nil, nil, fail("Pedido inválido.")
	elseif services.TutorialService.isActive(player) then
		return nil, nil, fail("Termine o tutorial para usar amuletos.")
	end
	if not services.WorldService.isAtShop(player, "Amulet") then
		return nil, nil, fail("Chegue mais perto da loja de amuletos.")
	end
	return data, amulet, { ok = true }
end

local function buy(player: Player, id: any): Types.Result
	local data, amulet, result = check(player, id)
	if not data or not amulet then
		return result
	end
	if data.amulets[amulet.id] then
		return fail("Você já tem esse amuleto.")
	end
	if not services.DiamondService.trySpend(player, amulet.price) then
		return { ok = false, missing = { kind = "diamonds", amount = amulet.price - data.diamonds } }
	end
	data.amulets[amulet.id] = true
	-- Já entra equipado se for melhor que o atual.
	local current = byId[data.equippedAmulets[amulet.kind] or ""]
	if not current or amulet.multiplier > current.multiplier then
		data.equippedAmulets[amulet.kind] = amulet.id
		if amulet.kind == "hatch" then
			-- Só na compra, que acontece uma vez: ao equipar, daria para repetir o corte tirando e pondo o anel.
			services.TempleService.shortenEggs(player, (if current then current.multiplier else 1) / amulet.multiplier, amulet.multiplier)
		end
	end
	services.DataService.markChanged(player)
	return result
end

-- Um de cada tipo por vez. Pedir o que já está equipado o tira.
local function equip(player: Player, id: any): Types.Result
	local data, amulet, result = check(player, id)
	if not data or not amulet then
		return result
	end
	if not data.amulets[amulet.id] then
		return fail("Você ainda não tem esse amuleto.")
	end
	local equipped = data.equippedAmulets[amulet.kind] == amulet.id
	data.equippedAmulets[amulet.kind] = if equipped then nil else amulet.id
	services.DataService.markChanged(player)
	return result
end

function AmuletService.init(given: Contracts.Services)
	services = given
end

function AmuletService.start()
	bindRemote("BuyAmulet", buy)
	bindRemote("EquipAmulet", equip)
end

function AmuletService.getMultiplier(player: Player, kind: AmuletConfig.Kind): number
	local data = services.DataService.get(player)
	local amulet = data and byId[data.equippedAmulets[kind] or ""]
	return if amulet then amulet.multiplier else 1
end

return AmuletService
