--!strict
-- Ciclo da noite: fecha o corredor, manda quem está nele para a base e renova os ovos.
-- A cena de abertura de um evento que muda o mapa vale como uma noite: fecha o corredor, renova os ovos e recomeça a
-- contagem. A noite nunca cai durante um desses eventos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EventConfig = require(Shared.Config.EventConfig)
local NightConfig = require(Shared.Config.NightConfig)
local Remotes = require(Shared.Remotes)
local Contracts = require(script.Parent.Parent.Contracts)
local isStandingOn = require(script.Parent.Parent.Base.isStandingOn)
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

-- Antes de mandar para a base: chegar à zona segura com o ovo na mão o entregaria.
local function renewEggs(message: string)
	for _, player in Players:GetPlayers() do
		if services.EggService.isCarrying(player) then
			Remotes.event("Notify"):FireClient(player, message)
		end
	end
	services.EggService.renewAll()
	services.GuardianService.resetAll()
end

local function setNight(value: boolean)
	night = value
	changesAt = Workspace:GetServerTimeNow() + (if value then NightConfig.wallSeconds else NightConfig.intervalSeconds)
	services.WorldService.setWallClosed(value or held)
	if value then
		renewEggs("Night fell and you lost the egg.")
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

function NightService.holdCorridor(reopensAt: number, eventEndsAt: number)
	held = true
	blockedUntil = eventEndsAt + EventConfig.nightGapSeconds
	-- Como depois de uma noite: a próxima conta a partir da reabertura do corredor.
	changesAt = math.max(reopensAt + NightConfig.intervalSeconds, blockedUntil)
	Remotes.event("NightChanged"):FireAllClients(night, changesAt)
	services.WorldService.setWallClosed(true)
	renewEggs("The event started and you lost the egg.")
	for _, player in Players:GetPlayers() do
		-- Quem treina na esteira continua nela: pode estar longe do teclado.
		if getLiving(player) and not isStandingOn(player, services.WorldService.getTreadmill(player)) then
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
