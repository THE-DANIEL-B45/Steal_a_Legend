--!strict
-- Plaquinha ao lado de cada guardião com a Velocidade que ele exige: verde para quem já tem, vermelha para quem não tem.
-- Conta com a criatura seguidora, como na perseguição (SpeedService.getChaseVelocidade).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Format = require(Shared:WaitForChild("Format"))
local Formulas = require(Shared.Formulas)
local RegionConfig = require(Shared.Config.RegionConfig)
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared.Types)

local UI = script.Parent.Parent:WaitForChild("UI")
local HudKit = require(UI:WaitForChild("HudKit"))
local Icons = require(UI:WaitForChild("Icons"))
local WoodSign = require(script.Parent:WaitForChild("WoodSign"))

local SIZE = Vector2.new(8.4, 3.1)
local HEIGHT = 3.8 -- acima dos ovos, que ficam na frente
local TO_MIDDLE, BACK = 12, 5 -- studs a partir do guardião: para o meio do corredor e para trás
local TURN = math.rad(12) -- para quem vem pelo meio
local PIXELS_PER_STUD = 45 -- o texto do Roblox vai só até 100 pixels
local MAX_DISTANCE = 220
local REACHED = HudKit.colors.money
local MISSING = { Color3.fromRGB(255, 115, 95), Color3.fromRGB(255, 45, 55) }

local GuardianSigns = {}

local labels: { [number]: TextLabel } = {}
local current: Types.PlayerState?

local function draw()
	local state = current
	if not state then
		return
	end
	local follower = if state.followerId then state.items[state.followerId] else nil
	local velocidade = state.velocidade * Formulas.followerMultiplier(follower)
	for regionId, label in labels do
		TextStyle.setColors(label, if velocidade >= RegionConfig[regionId].requirement then REACHED else MISSING)
	end
end

local function create(regionId: number, guardian: CFrame)
	local model, gui = WoodSign.create("GuardianSign", SIZE, HEIGHT, PIXELS_PER_STUD)
	gui.MaxDistance = MAX_DISTANCE
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = gui
	HudKit.icon(gui, Icons.velocidade, 108)
	local label = Instance.new("TextLabel")
	label.LayoutOrder = 1
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Size = UDim2.fromScale(0, 1)
	label.TextSize = 92
	label.Text = Format.number(RegionConfig[regionId].requirement)
	TextStyle.apply(label, MISSING)
	label.Parent = gui
	labels[regionId] = label

	for _, part in model:GetChildren() do
		(part :: BasePart).CanQuery = false -- não atrapalha pegar os ovos
	end
	-- No mundo, e não no PlayerGui, para o Eclipse escondê-la de longe (Blindness).
	gui.Parent = gui.Adornee
	local toMiddle = -math.sign(guardian.X)
	local position = guardian.Position + Vector3.new(toMiddle * TO_MIDDLE, 0, -BACK)
	model:PivotTo(CFrame.lookAt(position, position + Vector3.zAxis) * CFrame.Angles(0, toMiddle * TURN, 0))
	model.Parent = Workspace
end

function GuardianSigns.start()
	task.spawn(function()
		local map = Workspace:WaitForChild("Map")
		for regionId in RegionConfig do
			create(regionId, map:WaitForChild(`Region{regionId}`):GetAttribute("GuardianCFrame") :: CFrame)
		end
		draw()
	end)
end

function GuardianSigns.update(state: Types.PlayerState)
	current = state
	draw()
end

return GuardianSigns
