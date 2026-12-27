--!strict
-- Monta os modelos simples de teste a partir de ModelShapes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage.Shared.Config
local BossConfig = require(Config.BossConfig)
local CreatureConfig = require(Config.CreatureConfig)
local GuardianConfig = require(Config.GuardianConfig)
local RegionConfig = require(Config.RegionConfig)

local CreatureMeshes = require(script.Parent.CreatureMeshes)
local ModelShapes = require(script.Parent.ModelShapes)
local ModifierTint = require(ReplicatedStorage.Shared.ModifierTint)

local NAME_MAX_DISTANCE = 60

local ModelService = {}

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

local function build(name: string, shape: ModelShapes.Shape, scale: number, modifier: string?): Model
	local model = Instance.new("Model")
	model.Name = name
	for _, group in shape.groups do
		for _, piece in group do
			local color = shape.palette[piece.color]
			assert(color, `cor {piece.color} não existe na paleta de {name}`)
			color = ModifierTint.apply(color, modifier)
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

local function addNameTag(model: Model, text: string)
	local primary = model.PrimaryPart :: BasePart
	local boxCFrame, boxSize = model:GetBoundingBox()
	local top = boxCFrame.Y + boxSize.Y / 2

	local gui = Instance.new("BillboardGui")
	gui.Name = "NameTag"
	gui.Size = UDim2.fromScale(5, 1)
	gui.StudsOffsetWorldSpace = Vector3.new(0, top - primary.Position.Y + 0.7, 0)
	gui.MaxDistance = NAME_MAX_DISTANCE
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Text = text
	label.Parent = gui
	gui.Parent = primary
end

function ModelService.createEgg(regionId: number, rarity: string, modifier: string): Model
	local egg = ModelShapes.egg
	local modifierColor = ModifierTint.colors[modifier]
	local groups = { egg.pieces }
	if modifierColor then
		table.insert(groups, egg.modifierPieces)
	end
	return build("Egg", {
		palette = {
			biome = egg.regionColors[regionId],
			rarity = egg.rarityColors[rarity],
			modifier = modifierColor,
		},
		groups = groups,
	}, 1)
end

function ModelService.createCreature(creatureId: string, modifier: string?): Model
	local shape = ModelShapes.creatures[creatureId]
	assert(shape, `criatura sem modelo: {creatureId}`)
	local mesh = CreatureMeshes.clone(creatureId)
	if mesh then
		ModifierTint.paint(mesh, modifier)
	end
	local model = mesh or build(creatureId, shape, 1, modifier)
	model:SetAttribute("FireTrail", shape.fireTrail) -- client/World/Followers
	for _, creature in CreatureConfig do
		if creature.id == creatureId then
			addNameTag(model, creature.name)
			model:SetAttribute("Flies", creature.flies) -- client/World/Followers
			break
		end
	end
	return model
end

function ModelService.createCrate(): Model
	return build("Crate", ModelShapes.crate, 1)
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
	return build(RegionConfig[regionId].guardian, shape, GuardianConfig.height / shape.height)
end

return ModelService
