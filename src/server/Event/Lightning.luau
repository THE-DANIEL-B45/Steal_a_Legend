--!strict
-- Raios da Fúria dos Deuses: caem um a um, em pontos e momentos sorteados do corredor inteiro, cada um
-- com aviso no chão. O cliente desenha; o servidor decide o acerto.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EventConfig = require(Shared.Config.EventConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local Contracts = require(script.Parent.Parent.Contracts)
local Remotes = require(Shared.Remotes)
local getStrikable = require(script.Parent.getStrikable)
local getViewDelay = require(script.Parent.Parent.Chase.getViewDelay)

local config = EventConfig.fury
local MAX_VIEW_DELAY = 0.5 -- depois disto, todos já foram conferidos
local ATTEMPTS = 20 -- para achar um lugar livre

type Bolt = { landsAt: number, spot: Vector3, checked: { [Player]: boolean } }

local Lightning = {}
local rng = Random.new()

-- Longe dos círculos que ainda estão no chão: nunca fecham a passagem.
local function isFree(spot: Vector3, bolts: { Bolt }): boolean
	for _, bolt in bolts do
		if (spot - bolt.spot).Magnitude < config.width + config.gap then
			return false
		end
	end
	return true
end

local function launch(services: Contracts.Services, bolts: { Bolt }, regionId: number)
	for _ = 1, ATTEMPTS do
		local spot = services.WorldService.getRandomPoint(regionId, config.width / 2)
		if isFree(spot, bolts) then
			local landsAt = Workspace:GetServerTimeNow() + config.markSeconds
			table.insert(bolts, { landsAt = landsAt, spot = spot, checked = {} })
			Remotes.event("LightningFalling"):FireAllClients(landsAt, spot)
			return
		end
	end
end

local function checkPlayer(services: Contracts.Services, bolt: Bolt, player: Player)
	local living = getStrikable(services, player)
	if living then
		local offset = (living.root.Position - bolt.spot) * Vector3.new(1, 0, 1)
		if offset.Magnitude <= config.width / 2 then
			services.GuardianService.strike(player, offset)
		end
	end
end

-- Só volta quando o último raio caiu.
function Lightning.run(services: Contracts.Services, endsAt: number)
	local bolts: { Bolt } = {}
	-- Cada região tem o próprio relógio: os raios não caem todos juntos.
	local nextAt: { [number]: number } = {}
	for regionId in RegionConfig do
		nextAt[regionId] = Workspace:GetServerTimeNow() + rng:NextNumber(0, config.maxIntervalSeconds)
	end
	while Workspace:GetServerTimeNow() < endsAt or #bolts > 0 do
		local now = Workspace:GetServerTimeNow()
		for regionId, at in nextAt do
			if now >= at and now + config.markSeconds <= endsAt then
				nextAt[regionId] = now + rng:NextNumber(config.minIntervalSeconds, config.maxIntervalSeconds)
				launch(services, bolts, regionId)
			end
		end
		for index = #bolts, 1, -1 do
			local bolt = bolts[index]
			for _, player in Players:GetPlayers() do
				if not bolt.checked[player] and now >= bolt.landsAt + getViewDelay(player) then
					bolt.checked[player] = true
					checkPlayer(services, bolt, player)
				end
			end
			if now >= bolt.landsAt + MAX_VIEW_DELAY then
				table.remove(bolts, index)
			end
		end
		RunService.Heartbeat:Wait()
	end
end

return Lightning
