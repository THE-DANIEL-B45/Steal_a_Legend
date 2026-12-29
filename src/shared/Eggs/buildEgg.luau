--!strict
-- Monta o ovo inteiro de uma região, raridade e modificador, no tamanho 1 e com o pé na origem.
-- O servidor faz os ovos do jogo (ModelService), e o cliente, a cópia que racha (client/World/EggOpening).
local CollectionService = game:GetService("CollectionService")

local Shared = script.Parent.Parent
local EggConfig = require(Shared.Config.EggConfig)
local EggLookConfig = require(Shared.Config.EggLookConfig)
local EggLooks = require(script.Parent.EggLooks)
local EggShape = require(script.Parent.EggShape)
local ModifierLook = require(Shared.ModifierLook)
local PieceBuilder = require(Shared.PieceBuilder)

-- Devolve também as peças do corpo: as primeiras `EggShape.shellPieces` são a casca.
return function(regionId: number, rarity: string, modifier: string): (Model, { PieceBuilder.Piece })
	local model = Instance.new("Model")
	model.Name = "Egg"
	-- Invisível, do tamanho da casca: dá o centro, o tamanho e o apoio do ovo a quem precisar (client/World/EggAuras).
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Anchored = true
	root.CanCollide = false
	root.CanTouch = false
	root.CanQuery = false
	root.CastShadow = false
	root.Massless = true
	root.Transparency = 1
	root.Size = Vector3.new(EggShape.width, EggShape.height, EggShape.width)
	root.CFrame = CFrame.new(0, EggShape.height / 2, 0)
	root.PivotOffset = root.CFrame:Inverse()
	root.Parent = model
	model.PrimaryPart = root

	local level = 1
	for index, entry in EggConfig.rarities do
		if entry.id == rarity then
			level = index
		end
	end
	local builder = PieceBuilder.new(model, regionId)
	EggLooks[regionId].body(builder, level, EggLookConfig.looks[rarity].tone)
	for _, piece in builder.pieces do
		piece.part.CFrame = piece.offset
		piece.part.Massless = true
	end
	ModifierLook.apply(model, modifier, true)
	model:SetAttribute("RegionId", regionId)
	model:SetAttribute("Rarity", rarity)
	CollectionService:AddTag(model, "Egg")
	return model, builder.pieces
end
