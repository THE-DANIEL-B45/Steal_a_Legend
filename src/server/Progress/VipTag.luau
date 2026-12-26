--!strict
-- Nome dourado com etiqueta VIP acima do personagem, no lugar do nome padrão. Todos veem.
local GOLD = Color3.fromRGB(255, 205, 60)
local DARK = Color3.fromRGB(60, 42, 10)
local MAX_DISTANCE = 100

local function createLabel(parent: Instance, text: string, y: number, size: UDim2): TextLabel
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.fromScale(0.5, y)
	label.Size = size
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = text
	label.Parent = parent
	return label
end

local function showVipTag(player: Player)
	local character = player.Character
	local head = character and character:WaitForChild("Head", 10)
	local humanoid = character and character:WaitForChild("Humanoid", 10)
	if not head or not humanoid or head:FindFirstChild("VipTag") then
		return
	end
	(humanoid :: Humanoid).DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	local gui = Instance.new("BillboardGui")
	gui.Name = "VipTag"
	gui.Size = UDim2.fromScale(6, 1.6)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 2.2, 0)
	gui.MaxDistance = MAX_DISTANCE

	local badge = createLabel(gui, "VIP", 0, UDim2.fromScale(0.24, 0.42))
	badge.BackgroundTransparency = 0
	badge.BackgroundColor3 = GOLD
	badge.TextColor3 = DARK
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.3, 0)
	corner.Parent = badge

	local name = createLabel(gui, player.DisplayName, 0.48, UDim2.fromScale(1, 0.52))
	name.TextColor3 = GOLD
	name.TextStrokeColor3 = DARK
	name.TextStrokeTransparency = 0
	gui.Parent = head
end

return showVipTag
