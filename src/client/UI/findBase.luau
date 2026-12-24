--!strict
-- Base do jogador local. Pode faltar enquanto o mapa carrega.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local function findBase(): Instance?
	local map = Workspace:FindFirstChild("Map")
	for _, child in if map then map:GetChildren() else {} do
		if child:GetAttribute("OwnerUserId") == Players.LocalPlayer.UserId then
			return child
		end
	end
	return nil
end

return findBase
