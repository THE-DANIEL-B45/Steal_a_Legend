--!strict
-- Linha da zona segura: um fio de luz de parede a parede, com "ZONA SEGURA" escrito em uma moldura grega no meio
-- e um clarão que entra pela praça. O texto é fixo, de frente para quem está na praça, por decisão do dono.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local WorldConfig = require(Shared.Config.WorldConfig)
local EffectParts = require(script.Parent.EffectParts)

local rgb = Color3.fromRGB
local DARK, GREEN, LIGHT = rgb(16, 82, 48), rgb(60, 235, 120), rgb(205, 255, 215)
local HALF = WorldConfig.corridorWidth / 2
local PLATE = Vector2.new(36, 7) -- moldura do texto, do lado da praça
local LINE_WIDTH = 1.7
local GLOW_DEPTH = 9
local PIXELS = 20 -- por stud: a letra automática para em 100 pixels, e assim ela enche a moldura
local RUNNERS = 5 -- luzes que correm em cada metade
local RUNNER_SPEED = 11 -- studs/s
-- Meandro grego, em quadradinhos: cada um é { x, z }, a partir do canto de fora da moldura.
local MEANDER = { { 0, 0 }, { 0, 1 }, { 0, 2 }, { 0, 3 }, { 0, 4 }, { 1, 4 }, { 2, 4 }, { 3, 4 }, { 3, 3 }, { 3, 2 }, { 2, 2 } }
local MEANDER_CELL = 1

local SafeLine = {}

local function newGui(part: BasePart, light: number): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = "SafeLineGui"
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = light
	gui.LightInfluence = 0
	gui.ResetOnSpawn = false
	gui.Adornee = part
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

function SafeLine.start()
	local folder = Instance.new("Folder")
	folder.Name = "SafeLineView"
	local function add(size: Vector3, position: Vector3, color: Color3, neon: boolean): Part
		local part = EffectParts.new(color, if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, folder)
		part.CastShadow = false
		part.Size = size
		part.Position = position
		return part
	end

	add(Vector3.new(HALF * 2, 0.16, LINE_WIDTH), Vector3.new(0, 0.08, 0), DARK, false)
	add(Vector3.new(HALF * 2, 0.24, LINE_WIDTH * 0.45), Vector3.new(0, 0.12, 0), GREEN, true)

	-- A moldura, com a linha como borda de cima
	local plateZ = LINE_WIDTH / 2 + PLATE.Y / 2
	local plate = add(Vector3.new(PLATE.X, 0.4, PLATE.Y), Vector3.new(0, 0.2, plateZ), DARK, false)
	add(Vector3.new(PLATE.X, 0.5, 0.3), Vector3.new(0, 0.25, plateZ + PLATE.Y / 2), GREEN, true)
	for _, side in { -1, 1 } do
		add(Vector3.new(0.3, 0.5, PLATE.Y), Vector3.new(side * PLATE.X / 2, 0.25, plateZ), GREEN, true)
		for _, cell in MEANDER do
			local x = side * (PLATE.X / 2 + 1.2 + cell[1] * MEANDER_CELL)
			local z = LINE_WIDTH / 2 + (cell[2] + 0.5) * MEANDER_CELL
			add(Vector3.new(MEANDER_CELL, 0.46, MEANDER_CELL), Vector3.new(x, 0.23, z), GREEN, true)
		end
	end

	local gui = newGui(plate, PIXELS)
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	-- O quadro do topo de uma peça corre ao longo do Z: o texto é girado, com a largura da moldura.
	label.Size = UDim2.fromOffset(PLATE.X * PIXELS - 30, PLATE.Y * PIXELS - 16)
	label.Rotation = 90 -- de pé para quem olha da praça para o corredor
	label.TextScaled = true
	label.Text = "ZONA SEGURA"
	TextStyle.apply(label, { Color3.new(1, 1, 1), rgb(120, 255, 160) })
	label.Parent = gui

	-- Clarão que some para dentro da praça
	local glowPart = add(Vector3.new(HALF * 2, 0.05, GLOW_DEPTH), Vector3.new(0, 0.36, GLOW_DEPTH / 2), GREEN, false)
	glowPart.Transparency = 1
	local glowGui = newGui(glowPart, 10)
	local glow = Instance.new("Frame")
	glow.BorderSizePixel = 0
	glow.BackgroundColor3 = GREEN
	glow.Size = UDim2.fromScale(1, 1)
	local fade = Instance.new("UIGradient")
	fade.Rotation = 180
	fade.Parent = glow
	glow.Parent = glowGui

	local runners: { BasePart } = {}
	for _ = 1, RUNNERS * 2 do
		table.insert(runners, add(Vector3.new(3, 0.3, LINE_WIDTH * 0.45), Vector3.zero, LIGHT, true))
	end
	folder.Parent = Workspace

	-- O do servidor é a linha de quem ainda não carregou esta.
	task.spawn(function()
		local line = Workspace:WaitForChild("Map"):WaitForChild("SafeLine") :: BasePart
		line.Transparency = 1
	end)

	RunService.PreRender:Connect(function()
		local camera = Workspace.CurrentCamera
		if not camera or math.abs(camera.CFrame.Position.Z) > 260 then
			return
		end
		local now = os.clock()
		local breath = 0.5 + 0.5 * math.sin(now * 1.8)
		fade.Transparency = NumberSequence.new(0.62 + 0.12 * breath, 1)
		local poses = table.create(#runners)
		local length = HALF - PLATE.X / 2
		for index = 1, #runners do
			local side = if index % 2 == 0 then 1 else -1
			local along = (now * RUNNER_SPEED + index * length / #runners * 2) % length
			poses[index] = CFrame.new(side * (PLATE.X / 2 + along), 0.16, 0)
		end
		Workspace:BulkMoveTo(runners, poses, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

return SafeLine
