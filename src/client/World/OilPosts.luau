--!strict
-- Os postes que enchem a lanterna durante o Eclipse: brotam do chão no começo e afundam no fim. O lugar deles e o
-- alcance são os mesmos das regras do servidor (VampireMath.getLamps e EventConfig.eclipse.lampDistance).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EventConfig = require(Shared:WaitForChild("Config"):WaitForChild("EventConfig"))
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local VampireMath = require(Shared:WaitForChild("VampireMath"))

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))
local LanternView = require(script.Parent:WaitForChild("LanternView"))

local rgb = Color3.fromRGB
local STONE = rgb(120, 112, 140)
local WOOD = rgb(128, 84, 48)
local METAL = rgb(70, 60, 84)
local GOLD = rgb(235, 175, 70)
local AMBER = rgb(255, 180, 70)
local HEIGHT = 11 -- do chão ao centro da lanterna
local DEPTH = 16 -- quanto fica enterrado antes de brotar
local RISE_SECONDS = 1
local TEXT = "RECARREGUE A\nLANTERNA AQUI!"
local ICON = "rbxassetid://132160586991855" -- fogo
-- Círculo de luz no chão, do tamanho da área que protege.
local SEGMENTS = 36
local CURTAIN_HEIGHT = 3.5
local PULSE_SECONDS = 1.8 -- cada onda, do poste até a borda
local BOB = 0.12 -- quanto a placa sobe e desce, em parte da altura dela

local OilPosts = {}

type Post = { model: Model, curtain: { BasePart }, wave: BasePart, sign: GuiObject }

local posts: { Post } = {}
local glowing: RBXScriptConnection?
local visible = false

-- Sempre por cima do cenário, e com um tamanho mínimo em pixels, para achar o poste de longe.
local function addSign(part: BasePart): GuiObject
	local gui = Instance.new("BillboardGui")
	gui.Name = "OilSign"
	gui.Size = UDim2.new(13, 70, 6.5, 35)
	gui.StudsOffset = Vector3.new(0, 7.5, 0)
	gui.LightInfluence = 0
	gui.AlwaysOnTop = true
	gui.MaxDistance = 400
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	holder.Parent = gui

	local plate = Instance.new("Frame")
	plate.AnchorPoint = Vector2.new(0.5, 0)
	plate.Position = UDim2.fromScale(0.5, 0.12)
	plate.Size = UDim2.fromScale(1, 0.62)
	plate.BackgroundColor3 = Color3.new(1, 1, 1)
	plate.Parent = holder
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.18, 0)
	corner.Parent = plate
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(rgb(255, 170, 45), rgb(205, 80, 20))
	gradient.Rotation = 90
	gradient.Parent = plate
	local stroke = Instance.new("UIStroke")
	stroke.Color = rgb(70, 24, 8)
	stroke.Thickness = 3
	stroke.Parent = plate

	local icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Image = ICON
	icon.ScaleType = Enum.ScaleType.Fit
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.13, 0.42)
	icon.Size = UDim2.fromScale(0.3, 1.25)
	icon.Rotation = -10
	icon.ZIndex = 2
	icon.Parent = plate
	local label = Instance.new("TextLabel")
	label.TextScaled = true
	label.Text = TEXT
	label.Position = UDim2.fromScale(0.27, 0.1)
	label.Size = UDim2.fromScale(0.69, 0.8)
	TextStyle.apply(label, { rgb(255, 255, 255), rgb(255, 240, 190) })
	label.Parent = plate
	local arrow = Instance.new("TextLabel")
	arrow.TextScaled = true
	arrow.Text = "▼"
	arrow.AnchorPoint = Vector2.new(0.5, 0)
	arrow.Position = UDim2.fromScale(0.5, 0.74)
	arrow.Size = UDim2.fromScale(0.3, 0.26)
	TextStyle.apply(arrow, { rgb(255, 225, 110), rgb(255, 150, 40) })
	arrow.Parent = holder
	gui.Parent = part
	return holder
end

