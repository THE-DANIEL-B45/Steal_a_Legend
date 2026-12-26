--!strict
-- O servidor vê o jogador um pouco no passado. Quem esquiva se guia pela própria tela, então um
-- ataque precisa ser comparado com a posição que chega `getViewDelay` segundos depois.
local REPLICATION_SECONDS = 0.2 -- atraso do movimento até o servidor, além do ping
local MAX_DELAY = 0.4

local function getViewDelay(player: Player): number
	return math.min(REPLICATION_SECONDS + player:GetNetworkPing(), MAX_DELAY)
end

return getViewDelay
