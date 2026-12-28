--!strict
-- Monta os modelos simples de teste a partir de ModelShapes.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage.Shared.Config
local BossConfig = require(Config.BossConfig)
local CreatureConfig = require(Config.CreatureConfig)
local EggConfig = require(Config.EggConfig)
local EggLookConfig = require(Config.EggLookConfig)
local GuardianConfig = require(Config.GuardianConfig)
local RegionConfig = require(Config.RegionConfig)

local CreatureMeshes = require(script.Parent.CreatureMeshes)
local ModelShapes = require(script.Parent.ModelShapes)
local NameTag = require(script.Parent.NameTag)
local EggLooks = require(ReplicatedStorage.Shared.Eggs.EggLooks)
local EggShape = require(ReplicatedStorage.Shared.Eggs.EggShape)
local ModifierLook = require(ReplicatedStorage.Shared.ModifierLook)
local PieceBuilder = require(ReplicatedStorage.Shared.PieceBuilder)

local ModelService = {}

local eggs: { [string]: Model } = {} -- um molde de cada, porque a noite refaz todos de uma vez

-- Um modelo de cada criatura, para o cliente montar as fotos do Índice.
function ModelService.start()
	CreatureMeshes.load()
	local folder = Instance.new("Folder")
	folder.Name = "CreatureModels"
	for _, creature in CreatureConfig do
		ModelService.createCreature(creature.id).Parent = folder
	end
	folder.Parent = ReplicatedStorage
end

local function addPart(model: Model, piece: ModelShapes.Piece, color: Color3, material: Enum.Material, scale: number, side: number)
	local size = piece.size * scale
	local angles = piece.angles or Vector3.zero
	local cframe = CFrame.new(piece.at.X * side * scale, piece.at.Y * scale, piece.at.Z * scale)
		* CFrame.Angles(math.rad(angles.X), math.rad(angles.Y) * side, math.rad(angles.Z) * side)

	local part = Instance.new("Part")
	part.Name = piece.part or part.Name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	-- Fora de raycasts, para o modelo não tapar o próprio ProximityPrompt.
	part.CanQuery = false
	part.Massless = true
	part.Color = color
	part.Material = material
	if piece.shape == "Cylinder" then
		-- O cilindro do Roblox é deitado, com a altura em X.
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(size.Y, size.X, size.Z)
		part.CFrame = cframe * CFrame.Angles(0, 0, math.pi / 2)
	else
		part.Size = size
		part.CFrame = cframe
	end
	if piece.shape == "Sphere" then
		-- Ao contrário de PartType.Ball, aceita medidas diferentes em cada eixo.
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	part.Parent = model

	if not model.PrimaryPart then
		model.PrimaryPart = part
		-- O modelo é montado com o centro da base na origem.
		part.PivotOffset = part.CFrame:Inverse()
	end
end

local function build(name: string, shape: ModelShapes.Shape, scale: number): Model
	local model = Instance.new("Model")
	model.Name = name
	for _, group in shape.groups do
		for _, piece in group do
			local color = shape.palette[piece.color]
			assert(color, `cor {piece.color} não existe na paleta de {name}`)
			local material = if shape.glow and shape.glow[piece.color]
				then Enum.Material.Neon
				else Enum.Material.SmoothPlastic
			addPart(model, piece, color, material, scale, 1)
			if piece.mirror then
				addPart(model, piece, color, material, scale, -1)
			end
		end
	end
	return model
end

local function buildEgg(regionId: number, rarity: string, modifier: string): Model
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
	return model
end

-- `wild`: no ninho ou no chão, onde o ovo é maior e tem mais aura. Senão, na mão ou no templo.
function ModelService.createEgg(regionId: number, rarity: string, modifier: string, wild: boolean): Model
	local key = `{regionId} {rarity} {modifier}`
	local template = eggs[key]
	if not template then
		template = buildEgg(regionId, rarity, modifier)
		eggs[key] = template
	end
	local model = template:Clone()
	local look = EggLookConfig.looks[rarity]
	model:ScaleTo(if wild then look.size else look.heldSize)
	model:SetAttribute("Wild", wild)
	return model
end

function ModelService.createCreature(creatureId: string, modifier: string?): Model
	local shape = ModelShapes.creatures[creatureId]
	assert(shape, `criatura sem modelo: {creatureId}`)
	local model = CreatureMeshes.clone(creatureId) or build(creatureId, shape, 1)
	model:SetAttribute("FireTrail", shape.fireTrail) -- client/World/Followers
	for _, creature in CreatureConfig do
		if creature.id == creatureId then
			model:SetAttribute("Flies", creature.flies) -- client/World/Followers
			break
		end
	end
	ModifierLook.apply(model, modifier)
	return model
end

-- A cabeça é um modelo à parte, para o cliente abaixá-la.
function ModelService.createBoss(): Model
	local boss = ModelShapes.boss
	local scale = BossConfig.bossHeight / boss.height
	local model = build("Boss", boss.body, scale)
	build("Head", boss.head, scale).Parent = model
	return model
end

function ModelService.createGuardian(regionId: number): Model
	local shape = ModelShapes.guardians[regionId]
	assert(shape, `região sem modelo de guardião: {regionId}`)
	-- Com o modelo da artista, o servidor só move um ponto invisível: cada cliente anima o corpo (GuardianView).
	local id = GuardianConfig.models[regionId]
	local body = id and CreatureMeshes.clone(id)
	if body then
		local folder = ReplicatedStorage:FindFirstChild("GuardianModels") or Instance.new("Folder")
		folder.Name = "GuardianModels"
		folder.Parent = ReplicatedStorage
		body.Parent = folder
		local model = Instance.new("Model")
		model.Name = RegionConfig[regionId].guardian
		local root = (body.PrimaryPart :: BasePart):Clone()
		root.Parent = model
		model.PrimaryPart = root
		NameTag.addToGuardian(body, regionId) -- a altura muda com a animação, em GuardianView
		model:SetAttribute("Rig", id)
		return model
	end
	local model = build(RegionConfig[regionId].guardian, shape, GuardianConfig.height / shape.height)
	NameTag.addToGuardian(model, regionId)
	return model
end

return ModelService
