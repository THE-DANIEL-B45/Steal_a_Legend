--!strict
-- Veneno de Jörmungandr: uma linha de poças atravessa o corredor à frente do perseguido, com uma
-- abertura sorteada. Ele pula por cima ou passa pela abertura. O cliente desenha; o servidor decide o acerto.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local GuardianConfig = require(Shared.Config.GuardianConfig)
local WorldConfig = require(Shared.Config.WorldConfig)
local Remotes = require(Shared.Remotes)
local corridor = require(script.Parent.corridor)
local getViewDelay = require(script.Parent.getViewDelay)

local config = GuardianConfig.venom

export type Volley = {
	landsAt: number, -- Workspace:GetServerTimeNow()
	spots: { Vector3 }, -- no chão
}

local Venom = {}
local rng = Random.new()

-- nil quando a linha cairia na zona segura.
function Venom.start(player: Player, root: BasePart, guardianPosition: Vector3): Volley?
	local speed = root.AssemblyLinearVelocity.Z
	-- Parado ou andando de lado, a frente é a saída.
	local forward = if speed < -1 then -1 else 1
	local seconds = config.warningSeconds + getViewDelay(player) + config.aheadSeconds
	local lineZ = root.Position.Z + forward * math.max(math.abs(speed) * seconds, config.minDistance)
	if lineZ > -config.width then
		return nil
	end

	local halfWidth = WorldConfig.corridorWidth / 2
	local gapLimit = halfWidth - config.gap / 2
	local playerX = math.clamp(root.Position.X, -gapLimit, gapLimit)
	local gapX = rng:NextNumber(
		math.max(-gapLimit, playerX - config.gapReach),
		math.min(gapLimit, playerX + config.gapReach)
	)
	local spots = {}
	for x = -halfWidth + config.width / 2, halfWidth - config.width / 2, config.spacing do
		if math.abs(x - gapX) >= (config.gap + config.width) / 2 then
			local spot = Vector3.new(x, 0, lineZ + rng:NextNumber(-config.jitter, config.jitter))
			table.insert(spots, corridor.clamp(spot, config.width / 2))
		end
	end
	local volley: Volley = { landsAt = Workspace:GetServerTimeNow() + config.warningSeconds, spots = spots }
	Remotes.event("VenomSpat"):FireAllClients(player.UserId, guardianPosition, volley.landsAt, spots)
	return volley
end

-- "hit" vem com a direção do golpe, da poça até o jogador.
function Venom.update(volley: Volley, player: Player, root: BasePart): ("active" | "over" | "hit", Vector3?)
	local seenAt = Workspace:GetServerTimeNow() - getViewDelay(player)
	if seenAt < volley.landsAt then
		return "active"
	elseif seenAt >= volley.landsAt + config.staySeconds then
		return "over"
	end
	local humanoid = (root.Parent :: Instance):FindFirstChildOfClass("Humanoid")
	local feet = root.Position.Y - root.Size.Y / 2 - (if humanoid then humanoid.HipHeight else 0)
	if feet > config.height then
		return "active"
	end
	for _, spot in volley.spots do
		local offset = (root.Position - spot) * Vector3.new(1, 0, 1)
		if offset.Magnitude <= config.width / 2 then
			return "hit", if offset.Magnitude > 0.1 then offset else -Vector3.zAxis
		end
	end
	return "active"
end

return Venom
