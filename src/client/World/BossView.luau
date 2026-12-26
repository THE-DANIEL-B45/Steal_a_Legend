--!strict
-- Desenha os ataques da Medusa a partir do horário que o servidor manda. Os acertos são dele.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local BossConfig = require(Shared.Config.BossConfig)
local BossMath = require(Shared.BossMath)
local Types = require(Shared.Types)

local TAIL_PIECES = 6
local TAIL_WIDTH = 5 -- na base; afina até a ponta
local NECK = Vector3.new(0, 31, 0)
local BOW = math.rad(50)
local BOW_SECONDS = 0.6
local FLASH_SECONDS = 0.4
local GREEN = Color3.fromRGB(70, 220, 90)
local RED = Color3.fromRGB(255, 50, 40)
local PURPLE = Color3.fromRGB(85, 55, 130)

local BossView = {}

local folder: Folder?
local fighting = false
local current = 0 -- cada ataque novo encerra o desenho do anterior

local function newPart(className: string, color: Color3, transparency: number): BasePart
	local part = Instance.new(className) :: BasePart
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Color = color
	part.Transparency = transparency
	part.Material = Enum.Material.SmoothPlastic
	return part
end

local function getBoss(): (Model?, Vector3)
	local arena = Workspace:FindFirstChild("BossArena")
	local floor = arena and arena:FindFirstChild("Floor")
	local boss = arena and arena:FindFirstChild("Boss")
	local center = if floor and floor:IsA("BasePart") then floor.Position + Vector3.yAxis * floor.Size.Y / 2 else Vector3.zero
	return if boss and boss:IsA("Model") then boss else nil, center
end

local function clear()
	current += 1
	if folder then
		folder:Destroy()
		folder = nil
	end
end

local function newFolder(): Folder
	clear()
	local new = Instance.new("Folder")
	new.Name = "BossAttack"
	new.Parent = Workspace
	folder = new
	return new
end

local function pose(boss: Model?, center: Vector3, yaw: number, bow: number)
	if not boss or not boss.Parent then
		return
	end
	local cframe = CFrame.new(center) * CFrame.Angles(0, yaw, 0)
	boss:PivotTo(cframe)
	local head = boss:FindFirstChild("Head")
	if head and head:IsA("Model") then
		head:PivotTo(cframe * CFrame.new(NECK) * CFrame.Angles(-bow, 0, 0) * CFrame.new(-NECK))
	end
end

-- Repete `draw(horário do servidor)` a cada quadro até `endsAt`.
local function animate(endsAt: number, draw: (now: number) -> ())
	local id = current
	while id == current and Workspace:GetServerTimeNow() < endsAt do
		draw(Workspace:GetServerTimeNow())
		RunService.PreRender:Wait()
	end
	return id == current
end

local function drawTail(attack: Types.BossAttack)
	local boss, center = getBoss()
	local parent = newFolder()
	local pieces = {}
	for index = 1, TAIL_PIECES do
		local piece = newPart("Part", PURPLE, 0)
		piece.Parent = parent
		pieces[index] = piece
	end
	local start = attack.angle or 0
	local sweepsAt = attack.startsAt + BossConfig.tailWarningSeconds
	local endsAt = sweepsAt + BossConfig.tailSeconds
	local finished = animate(endsAt, function(now)
		local unrolled = math.clamp((now - attack.startsAt) / BossConfig.tailWarningSeconds, 0, 1)
		local angle = start + 2 * math.pi * math.clamp((now - sweepsAt) / BossConfig.tailSeconds, 0, 1)
		local inner = BossConfig.bossRadius - 4
		local length = (BossMath.wallDistance(angle, BossConfig.arenaHalf) - inner) * unrolled
		local rotation = CFrame.new(center) * CFrame.Angles(0, angle, 0)
		for index, piece in pieces do
			local width = TAIL_WIDTH * (1 - (index - 1) / TAIL_PIECES * 0.7)
			piece.Size = Vector3.new(width, BossConfig.tailHeight, math.max(length / TAIL_PIECES, 0.05))
			piece.CFrame = rotation
				* CFrame.new(0, BossConfig.tailHeight / 2, -(inner + length * (index - 0.5) / TAIL_PIECES))
		end
		pose(boss, center, angle + math.pi, 0) -- a cauda sai de trás dela
	end)
	if finished then
		clear()
		pose(boss, center, 0, 0)
	end
end

