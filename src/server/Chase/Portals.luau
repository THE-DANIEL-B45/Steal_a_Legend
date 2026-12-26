--!strict
-- Enigma da Esfinge: três portais em fila entre o perseguido e a saída, um azul e dois vermelhos.
-- O azul é seguro, o vermelho golpeia, e quem não passa por nenhum é pego por ela.
-- O cliente desenha; o servidor decide por onde o jogador passou.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local GuardianConfig = require(Shared.Config.GuardianConfig)
local WorldConfig = require(Shared.Config.WorldConfig)
local Remotes = require(Shared.Remotes)
local getViewDelay = require(script.Parent.getViewDelay)

local config = GuardianConfig.portals

export type Volley = {
	closesAt: number, -- Workspace:GetServerTimeNow()
	spots: { Vector3 }, -- no chão, lado a lado
	safeIndex: number, -- o azul
	last: Vector3, -- onde o jogador estava na última conferência
}

local Portals = {}
local rng = Random.new()

-- nil quando os portais cairiam na zona segura.
function Portals.start(player: Player, root: BasePart, _guardianPosition: Vector3, walkSpeed: number): Volley?
	local lineZ = root.Position.Z + walkSpeed * config.arriveSeconds
	if lineZ > -config.exitMargin then
		return nil
	end
	-- A fila inteira cabe no corredor, com o meio o mais perto possível do jogador.
	local reach = WorldConfig.corridorWidth / 2 - config.spacing - config.width / 2
	local center = Vector3.new(math.clamp(root.Position.X, -reach, reach), 0, lineZ)
	local spots = {}
	for index = 1, 3 do
		spots[index] = center + Vector3.xAxis * (index - 2) * config.spacing
	end
	local volley: Volley = {
		closesAt = Workspace:GetServerTimeNow() + config.openSeconds,
		spots = spots,
		safeIndex = rng:NextInteger(1, 3),
		last = root.Position,
	}
	Remotes.event("PortalsOpened"):FireAllClients(player.UserId, volley.closesAt, spots, volley.safeIndex)
	return volley
end

-- "hit" vem com a direção do golpe. "caught": não passou por nenhum.
function Portals.update(volley: Volley, player: Player, root: BasePart): ("active" | "over" | "hit" | "caught", Vector3?)
	local from, to = volley.last, root.Position
	volley.last = to
	local lineZ = volley.spots[1].Z
	if from.Z < lineZ and to.Z >= lineZ then
		local x = from.X + (to.X - from.X) * (lineZ - from.Z) / (to.Z - from.Z)
		if math.abs(x - volley.spots[volley.safeIndex].X) <= config.width / 2 + config.safeMargin then
			return "over"
		end
		for _, spot in volley.spots do
			if math.abs(x - spot.X) <= config.width / 2 then
				return "hit", -Vector3.zAxis -- de volta para o fundo
			end
		end
		return "caught"
	end
	if Workspace:GetServerTimeNow() - getViewDelay(player) >= volley.closesAt then
		return "caught"
	end
	return "active"
end

return Portals
