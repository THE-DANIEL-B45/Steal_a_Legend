--!strict
-- Foto 3D de uma criatura com fundo liso, para listas simples.
local Kit = require(script.Parent.Kit)
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))

local BACKGROUND = Color3.fromRGB(150, 158, 180)

local function createPhoto(parent: Instance, creatureId: string, height: number, modifier: string?): ViewportFrame
	local background = Kit.panel(parent, UDim2.new(1, 0, 0, height))
	background.BackgroundColor3 = BACKGROUND
	background.BackgroundTransparency = 0
	local photo = Instance.new("ViewportFrame")
	photo.Size = UDim2.fromScale(1, 1)
	photo.Parent = background
	fillPhoto(photo, creatureId, modifier)
	return photo
end

return createPhoto
