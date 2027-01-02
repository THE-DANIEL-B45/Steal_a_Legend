--!strict
-- Pedras do Ciclope: ele arranca um punhado do chão, ergue e arremessa, sem parar de correr. Caem em volta do
-- perseguido, um pouco à frente dele; só na hora em que saem da mão o lugar de cada uma é escolhido.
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
	releasesAt: number, -- Workspace:GetServerTimeNow()
	landsAt: number,
	spots: { Vector3 }?, -- no chão; nil enquanto as pedras estão na mão
}

local Rocks = {}
local rng = Random.new()

local function release(volley: Volley, player: Player, root: BasePart)
	local velocity = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	local ahead = root.Position + velocity * (config.warningSeconds + getViewDelay(player))
	local center = ahead + (if velocity.Magnitude > 1 then velocity.Unit * config.aheadDistance else Vector3.zero)
	local spots = corridor.scatter(ahead, config.count, config.width + config.gap, config.width / 2, function()
		local angle = rng:NextNumber(0, 2 * math.pi)
		local distance = config.spread * math.sqrt(rng:NextNumber()) -- espalha por igual na área
		return center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * distance
	end)
	volley.landsAt = Workspace:GetServerTimeNow() + config.warningSeconds
	volley.spots = spots
	Remotes.event("RocksFalling"):FireAllClients(volley.landsAt, spots)
end

-- `ThrewAt`: client/World/GuardianView começa a animação do arremesso.
function Rocks.start(_player: Player, _root: BasePart, _from: Vector3, _walkSpeed: number, guardian: Model): Volley
	guardian:SetAttribute("ThrewAt", os.clock())
	return { releasesAt = Workspace:GetServerTimeNow() + config.releaseSeconds, landsAt = math.huge, spots = nil }
end

-- "hit" vem com a direção do golpe, da pedra até o jogador.
function Rocks.update(volley: Volley, player: Player, root: BasePart): ("active" | "over" | "hit", Vector3?)
	local spots = volley.spots
	if not spots then
		if Workspace:GetServerTimeNow() >= volley.releasesAt then
			release(volley, player, root)
		end
		return "active"
	end
	if Workspace:GetServerTimeNow() < volley.landsAt + getViewDelay(player) then
		return "active"
	end
	for _, spot in spots do
		local offset = (root.Position - spot) * Vector3.new(1, 0, 1)
		if offset.Magnitude <= config.width / 2 + config.hitMargin then
			return "hit", offset
		end
	end
	return "over"
end

return Rocks
