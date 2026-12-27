--!strict
-- Raios da Fúria dos Deuses: caem em pontos sorteados do corredor inteiro, cada um com aviso no chão.
-- O cliente desenha; o servidor decide o acerto.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EventConfig = require(Shared.Config.EventConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local Contracts = require(script.Parent.Parent.Contracts)
local Remotes = require(Shared.Remotes)
local getLiving = require(script.Parent.Parent.Chase.getLiving)
local getViewDelay = require(script.Parent.Parent.Chase.getViewDelay)

local config = EventConfig.fury
local MAX_VIEW_DELAY = 0.5 -- depois disto, todos já foram conferidos
local ATTEMPTS = 20 -- para achar um lugar livre

type Strike = { landsAt: number, spots: { Vector3 }, checked: { [Player]: boolean } }

local Lightning = {}

-- Longe dos círculos que ainda estão no chão: nunca fecham a passagem.
local function isFree(spot: Vector3, strikes: { Strike }): boolean
	for _, strike in strikes do
		for _, other in strike.spots do
			if (spot - other).Magnitude < config.width + config.gap then
				return false
			end
		end
	end
	return true
end

local function launch(services: Contracts.Services, strikes: { Strike })
	local strike: Strike = {
		landsAt = Workspace:GetServerTimeNow() + config.markSeconds,
		spots = {},
		checked = {},
	}
	table.insert(strikes, strike)
	for regionId in RegionConfig do
		for _ = 1, config.perRegion do
			for _ = 1, ATTEMPTS do
				local spot = services.WorldService.getRandomPoint(regionId, config.width / 2)
				if isFree(spot, strikes) then
					table.insert(strike.spots, spot)
					break
				end
			end
		end
	end
	Remotes.event("LightningFalling"):FireAllClients(strike.landsAt, strike.spots)
end

local function checkPlayer(services: Contracts.Services, strike: Strike, player: Player)
	local living = getLiving(player)
	if
		not living
		or services.WorldService.isInSafeZone(living.root.Position)
		or services.TutorialService.isActive(player)
		or services.CombatService.isDown(player)
		or services.CombatService.isProtected(player)
	then
		return
	end
	for _, spot in strike.spots do
		local offset = (living.root.Position - spot) * Vector3.new(1, 0, 1)
		if offset.Magnitude <= config.width / 2 + config.hitMargin then
			services.GuardianService.strike(player, offset)
			return
		end
	end
end

-- Só volta quando o último raio caiu.
function Lightning.run(services: Contracts.Services, endsAt: number)
	local strikes: { Strike } = {}
	local nextAt = Workspace:GetServerTimeNow()
	while Workspace:GetServerTimeNow() < endsAt or #strikes > 0 do
		local now = Workspace:GetServerTimeNow()
		if now >= nextAt and now + config.markSeconds <= endsAt then
			nextAt = now + config.intervalSeconds
			launch(services, strikes)
		end
		for index = #strikes, 1, -1 do
			local strike = strikes[index]
			for _, player in Players:GetPlayers() do
				if not strike.checked[player] and now >= strike.landsAt + getViewDelay(player) then
					strike.checked[player] = true
					checkPlayer(services, strike, player)
				end
			end
			if now >= strike.landsAt + MAX_VIEW_DELAY then
				table.remove(strikes, index)
			end
		end
		RunService.Heartbeat:Wait()
	end
end

return Lightning
