--!strict
-- Tela no paredão que fecha o corredor à noite: avisa que é noite e quanto falta para ele abrir.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Format = require(Shared:WaitForChild("Format"))
local NightConfig = require(Shared.Config.NightConfig)
local TextStyle = require(Shared:WaitForChild("TextStyle"))

local rgb = Color3.fromRGB
local PIXELS_PER_STUD = 12 -- o texto do Roblox vai só até 100 pixels: aqui, 8 studs de altura
local STARS = 70
local BAR = Vector2.new(620, 34)
local SKY = ColorSequence.new({
	ColorSequenceKeypoint.new(0, rgb(12, 12, 48)),
	ColorSequenceKeypoint.new(0.6, rgb(45, 35, 120)),
	ColorSequenceKeypoint.new(1, rgb(125, 75, 180)),
})
local WHITE = { rgb(255, 255, 255), rgb(195, 210, 255) }
local GOLD = { rgb(255, 245, 170), rgb(255, 195, 70) }

local NightWall = {}

local gui: SurfaceGui?
local timer: TextLabel
local fill: Frame
local isNight = false
local changesAt = 0

local function round(object: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = object
end

local function circle(parent: Instance, position: UDim2, pixels: number, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = position
	frame.Size = UDim2.fromOffset(pixels, pixels)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent
	round(frame)
	return frame
end

local function text(parent: Instance, content: string, y: number, pixels: number, colors: { Color3 }): TextLabel
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.new(0.5, 0, 0, y)
	label.Size = UDim2.new(1, 0, 0, pixels)
	label.TextSize = pixels
	label.Text = content
	label.ZIndex = 3
	TextStyle.apply(label, colors)
	label.Parent = parent
	return label
end

local function build(wall: BasePart): SurfaceGui
	local surface = Instance.new("SurfaceGui")
	surface.Name = "NightWall"
	surface.Enabled = false
	surface.Face = Enum.NormalId.Back -- o lado da praça
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = PIXELS_PER_STUD
	surface.LightInfluence = 0
	surface.ClipsDescendants = true

	local sky = Instance.new("Frame")
	sky.Name = "Sky"
	sky.Size = UDim2.fromScale(1, 1)
	sky.BackgroundColor3 = Color3.new(1, 1, 1)
	sky.BorderSizePixel = 0
	sky.Parent = surface
	local gradient = Instance.new("UIGradient")
	gradient.Color = SKY
	gradient.Rotation = 90
	gradient.Parent = sky

	local random = Random.new(7)
	for _ = 1, STARS do
		local at = UDim2.fromScale(random:NextNumber(0.01, 0.99), random:NextNumber(0.03, 0.8))
		local star = circle(sky, at, random:NextInteger(3, 8), rgb(255, 250, 220))
		star.BackgroundTransparency = random:NextNumber(0, 0.5)
	end
	for _, side in { -1, 1 } do
		local at = UDim2.new(0.5, side * 540, 0.42, 0)
		circle(sky, at, 210, rgb(255, 240, 170)).BackgroundTransparency = 0.85
		local moon = circle(sky, at, 160, rgb(255, 240, 175))
		for _, crater in { Vector3.new(0.32, 0.35, 34), Vector3.new(0.65, 0.28, 20), Vector3.new(0.6, 0.66, 42) } do
			circle(moon, UDim2.fromScale(crater.X, crater.Y), crater.Z, rgb(235, 210, 130))
		end
	end

	text(sky, "ESTÁ DE NOITE!", 62, 92, WHITE)
	text(sky, "O caminho abre em", 146, 48, WHITE)
	timer = text(sky, "", 225, 100, GOLD)

	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Position = UDim2.new(0.5, 0, 0, 312)
	bar.Size = UDim2.fromOffset(BAR.X, BAR.Y)
	bar.BackgroundColor3 = rgb(15, 12, 45)
	bar.Parent = sky
	round(bar)
	local border = Instance.new("UIStroke")
	border.Color = Color3.new(1, 1, 1)
	border.Thickness = 4
	border.Parent = bar
	fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = GOLD[2]
	fill.Parent = bar
	round(fill)

	surface.Parent = wall
	return surface
end

local function draw()
	local surface = gui
	if not surface then
		return
	end
	surface.Enabled = isNight
	if isNight then
		local left = math.max(0, changesAt - Workspace:GetServerTimeNow())
		fill.Size = UDim2.fromScale(math.clamp(1 - left / NightConfig.wallSeconds, 0, 1), 1)
		TweenService:Create(fill, TweenInfo.new(left, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 1) }):Play()
		NightWall.tick()
	end
end

function NightWall.start()
	task.spawn(function()
		gui = build(Workspace:WaitForChild("Map"):WaitForChild("NightWall") :: BasePart)
		draw()
	end)
end

function NightWall.set(night: boolean, at: number)
	isNight, changesAt = night, at
	draw()
end

function NightWall.tick()
	if gui and isNight then
		timer.Text = Format.duration(changesAt - Workspace:GetServerTimeNow())
	end
end

return NightWall
