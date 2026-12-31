--!strict
-- Constrói o mapa e responde onde fica cada coisa. O corredor e a praça são blocos; templos, slots,
-- esteiras e lojas são modelos da artista (Scenery), com caixas invisíveis para a colisão.
--
-- Eixos: a linha segura fica em Z = 0. A praça ocupa Z positivo e o corredor, Z negativo.
-- O chão fica em Y = 0. Para quem entra no corredor, esquerda é X negativo.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage.Shared.Config
local CliffConfig = require(Config.CliffConfig)
local EconomyConfig = require(Config.EconomyConfig)
local RegionConfig = require(Config.RegionConfig)
local SceneryConfig = require(Config.SceneryConfig)
local SpeedConfig = require(Config.SpeedConfig)
local StoreConfig = require(Config.StoreConfig)
local Stretches = require(ReplicatedStorage.Shared.Stretches)
local TextStyle = require(ReplicatedStorage.Shared.TextStyle)
local WorldConfig = require(Config.WorldConfig)

local BoardFrame = require(script.Parent.BoardFrame)
local Cliffs = require(script.Parent.Cliffs)
local PodiumPillars = require(script.Parent.PodiumPillars)
local Scenery = require(script.Parent.Scenery)
local isNear = require(script.Parent.Parent.Base.isNear)
local slotLayout = require(script.Parent.slotLayout)

