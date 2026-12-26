--!strict
-- Chuva de pedras do Ciclope: várias caem em volta do perseguido, um pouco à frente dele.
-- Uma delas mira onde ele vai estar se continuar reto. O cliente desenha; o servidor decide o acerto.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local GuardianConfig = require(Shared.Config.GuardianConfig)
local Remotes = require(Shared.Remotes)
local corridor = require(script.Parent.corridor)
local getViewDelay = require(script.Parent.getViewDelay)

local config = GuardianConfig.rocks

export type Volley = {
	landsAt: number, -- Workspace:GetServerTimeNow()
	spots: { Vector3 }, -- no chão
}

local Rocks = {}
local rng = Random.new()

function Rocks.start(player: Player, root: BasePart): Volley
	local velocity = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	local ahead = root.Position + velocity * (config.warningSeconds + getViewDelay(player))
	local center = ahead + (if velocity.Magnitude > 1 then velocity.Unit * config.aheadDistance else Vector3.zero)
	local spots = corridor.scatter(ahead, config.count, config.width + config.gap, config.width / 2, function()
		local angle = rng:NextNumber(0, 2 * math.pi)
		local distance = config.spread * math.sqrt(rng:NextNumber()) -- espalha por igual na área
		return center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * distance
	end)
	local volley: Volley = { landsAt = Workspace:GetServerTimeNow() + config.warningSeconds, spots = spots }
	Remotes.event("RocksFalling"):FireAllClients(volley.landsAt, spots)
	return volley
end

-- "hit" vem com a direção do golpe, da pedra até o jogador.
function Rocks.update(volley: Volley, player: Player, root: BasePart): ("active" | "over" | "hit", Vector3?)
	if Workspace:GetServerTimeNow() < volley.landsAt + getViewDelay(player) then
		return "active"
	end
	for _, spot in volley.spots do
		local offset = (root.Position - spot) * Vector3.new(1, 0, 1)
		if offset.Magnitude <= config.width / 2 + config.hitMargin then
			return "hit", offset
		end
	end
	return "over"
end

return Rocks