local function build(): Post
	local model = Instance.new("Model")
	model.Name = "OilPost"
	local smooth = Enum.Material.SmoothPlastic
	local function add(color: Color3, size: Vector3, offset: CFrame, shape: Enum.PartType?): Part
		local part = EffectParts.new(color, smooth, model)
		part.Size = size
		part.CFrame = offset
		if shape then
			part.Shape = shape
		end
		return part
	end
	local upright = CFrame.Angles(0, 0, math.pi / 2)
	local base = add(STONE, Vector3.new(1, 5, 5), CFrame.new(0, 0.5, 0) * upright, Enum.PartType.Cylinder)
	add(STONE, Vector3.new(0.8, 3.4, 3.4), CFrame.new(0, 1.4, 0) * upright, Enum.PartType.Cylinder)
	add(METAL, Vector3.new(0.8, 8, 0.8), CFrame.new(0, 5.4, 0))
	for _, y in { 2.2, 5, 8.4 } do
		add(GOLD, Vector3.new(1.15, 0.35, 1.15), CFrame.new(0, y, 0))
	end
	add(METAL, Vector3.new(3, 0.4, 3), CFrame.new(0, 9.5, 0) * CFrame.Angles(0, math.pi / 4, 0))
	-- Barris de óleo ao pé dele.
	for index, spot in { Vector3.new(2.6, 0, 1.4), Vector3.new(3, 0, -1), Vector3.new(-2.7, 0, 0.6) } do
		local tall = if index == 2 then 1.7 else 2.3
		add(WOOD, Vector3.new(tall, 1.7, 1.7), CFrame.new(spot + Vector3.yAxis * tall / 2) * upright, Enum.PartType.Cylinder)
		for _, share in { 0.25, 0.75 } do
			add(METAL, Vector3.new(0.18, 1.82, 1.82), CFrame.new(spot + Vector3.yAxis * tall * share) * upright, Enum.PartType.Cylinder)
		end
		local oil = add(AMBER, Vector3.new(0.12, 1.3, 1.3), CFrame.new(spot + Vector3.yAxis * tall) * upright, Enum.PartType.Cylinder)
		oil.Material = Enum.Material.Neon
	end
	local parts, offsets, glass = LanternView.build(model, 2.6)
	for index, part in parts do
		part.CFrame = CFrame.new(0, HEIGHT, 0) * offsets[index]
	end
	local light = Instance.new("PointLight")
	light.Color = AMBER
	light.Range = 45
	light.Brightness = 1.8
	light.Parent = glass
	local sign = addSign(glass)

	-- Até onde a luz protege: o chão aceso, a borda com uma cortina de luz e uma onda que corre até ela.
	local radius = EventConfig.eclipse.lampDistance
	local function glow(size: Vector3, offset: CFrame, transparency: number, shape: Enum.PartType?): Part
		local part = add(AMBER, size, offset, shape)
		part.Material, part.Transparency, part.CastShadow = Enum.Material.Neon, transparency, false
		return part
	end
	glow(Vector3.new(0.12, radius * 2, radius * 2), CFrame.new(0, 0.1, 0) * upright, 0.72, Enum.PartType.Cylinder)
	local wave = glow(Vector3.new(0.12, 1, 1), CFrame.new(0, 0.16, 0) * upright, 1, Enum.PartType.Cylinder)
	local curtain: { BasePart } = {}
	local chord = 2 * radius * math.tan(math.pi / SEGMENTS)
	for index = 1, SEGMENTS do
		local edge = CFrame.Angles(0, index / SEGMENTS * math.pi * 2, 0) * CFrame.new(0, 0, radius)
		glow(Vector3.new(chord, 0.3, 0.45), edge * CFrame.new(0, 0.2, 0), 0.1)
		table.insert(curtain, glow(Vector3.new(chord, CURTAIN_HEIGHT, 0.1), edge * CFrame.new(0, CURTAIN_HEIGHT / 2, 0), 0.8))
	end
	-- Um facho para achar o poste de longe.
	glow(Vector3.new(120, 2.2, 2.2), CFrame.new(0, 74, 0) * upright, 0.72, Enum.PartType.Cylinder)

	model.PrimaryPart = base
	base.PivotOffset = base.CFrame:ToObjectSpace(CFrame.identity)
	return { model = model, curtain = curtain, wave = wave, sign = sign }
end

local function animate()
	local time = os.clock()
	local progress = time / PULSE_SECONDS % 1
	local width = EventConfig.eclipse.lampDistance * 2 * progress
	for _, post in posts do
		post.wave.Size = Vector3.new(0.12, width, width)
		post.wave.Transparency = 0.45 + 0.55 * progress
		for _, part in post.curtain do
			part.Transparency = 0.82 + 0.07 * math.sin(time * 3)
		end
		post.sign.Position = UDim2.fromScale(0, math.sin(time * 3) * BOB / 2)
	end
end

-- De 0 (enterrado) a 1 (de pé).
local function move(from: number, to: number)
	local spots = VampireMath.getLamps()
	local current = table.clone(posts)
	local startedAt = os.clock()
	local progress = 0
	while progress < 1 do
		progress = math.min((os.clock() - startedAt) / RISE_SECONDS, 1)
		local up = from + (to - from) * (1 - (1 - progress) ^ 3)
		for index, post in current do
			post.model:PivotTo(CFrame.new(spots[index] - Vector3.yAxis * DEPTH * (1 - up)))
		end
		RunService.RenderStepped:Wait()
	end
end

function OilPosts.setVisible(value: boolean)
	if value == visible then
		return
	end
	visible = value
	if value then
		for index, spot in VampireMath.getLamps() do
			local post = build()
			post.model:PivotTo(CFrame.new(spot - Vector3.yAxis * DEPTH))
			post.model.Parent = Workspace
			posts[index] = post
		end
		glowing = RunService.RenderStepped:Connect(animate)
		task.spawn(move, 0, 1)
	else
		if glowing then
			glowing:Disconnect()
			glowing = nil
		end
		local old = posts
		task.spawn(function()
			move(1, 0)
			for _, post in old do
				post.model:Destroy()
			end
		end)
		posts = {}
	end
end

return OilPosts
