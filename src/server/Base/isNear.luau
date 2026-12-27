--!strict
-- O personagem está a até `distance` do ponto? Conferido pela posição no servidor.
local function isNear(player: Player, position: Vector3, distance: number): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root ~= nil and root:IsA("BasePart") and (root.Position - position).Magnitude <= distance
end

return isNear
