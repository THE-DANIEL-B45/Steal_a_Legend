--!strict
-- O personagem está vivo e em cima da peça? Conferido pela posição no servidor.
local MAX_HEIGHT = 8 -- acima do topo da peça: cobre avatares altos e um pulo

local function isStandingOn(player: Player, part: BasePart?): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not part or not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return false
	end
	local offset = part.CFrame:PointToObjectSpace(root.Position)
	local half = part.Size / 2
	return math.abs(offset.X) <= half.X
		and math.abs(offset.Z) <= half.Z
		and offset.Y >= half.Y
		and offset.Y <= half.Y + MAX_HEIGHT
end

return isStandingOn
