--!strict
-- O mural dos velocistas: moldura de ouro entre duas colunas de mármore, com um frontão em cima. Só enfeite;
-- o quadro em si é de WorldService e o conteúdo, de Progress/Board.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PodiumConfig = require(ReplicatedStorage.Shared.Config.PodiumConfig)

local rgb = Color3.fromRGB
local MARBLE, SHADE = PodiumConfig.marble.base, PodiumConfig.marble.dark
local GOLD, GOLD_LIGHT = PodiumConfig.places[1].metal.base, PodiumConfig.places[1].metal.light
local BLUE = rgb(28, 70, 170)
local FLAME = rgb(255, 140, 20)
local MEDAL_IMAGE = "rbxassetid://87329254837497" -- tênis dourado
local COLUMN = 2.4 -- largura
local FLUTES = 10
local UPRIGHT = CFrame.Angles(0, 0, math.pi / 2)
local FORWARD = CFrame.Angles(0, math.pi / 2, 0)

local BoardFrame = {}

-- `floor`: chão embaixo do meio do quadro, com a frente em +Z. `size` e `bottom`: o quadro e a altura em que ele começa.
function BoardFrame.build(parent: Instance, floor: CFrame, size: Vector3, bottom: number)
	local model = Instance.new("Model")
	model.Name = "BoardFrame"
	local function add(partSize: Vector3, at: CFrame, color: Color3, shape: Enum.PartType?): Part
		local part = Instance.new("Part")
		part.Anchored = true
		part.Shape = shape or Enum.PartType.Block
		part.Size = partSize
		part.CFrame = floor * at
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.Parent = model
		return part
	end
	local function box(x: number, y: number, z: number, width: number, height: number, depth: number, color: Color3): Part
		return add(Vector3.new(width, height, depth), CFrame.new(x, y, z), color)
	end

	local top = bottom + size.Y
	local middle = bottom + size.Y / 2
	local edge = size.X / 2
	-- Moldura
	for _, side in { -1, 1 } do
		box(side * edge, middle, 0.3, 0.9, size.Y + 0.9, 1.2, GOLD).Reflectance = 0.08
		box(0, middle + side * size.Y / 2, 0.3, size.X + 0.9, 0.9, 1.2, GOLD).Reflectance = 0.08
		for _, height in { bottom, top } do
			add(Vector3.new(1.7, 1.7, 1.5), CFrame.new(side * edge, height, 0.3) * CFrame.Angles(0, 0, math.pi / 4), GOLD_LIGHT)
		end
	end
	-- Colunas
	local x = edge + 0.6 + COLUMN / 2
	for _, side in { -1, 1 } do
		local shaft = box(side * x, 0.8, 0, COLUMN + 1.6, 1.6, COLUMN + 1.6, SHADE)
		shaft.CanCollide = true
		box(side * x, 1.9, 0, COLUMN + 1, 0.6, COLUMN + 1, GOLD)
		local height = top - 2.2
		local at = CFrame.new(side * x, 2.2 + height / 2, 0)
		add(Vector3.new(height, COLUMN, COLUMN), at * UPRIGHT, SHADE, Enum.PartType.Cylinder).CanCollide = true
		for index = 1, FLUTES do
			local angle = index / FLUTES * math.pi * 2
			local out = CFrame.new(math.cos(angle) * COLUMN / 2, 0, math.sin(angle) * COLUMN / 2)
			add(Vector3.new(height, 0.52, 0.52), at * out * UPRIGHT, MARBLE, Enum.PartType.Cylinder)
		end
		for _, share in { 0.32, 0.36 } do
			add(Vector3.new(0.5, COLUMN + 0.9, COLUMN + 0.9), CFrame.new(side * x, top * share, 0) * UPRIGHT, GOLD, Enum.PartType.Cylinder)
		end
		box(side * x, top + 0.2, 0, COLUMN + 0.9, 0.6, COLUMN + 0.9, GOLD)
		box(side * x, top + 0.9, 0, COLUMN + 1.6, 0.8, COLUMN + 1.6, MARBLE)
	end
	-- Viga e frontão
	local beam = top + 1.3
	local half = x + COLUMN / 2 + 0.8
	box(0, beam + 0.7, 0, half * 2, 1.4, 3, BLUE)
	box(0, beam + 0.1, 0, half * 2 + 0.3, 0.4, 3.4, GOLD)
	box(0, beam + 1.5, 0, half * 2 + 0.6, 0.5, 3.6, MARBLE)
	for index = -7, 7 do
		add(Vector3.new(0.8, 0.8, 3.2), CFrame.new(index * 1.9, beam + 0.75, 0) * CFrame.Angles(0, 0, math.pi / 4), GOLD_LIGHT)
	end
	local base, rise = beam + 1.75, 5.6
	for _, side in { -1, 1 } do
		local wedge = Instance.new("WedgePart")
		wedge.Anchored, wedge.CanCollide, wedge.CanTouch, wedge.CanQuery = true, false, false, false
		wedge.Size = Vector3.new(1.6, rise, half)
		wedge.CFrame = floor * CFrame.new(side * half / 2, base + rise / 2, 0) * CFrame.Angles(0, -side * math.pi / 2, 0)
		wedge.Color = BLUE
		wedge.Material = Enum.Material.SmoothPlastic
		wedge.Parent = model
		local slope = math.atan2(rise, half)
		local length = math.sqrt(rise * rise + half * half)
		local at = CFrame.new(side * half / 2, base + rise / 2, 0) * CFrame.Angles(0, 0, -side * slope)
		add(Vector3.new(length + 1, 0.9, 3), at * CFrame.new(0, 0.3, 0), MARBLE)
		add(Vector3.new(length + 1.4, 0.5, 3.4), at * CFrame.new(0, 0.95, 0), GOLD)
		-- Taça com fogo em cada ponta
		box(side * half, base + 1.1, 0, 1.6, 1.4, 1.6, GOLD)
		box(side * half, base + 2, 0, 2.2, 0.5, 2.2, GOLD_LIGHT)
		local flame = add(Vector3.new(1.3, 1.3, 1.3), CFrame.new(side * half, base + 3, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), FLAME)
		flame.Material = Enum.Material.Neon
		flame.CastShadow = false
	end
	box(0, base + rise + 1.6, 0, 1.5, 1.5, 1.5, GOLD_LIGHT).CFrame *= CFrame.Angles(math.pi / 4, 0, math.pi / 4)

	-- Medalha com o tênis no meio do frontão
	local center = CFrame.new(0, base + 2.4, 0.9)
	add(Vector3.new(0.5, 4.4, 4.4), center * FORWARD, GOLD, Enum.PartType.Cylinder)
	add(Vector3.new(0.7, 3.7, 3.7), center * FORWARD, BLUE, Enum.PartType.Cylinder)
	local face = add(Vector3.new(3.3, 3.3, 0.05), center * CFrame.new(0, 0, 0.4), GOLD)
	face.Transparency = 1
	face.CastShadow = false
	local image = Instance.new("Decal")
	image.Face = Enum.NormalId.Back
	image.Texture = MEDAL_IMAGE
	image.Parent = face
	model.Parent = parent
end

return BoardFrame
