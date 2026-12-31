--!strict
-- Caminho do tutorial: uma seta aos pés do jogador, que gira para o destino, setinhas no chão que andam até ele, uma seta que pula em cima dele e um
-- círculo que pulsa embaixo. Só o próprio jogador vê. As medidas estão em TutorialTrailConfig.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local settings = require(Config:WaitForChild("TutorialTrailConfig"))
local findBase = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("findBase"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))
local HatchShow = require(script.Parent:WaitForChild("HatchShow"))

type Piece = { part: BasePart, size: Vector3, at: CFrame }
type Arrow = { pieces: { Piece }, scale: number }

local BORDER = Color3.fromRGB(70, 35, 5)
local AWAY = CFrame.new(0, -500, 0)
local ARM = Vector3.new(0.6, 0.16, 1.9) -- cada braço da setinha
local ARM_BORDER = Vector3.new(0.4, -0.08, 0.4) -- a mais, na parte escura de baixo
local HEAD = Vector3.new(0.9, 1.5, 2.8) -- ponta da seta de cima: grossura, altura e largura
local SHAFT = Vector3.new(0.9, 1.5, 1.1)
-- Lugares da base, a partir de onde o jogador nasce: Z negativo é para dentro do templo.
local BASE_HALF_WIDTH = 26
local FRONT_Z = 18 -- passa entre os dois pedestais
local TEMPLE_Z = -13
local STAIRS_BOTTOM, STAIRS_TOP = Vector3.new(0, 0, -7), Vector3.new(0, 4.5, -18)
-- Entrada do corredor: quem vem das bases da ponta contorna as lojas e o pódio.
local ENTRANCE_X, ENTRANCE_Z = 72, 14

local TutorialTrail = {}

local player = Players.LocalPlayer
local folder: Folder
local arrows: { Arrow } = {}
local compass: Arrow -- aos pés do jogador
local marker: Arrow
local ring: BasePart
local target: Vector3?
local showMarker = true
local style = settings.normal
local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Include
ground.RespectCanCollide = true

local function piece(shape: "Block" | "Wedge", size: Vector3, at: CFrame, color: Color3, material: Enum.Material): Piece
	local part: BasePart
	if shape == "Wedge" then
		part = Instance.new("WedgePart")
		part.Anchored = true
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		part.Color, part.Material = color, material
		part.Parent = folder
	else
		part = EffectParts.new(color, material, folder)
	end
	part.CastShadow = false
	part.Size = size
	part.CFrame = AWAY
	return { part = part, size = size, at = at }
end

-- Um ">" deitado, com a ponta para -Z.
local function createArrow(): Arrow
	local pieces = {}
	for _, side in { -1, 1 } do
		local turn = CFrame.Angles(0, side * math.pi / 4, 0)
		local at = CFrame.new(0, 0, -0.7) * turn * CFrame.new(0, 0, ARM.Z / 2 - 0.3)
		table.insert(pieces, piece("Block", ARM, at, settings.normal.color, Enum.Material.Neon))
		local border = at * CFrame.new(0, -0.09, 0)
		table.insert(pieces, piece("Block", ARM + ARM_BORDER, border, BORDER, Enum.Material.SmoothPlastic))
	end
	return { pieces = pieces, scale = 1 }
end

-- Seta em pé, com a ponta para baixo na origem.
local function createMarker(): Arrow
	local pieces = {
		piece("Block", SHAFT, CFrame.new(0, HEAD.Y + SHAFT.Y / 2, 0), settings.normal.color, Enum.Material.Neon),
	}
	for _, turn in { 0, math.pi } do
		local at = CFrame.Angles(0, turn, 0) * CFrame.new(0, HEAD.Y / 2, HEAD.Z / 4) * CFrame.Angles(math.pi, 0, 0)
		local size = Vector3.new(HEAD.X, HEAD.Y, HEAD.Z / 2)
		table.insert(pieces, piece("Wedge", size, at, settings.normal.color, Enum.Material.Neon))
	end
	return { pieces = pieces, scale = 1 }
end

