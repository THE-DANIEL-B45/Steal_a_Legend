--!strict
-- Chuva de pedras do Ciclope: várias caem em volta do perseguido, um pouco à frente dele.
-- Uma delas mira onde ele vai estar se continuar reto. O cliente desenha; o servidor decide o acerto.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local GuardianConfig = require(Shared.Config.GuardianConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local WorldConfig = require(Shared.Config.WorldConfig)
local Remotes = require(Shared.Remotes)
local getViewDelay = require(script.Parent.getViewDelay)

local config = GuardianConfig.rocks
local PLACE_ATTEMPTS = 100 -- por pedra; sem lugar livre, ela não cai

export type Volley = {
	landsAt: number, -- Workspace:GetServerTimeNow()
	spots: { Vector3 }, -- no chão
}

local Rocks = {}
local rng = Random.new()

local function isFree(spot: Vector3, spots: { Vector3 }): boolean
	for _, other in spots do
		if (spot - other).Magnitude < config.width + config.gap then
			return false
		end
	end
	return true
end

local function clampToCorridor(position: Vector3): Vector3
	local margin = config.width / 2
	local halfWidth = WorldConfig.corridorWidth / 2 - margin
	local length = #RegionConfig * WorldConfig.regionLength
	return Vector3.new(
		math.clamp(position.X, -halfWidth, halfWidth),
		0,
		math.clamp(position.Z, -length + margin, -margin)
	)
end

function Rocks.start(player: Player, root: BasePart): Volley
	local velocity = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	local ahead = root.Position + velocity * (config.warningSeconds + getViewDelay(player))
	local spots = { clampToCorridor(ahead) }
	local center = ahead + (if velocity.Magnitude > 1 then velocity.Unit * config.aheadDistance else Vector3.zero)
	for _ = 2, config.count do
		for _ = 1, PLACE_ATTEMPTS do
			local angle = rng:NextNumber(0, 2 * math.pi)
			local distance = config.spread * math.sqrt(rng:NextNumber()) -- espalha por igual na área
			local spot = clampToCorridor(center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * distance)
			if isFree(spot, spots) then
				table.insert(spots, spot)
				break
			end
		end
	end
	local volley: Volley = { landsAt = Workspace:GetServerTimeNow() + config.warningSeconds, spots = spots }
	Remotes.event("RocksFalling"):FireAllClients(volley.landsAt, spots)
	return volley
end

function Rocks.hasLanded(volley: Volley, player: Player): boolean
	return Workspace:GetServerTimeNow() >= volley.landsAt + getViewDelay(player)
end

-- Do centro da pedra que acertou até o jogador; nil = escapou.
function Rocks.findHit(volley: Volley, position: Vector3): Vector3?
	for _, spot in volley.spots do
		local offset = (position - spot) * Vector3.new(1, 0, 1)
		if offset.Magnitude <= config.width / 2 + config.hitMargin then
			return offset
		end
	end
	return nil
end

return Rocks
