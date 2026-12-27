--!strict
-- O personagem do jogador, se um raio ou um morcego puder acertá-lo agora.
local Contracts = require(script.Parent.Parent.Contracts)
local getLiving = require(script.Parent.Parent.Chase.getLiving)

local function getStrikable(services: Contracts.Services, player: Player): getLiving.Living?
	local living = getLiving(player)
	if
		not living
		or services.WorldService.isInSafeZone(living.root.Position)
		or services.TutorialService.isActive(player)
		or services.CombatService.isDown(player)
		or services.CombatService.isProtected(player)
	then
		return nil
	end
	return living
end

return getStrikable