local function place(arrow: Arrow, cframe: CFrame?, scale: number, parts: { BasePart }, cframes: { CFrame })
	local resize = cframe ~= nil and math.abs(scale - arrow.scale) > 0.01
	if resize then
		arrow.scale = scale
	end
	for _, item in arrow.pieces do
		if resize then
			item.part.Size = item.size * scale
		end
		table.insert(parts, item.part)
		table.insert(cframes, if cframe then cframe * (item.at.Rotation + item.at.Position * scale) else AWAY)
	end
end

local function inBase(place: Vector3): boolean
	return math.abs(place.X) < BASE_HALF_WIDTH and place.Z < FRONT_Z
end

-- Pontos por onde passar: a frente da base, a escada do templo e a entrada do corredor. O resto é linha reta.
local function getRoute(from: Vector3, to: Vector3): { Vector3 }
	local points = { from }
	local base = findBase()
	local spawnPart = base and base:FindFirstChild("Spawn")
	if spawnPart and spawnPart:IsA("BasePart") then
		local home = spawnPart.CFrame
		local a, b = home:PointToObjectSpace(from), home:PointToObjectSpace(to)
		local fromBase, toBase = inBase(a), inBase(b)
		local fromTemple, toTemple = fromBase and a.Z < TEMPLE_Z, toBase and b.Z < TEMPLE_Z
		if toBase and not fromBase then
			table.insert(points, home * Vector3.new(0, 0, FRONT_Z))
		end
		if fromTemple and not toTemple then
			table.insert(points, home * STAIRS_TOP)
			table.insert(points, home * STAIRS_BOTTOM)
		elseif toTemple and not fromTemple then
			if a.Z > STAIRS_BOTTOM.Z then
				table.insert(points, home * STAIRS_BOTTOM)
			end
			table.insert(points, home * STAIRS_TOP)
		end
		if fromBase and not toBase then
			table.insert(points, home * Vector3.new(0, 0, FRONT_Z))
		end
	end
	table.insert(points, to)
	-- O corredor fica em Z negativo.
	for index = 1, #points - 1 do
		local a, b = points[index], points[index + 1]
		if (a.Z > 0) ~= (b.Z > 0) then
			local x = a.X + (b.X - a.X) * a.Z / (a.Z - b.Z)
			if math.abs(x) > ENTRANCE_X then
				table.insert(points, index + 1, Vector3.new(math.sign(x) * ENTRANCE_X, a.Y, ENTRANCE_Z))
			end
			break
		end
	end
	return points
end

-- Ponto a `distance` do começo do caminho.
local function along(points: { Vector3 }, distance: number): Vector3
	for index = 1, #points - 1 do
		local step = points[index + 1] - points[index]
		if distance <= step.Magnitude or index == #points - 1 then
			return points[index] + (if step.Magnitude > 0 then step.Unit * math.clamp(distance, 0, step.Magnitude) else step)
		end
		distance -= step.Magnitude
	end
	return points[1]
end

local function findGround(point: Vector3): (Vector3, Vector3)
	local hit = Workspace:Raycast(point + Vector3.yAxis * 3, -Vector3.yAxis * 14, ground)
	if hit then
		return hit.Position, hit.Normal
	end
	return point, Vector3.yAxis
end

-- Deita a seta no chão, a `distance` do começo do caminho. nil quando não há para onde apontar.
local function lay(points: { Vector3 }, distance: number, hop: number): CFrame?
	local forward = along(points, distance + 1.2) - along(points, distance - 1.2)
	local spot, normal = findGround(along(points, distance))
	local flat = forward - normal * forward:Dot(normal)
	if flat.Magnitude < 0.01 then
		return nil
	end
	return CFrame.lookAlong(spot + normal * (0.28 + hop), flat, normal)
end

