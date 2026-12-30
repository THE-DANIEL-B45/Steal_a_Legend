--!strict
-- Baihu, a recompensa grátis do spawn (OfferSpotConfig). Único dono de baihu: as tarefas feitas e se já o recebeu.
local GroupService = game:GetService("GroupService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local OfferSpotConfig = require(Shared.Config.OfferSpotConfig)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)
local isNear = require(script.Parent.Parent.Base.isNear)

local LIKE_TOLERANCE = 1 -- segundos; o relógio do cliente começa um pouco depois
-- O Roblox guarda a primeira resposta de cada consulta neste servidor: por isso só pergunta depois que o jogador
-- diz que entrou, com uma pausa antes, e a segunda tentativa usa outra consulta.
local JOIN_WAITS = { 1, 3 }

local BaihuService = {}

local services: Contracts.Services
local likeAskedAt: { [Player]: number } = {}
local checking: { [Player]: boolean } = {}

local function fail(message: string): Types.Result
	return { ok = false, message = message }
end

local function isMember(player: Player): boolean
	for attempt, seconds in JOIN_WAITS do
		task.wait(seconds)
		local ok, member = pcall(function(): boolean
			if attempt == 1 then
				return player:IsInGroupAsync(OfferSpotConfig.communityId)
			end
			return (GroupService :: any):GetRolesInGroupAsync(player.UserId, OfferSpotConfig.communityId).IsMember
		end)
		if ok and member then
			return true
		end
	end
	return false
end

local function finishTask(player: Player, name: any): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return fail("Seu progresso ainda está carregando.")
	elseif type(name) ~= "string" or not table.find(OfferSpotConfig.tasks, name) then
		return { ok = false }
	elseif data.baihu.tasks[name] then
		return { ok = true }
	end
	if name == "like" then
		local askedAt = likeAskedAt[player]
		if not askedAt or os.clock() - askedAt < OfferSpotConfig.likeWaitSeconds - LIKE_TOLERANCE then
			likeAskedAt[player] = askedAt or os.clock()
			return fail("Você precisa dar like no jogo!")
		end
	elseif name == "community" then
		if checking[player] then
			return { ok = false }
		end
		checking[player] = true
		local member = isMember(player)
		checking[player] = nil
		if not member then
			return fail("Você não entrou na comunidade!")
		end
	end
	-- A consulta demora: o jogador pode ter saído.
	if services.DataService.get(player) ~= data then
		return { ok = false }
	end
	data.baihu.tasks[name] = true
	services.DataService.markChanged(player)
	return { ok = true }
end

local function claim(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return fail("Seu progresso ainda está carregando.")
	elseif data.baihu.claimed then
		return fail("Você já pegou essa recompensa.")
	elseif services.TutorialService.isActive(player) then
		return fail("Termine o tutorial para resgatar.")
	end
	for _, name in OfferSpotConfig.tasks do
		if not data.baihu.tasks[name] then
			return fail("Complete as 3 tarefas primeiro!")
		end
	end
	local spot = OfferSpotConfig.spots.baihu
	if not isNear(player, spot.position, OfferSpotConfig.radius + OfferSpotConfig.claimTolerance) then
		return fail("Chegue mais perto do Baihu.")
	end
	-- Sem yield entre as duas linhas: o save nunca guarda só uma delas.
	data.baihu.claimed = true
	services.TempleService.addExclusive(player, spot.creatureId)
	return { ok = true }
end

function BaihuService.init(given: Contracts.Services)
	services = given
end

function BaihuService.start()
	bindRemote("FinishBaihuTask", finishTask)
	bindRemote("ClaimBaihu", claim)
end

function BaihuService.playerRemoving(player: Player)
	likeAskedAt[player] = nil
	checking[player] = nil
end

function BaihuService.resetForTest(player: Player)
	local data = services.DataService.get(player)
	if data then
		services.TempleService.takeCreature(player, OfferSpotConfig.spots.baihu.creatureId)
		data.baihu = { tasks = {}, claimed = false }
		likeAskedAt[player] = nil
		services.DataService.markChanged(player)
	end
end

return BaihuService
