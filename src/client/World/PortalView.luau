--!strict
-- Desenha os portais da Esfinge e o muro de pedra que fecha o resto do corredor. Cada portal é uma porta egípcia com um
-- redemoinho liso dentro, azul ou vermelho. Tudo sobe do chão e desce ao fechar ou quando o perseguido atravessa.
-- O servidor decide por onde o jogador passou.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local GuardianConfig = require(Shared.Config.GuardianConfig)
local SoundConfig = require(Shared.Config.SoundConfig)
local PortalMath = require(Shared.PortalMath)
local EffectParts = require(script.Parent.EffectParts)

local config = GuardianConfig.portals
local rgb = Color3.fromRGB

type Look = { deep: Color3, main: Color3, light: Color3, core: Color3 }
local SAFE: Look = { deep = rgb(8, 30, 130), main = rgb(20, 110, 255), light = rgb(90, 215, 255), core = rgb(225, 250, 255) }
local WRONG: Look = { deep = rgb(90, 0, 16), main = rgb(225, 24, 34), light = rgb(255, 110, 70), core = rgb(255, 225, 180) }

local STONES = { rgb(214, 172, 100), rgb(202, 158, 88) }
local FRAME, DARK_STONE, GOLD = rgb(238, 204, 136), rgb(140, 98, 54), rgb(255, 196, 40)
local DANGER = rgb(255, 50, 40)
local PILLAR = 1
local WALL_BLOCK = 7 -- largura aproximada de cada bloco do muro
local WALL_DEPTH = 1.6
local MOVE_SECONDS = 0.35 -- para subir e para descer
local DEPTH = config.height + 5
local PIXELS = 30 -- por stud, nos redemoinhos
local ARCS = 6 -- voltas de luz de cada redemoinho

type Piece = { part: BasePart, home: CFrame }
type Arc = { gradient: UIGradient, speed: number, phase: number }

local PortalView = {}

local function adder(folder: Instance, pieces: { Piece })
	return function(position: Vector3, size: Vector3, color: Color3, neon: boolean?, turn: CFrame?): Part
		local part = EffectParts.new(color, if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, folder)
		part.Size = size
		part.CastShadow = false
		table.insert(pieces, { part = part, home = CFrame.new(position) * (turn or CFrame.identity) })
		return part
	end
end

-- O redemoinho de uma face: fundo em degradê, arcos de luz girando cada um no seu ritmo e um clarão no meio.
local function addSwirl(part: BasePart, face: Enum.NormalId, look: Look, arcs: { Arc })
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS
	gui.LightInfluence = 0
	gui.Brightness = 1.6
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	-- `share`: o tamanho, em relação à porta.
	local function oval(share: number, color: Color3, transparency: number, order: number): Frame
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5, 0.5)
		frame.Size = UDim2.fromScale(share, share)
		frame.BackgroundColor3 = color
		frame.BackgroundTransparency = transparency
		frame.BorderSizePixel = 0
		frame.ZIndex = order
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = frame
		frame.Parent = gui
		return frame
	end

	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BorderSizePixel = 0
	back.BackgroundColor3 = look.deep
	back.Parent = gui
	-- Ovais cada vez menores e mais claras: juntas, parecem um degradê até o centro.
	local steps = 9
	for step = 1, steps do
		local progress = step / steps
		oval(1.15 - progress * 0.95, look.deep:Lerp(look.main, progress), 0.25, 1 + step)
	end
	for index = 1, ARCS do
		local frame = oval(1.06 - index * 0.14, look.main, 1, 20 + index)
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.new(1, 1, 1)
		stroke.Thickness = 11 - index
		stroke.Parent = frame
		local gradient = Instance.new("UIGradient")
		gradient.Color = ColorSequence.new(look.main, look.light)
		-- Some de um lado e brilha do outro, como a cauda de um cometa.
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, 0.85),
			NumberSequenceKeypoint.new(1, 0),
		})
		gradient.Parent = stroke
		table.insert(arcs, { gradient = gradient, speed = 110 + index * 38, phase = index * 62 })
	end
	oval(0.22, look.light, 0.45, 40)
	oval(0.14, look.core, 0.1, 41)
	gui.Parent = part
end

local function buildPortal(folder: Instance, spot: Vector3, look: Look, pieces: { Piece }, arcs: { Arc }, emitters: { ParticleEmitter })
	local add = adder(folder, pieces)
	local top = config.height
	local half = (config.width - PILLAR) / 2
	for _, side in { -1, 1 } do
		add(spot + Vector3.new(side * half, 0.5, 0), Vector3.new(PILLAR + 0.5, 1, 2.9), GOLD)
		add(spot + Vector3.new(side * half, top / 2, 0), Vector3.new(PILLAR, top, 2.4), FRAME)
		-- Um filete de luz na frente e atrás da coluna inteira
		add(spot + Vector3.new(side * half, top / 2 + 0.3, 0), Vector3.new(0.3, top - 2, 2.5), look.light, true)
	end
	add(spot + Vector3.new(0, top + 0.6, 0), Vector3.new(config.width + 0.4, 1.2, 2.6), FRAME)
	add(spot + Vector3.new(0, top + 1.4, 0), Vector3.new(config.width + 1.2, 0.4, 3), GOLD)
	-- Disco do sol, na cor do portal
	local flat = CFrame.Angles(0, math.pi / 2, 0)
	add(spot + Vector3.new(0, top + 2.9, 0), Vector3.new(0.9, 3, 3), GOLD, false, flat).Shape = Enum.PartType.Cylinder
	add(spot + Vector3.new(0, top + 2.9, 0), Vector3.new(1.1, 2.2, 2.2), look.main, true, flat).Shape = Enum.PartType.Cylinder

	local door = add(spot + Vector3.new(0, top / 2, 0), Vector3.new(config.width - 2 * PILLAR, top, 0.3), look.deep)
	addSwirl(door, Enum.NormalId.Front, look, arcs)
	addSwirl(door, Enum.NormalId.Back, look, arcs)
	local light = Instance.new("PointLight")
	light.Color = look.main
	light.Range = 16
	light.Brightness = 1
	light.Parent = door
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(look.core, look.main)
	emitter.LightEmission = 0.8
	emitter.Size = NumberSequence.new(0.7, 0)
	emitter.Lifetime = NumberRange.new(0.5, 1)
	emitter.Speed = NumberRange.new(3, 7)
	emitter.SpreadAngle = Vector2.new(25, 25)
	emitter.Rate = 14
	emitter.EmissionDirection = Enum.NormalId.Front -- para quem vem correndo
	emitter.Parent = door
	table.insert(emitters, emitter)