local function drawTrail(from: Vector3, to: Vector3, parts: { BasePart }, cframes: { CFrame })
	local points = getRoute(from, to)
	local length = 0
	for index = 1, #points - 1 do
		length += (points[index + 1] - points[index]).Magnitude
	end
	-- Contadas a partir do destino: ficam no lugar delas quando o jogador anda.
	local shift = os.clock() * style.speed % settings.gap
	local last = length - settings.startDistance
	local index = math.floor((last - settings.stopDistance + shift) / settings.gap)
	for _, arrow in arrows do
		local left = settings.stopDistance + index * settings.gap - shift -- até o destino
		local walked = length - left
		index -= 1
		-- Crescem ao sair do jogador e somem no fim.
		local scale = math.min((last - left) / 2, (left - settings.stopDistance) / 2, (settings.range - walked) / 8, 1)
		if scale <= 0.05 then
			place(arrow, nil, 1, parts, cframes)
			continue
		end
		local hop = math.max(0, math.sin(os.clock() * 5 + left * 0.45)) * settings.hop
		place(arrow, lay(points, walked, hop), scale, parts, cframes)
	end
	local near = settings.compassDistance
	place(compass, if length > near + settings.stopDistance then lay(points, near, 0) else nil, settings.compassScale, parts, cframes)
end

local function drawMarker(to: Vector3, parts: { BasePart }, cframes: { CFrame })
	local now = os.clock()
	local camera = Workspace.CurrentCamera
	local distance = (camera.CFrame.Position - to).Magnitude
	-- De longe ela cresce, para continuar visível.
	local scale = math.clamp(distance / 45, 1, 3)
	local bounce = math.abs(math.sin(now * 3.2)) * 1.2 * scale
	local spin = CFrame.new(to + Vector3.yAxis * (settings.markerHeight + bounce)) * CFrame.Angles(0, now * 2, 0)
	place(marker, if showMarker then spin else nil, scale, parts, cframes)

	local progress = now / settings.ringSeconds % 1
	local spot = findGround(to)
	local width = 2 + settings.ringWidth * progress
	ring.Size = Vector3.new(0.12, width, width)
	ring.Transparency = 0.35 + 0.65 * progress
	table.insert(parts, ring)
	table.insert(cframes, CFrame.new(spot + Vector3.yAxis * 0.12) * CFrame.Angles(0, 0, math.pi / 2))
end

local function draw()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local camera = Workspace.CurrentCamera
	-- Some nas cenas de câmera e enquanto o ovo racha.
	local inScene = camera.CameraType == Enum.CameraType.Scriptable or HatchShow.isPlaying()
	local visible = target ~= nil and root ~= nil and not inScene
	folder.Parent = if visible then Workspace else nil
	if not visible then
		return
	end
	ground.FilterDescendantsInstances = { Workspace:FindFirstChild("Map") :: Instance }
	local parts: { BasePart }, cframes: { CFrame } = {}, {}
	local from = (root :: BasePart).Position - Vector3.yAxis * 2.5
	drawTrail(from, target :: Vector3, parts, cframes)
	drawMarker(target :: Vector3, parts, cframes)
	Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

local function paint(color: Color3)
	for _, arrow in { compass, table.unpack(arrows) } do
		for _, item in arrow.pieces do
			if item.part.Material == Enum.Material.Neon then
				item.part.Color = color
			end
		end
	end
	for _, item in marker.pieces do
		item.part.Color = color
	end
	ring.Color = color
end

function TutorialTrail.start()
	folder = Instance.new("Folder")
	folder.Name = "TutorialTrail"
	for _ = 1, math.ceil(settings.range / settings.gap) + 1 do
		table.insert(arrows, createArrow())
	end
	compass = createArrow()
	marker = createMarker()
	ring = EffectParts.new(settings.normal.color, Enum.Material.Neon, folder);
	(ring :: Part).Shape = Enum.PartType.Cylinder
	ring.CastShadow = false
	RunService.RenderStepped:Connect(draw)
end

-- nil = sem caminho. `hideMarker`: sem a seta em cima do destino, que ficaria dentro de uma criatura.
function TutorialTrail.set(to: Vector3?, urgent: boolean, hideMarker: boolean?)
	target = to
	showMarker = not hideMarker
	style = if urgent then settings.urgent else settings.normal
	paint(style.color)
end

return TutorialTrail