local FLOOR_THICKNESS = 2
local SCALE = WorldConfig.templeScale
local WIDE = WorldConfig.templeWidthScale
local TEMPLE_SCALE = Vector3.new(WIDE, SCALE, SCALE)
local WALL_THICKNESS = 4
local MAX_SLOTS = EconomyConfig.slotUpgrades[#EconomyConfig.slotUpgrades].slots + StoreConfig.extraSlots

local COLORS = {
	plaza = Color3.fromRGB(84, 151, 34), -- a cor média da grama
	temple = Color3.fromRGB(235, 226, 200),
	slot = Color3.fromRGB(120, 170, 220),
	showcase = Color3.fromRGB(150, 85, 230),
	gift = Color3.fromRGB(235, 185, 60),
	treadmill = Color3.fromRGB(50, 50, 55),
	collect = Color3.fromRGB(60, 200, 80),
	autoCollect = { -- de baixo para cima
		Color3.fromRGB(150, 215, 255),
		Color3.fromRGB(20, 90, 190),
		Color3.fromRGB(45, 150, 255),
	},
	sign = Color3.fromRGB(120, 82, 48),
	board = Color3.fromRGB(35, 38, 48),
	line = Color3.fromRGB(80, 255, 120),
	nest = Color3.fromRGB(110, 80, 50),
	night = Color3.fromRGB(30, 30, 60),
}

-- Medidas dentro da base: X para a direita, Z negativo para a frente (corredor).
-- As que têm SCALE ou WIDE (só a largura) estão no tamanho do arquivo da artista.
-- O templo é um pouco mais alto que a praça, para os dois chãos não piscarem.
local TEMPLE_OFFSET = CFrame.new(0, 0.2, -7)
-- Dentro do templo, com a origem do arquivo da artista. O pátio vai até a escada; atrás dela fica o templo.
local YARD_FRONT_Z = -25 * SCALE
local TEMPLE_FRONT_Z = -11 * SCALE
local STAIRS = { width = 8.2 * WIDE, frontZ = -14 * SCALE, backZ = -9 * SCALE }
local TEMPLE_HEIGHT = 3 * SCALE
-- Painel para o corredor. Sobram uns 8 studs entre a esteira e o templo.
local TREADMILL_OFFSET = CFrame.new(-15, 0, -29) * CFrame.Angles(0, math.pi, 0)
local BELT = { center = Vector3.new(0, 0, -0.3), size = Vector3.new(5, 0.7, 8.8) }
local CONSOLE = { center = Vector3.new(0, 0, 4.8), size = Vector3.new(6, 5, 1.4) }
-- Afastado da placa do templo, para não parecer parte dela.
local COLLECT_OFFSET = CFrame.new(9 * WIDE, 0, -20 * SCALE)
local COLLECT_ART = CFrame.new(9 * WIDE, 0, -18 * SCALE) -- onde ele está no modelo
local COLLECT_SIZE = Vector3.new(6, 0.55, 6) * TEMPLE_SCALE
-- Camadas que cobrem o botão verde da artista, de quem tem a Coleta Automática. Lado e altura.
local AUTO_COLLECT_LAYERS = { Vector2.new(6.9, 0.2) * SCALE, Vector2.new(6.3, 0.6) * SCALE, Vector2.new(5.5, 0.64) * SCALE }
local AUTO_COLLECT_IMAGE = "rbxassetid://104524954351557" -- dinheiro azul
-- No meio do círculo, entre a esteira e o botão de coleta.
local SPAWN_OFFSET = CFrame.new(0, 0.4 * SCALE, -20 * SCALE)
-- Placas de upgrade da artista. A da esteira ficava atrás dela, que agora é alta: foi para o lado de fora,
-- virada para o círculo e atrás do painel. A do templo tem os pés altos, por causa dos arbustos na frente dela.
-- O dono vê o botão de compra na frente do quadro.
local SIGN_BOARD = { size = Vector3.new(5.2 * WIDE, 3.2 * SCALE, 0.1), height = 1.25 * SCALE, front = -0.45 * SCALE }
local TEMPLE_SIGN_LIFT = 1.4 * SCALE -- SIGN_LIFT em tools/exportar_cenario.py
local SIGN_OFFSETS = {
	TreadmillSign = CFrame.new(-21.7, 0, -23) * CFrame.Angles(0, -math.pi / 2, 0),
	TempleSign = CFrame.new(9 * WIDE, TEMPLE_SIGN_LIFT, -11.94 * SCALE),
}
-- Slot de destaque, na frente do pátio e do lado do botão de coleta: à direita de quem sai do templo.
local SHOWCASE_OFFSET = CFrame.new(16, 0, -42.25)
local GIFT_OFFSET = CFrame.new(-16, 0, -42.25) -- o do ovo de presente, do outro lado do caminho
local PEDESTAL_SCALE = SceneryConfig.pedestalScale
local SHOWCASE_STEP = Vector3.new(7.4 * PEDESTAL_SCALE, 1, 7.4 * PEDESTAL_SCALE) -- degrau embaixo dele
local SLOT_SIZE = Vector3.new(6, 0.5, 6) -- da artista
local SHOWCASE_FRAME = "PassFrame6" -- a moldura roxa dos slots do passe
local GIFT_FRAME = "Frame6"
local TREADMILL_SIGN_ART = CFrame.new(-9 * WIDE, 0, -11.94 * SCALE) -- onde ela está no modelo
-- Foto e nome do dono acima da entrada, por estágio do templo.
local OWNER_SIZE = Vector2.new(10, 6.5) * SCALE
local OWNER_HEIGHTS = { 16, 16, 18, 17.5, 17.5, 17.5 }
local OWNER_Z = -12 * SCALE
-- Placar de Velocidade, na parede da frente, à esquerda da entrada do corredor, e o pódio diante dele.
local BOARD_SIZE = Vector3.new(24, 18, 1)
local BOARD_POSITION = Vector3.new(-105, 18, 0.5) -- acima da cabeça de quem está no pódio
local PODIUM_Z = 6

-- As três lojas, encostadas na parede da frente. O modelo fica de frente para a praça.
type Shop = {
	name: string,
	scenery: string,
	x: number,
	title: string,
	colors: { Color3 },
}
local SHOPS: { Shop } = {
	{
		name = "Shop",
		scenery = "loja",
		x = 98,
		title = "SHOP",
		colors = { Color3.fromRGB(255, 236, 170), Color3.fromRGB(240, 160, 70) },
	},
	{
		name = "Amulet",
		scenery = "amuletos",
		x = 122,
		title = "AMULETS",
		colors = { Color3.fromRGB(230, 200, 255), Color3.fromRGB(150, 90, 230) },
	},
	{
		name = "Fusion",
		scenery = "fusao",
		x = 146,
		title = "FUSION",
		colors = { Color3.fromRGB(190, 255, 240), Color3.fromRGB(60, 200, 190) },
	},
}
-- Pedras da praça: sorteadas sempre iguais, longe do caminho do corredor, das lojas e do pódio.
local ROCK_SEED = 7
local ROCK_AREA = { minZ = 15, maxZ = 58, clearHalfWidth = 74, wallMargin = 4, spacing = 9 }
local SHOP_Z = 5
local SHOP_SIZE = Vector3.new(10.5, 9, 7.5) -- colisão; a borda do estrado fica de fora
local SHOP_TITLE_HEIGHT = 14.5
local SHOP_RING_Z = 16.5 -- centro do aro, na frente do balcão

type Base = {
	model: Model,
	center: CFrame,
	slots: { BasePart }, -- só os abertos ficam no modelo
	showcase: BasePart, -- slot de destaque: TempleService põe nele a criatura mais rara do dono
	gift: Model, -- pedestal do ovo de presente; só fica na base de quem tem um
	templeCenter: CFrame, -- origem do templo da artista
	temple: Folder?, -- estágio atual: modelo, colisão e molduras dos slots
	templeKey: string?,
	treadmill: BasePart,
	treadmillArt: Model?,
	collectButton: BasePart,
	autoCollect: Model?,
	spawnLocation: SpawnLocation,
	ownerSign: BillboardGui,
	owner: Player?,
}

local WorldService = {}

local rng = Random.new()

local bases: { Base } = {}
local nightWall: BasePart
local shopRings: { [string]: BasePart } = {}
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

-- Peça invisível de colisão; aparece se o modelo da artista não carregou.
local function collider(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, hidden: boolean): Part
	local part = block(parent, name, size, cframe, color)
	part.Transparency = if hidden then 1 else 0
	part.CastShadow = not hidden
	return part
end

-- Texto solto no ar. Não fica no modelo, para o Roblox poder traduzi-lo.
local function createBillboard(name: string, adornee: BasePart, size: UDim2, offset: Vector3): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Name = name
	gui.Adornee = adornee
	gui.Size = size
	gui.StudsOffsetWorldSpace = offset
	gui.LightInfluence = 0
	gui.MaxDistance = 250
	return gui
end

-- O aro na frente dela só marca o lugar: client/World/ShopRings o desenha e abre a janela de quem pisa nele.
local function buildShop(parent: Instance, shop: Shop)
	local art = Scenery.place(shop.scenery, CFrame.new(shop.x, 0, SHOP_Z) * CFrame.Angles(0, math.pi, 0), parent)
	local counter = collider(
		parent,
		`{shop.name}Counter`,
		SHOP_SIZE,
		CFrame.new(shop.x, 0, SHOP_Z),
		shop.colors[2],
		art ~= nil
	)
	local height = SHOP_TITLE_HEIGHT - SHOP_SIZE.Y / 2
	local gui = createBillboard("Title", counter, UDim2.fromScale(12, 2.6), Vector3.new(0, height, 0))
	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 1)
	title.TextScaled = true
	title.Text = shop.title
	TextStyle.apply(title, shop.colors)
	title.Parent = gui
	gui.Parent = counter

	local width = EconomyConfig.shopRingRadius * 2
	local ring = block(parent, `{shop.name}Ring`, Vector3.new(width, 0.2, width), CFrame.new(shop.x, 0, SHOP_RING_Z), shop.colors[2])
	ring.Transparency = 1
	ring.CanCollide, ring.CanTouch, ring.CanQuery, ring.CastShadow = false, false, false, false
	ring:SetAttribute("Shop", shop.name)
	CollectionService:AddTag(ring, "ShopRing")
	shopRings[shop.name] = ring