end

local function buildWall(folder: Instance, from: number, to: number, lineZ: number, pieces: { Piece })
	local width = to - from
	if width <= 0 then
		return
	end
	local add = adder(folder, pieces)
	local height = config.wallHeight
	local middle = Vector3.new((from + to) / 2, 0, lineZ)
	add(middle + Vector3.yAxis * 0.6, Vector3.new(width, 1.2, WALL_DEPTH + 0.6), DARK_STONE)
	add(middle + Vector3.yAxis * (height + 0.25), Vector3.new(width, 0.5, WALL_DEPTH + 0.5), GOLD)
	add(middle + Vector3.yAxis * (height - 1), Vector3.new(width, 0.3, WALL_DEPTH + 0.1), DANGER, true)
	local blocks = math.max(1, math.round(width / WALL_BLOCK))
	local size = width / blocks
	for block = 1, blocks do
		local center = Vector3.new(from + (block - 0.5) * size, 0, lineZ)
		add(center + Vector3.yAxis * height / 2, Vector3.new(size, height, WALL_DEPTH), STONES[block % 2 + 1])
		if size > 4 then
			-- Losango vermelho aceso: por aqui, não.
			local turn = CFrame.Angles(0, 0, math.pi / 4)
			local eye = center + Vector3.yAxis * height * 0.47
			add(eye, Vector3.new(2.5, 2.5, WALL_DEPTH + 0.2), DARK_STONE, false, turn)
			add(eye, Vector3.new(1.5, 1.5, WALL_DEPTH + 0.4), DANGER, true, turn)
			-- Espigão no alto
			add(center + Vector3.yAxis * (height + 0.5), Vector3.new(1.7, 1.7, WALL_DEPTH * 0.7), DARK_STONE, false, turn)
		end
	end
end

local function getRoot(userId: number): BasePart?
	local player = Players:GetPlayerByUserId(userId)
	local character = player and player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

function PortalView.show(targetId: number, closesAt: number, spots: { Vector3 }, safeIndex: number)
	local folder = EffectParts.chaseFolder("Portals", targetId)
	local pieces: { Piece }, arcs: { Arc }, emitters: { ParticleEmitter } = {}, {}, {}
	for index, spot in spots do
		buildPortal(folder, spot, if index == safeIndex then SAFE else WRONG, pieces, arcs, emitters)
	end
	for _, wall in PortalMath.walls(spots) do
		buildWall(folder, wall.from, wall.to, spots[1].Z, pieces)
	end
	local parts: { BasePart } = {}
	for _, piece in pieces do
		table.insert(parts, piece.part)
	end

	local root = getRoot(targetId)
	local last = root and root.Position
	if last then
		EffectParts.worldSound(last, SoundConfig.world.portalWall)
	end
	local opensAt = Workspace:GetServerTimeNow()
	local standing, crossed = false, false
	while folder.Parent and Workspace:GetServerTimeNow() < closesAt do
		local now = Workspace:GetServerTimeNow()
		root = getRoot(targetId)
		if root and last and not crossed then
			local position = root.Position
			local result = PortalMath.cross(last, position, spots, safeIndex)
			last = position
			if result then
				crossed = true
				-- Já serviu: desce logo, para não ficar entre a câmera e o jogador.
				closesAt = math.min(closesAt, now + MOVE_SECONDS)
				if result == "wrong" then
					EffectParts.burst(position, DANGER, 30, 14)
					EffectParts.worldSound(position, SoundConfig.world.portalWrong)
				else
					EffectParts.burst(position, SAFE.light, 24, 10)
				end
			end
		end
		local shown = math.clamp(math.min(now - opensAt, closesAt - now) / MOVE_SECONDS, 0, 1)
		if shown < 1 or not standing then
			local drop = Vector3.yAxis * DEPTH * (1 - shown) ^ 2
			local poses = table.create(#pieces)
			for index, piece in pieces do
				poses[index] = piece.home - drop
			end
			Workspace:BulkMoveTo(parts, poses, Enum.BulkMoveMode.FireCFrameChanged)
			standing = shown >= 1
			for _, emitter in emitters do
				emitter.Enabled = standing
			end
		end
		for _, arc in arcs do
			arc.gradient.Rotation = (arc.phase + (now - opensAt) * arc.speed) % 360
		end
		RunService.PreRender:Wait()
	end
	folder:Destroy()
end

return PortalView
