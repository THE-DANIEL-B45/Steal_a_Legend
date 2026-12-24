--!strict
-- Personagem vivo do jogador. O personagem pode faltar ou morrer a qualquer momento.
export type Living = { character: Model, root: BasePart, humanoid: Humanoid }

local function getLiving(player: Player): Living?
	local character = player.Character
	if not character or not character.Parent then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return nil
	end
	return { character = character, root = root, humanoid = humanoid }
end

return getLiving
