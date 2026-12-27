--!strict
-- Quadro com a foto de uma criatura, ou o desenho de um ovo, sobre a cor da raridade.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local ItemText = require(Shared.ItemText)
local Types = require(Shared.Types)

local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))

local function itemTile(parent: Instance, item: Types.Item, pixels: number, at: Vector2?): Frame
	local rarity = if item.kind == "creature" then ItemText.rarity(item.creatureId, item.rarity) else item.rarity
	local tile = MenuKit.plate(parent, {
		name = "Tile",
		size = Vector2.new(pixels, pixels),
		at = at,
		theme = MenuKit.rarityThemes[rarity],
		rays = true,
	})
	if item.kind == "egg" then
		MenuKit.image(tile, MenuKit.icons.egg, {
			size = Vector2.new(pixels, pixels) * 0.78,
			at = Vector2.new(pixels, pixels) * 0.11,
		})
		return tile
	end
	local photo = Instance.new("ViewportFrame")
	photo.BackgroundTransparency = 1
	photo.Size = UDim2.new(1, -8, 1, -8)
	photo.Position = UDim2.fromOffset(4, 4)
	photo.ZIndex = 4
	photo.Parent = tile
	MenuKit.whenVisible(tile, function()
		fillPhoto(photo, item.creatureId, item.modifier, 1.2)
	end)
	return tile
end

return itemTile