end

local function addTexture(part: BasePart, face: Enum.NormalId, image: string, tileU: number, tileV: number): Texture
	local texture = Instance.new("Texture")
	texture.Face = face
	texture.Texture = image
	texture.StudsPerTileU, texture.StudsPerTileV = tileU, tileV
	texture.Parent = part
	return texture
end

local function addGrass(part: BasePart)
	local tile, tint = SceneryConfig.grassTile, SceneryConfig.grassTint
	local texture = addTexture(part, Enum.NormalId.Top, SceneryConfig.grassTexture, tile, tile)
	texture.Color3 = Color3.fromRGB(tint[1], tint[2], tint[3])
end

-- Onde client/Life põe um enfeite grande ou um lago.
local function getClear(theme: CliffConfig.Theme, startZ: number): { Cliffs.Clear }
	local clear: { Cliffs.Clear } = {}
	for _, spot in theme.clear or {} do
		-- Os enfeites da região se repetem em dois trechos.
		for stretch = 1, if theme.seam then Stretches.count else 1 do
			if not theme.seam or Stretches.has(stretch, theme.seam, spot.z) then
				local z = startZ + spot.z + (if theme.seam then Stretches.getShift(stretch) else 0)
				table.insert(clear, { position = Vector3.new(spot.x, 0, z), radius = spot.radius, ledges = true })
			end
		end
	end
	return clear
end

