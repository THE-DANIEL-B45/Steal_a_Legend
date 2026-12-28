--!strict
-- Os três pilares gregos do pódio, de ouro, prata e bronze, sobre um estrado de mármore (PodiumConfig).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PodiumConfig = require(ReplicatedStorage.Shared.Config.PodiumConfig)

local STAGE = { size = Vector3.new(23.6, 0.5, 8), step = 0.9 } -- estrado de dois degraus
local FLUTES = 14 -- gomos do fuste
local SHAFT = 2.8 -- largura do fuste
local TOP = 4.8 -- lado do bloco onde o avatar pisa
local MEDAL = 2.3
local SIDEWAYS = CFrame.Angles(0, 0, math.pi / 2) -- põe o cilindro em pé
local FORWARD = CFrame.Angles(0, math.pi / 2, 0) -- vira o cilindro para a frente

local PodiumPillars = {}

local function add(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Shape = shape or Enum.PartType.Block
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- Só enfeite: quem segura o jogador são o fuste e os blocos.
local function decorate(part: Part, reflectance: number): Part
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Reflectance = reflectance
	return part
end

local function addMedal(parent: Instance, frame: CFrame, place: number, metal: PodiumConfig.Metal)
	local cylinder = Enum.PartType.Cylinder
	decorate(add(parent, "Medal", Vector3.new(0.3, MEDAL, MEDAL), frame * FORWARD, metal.dark, cylinder), 0)
	decorate(add(parent, "Medal", Vector3.new(0.4, MEDAL - 0.4, MEDAL - 0.4), frame * FORWARD, metal.light, cylinder), 0)
	-- Coroa de louros, aberta em cima.
	for _, side in { -1, 1 } do
		for index = 0, 5 do
			local angle = math.rad(-82 + index * 27)
			local at = frame
				* CFrame.new(side * math.cos(angle) * (MEDAL / 2 + 0.12), math.sin(angle) * (MEDAL / 2 + 0.12), 0.12)
				* CFrame.Angles(0, 0, side * (angle - math.rad(24)))
			local color = if index % 2 == 0 then metal.light else metal.base
			decorate(add(parent, "Laurel", Vector3.new(0.24, 0.66, 0.2), at, color), 0)
		end
	end
	local plate = decorate(add(parent, "Number", Vector3.new(MEDAL, MEDAL, 0.05), frame * CFrame.new(0, 0, 0.21), metal.light), 0)
	plate.Transparency = 1
	plate.CastShadow = false
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.Parent = plate
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.66, 0.66)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = metal.dark:Lerp(Color3.new(), 0.35)
	label.Text = `{place}º`
	label.Parent = gui
end

-- `floor`: centro da base, com a frente em +Z. Devolve o bloco onde o avatar pisa.
local function buildPillar(parent: Instance, floor: CFrame, height: number, place: number, metal: PodiumConfig.Metal): Part
	local shine = if place == 1 then 0.1 else 0.06
	local function box(name: string, width: number, tall: number, bottom: number, color: Color3): Part
		local part = add(parent, name, Vector3.new(width, tall, width), floor * CFrame.new(0, bottom + tall / 2, 0), color)
		part.Reflectance = shine
		return part
	end
	local function disc(width: number, tall: number, bottom: number, color: Color3)
		local at = floor * CFrame.new(0, bottom + tall / 2, 0) * SIDEWAYS
		decorate(add(parent, "Ring", Vector3.new(tall, width, width), at, color, Enum.PartType.Cylinder), shine)
	end

	-- Base
	box("Plinth", 4.6, 0.6, 0, metal.dark)
	disc(4.4, 0.4, 0.6, metal.light)
	disc(3.8, 0.25, 1, metal.dark)
	disc(4, 0.3, 1.25, metal.base)

	-- Fuste canelado
	local bottom, top = 1.55, height - 1.95
	local middle, length = (bottom + top) / 2, top - bottom
	local shaft = add(
		parent,
		"Shaft",
		Vector3.new(length, SHAFT, SHAFT),
		floor * CFrame.new(0, middle, 0) * SIDEWAYS,
		metal.dark,
		Enum.PartType.Cylinder
	)
	shaft.Reflectance = shine
	for index = 1, FLUTES do
		local angle = index / FLUTES * math.pi * 2
		local at = floor * CFrame.new(math.cos(angle) * SHAFT / 2, middle, math.sin(angle) * SHAFT / 2) * SIDEWAYS
		decorate(add(parent, "Flute", Vector3.new(length, 0.5, 0.5), at, metal.base, Enum.PartType.Cylinder), shine)
	end

	-- Capitel jônico: anéis, volutas e o bloco de cima
	disc(3.6, 0.25, top, metal.light)
	disc(4, 0.4, top + 0.25, metal.base)
	local scroll = floor * CFrame.new(0, top + 0.95, 0)
	decorate(add(parent, "Capital", Vector3.new(4.2, 0.8, 3.7), scroll * CFrame.new(0, 0.1, 0), metal.base), shine)
	for _, side in { -1, 1 } do
		local at = scroll * CFrame.new(side * 2.05, -0.15, 0) * FORWARD
		decorate(add(parent, "Volute", Vector3.new(3.9, 1.5, 1.5), at, metal.base, Enum.PartType.Cylinder), shine)
		decorate(add(parent, "Volute", Vector3.new(4, 1, 1), at, metal.dark, Enum.PartType.Cylinder), 0)
		decorate(add(parent, "Volute", Vector3.new(4.1, 0.5, 0.5), at, metal.light, Enum.PartType.Cylinder), 0)
	end
	local step = box(`PodiumStep{place}`, TOP, 0.5, height - 0.5, metal.light)
	addMedal(parent, floor * CFrame.new(0, middle, SHAFT / 2 + 0.35), place, metal)
	return step
end

-- `floor`: chão no meio do pódio, com a frente em +Z. Devolve onde pisam o 1º, o 2º e o 3º.
function PodiumPillars.build(parent: Instance, floor: CFrame): { BasePart }
	local model = Instance.new("Model")
	model.Name = "Podium"
	local marble = PodiumConfig.marble
	local size, step = STAGE.size, STAGE.step
	local wide = size + Vector3.new(step * 2, 0, step * 2)
	add(model, "Stage", wide, floor * CFrame.new(0, size.Y / 2, 0), marble.dark)
	add(model, "Stage", size, floor * CFrame.new(0, size.Y * 1.5, 0), marble.base)

	local steps: { BasePart } = {}
	for place, config in PodiumConfig.places do
		local base = floor * CFrame.new(config.x, size.Y * 2, 0)
		steps[place] = buildPillar(model, base, config.height - size.Y * 2, place, config.metal)
	end
	model.Parent = parent
	return steps
end

return PodiumPillars
