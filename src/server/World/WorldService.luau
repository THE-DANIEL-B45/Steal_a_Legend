--!strict
-- Constrói o mapa em blocos e responde onde fica cada coisa.
--
-- Eixos: a linha segura fica em Z = 0. A praça ocupa Z positivo e o corredor, Z negativo.
-- O chão fica em Y = 0. Para quem entra no corredor, esquerda é X negativo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage.Shared.Config
local DiamondConfig = require(Config.DiamondConfig)
local EconomyConfig = require(Config.EconomyConfig)
local RegionConfig = require(Config.RegionConfig)
local StoreConfig = require(Config.StoreConfig)
local WorldConfig = require(Config.WorldConfig)

local FLOOR_THICKNESS = 2
local WALL_THICKNESS = 4
local MAX_SLOTS = EconomyConfig.slotUpgrades[#EconomyConfig.slotUpgrades].slots + StoreConfig.extraSlots

local COLORS = {
	plaza = Color3.fromRGB(163, 162, 165),
	wall = Color3.fromRGB(99, 95, 98),
	base = Color3.fromRGB(202, 191, 163),
	temple = Color3.fromRGB(235, 226, 200),
	roof = Color3.fromRGB(150, 70, 55),
	slotOpen = Color3.fromRGB(120, 170, 220),
	slotLocked = Color3.fromRGB(80, 80, 85),
	treadmill = Color3.fromRGB(50, 50, 55),
	collect = Color3.fromRGB(60, 200, 80),
	shop = Color3.fromRGB(196, 120, 60),
	amulets = Color3.fromRGB(60, 150, 190),
	fusion = Color3.fromRGB(130, 80, 180),
	sign = Color3.fromRGB(120, 82, 48),
	board = Color3.fromRGB(35, 38, 48),
	line = Color3.fromRGB(80, 255, 120),
	nest = Color3.fromRGB(110, 80, 50),
	guardianNest = Color3.fromRGB(120, 50, 50),
	night = Color3.fromRGB(30, 30, 60),
	regions = {
		Color3.fromRGB(86, 140, 80), -- Floresta Encantada
		Color3.fromRGB(200, 180, 130), -- Labirinto de Creta
		Color3.fromRGB(105, 60, 55), -- Forja Vulcânica
		Color3.fromRGB(60, 130, 150), -- Atlantis
		Color3.fromRGB(205, 220, 235), -- Reinos Nórdicos
		Color3.fromRGB(230, 170, 85), -- Deserto Egípcio
		Color3.fromRGB(190, 130, 155), -- Floresta dos Yokais
	},
}

-- Medidas dentro da base: X para a direita, Z negativo para a frente (corredor).
-- O celeiro ocupa o fundo; a esteira e o botão ficam na frente dele.
local BARN = {
	depth = 50,
	centerZ = 7,
	wallHeight = 10,
	roofRise = 8,
	roofOverhang = 1.5,
}
-- Slots em pares, um de cada lado, começando pela entrada.
local SLOT_SIDE_X = 8.5
local SLOT_FIRST_Z = -13.5
local SLOT_SPACING_Z = 6.8
local TREADMILL_OFFSET = Vector3.new(-9, 0, -25)
local COLLECT_OFFSET = Vector3.new(9, 0, -25)
-- Placas de upgrade, na entrada do celeiro: uma atrás da esteira, outra atrás do botão de coleta.
local SIGN_SIZE = Vector3.new(6, 4.5, 0.5)
local SIGN_OFFSETS = {
	TreadmillSign = Vector3.new(-9, 0, -19),
	TempleSign = Vector3.new(9, 0, -19),
}
-- Placar de Velocidade, na parede da frente, à esquerda da entrada do corredor, e o pódio diante dele.
local BOARD_SIZE = Vector3.new(24, 18, 1)
local BOARD_POSITION = Vector3.new(-61, 11, 0.5) -- acima da cabeça de quem está no pódio
local PODIUM_Z = 6
local PODIUM_STEPS = { -- 1º, 2º e 3º
	{ x = 0, height = 3 },
	{ x = -7, height = 2 },
	{ x = 7, height = 1.2 },
}
local PODIUM_WIDTH = 6
local SPAWN_OFFSET = Vector3.new(0, 0, -38)

type Base = {
	model: Model,
	center: CFrame,
	slots: { BasePart },
	treadmill: BasePart,
	collectButton: BasePart,
	spawnLocation: SpawnLocation,
	sign: TextLabel,
	photo: BillboardGui,
	owner: Player?,
}

local WorldService = {}

local rng = Random.new()

local bases: { Base } = {}
local nightWall: BasePart
local shopCounter: BasePart
local amuletCounter: BasePart
local fusionCounter: BasePart
local board: BasePart
local podium: { BasePart } = {}

-- `cframe` é o centro da face de baixo, para tudo ficar apoiado no chão.
local function block(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = cframe * CFrame.new(0, size.Y / 2, 0)
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function label(part: BasePart, face: Enum.NormalId, text: string): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 20
	gui.Parent = part
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.BackgroundTransparency = 1
	textLabel.TextScaled = true
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.TextStrokeTransparency = 0
	textLabel.Text = text
	textLabel.Parent = gui
	return textLabel
end

-- Balcão com letreiro na parede da frente. O cliente abre a janela ao ver o botão `{name}Prompt`.
local function buildCounter(
	parent: Instance,
	name: string,
	x: number,
	color: Color3,
	title: string,
	action: string,
	distance: number
): BasePart
	local counter = block(parent, `{name}Counter`, Vector3.new(14, 4, 4), CFrame.new(x, 0, 8), color)
	local sign = block(parent, `{name}Sign`, Vector3.new(14, 4, 1), CFrame.new(x, 10, 4), color)
	label(sign, Enum.NormalId.Back, title)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = `{name}Prompt`
	prompt.ActionText = action
	prompt.ObjectText = title
	prompt.MaxActivationDistance = distance
	prompt.RequiresLineOfSight = false
	prompt.Parent = counter
	return counter
end

local function buildPlaza(parent: Instance)
	local width, depth = WorldConfig.plazaWidth, WorldConfig.plazaDepth
	local half = width / 2
	local height, corridorHalf = WorldConfig.wallHeight, WorldConfig.corridorWidth / 2

	block(parent, "Floor", Vector3.new(width, FLOOR_THICKNESS, depth), CFrame.new(0, -FLOOR_THICKNESS, depth / 2), COLORS.plaza)

	local outer = half + WALL_THICKNESS / 2
	block(parent, "WallLeft", Vector3.new(WALL_THICKNESS, height, depth), CFrame.new(-outer, 0, depth / 2), COLORS.wall)
	block(parent, "WallRight", Vector3.new(WALL_THICKNESS, height, depth), CFrame.new(outer, 0, depth / 2), COLORS.wall)
	block(
		parent,
		"WallBack",
		Vector3.new(width, height, WALL_THICKNESS),
		CFrame.new(0, 0, depth + WALL_THICKNESS / 2),
		COLORS.wall
	)
	-- Frente: duas paredes, com a entrada do corredor no meio.
	local corridorOuter = corridorHalf + WALL_THICKNESS
	local frontWidth = half - corridorOuter
	for _, side in { -1, 1 } do
		block(
			parent,
			"WallFront",
			Vector3.new(frontWidth, height, WALL_THICKNESS),
			CFrame.new(side * (corridorOuter + frontWidth / 2), 0, -WALL_THICKNESS / 2),
			COLORS.wall
		)
	end

	local line = block(
		parent,
		"SafeLine",
		Vector3.new(WorldConfig.corridorWidth, 0.1, 2),
		CFrame.new(0, 0, 0),
		COLORS.line
	)
	line.Material = Enum.Material.Neon
	line.CanCollide = false

	shopCounter = buildCounter(parent, "Shop", 54, COLORS.shop, "LOJA", "Vender", EconomyConfig.shopDistance)
	amuletCounter =
		buildCounter(parent, "Amulet", 78, COLORS.amulets, "AMULETOS", "Ver amuletos", DiamondConfig.shopDistance)
	fusionCounter = buildCounter(parent, "Fusion", 102, COLORS.fusion, "FUSÃO", "Fundir", EconomyConfig.shopDistance)

	board = block(parent, "BoardVelocidade", BOARD_SIZE, CFrame.new(BOARD_POSITION), COLORS.board)
	for place, step in PODIUM_STEPS do
		podium[place] = block(
			parent,
			`PodiumStep{place}`,
			Vector3.new(PODIUM_WIDTH, step.height, PODIUM_WIDTH),
			CFrame.new(BOARD_POSITION.X + step.x, 0, PODIUM_Z),
			COLORS.board
		)
		label(podium[place], Enum.NormalId.Back, `{place}º`)
	end
end

local function buildCorridor(parent: Instance)
	local width, length = WorldConfig.corridorWidth, WorldConfig.regionLength
	local height = WorldConfig.wallHeight

	for regionId, region in RegionConfig do
		local folder = Instance.new("Folder")
		folder.Name = `Region{regionId}`
		folder.Parent = parent

		local startZ = -(regionId - 1) * length
		local centerZ = startZ - length / 2
		local color = COLORS.regions[regionId] or COLORS.plaza
		block(
			folder,
			"Floor",
			Vector3.new(width, FLOOR_THICKNESS, length),
			CFrame.new(0, -FLOOR_THICKNESS, centerZ),
			color
		)
		for _, side in { -1, 1 } do
			block(
				folder,
				"Wall",
				Vector3.new(WALL_THICKNESS, height, length),
				CFrame.new(side * (width + WALL_THICKNESS) / 2, 0, centerZ),
				color:Lerp(Color3.new(), 0.35)
			)
		end

		-- Faixa alta com o nome, na entrada da região. Não bloqueia a passagem.
		local banner =
			block(folder, "Banner", Vector3.new(width, 8, 1), CFrame.new(0, height - 8, startZ - 5), COLORS.wall)
		label(banner, Enum.NormalId.Back, `{regionId}. {region.name}`)

		for index, cframe in WorldService.getEggCFrames(regionId) do
			local nest = block(folder, `Nest{index}`, Vector3.new(5, 0.2, 5), cframe, COLORS.nest)
			nest.CanCollide = false
		end
		local guardianNest = block(
			folder,
			"GuardianNest",
			Vector3.new(14, 0.2, 14),
			WorldService.getGuardianCFrame(regionId),
			COLORS.guardianNest
		)
		guardianNest.CanCollide = false
	end

	local endZ = -#RegionConfig * length
	block(
		parent,
		"EndWall",
		Vector3.new(width + WALL_THICKNESS * 2, height, WALL_THICKNESS),
		CFrame.new(0, 0, endZ - WALL_THICKNESS / 2),
		COLORS.wall
	)

	nightWall = block(
		parent,
		"NightWall",
		Vector3.new(width, height, WALL_THICKNESS),
		CFrame.new(0, 0, -WALL_THICKNESS / 2),
		COLORS.night
	)
end

-- Foto e nome do dono, flutuando acima do telhado.
local function createPhoto(model: Model): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Name = "OwnerPhoto"
	gui.Adornee = model.PrimaryPart
	gui.Size = UDim2.fromScale(9, 11)
	gui.StudsOffsetWorldSpace = Vector3.yAxis * (BARN.wallHeight + BARN.roofRise + 8)
	gui.LightInfluence = 0
	gui.MaxDistance = 250
	gui.Enabled = false
	local image = Instance.new("ImageLabel")
	image.Name = "Photo"
	image.Size = UDim2.fromScale(1, 9 / 11)
	image.BackgroundColor3 = COLORS.board
	image.Parent = gui
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = image
	local border = Instance.new("UIStroke")
	border.Color = Color3.new(1, 1, 1)
	border.Thickness = 3
	border.Parent = image
	local name = Instance.new("TextLabel")
	name.Name = "OwnerName"
	name.Position = UDim2.fromScale(0, 9 / 11)
	name.Size = UDim2.fromScale(1, 2 / 11)
	name.BackgroundTransparency = 1
	name.TextScaled = true
	name.Font = Enum.Font.GothamBold
	name.TextColor3 = Color3.new(1, 1, 1)
	name.TextStrokeTransparency = 0
	name.Parent = gui
	gui.Parent = model
	return gui
end

local function showPhoto(base: Base, owner: Player?)
	base.photo.Enabled = owner ~= nil
	if owner then
		(base.photo :: any).Photo.Image = `rbxthumb://type=AvatarHeadShot&id={owner.UserId}&w=150&h=150`;
		(base.photo :: any).OwnerName.Text = owner.DisplayName
	end
end

-- Paredes nos lados e no fundo, frente aberta e telhado de duas águas.
local function buildBarn(parent: Instance, center: CFrame)
	local halfWidth = WorldConfig.baseWidth / 2
	local wall, rise = BARN.wallHeight, BARN.roofRise
	local backZ = BARN.centerZ + BARN.depth / 2
	local frontZ = BARN.centerZ - BARN.depth / 2

	block(
		parent,
		"BarnBack",
		Vector3.new(WorldConfig.baseWidth, wall, 1),
		center * CFrame.new(0, 0, backZ - 0.5),
		COLORS.temple
	)

	local slope = math.atan2(rise, halfWidth)
	local roofLength = math.sqrt(rise ^ 2 + halfWidth ^ 2) + BARN.roofOverhang
	for _, side in { -1, 1 } do
		block(
			parent,
			"BarnWall",
			Vector3.new(1, wall, BARN.depth),
			center * CFrame.new(side * (halfWidth - 0.5), 0, BARN.centerZ),
			COLORS.temple
		)
		-- Cada água do telhado desce do topo para o lado.
		block(
			parent,
			"BarnRoof",
			Vector3.new(roofLength, 1, BARN.depth + 2),
			center
				* CFrame.new(0, wall + rise, BARN.centerZ)
				* CFrame.Angles(0, 0, -side * slope)
				* CFrame.new(side * roofLength / 2, 0, 0),
			COLORS.roof
		)
		-- Triângulos que fecham o telhado na frente e no fundo.
		for _, z in { frontZ + 0.5, backZ - 0.5 } do
			local gable = Instance.new("WedgePart")
			gable.Name = "BarnGable"
			gable.Anchored = true
			gable.Size = Vector3.new(1, rise, halfWidth)
			gable.CFrame = center
				* CFrame.new(side * halfWidth / 2, wall + rise / 2, z)
				* CFrame.Angles(0, -side * math.pi / 2, 0)
			gable.Color = COLORS.temple
			gable.Material = Enum.Material.SmoothPlastic
			gable.Parent = parent
		end
	end
end

local function buildBase(parent: Instance, index: number): Base
	-- Lado a lado, de frente para o corredor. As primeiras ficam no meio,
	-- ímpares para a esquerda e pares para a direita.
	local side = if index % 2 == 1 then -1 else 1
	local x = side * (math.ceil(index / 2) - 0.5) * WorldConfig.baseSpacing
	local center = CFrame.new(x, 0, WorldConfig.plazaDepth - WorldConfig.baseDepth / 2)

	local model = Instance.new("Model")
	model.Name = `Base{index}`

	local floorSize = Vector3.new(WorldConfig.baseWidth, 0.2, WorldConfig.baseDepth)
	model.PrimaryPart = block(model, "Floor", floorSize, center, COLORS.base)
	buildBarn(model, center)
	local signPart = block(
		model,
		"Sign",
		Vector3.new(14, 3, 0.5),
		center * CFrame.new(0, BARN.wallHeight + 0.5, BARN.centerZ - BARN.depth / 2 - 0.25),
		COLORS.wall
	)

	local slots = {}
	for slot = 1, MAX_SLOTS do
		local slotSide = if slot % 2 == 1 then -1 else 1
		local z = SLOT_FIRST_Z + (math.ceil(slot / 2) - 1) * SLOT_SPACING_Z
		-- Virado para o corredor central do celeiro.
		local cframe = center * CFrame.new(slotSide * SLOT_SIDE_X, 0, z) * CFrame.Angles(0, slotSide * math.pi / 2, 0)
		local pad = block(model, `Slot{slot}`, Vector3.new(6, 0.5, 6), cframe, COLORS.slotLocked)
		pad:SetAttribute("Slot", slot)
		table.insert(slots, pad)
	end

	-- Só o dono as vê: o cliente dele mostra a placa e desenha o botão de compra.
	for name, offset in SIGN_OFFSETS do
		local sign = block(model, name, SIGN_SIZE, center * CFrame.new(offset), COLORS.sign)
		sign.CanCollide = false
		sign.Transparency = 1
	end

	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "Spawn"
	spawnLocation.Anchored = true
	spawnLocation.CanCollide = false
	spawnLocation.Size = Vector3.new(8, 0.2, 8)
	-- Quem nasce olha para o próprio templo.
	spawnLocation.CFrame = center * CFrame.new(SPAWN_OFFSET + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, math.pi, 0)
	spawnLocation.Color = COLORS.base
	spawnLocation.Material = Enum.Material.SmoothPlastic
	spawnLocation.Duration = 0
	spawnLocation.Parent = model

	local base: Base = {
		model = model,
		center = center,
		slots = slots,
		treadmill = block(
			model,
			"Treadmill",
			Vector3.new(6, 0.8, 10),
			center * CFrame.new(TREADMILL_OFFSET),
			COLORS.treadmill
		),
		collectButton = block(
			model,
			"CollectButton",
			Vector3.new(6, 0.6, 6),
			center * CFrame.new(COLLECT_OFFSET),
			COLORS.collect
		),
		spawnLocation = spawnLocation,
		sign = label(signPart, Enum.NormalId.Front, "Base livre"),
		photo = createPhoto(model),
		owner = nil,
	}
	model.Parent = parent
	return base
end

local function findBase(player: Player): Base?
	for _, base in bases do
		if base.owner == player then
			return base
		end
	end
	return nil
end

local function showOpenSlots(base: Base, count: number)
	for slot, pad in base.slots do
		pad.Color = if slot <= count then COLORS.slotOpen else COLORS.slotLocked
	end
end

function WorldService.init()
	local map = Instance.new("Folder")
	map.Name = "Map"
	buildPlaza(map)
	buildCorridor(map)
	for index = 1, WorldConfig.baseCount do
		table.insert(bases, buildBase(map, index))
	end
	WorldService.setWallClosed(false)
	map.Parent = Workspace
end

function WorldService.playerReady(player: Player)
	for _, base in bases do
		if not base.owner then
			base.owner = player
			base.model:SetAttribute("OwnerUserId", player.UserId)
			base.sign.Text = player.DisplayName
			showPhoto(base, player)
			player.RespawnLocation = base.spawnLocation
			showOpenSlots(base, EconomyConfig.startSlots)
			WorldService.sendToBase(player)
			return
		end
	end
	warn(`[WorldService] sem base livre para {player.Name}: o limite do servidor deve ser {WorldConfig.baseCount}`)
end

function WorldService.playerRemoving(player: Player)
	local base = findBase(player)
	if base then
		base.owner = nil
		base.model:SetAttribute("OwnerUserId", nil)
		base.sign.Text = "Base livre"
		showPhoto(base, nil)
		showOpenSlots(base, 0)
	end
end

function WorldService.getBase(player: Player): Model?
	local base = findBase(player)
	return base and base.model
end

-- Centro do topo do slot, virado para o meio do celeiro.
function WorldService.getSlotCFrame(player: Player, slot: number): CFrame?
	local base = findBase(player)
	local pad = base and base.slots[slot]
	return pad and pad.CFrame * CFrame.new(0, pad.Size.Y / 2, 0)
end

function WorldService.setOpenSlots(player: Player, count: number)
	local base = findBase(player)
	if base then
		showOpenSlots(base, count)
	end
end

function WorldService.getTreadmill(player: Player): BasePart?
	local base = findBase(player)
	return base and base.treadmill
end

function WorldService.getCollectButton(player: Player): BasePart?
	local base = findBase(player)
	return base and base.collectButton
end

function WorldService.getShopCounter(): BasePart
	return shopCounter
end

function WorldService.getAmuletCounter(): BasePart
	return amuletCounter
end

function WorldService.getFusionCounter(): BasePart
	return fusionCounter
end

-- No chão, virado para a saída, com espaço livre atrás.
function WorldService.getGuardianCFrame(regionId: number): CFrame
	local side = if RegionConfig[regionId].eggSide == "Left" then -1 else 1
	local z = -((regionId - 1) * WorldConfig.regionLength + WorldConfig.guardianOffsetInRegion)
	local position = Vector3.new(side * WorldConfig.guardianSideOffset, 0, z)
	return CFrame.lookAt(position, position + Vector3.zAxis)
end

-- Em arco ao redor do guardião, no chão, sem ovos atrás dele.
function WorldService.getEggCFrames(regionId: number): { CFrame }
	local guardian = WorldService.getGuardianCFrame(regionId)
	local count = RegionConfig[regionId].eggCount
	local arc = math.rad(WorldConfig.eggArcDegrees)
	local cframes = {}
	for index = 1, count do
		local progress = if count > 1 then (index - 1) / (count - 1) else 0.5
		local angle = (progress - 0.5) * arc
		table.insert(cframes, guardian * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -WorldConfig.eggRadius))
	end
	return cframes
end

-- O mesmo lugar para todos os novatos: cada um só vê o próprio ovo.
function WorldService.getTutorialEggCFrame(regionId: number): CFrame
	return WorldService.getGuardianCFrame(regionId) * CFrame.new(0, 0, -WorldConfig.tutorialEggRadius)
end

-- Ponto qualquer do chão da região, a pelo menos `margin` das bordas.
function WorldService.getRandomPoint(regionId: number, margin: number): Vector3
	local side = WorldConfig.corridorWidth / 2 - margin
	local depth = rng:NextNumber(margin, WorldConfig.regionLength - margin)
	return Vector3.new(rng:NextNumber(-side, side), 0, -(regionId - 1) * WorldConfig.regionLength - depth)
end

function WorldService.isInSafeZone(position: Vector3): boolean
	return position.Z >= 0
end

function WorldService.getBoard(): BasePart
	return board
end

function WorldService.getPodium(): { BasePart }
	return podium
end

function WorldService.setWallClosed(closed: boolean)
	nightWall.CanCollide = closed
	nightWall.Transparency = if closed then 0 else 1
end

function WorldService.sendToBase(player: Player)
	local base = findBase(player)
	local character = player.Character
	if base and character then
		character:PivotTo(base.spawnLocation.CFrame * CFrame.new(0, 3.5, 0))
	end
end

return WorldService
