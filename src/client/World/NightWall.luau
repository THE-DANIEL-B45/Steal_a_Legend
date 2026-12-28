--!strict
-- Tela no paredão que fecha o corredor. À noite, avisa que é noite e quanto falta para ele abrir; na cena de abertura de um
-- evento, mostra o nome dele, e depois o paredão cai.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Format = require(Shared:WaitForChild("Format"))
local EventSceneConfig = require(Shared.Config:WaitForChild("EventSceneConfig"))
local NightConfig = require(Shared.Config.NightConfig)
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared:WaitForChild("Types"))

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
local back: UIGradient
local nightOnly: { GuiObject } = {}
local eventTitle: TextLabel
local scene: string? -- evento que está abrindo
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
	back = gradient

	local random = Random.new(7)
	for _ = 1, STARS do
		local at = UDim2.fromScale(random:NextNumber(0.01, 0.99), random:NextNumber(0.03, 0.8))
		local star = circle(sky, at, random:NextInteger(3, 8), rgb(255, 250, 220))
		star.BackgroundTransparency = random:NextNumber(0, 0.5)
	end
	for _, side in { -1, 1 } do
		local at = UDim2.new(0.5, side * 540, 0.42, 0)
		local halo = circle(sky, at, 210, rgb(255, 240, 170))
		halo.BackgroundTransparency = 0.85
		table.insert(nightOnly, halo)
		local moon = circle(sky, at, 160, rgb(255, 240, 175))
		table.insert(nightOnly, moon)
		for _, crater in { Vector3.new(0.32, 0.35, 34), Vector3.new(0.65, 0.28, 20), Vector3.new(0.6, 0.66, 42) } do
			circle(moon, UDim2.fromScale(crater.X, crater.Y), crater.Z, rgb(235, 210, 130))
		end
	end

	table.insert(nightOnly, text(sky, "ESTÁ DE NOITE!", 62, 92, WHITE))
	table.insert(nightOnly, text(sky, "O caminho abre em", 146, 48, WHITE))
	timer = text(sky, "", 225, 100, GOLD)
	table.insert(nightOnly, timer)
	eventTitle = text(sky, "", 180, 100, GOLD)

	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Position = UDim2.new(0.5, 0, 0, 312)
	bar.Size = UDim2.fromOffset(BAR.X, BAR.Y)
	bar.BackgroundColor3 = rgb(15, 12, 45)
	bar.Parent = sky
	table.insert(nightOnly, bar)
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
	surface.Enabled = isNight or scene ~= nil
	local wall = if scene then EventSceneConfig.walls[scene] else nil
	eventTitle.Visible = wall ~= nil
	for _, object in nightOnly do
		object.Visible = wall == nil
	end
	back.Color = SKY
	if wall then
		eventTitle.Text = wall.text
		eventTitle.TextSize = wall.pixels
		back.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, wall.sky[1]),
			ColorSequenceKeypoint.new(0.6, wall.sky[2]),
			ColorSequenceKeypoint.new(1, wall.sky[3]),
		})
	end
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

-- O paredão de verdade some na hora, no servidor: quem cai é uma cópia.
local function fall()
	local wall = gui and gui.Parent
	if not wall or not wall:IsA("BasePart") then
		return
	end
	local copy = wall:Clone()
	copy.Name = "FallingWall"
	copy.Transparency = 0
	copy.CanCollide, copy.CanQuery, copy.CanTouch = false, false, false
	copy.Parent = Workspace
	local seconds = EventSceneConfig.wallSeconds
	TweenService:Create(copy, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		CFrame = wall.CFrame - Vector3.yAxis * (wall.Size.Y + 2),
	}):Play()
	Debris:AddItem(copy, seconds)
end

function NightWall.setEvent(status: Types.EventStatus)
	if scene and status.active and not isNight then
		fall()
	end
	scene = if status.sceneAt then status.id else nil
	draw()
end

function NightWall.tick()
	if gui and isNight then
		timer.Text = Format.duration(changesAt - Workspace:GetServerTimeNow())
	end
end

return NightWall
