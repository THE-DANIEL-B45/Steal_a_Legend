--!strict
-- Põe em um ViewportFrame o modelo de uma criatura, tirado de ReplicatedStorage.CreatureModels.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ModifierLook = require(ReplicatedStorage.Shared:WaitForChild("ModifierLook"))
local framePhoto = require(script.Parent:WaitForChild("framePhoto"))

-- `zoom` maior que 1 aproxima.
local function fillPhoto(photo: ViewportFrame, creatureId: string, modifier: string?, zoom: number?)
	photo.BackgroundTransparency = 1
	task.spawn(function()
		local source = ReplicatedStorage:WaitForChild("CreatureModels"):WaitForChild(creatureId) :: Model
		local model = source:Clone()
		if modifier then
			ModifierLook.paint(model, modifier)
		end
		framePhoto(photo, model, zoom)
	end)
end

return fillPhoto
