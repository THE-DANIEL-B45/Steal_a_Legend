--!strict
-- Aro brilhante na frente de cada loja do spawn: pisar nele abre a janela dela, e sair fecha. Sem tecla nenhuma.
-- O servidor marca o lugar das lojas (etiqueta ShopRing), e OfferSpots, o dos círculos de oferta, só neste aparelho,
-- com o próprio raio no atributo Radius. O servidor confere a distância de novo em cada pedido.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local EconomyConfig = require(ReplicatedStorage.Shared.Config.EconomyConfig)
local EffectParts = require(script.Parent.EffectParts)
local Kit = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Kit"))

local RADIUS = EconomyConfig.shopRingRadius
local LEAVE_MARGIN = 0.8 -- quem para bem na borda não abre e fecha sem parar
local MAX_HEIGHT = 12
local CHECK_SECONDS = 0.1
local DRAW_DISTANCE = 160
local WHITE = Color3.new(1, 1, 1)
-- Duas voltas de blocos, que giram para lados opostos
local TURNS = {
	{ count = 28, radius = 1, size = Vector3.new(0.85, 0.24, 0.62), speed = 0.35 },
	{ count = 16, radius = 0.8, size = Vector3.new(0.9, 0.16, 0.24), speed = -0.6 },
}

type Ring = {
	mark: BasePart,
	radius: number,
	folder: Folder,
	disc: Part,
	light: PointLight,
	blocks: { BasePart },
	turns: { { offset: CFrame, speed: number } },
	heat: number, -- de 0 a 1: quanto o aro está aceso, com o jogador dentro
}

local ShopRings = {}

local rings: { [Instance]: Ring } = {}
local shops: { [string]: Kit.Handle } = {}
local inside: string? -- a loja em cujo aro o jogador está
local opened = false -- já abriu desde que ele entrou: fechar no X não a abre de novo

local function build(mark: BasePart): Ring
	local color = mark.Color
	local radius = mark:GetAttribute("Radius") :: number? or RADIUS
	local size = radius / RADIUS
	local folder = Instance.new("Folder")
	folder.Name = "ShopRing"
	local center = CFrame.new(mark.Position * Vector3.new(1, 0, 1))
	local disc = EffectParts.new(color, Enum.Material.Neon, folder)
	disc.Shape = Enum.PartType.Cylinder
	disc.CastShadow = false
	disc.Size = Vector3.new(0.12, radius * 2, radius * 2)
	disc.CFrame = center * CFrame.new(0, 0.14, 0) * CFrame.Angles(0, 0, math.pi / 2)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 12
	light.Parent = disc

	local ring: Ring = { mark = mark, radius = radius, folder = folder, disc = disc, light = light, blocks = {}, turns = {}, heat = 0 }
	for turn, entry in TURNS do
		for index = 1, entry.count do
			local shade = if turn == 1 and index % 2 == 0 then color:Lerp(WHITE, 0.55) else color
			local block = EffectParts.new(shade, Enum.Material.Neon, folder)
			block.CastShadow = false
			block.Size = entry.size * Vector3.new(size, 1, 1)
			table.insert(ring.blocks, block)
			table.insert(ring.turns, {
				offset = CFrame.Angles(0, index / entry.count * 2 * math.pi, 0) * CFrame.new(0, 0.26, -radius * entry.radius),
				speed = entry.speed,
			})
		end
	end

	local source = EffectParts.new(color, Enum.Material.SmoothPlastic, folder)
	source.Transparency = 1
	source.Size = Vector3.new(radius * 1.5, 0.1, radius * 1.5)
	source.CFrame = center * CFrame.new(0, 0.4, 0)
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(color:Lerp(WHITE, 0.5), color)
	sparks.Size = NumberSequence.new(0.55, 0)
	sparks.Lifetime = NumberRange.new(1, 1.8)
	sparks.Speed = NumberRange.new(1.5, 3.5)
	sparks.SpreadAngle = Vector2.new(6, 6)
	sparks.LightInfluence = 0
	sparks.Rate = 7
	sparks.Parent = source
	folder.Parent = Workspace
	return ring
end

local function draw(ring: Ring, deltaTime: number)
	local camera = Workspace.CurrentCamera
	local position = ring.mark.Position
	if not camera or (camera.CFrame.Position - position).Magnitude > DRAW_DISTANCE then
		return
	end
	local goal = if inside == ring.mark:GetAttribute("Shop") then 1 else 0
	ring.heat += (goal - ring.heat) * math.min(1, deltaTime * 8)
	local now = os.clock()
	local pulse = 0.5 + 0.5 * math.sin(now * 2.6)
	ring.disc.Transparency = 0.8 - 0.1 * pulse - 0.2 * ring.heat
	ring.light.Brightness = 0.5 + 0.3 * pulse + 0.7 * ring.heat
	local center = CFrame.new(position * Vector3.new(1, 0, 1)) * CFrame.new(0, 0.05 * pulse + 0.2 * ring.heat, 0)
	local poses = table.create(#ring.blocks)
	for index, turn in ring.turns do
		poses[index] = center * CFrame.Angles(0, now * turn.speed, 0) * turn.offset
	end
	Workspace:BulkMoveTo(ring.blocks, poses, Enum.BulkMoveMode.FireCFrameChanged)
end

local function findRing(): string?
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	for mark, ring in rings do
		local offset = root.Position - (mark :: BasePart).Position
		local name = mark:GetAttribute("Shop") :: string
		local limit = ring.radius + (if inside == name then LEAVE_MARGIN else 0)
		if math.abs(offset.Y) < MAX_HEIGHT and (offset * Vector3.new(1, 0, 1)).Magnitude <= limit then
			return name
		end
	end
	return nil
end

local function check()
	local name = findRing()
	if name ~= inside then
		local left = if inside then shops[inside] else nil
		inside, opened = name, false
		if left and left.isOpen() then
			left.close()
		end
	end
	local shop = if name then shops[name] else nil
	if not shop or shop.isOpen() then
		return
	end
	if Kit.hasOpenWindow() then
		opened = false -- outra janela tomou o lugar, como a loja de diamantes: ao fechá-la, volta esta
	elseif not opened then
		opened = true
		shop.open()
	end
end

function ShopRings.start(given: { [string]: Kit.Handle })
	shops = given
	local function add(mark: Instance)
		if mark:IsA("BasePart") and not rings[mark] then
			rings[mark] = build(mark)
		end
	end
	CollectionService:GetInstanceAddedSignal("ShopRing"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("ShopRing"):Connect(function(mark)
		local ring = rings[mark]
		if ring then
			rings[mark] = nil
			ring.folder:Destroy()
		end
	end)
	for _, mark in CollectionService:GetTagged("ShopRing") do
		add(mark)
	end
	local since = 0
	RunService.PreRender:Connect(function(deltaTime)
		for _, ring in rings do
			draw(ring, deltaTime)
		end
		since += deltaTime
		if since >= CHECK_SECONDS then
			since = 0
			check()
		end
	end)
end

return ShopRings
