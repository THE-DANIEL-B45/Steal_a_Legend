--!strict
-- Tentáculos do Kraken: brotam à frente do perseguido e ficam alguns segundos. Encostar em um prende
-- o jogador, sem contar como golpe. O cliente desenha; o servidor decide quem foi preso.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local GuardianConfig = require(Shared.Config.GuardianConfig)
local Remotes = require(Shared.Remotes)
local corridor = require(script.Parent.corridor)
local getViewDelay = require(script.Parent.getViewDelay)

local config = GuardianConfig.tentacles

export type Volley = {
	risesAt: number, -- Workspace:GetServerTimeNow()
	spots: { Vector3 }, -- no chão
	used: { [number]: boolean }, -- cada tentáculo prende uma vez só
}

local Tentacles = {}
local rng = Random.new()

function Tentacles.start(player: Player, root: BasePart): Volley
	local velocity = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	-- Parado, a frente é a saída.
	local forward = if velocity.Magnitude > 1 then velocity.Unit else Vector3.zAxis
	local side = forward:Cross(Vector3.yAxis)
	local ahead = root.Position + velocity * (config.warningSeconds + getViewDelay(player)) + forward * config.width / 2
	local spots = corridor.scatter(
		ahead,
		rng:NextInteger(config.minCount, config.maxCount),
		config.width + config.gap,
		config.width / 2,
		function()
			return ahead
				+ forward * rng:NextNumber(0, config.depth)
				+ side * rng:NextNumber(-config.sideSpread, config.sideSpread)
		end
	)
	local volley: Volley = { risesAt = Workspace:GetServerTimeNow() + config.warningSeconds, spots = spots, used = {} }
	Remotes.event("TentaclesRising"):FireAllClients(volley.risesAt, spots)
	return volley
end

-- "grab" vem com o lugar em que o jogador fica preso: dentro da volta do tentáculo, fora do chão.
function Tentacles.update(volley: Volley, player: Player, root: BasePart): ("active" | "over" | "grab", Vector3?)
	local seenAt = Workspace:GetServerTimeNow() - getViewDelay(player)
	if seenAt < volley.risesAt then
		return "active"
	elseif seenAt >= volley.risesAt + config.staySeconds then
		return "over"
	end
	for index, spot in volley.spots do
		local offset = (root.Position - spot) * Vector3.new(1, 0, 1)
		if not volley.used[index] and offset.Magnitude <= config.width / 2 + config.grabMargin then
			volley.used[index] = true
			local direction = if offset.Magnitude > 0.1 then offset.Unit else Vector3.zAxis
			Remotes.event("TentacleGrabbed"):FireAllClients(volley.risesAt, index, player, direction)
			return "grab", spot + direction * config.holdOffset + Vector3.yAxis * config.holdHeight
		end
	end
	return "active"
end

return Tentacles
