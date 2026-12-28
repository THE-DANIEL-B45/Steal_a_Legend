--!strict
-- A aura dos ovos, de Incomum para cima: o que gira em volta, brilhos, névoa, luz e, no corredor, a marca no chão
-- e o feixe que se vê de longe. O corpo do ovo é do servidor (ModelService.createEgg). As formas estão em
-- shared/Eggs e os números em EggLookConfig.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EggConfig = require(Shared:WaitForChild("Config"):WaitForChild("EggConfig"))
local EggLookConfig = require(Shared.Config:WaitForChild("EggLookConfig"))
local EggLooks = require(Shared:WaitForChild("Eggs"):WaitForChild("EggLooks"))
local EggShape = require(Shared.Eggs:WaitForChild("EggShape"))
local ModifierLook = require(Shared:WaitForChild("ModifierLook"))
local PieceBuilder = require(Shared:WaitForChild("PieceBuilder"))

local TAG = "Egg" -- server/World/ModelService
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SIGIL_RADIUS = 3.7 -- studs, logo depois da borda do ninho
local SIGIL_SPEED = 0.05

type Aura = {
	folder: Folder,
	pieces: { PieceBuilder.Piece },
	extras: { Instance }, -- presos à peça principal do ovo
}
type View = { model: Model, level: number, look: EggLookConfig.Look, aura: Aura? }

local EggAuras = {}

local views: { [Instance]: View } = {}
local folder: Folder
local levels: { [string]: number } = {}
for index, rarity in EggConfig.rarities do
	levels[rarity.id] = index
end

local function emitter(texture: string, color: Color3, rate: number, size: number, clear: number): ParticleEmitter
	local particles = Instance.new("ParticleEmitter")
	particles.Texture = texture
	particles.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.45), color)
	particles.LightEmission = 0.8
	particles.LightInfluence = 0
	particles.Rate = rate
	particles.Lifetime = NumberRange.new(1, 1.9)
	particles.Speed = NumberRange.new(1, 2.6)
	particles.EmissionDirection = Enum.NormalId.Top
	particles.SpreadAngle = Vector2.new(20, 20)
	particles.Rotation = NumberRange.new(0, 360)
	particles.RotSpeed = NumberRange.new(-50, 50)
	particles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.35, size),
		NumberSequenceKeypoint.new(1, if texture == SMOKE then size * 1.3 else 0),
	})
	particles.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, clear),
		NumberSequenceKeypoint.new(1, 1),
	})
	return particles
end

local function addBeam(root: BasePart, look: EggLookConfig.Look, extras: { Instance })
	local bottom, top = Instance.new("Attachment"), Instance.new("Attachment")
	bottom.Position = Vector3.yAxis * -root.Size.Y / 2
	top.Position = bottom.Position + Vector3.yAxis * look.beam
	bottom.Parent, top.Parent = root, root
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = bottom, top
	beam.FaceCamera = true
	beam.Color = ColorSequence.new(look.tone)
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Width0, beam.Width1 = root.Size.X * 0.8, 0.3 -- afina para cima, sem virar uma placa
	beam.Segments = 1
	beam.Transparency = NumberSequence.new(0.55, 1)
	beam.Parent = root
	table.insert(extras, bottom)
	table.insert(extras, top)
	table.insert(extras, beam)
end

-- Medida em studs do mundo: `scale` desfaz o tamanho do ovo, e `height` é a do pé dele até o chão do corredor.
local function addSigil(b: EggShape.Builder, look: EggLookConfig.Look, scale: number, height: number)
	local radius = SIGIL_RADIUS / scale
	local unit = 1 / scale
	b:spin(CFrame.new(0, (0.12 - height) * unit, 0), SIGIL_SPEED, 0, function()
		b:ring(radius, 24, Vector2.new(0.2, 0.08) * unit, look.tone, { glow = true })
		b:around(look.sigil, function(turn)
			local spot = turn * CFrame.new(0, 0, -radius)
			b:block(Vector3.new(0.55, 0.1, 0.55) * unit, spot * CFrame.Angles(0, math.pi / 4, 0), look.tone, { glow = true })
			b:block(Vector3.new(0.18, 0.08, 0.9) * unit, spot * CFrame.new(0, 0, -0.6 * unit), look.tone, { glow = true })
		end)
	end)
end

