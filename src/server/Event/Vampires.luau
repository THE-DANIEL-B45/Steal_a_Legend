--!strict
-- Vampiros do Eclipse: vão atrás de quem está no corredor, fogem da luz das lanternas e dos postes e batem em quem ficou
-- sem óleo. Quem apanha morre e volta para a base. Eles não morrem. O cliente desenha (client/World/VampireView).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EventConfig = require(Shared.Config.EventConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local VampireMath = require(Shared.VampireMath)
local Contracts = require(script.Parent.Parent.Contracts)
local Remotes = require(Shared.Remotes)
local Lanterns = require(script.Parent.Lanterns)
local corridor = require(script.Parent.Parent.Chase.corridor)
local getStrikable = require(script.Parent.getStrikable)
local getViewDelay = require(script.Parent.Parent.Chase.getViewDelay)

local config = EventConfig.eclipse
local MARGIN = 4 -- das bordas do corredor
local ENTRANCE = 25 -- da praça: nenhum nasce na cara de quem sai
local FLAT = Vector3.new(1, 0, 1)
local REFRESH_SECONDS = 1 -- manda todos, para quem acabou de entrar
local ARM = 2.4 -- do vampiro até quem ele acerta
local CONTACT_GRACE = 0.4 -- depois do susto, um instante até poder bater

type Vampire = {
	id: number,
	regionId: number,
	leg: VampireMath.Leg,
	previous: VampireMath.Leg,
	mood: VampireMath.Mood,
	untilAt: number, -- fim do susto ou da pancada
	changed: boolean,
}
type Target = { player: Player, position: Vector3 }

local Vampires = {}

-- O servidor vê o jogador atrasado: a posição dele agora se compara com a do vampiro naquele momento.
local function positionAt(vampire: Vampire, time: number): Vector3
	return VampireMath.position(if time < vampire.leg.startsAt then vampire.previous else vampire.leg, time)
end

local function setLeg(vampire: Vampire, mood: VampireMath.Mood, from: Vector3, to: Vector3, speed: number, now: number)
	vampire.mood = mood
	vampire.previous = vampire.leg
	vampire.leg = { from = from, to = corridor.clamp(to * FLAT, MARGIN), startsAt = now, speed = speed }
	vampire.changed = true
end

local function getTargets(services: Contracts.Services): { Target }
	local targets: { Target } = {}
	for _, player in Players:GetPlayers() do
		local living = getStrikable(services, player)
		if living then
			table.insert(targets, { player = player, position = living.root.Position * FLAT })
		end
	end
	return targets
end

local function getSpeed(services: Contracts.Services, player: Player): number
	return math.max(services.SpeedService.getWalkSpeed(player) * config.chaseScale, config.minChaseSpeed)
end

-- Foge para longe de `light`.
local function scare(vampire: Vampire, position: Vector3, light: Vector3, speed: number, now: number)
	local away = (position - light) * FLAT
	local direction = if away.Magnitude > 0.1 then away.Unit else -Vector3.zAxis
	vampire.untilAt = now + config.scaredSeconds
	setLeg(vampire, "scared", position, position + direction * config.scaredDistance, speed * 1.3, now)
end

-- O mais perto, desde que ainda não haja vampiros demais atrás dele.
local function findTarget(targets: { Target }, chasers: { [Player]: number }, position: Vector3): Target?
	local best: Target?, bestDistance = nil, config.sight
	for _, target in targets do
		local distance = (target.position - position).Magnitude
		if distance <= bestDistance and (chasers[target.player] or 0) < config.maxChasers then
			best, bestDistance = target, distance
		end
	end
	return best
end

local function steer(services: Contracts.Services, vampires: { Vampire }, now: number)
	local targets = getTargets(services)
	local chasers: { [Player]: number } = {}
	for _, vampire in vampires do
		if now < vampire.untilAt then
			continue
		end
		local position = positionAt(vampire, now)
		local target = findTarget(targets, chasers, position)
		if target then
			chasers[target.player] = (chasers[target.player] or 0) + 1
			local speed = getSpeed(services, target.player)
			local lamp: Vector3?
			for _, spot in VampireMath.getLamps() do
				if (spot - position).Magnitude <= config.lampDistance then
					lamp = spot
				end
			end
			if lamp and Lanterns.isNearLamp(target.position) then
				scare(vampire, position, lamp, speed, now)
			elseif lamp then
				-- Contorna a luz do poste para seguir atrás do jogador.
				local away, ahead = position - lamp, target.position - position
				local direction = (if away.Magnitude > 0.1 then away.Unit else Vector3.xAxis) * 1.5
					+ (if ahead.Magnitude > 0.1 then ahead.Unit else Vector3.zero)
				setLeg(vampire, "chase", position, position + direction * 6, speed, now)
			elseif Lanterns.isLit(target.player) and (target.position - position).Magnitude <= config.lanternDistance then
				scare(vampire, position, target.position, speed, now)
			else
				setLeg(vampire, "chase", position, target.position, speed, now)
			end
		elseif vampire.mood ~= "walk" or (vampire.leg.to - position).Magnitude < 1 then
			setLeg(vampire, "walk", position, services.WorldService.getRandomPoint(vampire.regionId, MARGIN), config.wanderSpeed, now)
		end
	end
end

local function send(vampires: { Vampire }, everyone: boolean)
	local list: { VampireMath.Vampire } = {}
	for _, vampire in vampires do
		if vampire.changed or everyone then
			vampire.changed = false
			table.insert(list, { id = vampire.id, leg = vampire.leg, mood = vampire.mood })
		end
	end
	if #list > 0 then
		Remotes.event("VampiresMoved"):FireAllClients(list)
	end
end

local function kill(player: Player, character: Model)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if player.Character ~= character or not humanoid then
		return
	end
	humanoid.Health = 0
	task.wait(config.respawnSeconds)
	if player.Parent and player.Character == character then
		pcall(player.LoadCharacterAsync, player)
	end
end

-- Uma pancada: o jogador fica parado o instante do golpe e cai.
local function hit(services: Contracts.Services, vampire: Vampire, vampires: { Vampire }, player: Player, root: BasePart, now: number)
	local character = root.Parent :: Model
	local position = positionAt(vampire, now)
	-- O ovo volta ao ninho antes: isso encerra a perseguição, que soltaria o jogador.
	services.EggService.returnEgg(player)
	services.CombatService.protect(player, config.hitDelay + config.respawnSeconds)
	services.CombatService.hold(player, root.Position, config.hitDelay + 0.5)
	vampire.untilAt = now + config.hitSeconds
	local offset = root.Position * FLAT - position
	local front = if offset.Magnitude > 0.1 then offset.Unit else Vector3.zAxis
	setLeg(vampire, "hit", position, position + front * math.max(offset.Magnitude - ARM, 0.2), config.minChaseSpeed, now)
	send(vampires, false)
	-- Mesmo que o evento acabe no meio.
	task.delay(config.hitDelay, kill, player, character)
end

local function touch(services: Contracts.Services, vampires: { Vampire }, now: number)
	for _, player in Players:GetPlayers() do
		local living = not Lanterns.isLit(player) and getStrikable(services, player)
		if living and not Lanterns.isNearLamp(living.root.Position) then
			for _, vampire in vampires do
				if vampire.mood ~= "chase" or now < vampire.untilAt + CONTACT_GRACE then
					continue
				end
				local offset = (living.root.Position - positionAt(vampire, now - getViewDelay(player))) * FLAT
				if offset.Magnitude <= config.hitDistance then
					hit(services, vampire, vampires, player, living.root, now)
					break
				end
			end
		end
	end
end

local function create(services: Contracts.Services): { Vampire }
	local vampires: { Vampire } = {}
	local now = Workspace:GetServerTimeNow()
	for regionId in RegionConfig do
		for _ = 1, config.vampiresPerRegion do
			local spot = services.WorldService.getRandomPoint(regionId, MARGIN)
			spot = Vector3.new(spot.X, 0, math.min(spot.Z, -ENTRANCE))
			local leg: VampireMath.Leg = { from = spot, to = spot, startsAt = now, speed = config.wanderSpeed }
			table.insert(vampires, {
				id = #vampires + 1,
				regionId = regionId,
				leg = leg,
				previous = leg,
				mood = "walk" :: VampireMath.Mood,
				untilAt = 0,
				changed = true,
			})
		end
	end
	return vampires
end

local function loop(services: Contracts.Services, endsAt: number)
	local vampires = create(services)
	local steerAt, refreshAt = 0, 0
	while Workspace:GetServerTimeNow() < endsAt do
		local now = Workspace:GetServerTimeNow()
		touch(services, vampires, now)
		if now >= steerAt then
			steerAt = now + config.steerSeconds
			steer(services, vampires, now)
			send(vampires, now >= refreshAt)
			if now >= refreshAt then
				refreshAt = now + REFRESH_SECONDS
			end
		end
		Lanterns.update(services, RunService.Heartbeat:Wait())
	end
end

function Vampires.run(services: Contracts.Services, endsAt: number)
	local ok, message = pcall(loop, services, endsAt)
	-- Aconteça o que acontecer, ninguém fica com a lanterna nem com vampiros na tela.
	Lanterns.stop()
	Remotes.event("VampiresMoved"):FireAllClients({})
	if not ok then
		error(message, 0)
	end
end

return Vampires