-- Um triângulo qualquer no chão são duas cunhas.
local function addTriangle(parent: Instance, a: Vector3, b: Vector3, c: Vector3)
	local ab, ac, bc = b - a, c - a, c - b
	-- `bc` precisa ser o lado maior.
	if ab.Magnitude > ac.Magnitude and ab.Magnitude > bc.Magnitude then
		a, c = c, a
	elseif ac.Magnitude > bc.Magnitude then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	local first = newPart("WedgePart", GREEN, 0.55)
	first.Size = Vector3.new(0.1, height, math.abs(ab:Dot(back)))
	first.CFrame = CFrame.fromMatrix((a + b) / 2, right, up, back)
	first.Parent = parent
	local second = newPart("WedgePart", GREEN, 0.55)
	second.Size = Vector3.new(0.1, height, math.abs(ac:Dot(back)))
	second.CFrame = CFrame.fromMatrix((a + c) / 2, -right, up, -back)
	second.Parent = parent
end

local function drawZone(parent: Instance, center: Vector3, rocks: { BossMath.Point }): Folder
	local zone = Instance.new("Folder")
	zone.Name = "Zone"
	local ground = center + Vector3.yAxis * 0.15
	local triangles =
		BossMath.litTriangles(rocks, BossConfig.rockWidth, BossConfig.rockDepth, BossConfig.arenaHalf)
	for _, triangle in triangles do
		addTriangle(
			zone,
			ground,
			ground + Vector3.new(triangle.a.x, 0, triangle.a.z),
			ground + Vector3.new(triangle.b.x, 0, triangle.b.z)
		)
	end
	zone.Parent = parent
	return zone
end

local function drawGaze(attack: Types.BossAttack)
	local boss, center = getBoss()
	local parent = newFolder()
	local points: { BossMath.Point } = {}
	local zone = drawZone(parent, center, {})
	local marks = Instance.new("Folder")
	marks.Parent = parent
	for _, position in attack.rocks or {} do
		local offset = position - center
		table.insert(points, { x = offset.X, z = offset.Z })
		local mark = newPart("Part", RED, 0.3)
		mark.Size = Vector3.new(BossConfig.rockWidth + 2, 0.1, BossConfig.rockDepth + 2)
		mark.CFrame = CFrame.lookAt(position, center) + Vector3.yAxis * 0.3
		mark.Parent = marks
	end

	local landsAt = attack.startsAt + BossConfig.rockLandSeconds
	local beamAt = attack.startsAt + BossConfig.gazeSeconds
	local function bow(now: number)
		local down = math.clamp((now - attack.startsAt) / BOW_SECONDS, 0, 1)
		pose(boss, center, 0, BOW * down)
	end
	if not animate(landsAt, bow) then
		return
	end
	-- As rochas chegaram: as sombras delas passam a cortar a zona.
	marks:Destroy()
	zone:Destroy()
	zone = drawZone(parent, center, points)
	if not animate(beamAt, bow) then
		return
	end
	for _, piece in zone:GetChildren() do
		local part = piece :: BasePart
		part.Material = Enum.Material.Neon
		part.Transparency = 0.1
	end
	if not animate(beamAt + FLASH_SECONDS, bow) then
		return
	end
	zone:Destroy()
	local finished = animate(beamAt + FLASH_SECONDS + BOW_SECONDS, function(now)
		pose(boss, center, 0, BOW * (1 - (now - beamAt - FLASH_SECONDS) / BOW_SECONDS))
	end)
	if finished then
		clear()
		pose(boss, center, 0, 0)
	end
end

function BossView.attack(attack: Types.BossAttack)
	if attack.kind == "tail" then
		task.spawn(drawTail, attack)
	elseif attack.kind == "gaze" then
		task.spawn(drawGaze, attack)
	end
end

-- Chega à arena já olhando para a Medusa: a câmera guarda a direção que tinha na base.
local function faceBoss()
	local _, center = getBoss()
	local character = Players.LocalPlayer.Character
	local root = character and character:WaitForChild("HumanoidRootPart", 5)
	if not root or not root:IsA("BasePart") then
		return
	end
	-- O teleporte pode chegar depois do aviso da luta.
	local giveUpAt = os.clock() + 2
	while (root.Position - center).Magnitude > BossConfig.arenaHalf * 2 and os.clock() < giveUpAt do
		RunService.Heartbeat:Wait()
	end
	local away = ((root.Position - center) * Vector3.new(1, 0, 1)).Unit
	local eye = root.Position + away * 12 + Vector3.yAxis * 4
	Workspace.CurrentCamera.CFrame = CFrame.lookAt(eye, center + Vector3.yAxis * BossConfig.bossHeight * 0.3)
end

function BossView.setFight(fight: Types.BossFight?)
	if fight and not fighting then
		task.spawn(faceBoss)
	end
	fighting = fight ~= nil
	if not fight or fight.health <= 0 then
		clear()
	end
end

return BossView