local function createAura(view: View, root: BasePart): Aura
	local look = view.look
	local wild = view.model:GetAttribute("Wild") == true
	local scale = root.Size.Y / EggShape.height
	local auraFolder = Instance.new("Folder")
	auraFolder.Name = "EggAura"
	local b = PieceBuilder.new(auraFolder, 1)
	EggLooks[view.model:GetAttribute("RegionId") :: number].aura(b, view.level, look.tone)
	ModifierLook.paint(auraFolder, view.model:GetAttribute("Modifier") :: string?) -- a marca no chão fica na cor da raridade
	if wild and look.sigil > 0 then
		addSigil(b, look, scale, root.Position.Y - root.Size.Y / 2) -- o chão fica em Y = 0
	end
	local scaled: { [PieceBuilder.Spin]: PieceBuilder.Spin } = {}
	for _, piece in b.pieces do
		piece.part.Size *= scale
		piece.part.CastShadow = false
		piece.offset = piece.offset.Rotation + piece.offset.Position * scale
		local spin = piece.spin
		if spin then
			scaled[spin] = scaled[spin] or {
				center = spin.center.Rotation + spin.center.Position * scale,
				speed = spin.speed,
				bob = spin.bob * scale,
			}
			piece.spin = scaled[spin]
		end
	end

	local extras: { Instance } = {}
	table.insert(extras, emitter(SPARKLE, look.tone, look.motes, 0.3 + view.level * 0.07, 0))
	if look.smoke > 0 then
		table.insert(extras, emitter(SMOKE, look.tone, look.smoke, scale * 1.5, 0.75))
	end
	if look.light > 0 then
		local light = Instance.new("PointLight")
		light.Color = look.tone
		light.Range = look.light
		light.Brightness = EggLookConfig.lightBrightness * (if wild then 1 else EggLookConfig.templeLight)
		light.Shadows = false
		table.insert(extras, light)
	end
	for _, extra in extras do
		extra.Parent = root
	end
	if wild and look.beam > 0 then
		addBeam(root, look, extras)
	end
	auraFolder.Parent = folder
	return { folder = auraFolder, pieces = b.pieces, extras = extras }
end

local function clear(view: View)
	local aura = view.aura
	if aura then
		view.aura = nil
		aura.folder:Destroy()
		for _, extra in aura.extras do
			extra:Destroy()
		end
	end
end

local parts: { BasePart } = {}
local frames: { CFrame } = {}

local function move(aura: Aura, root: BasePart, clock: number)
	local base = root.CFrame * CFrame.new(0, -root.Size.Y / 2, 0)
	local current: PieceBuilder.Spin?, frame = nil, base
	for _, piece in aura.pieces do
		local spin = piece.spin
		if spin and spin ~= current then -- as peças de um mesmo giro vêm juntas
			current = spin
			frame = base
				* spin.center
				* CFrame.new(0, math.sin(clock * 1.7 + spin.speed * 40) * spin.bob, 0)
				* CFrame.Angles(0, clock * spin.speed * 2 * math.pi, 0)
		end
		table.insert(parts, piece.part)
		table.insert(frames, (if spin then frame else base) * piece.offset)
	end
end

local function update()
	table.clear(parts)
	table.clear(frames)
	local eye = Workspace.CurrentCamera.CFrame.Position
	local clock = os.clock()
	for model, view in views do
		-- Na mochila o ovo existe, mas fora do mundo. Com o streaming, a peça principal pode faltar.
		local root = if model:IsDescendantOf(Workspace) then view.model.PrimaryPart else nil
		if not root or (root.Position - eye).Magnitude > EggLookConfig.auraDistance then
			clear(view)
			continue
		end
		local aura = view.aura
		if not aura then
			aura = createAura(view, root)
			view.aura = aura
		end
		move(aura :: Aura, root, clock)
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local function add(model: Instance)
	local rarity = model:GetAttribute("Rarity") :: string
	local level = levels[rarity]
	if model:IsA("Model") and level and level > 1 then
		views[model] = { model = model, level = level, look = EggLookConfig.looks[rarity], aura = nil }
	end
end

function EggAuras.start()
	folder = Instance.new("Folder")
	folder.Name = "EggAuras"
	folder.Parent = Workspace
	CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(model)
		local view = views[model]
		if view then
			views[model] = nil
			clear(view)
		end
	end)
	for _, model in CollectionService:GetTagged(TAG) do
		add(model)
	end
	-- Depois da física, para acompanhar a mão sem atraso.
	RunService.PreRender:Connect(update)
end

return EggAuras