local function buildRocks(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Rocks"
	folder.Parent = parent
	local random = Random.new(ROCK_SEED)
	local kinds = #Scenery.getData("pedras").pieces
	local maxX = WorldConfig.plazaWidth / 2 - ROCK_AREA.wallMargin
	local placed: { Vector3 } = {}
	for _ = 1, SceneryConfig.rockGroups * 20 do
		if #placed == SceneryConfig.rockGroups then
			break
		end
		local side = if random:NextNumber() < 0.5 then -1 else 1
		local position = Vector3.new(
			side * random:NextNumber(ROCK_AREA.clearHalfWidth, maxX),
			0,
			random:NextNumber(ROCK_AREA.minZ, ROCK_AREA.maxZ)
		)
		local free = true
		for _, zone in getClear(CliffConfig.safe, 0) do
			free = free and (zone.position - position).Magnitude >= zone.radius
		end
		for _, shop in SHOPS do
			local ring = Vector3.new(shop.x, 0, SHOP_RING_Z)
			free = free and (ring - position).Magnitude >= EconomyConfig.shopRingRadius + 4
		end
		for _, other in placed do
			free = free and (other - position).Magnitude >= ROCK_AREA.spacing
		end
		if free then
			table.insert(placed, position)
			local cframe = CFrame.new(position) * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
			local piece = `Rock{(#placed - 1) % kinds + 1}`
			Scenery.placePiece("pedras", piece, cframe, folder, SceneryConfig.rockScale)
		end
	end
end

local function buildPlaza(parent: Instance)
	local width, depth = WorldConfig.plazaWidth, WorldConfig.plazaDepth
	local half = width / 2
	local corridorHalf = WorldConfig.corridorWidth / 2

	local floorSize = Vector3.new(width, FLOOR_THICKNESS, depth)
	local floor = block(parent, "Floor", floorSize, CFrame.new(0, -FLOOR_THICKNESS, depth / 2), COLORS.plaza)
	addGrass(floor)
	buildRocks(parent)

	local clear = getClear(CliffConfig.safe, 0)
	table.insert(clear, { position = Vector3.new(BOARD_POSITION.X, 0, 0), radius = 16 })
	for _, shop in SHOPS do
		table.insert(clear, { position = Vector3.new(shop.x, 0, 0), radius = 9 })
	end
	for _, x in CliffConfig.waterfalls do
		table.insert(clear, { position = Vector3.new(x, 0, 0), radius = 14 })
	end
	local theme, cliffDepth = CliffConfig.safe, CliffConfig.depth
	-- `position` é o pé do penhasco e `inward`, a direção da praça.
	local function cliff(name: string, position: Vector3, inward: Vector3, length: number)
		Cliffs.build(parent, name, CFrame.lookAt(position, position + inward), length, theme, clear)
	end
	-- Os degraus de cima recuam: sem passar do canto, sobraria uma fresta.
	local sideLength = depth + cliffDepth * 2
	cliff("CliffLeft", Vector3.new(-half, 0, depth / 2), Vector3.xAxis, sideLength)
	cliff("CliffRight", Vector3.new(half, 0, depth / 2), -Vector3.xAxis, sideLength)
	cliff("CliffBack", Vector3.new(0, 0, depth), -Vector3.zAxis, width + cliffDepth * 2)
	-- Frente: dois penhascos, com a entrada do corredor no meio.
	local frontWidth = half + cliffDepth - corridorHalf
	for _, side in { -1, 1 } do
		local foot = Vector3.new(side * (corridorHalf + frontWidth / 2), 0, 0)
		local frame = CFrame.lookAt(foot, foot + Vector3.zAxis)
		Cliffs.build(parent, "CliffFront", frame, frontWidth, theme, clear, { side = side, gap = 0.5 })
	end
	for _, x in CliffConfig.waterfalls do
		Cliffs.buildWaterfall(parent, CFrame.new(x, 0, 0) * CFrame.Angles(0, math.pi, 0), theme)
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

	for _, shop in SHOPS do
		buildShop(parent, shop)
	end

	board = block(parent, "BoardVelocidade", BOARD_SIZE, CFrame.new(BOARD_POSITION), COLORS.board)
	BoardFrame.build(parent, CFrame.new(BOARD_POSITION.X, 0, BOARD_POSITION.Z), BOARD_SIZE, BOARD_POSITION.Y)
	podium = PodiumPillars.build(parent, CFrame.new(BOARD_POSITION.X, 0, PODIUM_Z))
end

-- Manchas rasas mais claras e mais escuras, para o chão não ser uma cor só. Cada tom tem a sua altura, para não piscarem.
local function buildFloorPatches(parent: Instance, centerZ: number, color: Color3, seed: number)
	local random = Random.new(seed)
	for index = 1, CliffConfig.floorPatches do
		local light = index % 2 == 0
		local size = Vector3.new(random:NextNumber(5, 14), if light then 0.05 else 0.09, random:NextNumber(4, 10))
		local x = random:NextNumber(-1, 1) * (WorldConfig.corridorWidth - size.X) / 2
		local z = centerZ + random:NextNumber(-1, 1) * (WorldConfig.regionLength - size.Z) / 2
		local shade = color:Lerp(if light then Color3.new(1, 1, 1) else Color3.new(), 0.08)
		local patch = block(parent, "FloorPatch", size, CFrame.new(x, 0, z), shade)
		patch.CanCollide, patch.CanTouch, patch.CanQuery, patch.CastShadow = false, false, false, false
	end
end

local function buildCorridor(parent: Instance)
	local width, length = WorldConfig.corridorWidth, WorldConfig.regionLength
	local height = WorldConfig.wallHeight

	for regionId in RegionConfig do
		local folder = Instance.new("Folder")
		folder.Name = `Region{regionId}`
		folder.Parent = parent

		local startZ = -(regionId - 1) * length
		local centerZ = startZ - length / 2
		local theme = CliffConfig.regions[regionId] or CliffConfig.safe
		local color = theme.floor or COLORS.plaza
		local floor = block(
			folder,
			"Floor",
			Vector3.new(width, FLOOR_THICKNESS, length),
			CFrame.new(0, -FLOOR_THICKNESS, centerZ),
			color
		)
		if regionId == 1 then
			addGrass(floor)
		elseif theme.patches then
			buildFloorPatches(folder, centerZ, color, regionId)
		end
		local clear = getClear(theme, startZ)
		for _, side in { -1, 1 } do
			-- Na última, passa do canto com o penhasco do fundo, para não sobrar uma fresta.
			local extra = if regionId == #RegionConfig then CliffConfig.depth else 0
			local foot = Vector3.new(side * width / 2, 0, centerZ - extra / 2)
			local frame = CFrame.lookAt(foot, foot - Vector3.xAxis * side)
			-- Na primeira região, a quina com a praça.
			local corner = if regionId == 1 then { side = -side, gap = 3.5 } else nil
			Cliffs.build(folder, "Cliff", frame, length + extra, theme, clear, corner)
		end

		for index, cframe in WorldService.getEggCFrames(regionId) do
			local nest = block(folder, `Nest{index}`, Vector3.new(5, 0.2, 5), cframe, COLORS.nest)
			nest.CanCollide = false
			-- Só marca o lugar: quem desenha o ninho é client/World/EggNests.
			nest.Transparency = 1
			nest:SetAttribute("RegionId", regionId)
			CollectionService:AddTag(nest, "EggNest")
		end
		-- Também só marca o lugar. A cama existe nas regiões com guardianNest em shared/Eggs.
		local bed = block(folder, "GuardianNest", Vector3.new(28, 0.2, 28), WorldService.getGuardianCFrame(regionId), COLORS.nest)
		bed.CanCollide = false
		bed.Transparency = 1
		bed:SetAttribute("RegionId", regionId)
		bed:SetAttribute("Guardian", true)
		CollectionService:AddTag(bed, "EggNest")
		folder:SetAttribute("GuardianCFrame", WorldService.getGuardianCFrame(regionId)) -- client/World/GuardianSigns
	end

	local endZ = -#RegionConfig * length
	local lastTheme = CliffConfig.regions[#RegionConfig] or CliffConfig.safe
	Cliffs.build(
		parent,
		"CliffEnd",
		CFrame.lookAt(Vector3.new(0, 0, endZ), Vector3.zero),
		width + CliffConfig.depth * 2,
		lastTheme,
		getClear(lastTheme, endZ + length)
	)

	nightWall = block(
		parent,
		"NightWall",
		Vector3.new(width, height, WALL_THICKNESS),
		CFrame.new(0, 0, -WALL_THICKNESS / 2),
		COLORS.night
	)
end

-- Foto e nome do dono. Fica na frente da fachada: sobre o telhado, o HUD e as telhas a escondiam de perto.
local function createOwnerSign(model: Model, floor: BasePart): BillboardGui
	local gui = createBillboard("OwnerSign", floor, UDim2.fromScale(OWNER_SIZE.X, OWNER_SIZE.Y), Vector3.zero)
	gui.Enabled = false
	local image = Instance.new("ImageLabel")
	image.Name = "Photo"
	image.AnchorPoint = Vector2.new(0.5, 0)
	image.Position = UDim2.fromScale(0.5, 0)
	image.Size = UDim2.fromScale(0.7, 0.7)
	image.SizeConstraint = Enum.SizeConstraint.RelativeYY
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
	name.Position = UDim2.fromScale(0, 0.73)
	name.Size = UDim2.fromScale(1, 0.27)
	name.TextScaled = true
	TextStyle.apply(name, { Color3.new(1, 1, 1), Color3.fromRGB(255, 220, 130) })
	name.Parent = gui
	gui.Parent = model
	return gui
end

local function showOwner(base: Base, owner: Player?)
	local gui = base.ownerSign :: any
	gui.Enabled = owner ~= nil
	if owner then
		gui.Photo.Image = `rbxthumb://type=AvatarHeadShot&id={owner.UserId}&w=150&h=150`
		gui.OwnerName.Text = owner.DisplayName
	end
end

-- Chão do templo, escada como rampa, colunas e paredes.
local function buildTempleColliders(parent: Instance, center: CFrame, data: Scenery.Data, hidden: boolean)
	local function box(name: string, width: number, height: number, x: number, frontZ: number, backZ: number)
		local size = Vector3.new(width, height, backZ - frontZ)
		collider(parent, name, size, center * CFrame.new(x, 0, (frontZ + backZ) / 2), COLORS.temple, hidden)
	end
	local width = WorldConfig.baseWidth
	box("TempleFloor", width, TEMPLE_HEIGHT, 0, STAIRS.backZ, (data.backZ or 25) * SCALE)
	local sideWidth = (width - STAIRS.width) / 2
	for _, side in { -1, 1 } do
		box("TempleFloor", sideWidth, TEMPLE_HEIGHT, side * (width - sideWidth) / 2, TEMPLE_FRONT_Z, STAIRS.backZ)
	end
	local ramp = Instance.new("WedgePart")
	ramp.Name = "TempleStairs"
	ramp.Anchored = true
	ramp.Size = Vector3.new(STAIRS.width, TEMPLE_HEIGHT, STAIRS.backZ - STAIRS.frontZ)
	ramp.CFrame = center * CFrame.new(0, TEMPLE_HEIGHT / 2, (STAIRS.frontZ + STAIRS.backZ) / 2)
	ramp.Color = COLORS.temple
	ramp.Transparency = if hidden then 1 else 0
	ramp.Parent = parent
	for _, item in data.boxes or {} do
		local size = Scenery.vector(item.size) * TEMPLE_SCALE
		local bottom = Scenery.vector(item.center) * TEMPLE_SCALE - Vector3.yAxis * size.Y / 2
		collider(parent, "TempleWall", size, center * CFrame.new(bottom), COLORS.temple, hidden)
	end
end

-- Leva uma peça do lugar que ela tem no modelo da artista para o lugar dela no jogo.
local function movePiece(art: Model, name: string, center: CFrame, from: CFrame, to: CFrame)
	local part = art:FindFirstChild(name)
	if part and part:IsA("BasePart") then
		part.CFrame = center * to * from:Inverse() * center:ToObjectSpace(part.CFrame)
	end
end

-- `slotCount` escolhe o templo; `openSlots` inclui os slots do passe.
local function showTemple(base: Base, slotCount: number, openSlots: number)
	local key = `{slotCount}|{openSlots}`
	if base.templeKey == key then
		return
	end
	base.templeKey = key
	if base.temple then
		base.temple:Destroy()
	end
	local stage = 1
	for index, upgrade in EconomyConfig.slotUpgrades do
		if slotCount >= upgrade.slots then
			stage = index + 1
		end
	end
	local name = `templo{stage}`
	local data = Scenery.getData(name)
	local center = base.templeCenter
	local folder = Instance.new("Folder")
	folder.Name = "Temple"
	local art = Scenery.place(name, center, folder, TEMPLE_SCALE)
	if art then
		movePiece(art, "SignTreadmill", center, TREADMILL_SIGN_ART, SIGN_OFFSETS.TreadmillSign)
		movePiece(art, "CollectButton", center, COLLECT_ART, COLLECT_OFFSET)
	end
	buildTempleColliders(folder, center, data, art ~= nil)

	local places = slotLayout(data.slots or {}, openSlots, SceneryConfig.minSlotSpacing, SCALE, SceneryConfig.slotSideOffset)
	for slot, pad in base.slots do
		local place = places[slot]
		pad.Parent = if place then base.model else nil
		if place then
			local position = center * CFrame.new(Scenery.vector(place))
			-- Virado para o corredor central do templo.
			local side = math.sign(place[1])
			pad.CFrame = position * CFrame.new(0, pad.Size.Y / 2, 0) * CFrame.Angles(0, side * math.pi / 2, 0)
			pad.Transparency = if art then 1 else 0
			-- Os do passe, sempre os últimos, são roxos.
			local kind = if slot > slotCount then "Pass" else ""
			Scenery.placePiece("slots", `{kind}Frame{stage}`, position, folder, SceneryConfig.slotScale)
			Scenery.placePiece("slots", `{kind}Number{slot}`, position, folder, SceneryConfig.slotScale)
		end
	end
	base.ownerSign.StudsOffsetWorldSpace = Vector3.new(0, OWNER_HEIGHTS[stage] * SCALE, OWNER_Z - (YARD_FRONT_Z + TEMPLE_FRONT_Z) / 2)
	folder.Parent = base.model
	base.temple = folder
end

local function showTreadmill(base: Base, level: number)
	local name = `esteira{level}`
	if base.treadmillArt and base.treadmillArt.Name == name then
		return
	end
	if base.treadmillArt then
		base.treadmillArt:Destroy()
	end
	base.treadmillArt = Scenery.place(name, base.templeCenter * TREADMILL_OFFSET, base.model)
	base.treadmill.Transparency = if base.treadmillArt then 1 else 0
end

local function showAutoCollect(base: Base, on: boolean)
	if on == (base.autoCollect ~= nil) then
		return
	elseif base.autoCollect then
		base.autoCollect:Destroy()
		base.autoCollect = nil
		return
	end
	local model = Instance.new("Model")
	model.Name = "AutoCollect"
	for index, layer in AUTO_COLLECT_LAYERS do
		local size = Vector3.new(layer.X * WIDE / SCALE, layer.Y, layer.X)
		local part = block(model, "Layer", size, base.templeCenter * COLLECT_OFFSET, COLORS.autoCollect[index])
		part.CanCollide = false
		if index == #AUTO_COLLECT_LAYERS then
			local image = Instance.new("Decal")
			image.Face = Enum.NormalId.Top
			image.Texture = AUTO_COLLECT_IMAGE
			image.Parent = part
		end
	end
	model.Parent = base.model
	base.autoCollect = model
end

-- Um degrau com a moldura de um slot em cima. Devolve a peça onde o modelo se apoia.
local function buildPedestal(parent: Instance, name: string, center: CFrame, frame: string, color: Color3): BasePart
	block(parent, `{name}Step`, SHOWCASE_STEP, center, COLORS.temple)
	local top = center * CFrame.new(0, SHOWCASE_STEP.Y, 0)
	local pad = block(parent, name, SLOT_SIZE * PEDESTAL_SCALE, top, color)
	if Scenery.placePiece("slots", frame, top, parent, PEDESTAL_SCALE) then
		pad.Transparency = 1
	end
	return pad
end

local function buildBase(parent: Instance, index: number): Base
	-- Lado a lado, de frente para o corredor. A primeira fica no meio; as outras se afastam dela,
	-- pares para a esquerda e ímpares para a direita.
	local side = if index % 2 == 0 then -1 else 1
	local x = side * math.floor(index / 2) * WorldConfig.baseSpacing
	local center = CFrame.new(x, 0, WorldConfig.baseCenterZ)
	local templeCenter = center * TEMPLE_OFFSET

	local model = Instance.new("Model")
	model.Name = `Base{index}`

	-- O pátio, que é igual em todos os estágios.
	local yardDepth = TEMPLE_FRONT_Z - YARD_FRONT_Z
	local floor = collider(
		model,
		"Floor",
		Vector3.new(WorldConfig.baseWidth, TEMPLE_OFFSET.Y, yardDepth),
		center * CFrame.new(0, 0, TEMPLE_OFFSET.Z + (YARD_FRONT_Z + TEMPLE_FRONT_Z) / 2),
		COLORS.temple,
		true
	)
	model.PrimaryPart = floor

	local slots = {}
	for slot = 1, MAX_SLOTS do
		local pad = block(model, `Slot{slot}`, SLOT_SIZE * SceneryConfig.slotScale, center, COLORS.slot)
		pad:SetAttribute("Slot", slot)
		table.insert(slots, pad)
	end

	-- Só o dono as vê: o cliente dele mostra a placa e desenha o botão de compra.
	for name, offset in SIGN_OFFSETS do
		local cframe = templeCenter * offset * CFrame.new(0, SIGN_BOARD.height, SIGN_BOARD.front)
		local sign = block(model, name, SIGN_BOARD.size, cframe, COLORS.sign)
		sign.CanCollide = false
		sign.Transparency = 1
	end

	local showcase = buildPedestal(model, "Showcase", templeCenter * SHOWCASE_OFFSET, SHOWCASE_FRAME, COLORS.showcase)
	local gift = Instance.new("Model")
	gift.Name = "GiftPedestal"
	CollectionService:AddTag(gift, "GiftPedestal") -- client/World/GiftEgg esconde o dos outros
	buildPedestal(gift, "Pad", templeCenter * GIFT_OFFSET, GIFT_FRAME, COLORS.gift)

	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "Spawn"
	spawnLocation.Anchored = true
	spawnLocation.CanCollide = false
	spawnLocation.Transparency = 1
	spawnLocation.Size = Vector3.new(6, 0.2, 6)
	-- Quem nasce olha para o próprio templo.
	spawnLocation.CFrame = templeCenter * SPAWN_OFFSET * CFrame.Angles(0, math.pi, 0)
	spawnLocation.Duration = 0
	spawnLocation.Parent = model

	local treadmillCenter = templeCenter * TREADMILL_OFFSET
	collider(model, "TreadmillConsole", CONSOLE.size, treadmillCenter * CFrame.new(CONSOLE.center), COLORS.treadmill, true)
	local base: Base = {
		model = model,
		center = center,
		templeCenter = templeCenter,
		slots = slots,
		showcase = showcase,
		gift = gift,
		treadmill = block(
			model,
			"Treadmill",
			BELT.size,
			treadmillCenter * CFrame.new(BELT.center),
			COLORS.treadmill
		),
		collectButton = block(
			model,
			"CollectButton",
			COLLECT_SIZE,
			templeCenter * COLLECT_OFFSET,
			COLORS.collect
		),
		spawnLocation = spawnLocation,
		ownerSign = createOwnerSign(model, floor),
		owner = nil,
	}
	showTreadmill(base, 1)
	showTemple(base, EconomyConfig.startSlots, 0)
	base.collectButton.Transparency = base.treadmill.Transparency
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

function WorldService.init()
	Scenery.load()
	local map = Instance.new("Folder")
	map.Name = "Map"
	buildPlaza(map)
	buildCorridor(map)
	Cliffs.publishTops()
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
			showOwner(base, player)
			player.RespawnLocation = base.spawnLocation
			WorldService.sendToBase(player)
			return
		end
	end
	warn(`[WorldService] sem base livre para {player.Name}: o limite do servidor deve ser {WorldConfig.baseCount}`)
end

function WorldService.playerRemoving(player: Player)
	local base = findBase(player)
	if base then
		WorldService.setGift(player, nil)
		base.owner = nil
		base.model:SetAttribute("OwnerUserId", nil)
		showOwner(base, nil)
		showTreadmill(base, 1)
		showTemple(base, EconomyConfig.startSlots, 0)
		showAutoCollect(base, false)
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
	return pad and pad.Parent and pad.CFrame * CFrame.new(0, pad.Size.Y / 2, 0)
end

function WorldService.getShowcaseCFrame(player: Player): CFrame?
	local base = findBase(player)
	return base and base.showcase.CFrame * CFrame.new(0, base.showcase.Size.Y / 2, 0)
end

function WorldService.setGift(player: Player, egg: Model?)
	local base = findBase(player)
	if not base then
		return
	end
	local old = base.gift:FindFirstChild("Egg")
	if old then
		old:Destroy()
	end
	if egg then
		local pad = base.gift:FindFirstChild("Pad") :: BasePart
		egg:PivotTo(pad.CFrame * CFrame.new(0, pad.Size.Y / 2, 0))
		egg.Parent = base.gift
	end
	base.gift.Parent = if egg then base.model else nil
end

function WorldService.getGiftPosition(player: Player): Vector3?
	local base = findBase(player)
	return if base and base.gift.Parent then (base.gift:FindFirstChild("Pad") :: BasePart).Position else nil
end

function WorldService.setTemple(player: Player, slotCount: number, openSlots: number)
	local base = findBase(player)
	if base then
		showTemple(base, slotCount, openSlots)
	end
end

function WorldService.setTreadmillLevel(player: Player, level: number)
	local base = findBase(player)
	if base then
		showTreadmill(base, math.clamp(level, 1, #SpeedConfig.treadmillLevels))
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

function WorldService.setAutoCollect(player: Player, on: boolean)
	local base = findBase(player)
	if base then
		showAutoCollect(base, on)
	end
end

function WorldService.isAtShop(player: Player, name: string): boolean
	return isNear(player, shopRings[name].Position, EconomyConfig.shopRingRadius + EconomyConfig.shopTolerance)
end

-- No chão, virado para a saída e um pouco para o meio do corredor.
function WorldService.getGuardianCFrame(regionId: number): CFrame
	local side = if RegionConfig[regionId].eggSide == "Left" then -1 else 1
	local z = -((regionId - 1) * WorldConfig.regionLength + WorldConfig.guardianOffsetInRegion)
	local position = Vector3.new(side * WorldConfig.guardianSideOffset, 0, z)
	return CFrame.lookAt(position, position + Vector3.zAxis)
		* CFrame.Angles(0, -side * math.rad(WorldConfig.guardianTurnDegrees), 0)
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

-- Do pátio para dentro.
function WorldService.isInBase(player: Player, position: Vector3): boolean
	local base = findBase(player)
	if not base then
		return false
	end
	local offset = base.templeCenter:PointToObjectSpace(position)
	return math.abs(offset.X) <= WorldConfig.baseWidth / 2 and offset.Z >= YARD_FRONT_Z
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
