--!strict
-- Ciclo da noite: fecha o corredor, manda quem está nele para a base e renova os ovos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local NightConfig = require(Shared.Config.NightConfig)
local Remotes = require(Shared.Remotes)
local Contracts = require(script.Parent.Parent.Contracts)
local getLiving = require(script.Parent.getLiving)

local TICK_SECONDS = 0.25

local NightService = {}

local services: Contracts.Services
local night = false
local changesAt = 0 -- Workspace:GetServerTimeNow()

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
	services.WorldService.setWallClosed(value)
	if value then
		for _, player in Players:GetPlayers() do
			if services.EggService.isCarrying(player) then
				Remotes.event("Notify"):FireClient(player, "A noite caiu e você perdeu o ovo.")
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
			if night then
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

-- Só para testes no Studio.
function NightService.changeIn(seconds: number)
	changesAt = Workspace:GetServerTimeNow() + seconds
	Remotes.event("NightChanged"):FireAllClients(night, changesAt)
end

return NightService
