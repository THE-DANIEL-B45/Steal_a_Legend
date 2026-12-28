--!strict
-- Até onde o golpe do bastão chega, na tela de quem bate. Sem serviços do Roblox, para rodar nos testes.
local CombatConfig = require("./Config/CombatConfig")

local BatMath = {}

-- `offset`: de quem bate até o alvo. Devolve a distância na horizontal, ou nil se o golpe não alcança.
function BatMath.getReach(look: Vector3, offset: Vector3): number?
	local distance = math.sqrt(offset.X ^ 2 + offset.Z ^ 2)
	if distance > CombatConfig.batRange or math.abs(offset.Y) > CombatConfig.batHeight then
		return nil
	elseif distance <= CombatConfig.batCloseRange then
		return distance
	end
	local length = math.sqrt(look.X ^ 2 + look.Z ^ 2)
	local ahead = if length > 0.01 then (offset.X * look.X + offset.Z * look.Z) / (distance * length) else 1
	return if ahead >= -math.cos(math.rad(CombatConfig.batBackDegrees)) then distance else nil
end

return BatMath
