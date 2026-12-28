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
local TEXT = "REABASTEÇA O ÓLEO AQUI!"
local ICON = "rbxassetid://132160586991855" -- fogo

local OilPosts = {}

local models: { Model } = {}
local visible = false

local function addSign(part: BasePart)
	local gui = Instance.new("BillboardGui")
	gui.Name = "OilSign"
	gui.Size = UDim2.fromScale(17, 5)
	gui.StudsOffset = Vector3.new(0, 5.4, 0)
	gui.LightInfluence = 0
	gui.MaxDistance = 320
	local icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Image = ICON
	icon.ScaleType = Enum.ScaleType.Fit
	icon.AnchorPoint = Vector2.new(0.5, 0)
	icon.Position = UDim2.fromScale(0.5, 0)
	icon.Size = UDim2.fromScale(1, 0.56)
	icon.Parent = gui
	local label = Instance.new("TextLabel")
	label.TextScaled = true
	label.Text = TEXT
	label.Position = UDim2.fromScale(0, 0.58)
	label.Size = UDim2.fromScale(1, 0.42)
	TextStyle.apply(label, { rgb(255, 250, 200), rgb(255, 185, 60) })
	label.Parent = gui
	gui.Parent = part
end

local function build(): Model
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
	addSign(glass)

	-- Até onde a luz protege, e um facho para achar o poste de longe.
	local width = EventConfig.eclipse.lampDistance * 2
	local ring = add(AMBER, Vector3.new(0.12, width, width), CFrame.new(0, 0.12, 0) * upright, Enum.PartType.Cylinder)
	ring.Material, ring.Transparency, ring.CastShadow = Enum.Material.Neon, 0.82, false
	local beam = add(AMBER, Vector3.new(120, 2.2, 2.2), CFrame.new(0, 74, 0) * upright, Enum.PartType.Cylinder)
	beam.Material, beam.Transparency, beam.CastShadow = Enum.Material.Neon, 0.72, false

	model.PrimaryPart = base
	base.PivotOffset = base.CFrame:ToObjectSpace(CFrame.identity)
	return model
end

-- De 0 (enterrado) a 1 (de pé).
local function move(from: number, to: number)
	local spots = VampireMath.getLamps()
	local current = table.clone(models)
	local startedAt = os.clock()
	local progress = 0
	while progress < 1 do
		progress = math.min((os.clock() - startedAt) / RISE_SECONDS, 1)
		local up = from + (to - from) * (1 - (1 - progress) ^ 3)
		for index, model in current do
			model:PivotTo(CFrame.new(spots[index] - Vector3.yAxis * DEPTH * (1 - up)))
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
			local model = build()
			model:PivotTo(CFrame.new(spot - Vector3.yAxis * DEPTH))
			model.Parent = Workspace
			models[index] = model
		end
		task.spawn(move, 0, 1)
	else
		local old = models
		task.spawn(function()
			move(1, 0)
			for _, model in old do
				model:Destroy()
			end
		end)
		models = {}
	end
end

return OilPosts
