--!strict
-- Ciclo da noite: fecha o corredor, manda quem está nele para a base e renova os ovos.
-- A cena de abertura de um evento fecha o corredor do mesmo jeito, mas não renova os ovos. A noite nunca cai durante
-- um evento que muda o mapa: ela espera ele acabar.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EventConfig = require(Shared.Config.EventConfig)
local NightConfig = require(Shared.Config.NightConfig)
local Remotes = require(Shared.Remotes)
local Contracts = require(script.Parent.Parent.Contracts)
local getLiving = require(script.Parent.getLiving)

local TICK_SECONDS = 0.25

local NightService = {}

local services: Contracts.Services
local night = false
local held = false -- cena de abertura de um evento
local changesAt = 0 -- Workspace:GetServerTimeNow()
local blockedUntil = 0 -- a noite não cai antes disto

-- Quem já está na praça fica onde está, para não interromper quem treina na esteira.
local function clearCorridor()
	for _, player in Players:GetPlayers() do
		local living = getLiving(player)
		if living and not services.WorldService.isInSafeZone(living.root.Position) then
			services.WorldService.sendToBase(player)
		end
	end
end

local function setNight(value: boolean)
	night = value
	changesAt = Workspace:GetServerTimeNow() + (if value then NightConfig.wallSeconds else NightConfig.intervalSeconds)
	services.WorldService.setWallClosed(value or held)
	if value then
		for _, player in Players:GetPlayers() do
			if services.EggService.isCarrying(player) then
				Remotes.event("Notify"):FireClient(player, "Night fell and you lost the egg.")
			end
		end
		-- Antes de mandar para a base: chegar à zona segura com o ovo na mão o entregaria.
		services.EggService.renewAll()
		services.GuardianService.resetAll()
	end
	Remotes.event("NightChanged"):FireAllClients(night, changesAt)
end

function NightService.init(allServices: Contracts.Services)
	services = allServices
end

function NightService.start()
	setNight(false)
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			if Workspace:GetServerTimeNow() >= changesAt then
				setNight(not night)
				if not night then
					Remotes.event("EggsRenewed"):FireAllClients(services.EggService.getModifiedEggs())
				end
			end
			if night or held then
				clearCorridor()
			end
		end
	end)
end

function NightService.playerReady(player: Player)
	Remotes.event("NightChanged"):FireClient(player, night, changesAt)
end

function NightService.isNight(): boolean
	return night
end

function NightService.holdCorridor(eventEndsAt: number)
	held = true
	blockedUntil = eventEndsAt + EventConfig.nightGapSeconds
	if not night and changesAt < blockedUntil then
		changesAt = blockedUntil
		Remotes.event("NightChanged"):FireAllClients(night, changesAt)
	end
	services.WorldService.setWallClosed(true)
	for _, player in Players:GetPlayers() do
		local state = services.EggService.getEggState(player)
		if state then
			services.EggService.returnEgg(player)
			if state == "carried" then
				Remotes.event("Notify"):FireClient(player, "The event started and you lost the egg.")
			end
		end
	end
	services.GuardianService.resetAll()
	-- Depois dos ovos: chegar à zona segura com um na mão o entregaria.
	for _, player in Players:GetPlayers() do
		if getLiving(player) then
			services.WorldService.sendToBase(player)
		end
	end
end

function NightService.releaseCorridor()
	held = false
	services.WorldService.setWallClosed(night)
end

-- Só para testes no Studio.
function NightService.changeIn(seconds: number)
	changesAt = math.max(Workspace:GetServerTimeNow() + seconds, if night then 0 else blockedUntil)
	Remotes.event("NightChanged"):FireAllClients(night, changesAt)
end

return NightService
