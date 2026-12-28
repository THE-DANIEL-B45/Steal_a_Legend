--!strict
-- Códigos do playtest (PlaytestConfig). O primeiro código põe o jogador no modo de teste: o save fica como
-- estava antes dele, e nada do que acontece depois é salvo, até ele sair (DataService.startTest).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CheatCode = require(Shared.CheatCode)
local Contracts = require(script.Parent.Parent.Contracts)
local Format = require(Shared.Format)
local PlaytestConfig = require(Shared.Config.PlaytestConfig)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)

local CheatService = {}

local services: Contracts.Services

local function fail(message: string): Types.Result
	return { ok = false, message = message }
end

local function findPlayer(name: string): Player?
	local wanted = string.lower(name)
	for _, player in Players:GetPlayers() do
		if string.lower(player.Name) == wanted or string.lower(player.DisplayName) == wanted then
			return player
		end
	end
	return nil
end

local function findEgg(player: Player, slot: number): Types.Egg?
	local data = services.DataService.get(player)
	for _, item in if data then data.items else {} do
		if item.kind == "egg" and item.slot == slot then
			return item
		end
	end
	return nil
end

local function useCheat(player: Player, text: any): Types.Result
	if not PlaytestConfig.cheats or type(text) ~= "string" or #text > PlaytestConfig.maxCodeLength then
		return fail("Código inválido.")
	elseif not services.DataService.get(player) then
		return fail("Espere o jogo carregar.")
	elseif services.TutorialService.isActive(player) then
		return fail("Termine o tutorial para usar códigos.")
	elseif services.TradeService.isSettling(player) then
		return fail("Espere a troca terminar.")
	end
	local code = CheatCode.parse(text)
	if not code then
		return fail("Código inválido. Exemplo: dinheiro 1000")
	end

	-- Tudo é conferido antes: um código recusado não põe ninguém no modo de teste.
	local owner = player
	local egg: Types.Egg?
	if code.kind == "hatch" then
		if code.playerName then
			local found = findPlayer(code.playerName)
			if not found then
				return fail(`{code.playerName} não está neste servidor.`)
			end
			owner = found
		end
		-- O progresso de quem não usou código continua sendo salvo, então ninguém mexe nele.
		if owner ~= player and not services.DataService.isTest(owner) then
			return fail(`{owner.DisplayName} precisa estar no modo de teste também.`)
		end
		egg = findEgg(owner, code.value)
		if not egg then
			return fail(`Não há ovo no slot {code.value}.`)
		end
	elseif code.value > PlaytestConfig.maxAmount then
		return fail(`O máximo por código é {Format.number(PlaytestConfig.maxAmount)}.`)
	end

	services.DataService.startTest(player)
	local done
	if egg then
		egg.hatchAt = os.time()
		services.TempleService.hatchReady(owner, code.value)
		done = `Ovo do slot {code.value} rachado!`
	elseif code.kind == "money" then
		services.EconomyService.addMoney(player, code.value)
		done = `+${Format.number(code.value)}`
	elseif code.kind == "velocidade" then
		services.SpeedService.addVelocidade(player, code.value)
		done = `+{Format.number(code.value)} de Velocidade`
	else
		services.DiamondService.add(player, code.value)
		done = `+{Format.number(code.value)} diamantes`
	end
	Remotes.event("Notify"):FireClient(player, done)
	return { ok = true }
end

function CheatService.init(given: Contracts.Services)
	services = given
end

function CheatService.start()
	bindRemote("UseCheat", useCheat)
end

return CheatService
