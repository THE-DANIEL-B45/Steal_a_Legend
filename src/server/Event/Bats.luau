--!strict
-- Morcegos do Eclipse: voam devagar pela região e vão atrás de quem chega perto. Encostar em um vale como
-- golpe de guardião; ele some e outro nasce em outro ponto da mesma região. O cliente desenha.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local BatMath = require(Shared.BatMath)
local EventConfig = require(Shared.Config.EventConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local WorldConfig = require(Shared.Config.WorldConfig)
local Contracts = require(script.Parent.Parent.Contracts)
local Remotes = require(Shared.Remotes)
local getLiving = require(script.Parent.Parent.Chase.getLiving)
local getStrikable = require(script.Parent.getStrikable)
local getViewDelay = require(script.Parent.Parent.Chase.getViewDelay)

local config = EventConfig.eclipse
local MARGIN = 4 -- das bordas da região
local SPAWN_ATTEMPTS = 20
local FLAT = Vector3.new(1, 0, 1)

type Bat = { id: number, regionId: number, leg: BatMath.Leg, previous: BatMath.Leg, chasing: boolean }

local Bats = {}
local lastId = 0

local function getNearestDistance(position: Vector3): number
	local nearest = math.huge
	for _, player in Players:GetPlayers() do
		local living = getLiving(player)
		if living then
			nearest = math.min(nearest, ((living.root.Position - position) * FLAT).Magnitude)
		end
	end
	return nearest
end

-- Longe dos jogadores, para nenhum nascer em cima de alguém que não o viu.
local function spawnBat(services: Contracts.Services, regionId: number): Bat
	local best, bestDistance = Vector3.zero, -1
	for _ = 1, SPAWN_ATTEMPTS do
		local spot = services.WorldService.getRandomPoint(regionId, MARGIN)
		local distance = getNearestDistance(spot)
		if distance > bestDistance then
			best, bestDistance = spot, distance
		end
		if distance >= config.batSpawnDistance then
			break
		end
	end
	lastId += 1
	local leg: BatMath.Leg = { from = best, to = best, startsAt = Workspace:GetServerTimeNow(), speed = config.batSpeed }
	return { id = lastId, regionId = regionId, leg = leg, previous = leg, chasing = false }
end

-- O servidor vê o jogador atrasado: a posição dele agora se compara com a do morcego naquele momento.
local function positionAt(bat: Bat, time: number): Vector3
	return BatMath.position(if time < bat.leg.startsAt then bat.previous else bat.leg, time)
end

local function isInRegion(regionId: number, position: Vector3): boolean
	local depth = -position.Z - (regionId - 1) * WorldConfig.regionLength
	return depth >= 0 and depth <= WorldConfig.regionLength
end

local function findTarget(services: Contracts.Services, bat: Bat, position: Vector3): Vector3?
	local best: Vector3?, bestDistance = nil, config.batSight
	for _, player in Players:GetPlayers() do
		local living = getStrikable(services, player)
		if living and isInRegion(bat.regionId, living.root.Position) then
			local spot = living.root.Position * FLAT
			local distance = (spot - position).Magnitude
			if distance <= bestDistance then
				best, bestDistance = spot, distance
			end
		end
	end
	return best
end

local function steer(services: Contracts.Services, bat: Bat, now: number)
	local position = positionAt(bat, now)
	local target = findTarget(services, bat, position)
	local arrived = (bat.leg.to - position).Magnitude < 1
	if not target and not bat.chasing and not arrived then
		return
	end
	bat.chasing = target ~= nil
	bat.previous = bat.leg
	bat.leg = {
		from = position,
		to = target or services.WorldService.getRandomPoint(bat.regionId, MARGIN),
		startsAt = now,
		speed = config.batSpeed,
	}
end

local function send(bats: { Bat })
	local list: { BatMath.Bat } = {}
	for _, bat in bats do
		table.insert(list, { id = bat.id, leg = bat.leg })
	end
	Remotes.event("BatsMoved"):FireAllClients(list)
end

-- Devolve true se acertou alguém.
local function touch(services: Contracts.Services, bat: Bat, now: number): boolean
	for _, player in Players:GetPlayers() do
		local living = getStrikable(services, player)
		if living then
			local offset = (living.root.Position - positionAt(bat, now - getViewDelay(player))) * FLAT
			if offset.Magnitude <= config.batHitDistance then
				services.GuardianService.strike(player, offset)
				return true
			end
		end
	end
	return false
end

function Bats.run(services: Contracts.Services, endsAt: number)
	local bats: { Bat } = {}
	for regionId in RegionConfig do
		for _ = 1, config.batsPerRegion do
			table.insert(bats, spawnBat(services, regionId))
		end
	end
	local steerAt = 0
	while Workspace:GetServerTimeNow() < endsAt do
		local now = Workspace:GetServerTimeNow()
		local changed = false
		for index, bat in bats do
			if touch(services, bat, now) then
				bats[index] = spawnBat(services, bat.regionId)
				changed = true
			end
		end
		if now >= steerAt then
			steerAt = now + config.batSteerSeconds
			for _, bat in bats do
				steer(services, bat, now)
			end
			changed = true
		end
		if changed then
			send(bats)
		end
		RunService.Heartbeat:Wait()
	end
	send({})
end

return Bats
