--!strict
-- Troca as animações de andar, correr, pular, cair e ficar parado pelas do jogo (AnimationConfig), no lugar das do
-- avatar. O script Animate do Roblox continua tocando; só mudam as que ele usa.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnimationConfig = require(ReplicatedStorage.Shared.Config.AnimationConfig)

local function apply(animate: Instance)
	for name, ids in AnimationConfig.movement do
		local folder = animate:FindFirstChild(name)
		local index = 0
		for _, animation in if folder then folder:GetChildren() else {} do
			if animation:IsA("Animation") then
				index += 1
				animation.AnimationId = `rbxassetid://{ids[math.min(index, #ids)]}`
			end
		end
	end
end

local function setMoveAnimations(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	-- Animações de R15 não servem em um avatar R6.
	if not humanoid or not humanoid:IsA("Humanoid") or humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		return
	end
	local animate = character:WaitForChild("Animate", 10)
	if animate then
		apply(animate)
		if not player:HasAppearanceLoaded() then
			player.CharacterAppearanceLoaded:Wait()
			apply(animate) -- a aparência do avatar pode trazer as dele
		end
	end
end

return setMoveAnimations
