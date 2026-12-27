--!strict
-- Bolha da esteira, que surge em um lugar diferente a cada vez, e o tempo restante do bônus.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Remotes = require(Shared.Remotes)
local SpeedConfig = require(Shared.Config.SpeedConfig)
local TreadmillGainConfig = require(Shared.Config:WaitForChild("TreadmillGainConfig"))
local Types = require(Shared.Types)

local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local Toast = require(script.Parent.Toast)

local PIXELS = 170 -- em uma tela com 980 de altura
local MIN_SCALE = 0.6 -- menor que isso, fica ruim para o dedo
local HURRY_SECONDS = 2 -- no fim, treme para chamar atenção
local OPEN = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local CLOSE = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local BURST = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local rgb = Color3.fromRGB

local Bubble = {}

local rng = Random.new()
local holder: Frame -- posição e tamanho na tela
local button: ImageButton
local pop: UIScale -- entrada e saída
local cursor: ImageLabel
local ring: Frame
local ringScale: UIScale
local ringStroke: UIStroke
local bonusGroup: Frame
local bonusLabel: TextLabel
local bubble: { id: number, expiresAt: number }?
local bonusEndsAt: number?
local lastPlace: Vector2?

local function hide()
	bubble = nil
	button.Active = false
	TweenService:Create(pop, CLOSE, { Scale = 0 }):Play()
end

local function click()
	local clicked = bubble
	if not clicked then
		return
	end
	hide()
	ringScale.Scale = 1
	ringStroke.Transparency = 0
	TweenService:Create(ringScale, BURST, { Scale = 1.8 }):Play()
	TweenService:Create(ringStroke, BURST, { Transparency = 1 }):Play()
	local ok, result = pcall(function(): Types.Result
		return Remotes.func("ClickBubble"):InvokeServer(clicked.id)
	end)
	if not ok or not result.ok then
		Toast.show(ok and result.message or "Não foi possível ativar o bônus.")
	end
end

local function circle(object: GuiObject, color: Color3, thickness: number): UIStroke
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = object
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = object
	return stroke
end

local function createButton(screen: ScreenGui)
	holder = Instance.new("Frame")
	holder.Name = "Bubble"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.fromOffset(PIXELS, PIXELS)
	HudKit.scale(holder, MIN_SCALE)

	ring = Instance.new("Frame")
	ring.Name = "Ring"
	ring.BackgroundTransparency = 1
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromScale(1, 1)
	ringStroke = circle(ring, rgb(150, 225, 255), 6)
	ringStroke.Transparency = 1
	ringScale = Instance.new("UIScale")
	ringScale.Parent = ring
	ring.Parent = holder

	button = Instance.new("ImageButton")
	button.Name = "Button"
	button.AutoButtonColor = false
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.fromScale(0.5, 0.5)
	button.Size = UDim2.fromScale(1, 1)
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.Active = false
	button.Activated:Connect(click)
	circle(button, rgb(18, 62, 150), 7)
	local fill = Instance.new("UIGradient")
	fill.Color = ColorSequence.new(rgb(125, 215, 255), rgb(40, 125, 240))
	fill.Rotation = 90
	fill.Parent = button
	pop = Instance.new("UIScale")
	pop.Scale = 0
	pop.Parent = button

	-- Reflexo de bolha, no alto à esquerda.
	local shine = Instance.new("Frame")
	shine.BackgroundColor3 = Color3.new(1, 1, 1)
	shine.BackgroundTransparency = 0.45
	shine.BorderSizePixel = 0
	shine.AnchorPoint = Vector2.new(0.5, 0.5)
	shine.Position = UDim2.fromScale(0.27, 0.17)
	shine.Size = UDim2.fromScale(0.26, 0.1)
	shine.Rotation = -35
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = shine
	shine.Parent = button

	local shoe = HudKit.icon(button, Icons.velocidadeGold, 118)
	shoe.AnchorPoint = Vector2.new(0.5, 0.5)
	shoe.Position = UDim2.fromScale(0.46, 0.44)
	shoe.Rotation = -12
	cursor = HudKit.icon(button, Icons.cursor, 58)
	cursor.AnchorPoint = Vector2.new(0.5, 0.5)
	cursor.ZIndex = 2
	local label = HudKit.text(button, `{SpeedConfig.bubbleMultiplier}x`, 74, HudKit.colors.bonus)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.95)
	label.Rotation = -5
	label.ZIndex = 3
	button.Parent = holder
	holder.Parent = screen
end

-- Longe do lugar da anterior.
local function pickPlace(): Vector2
	local min, max = TreadmillGainConfig.bubbleMin, TreadmillGainConfig.bubbleMax
	local place = min
	for _ = 1, 10 do
		place = Vector2.new(rng:NextNumber(min.X, max.X), rng:NextNumber(min.Y, max.Y))
		if not lastPlace or (place - lastPlace).Magnitude >= TreadmillGainConfig.bubbleMinDistance then
			break
		end
	end
	lastPlace = place
	return place
end

function Bubble.start()
	local screen = Kit.screen("Bubble", 5)
	createButton(screen)

	bonusGroup = HudKit.group(screen, "Bonus", Enum.FillDirection.Horizontal, 8)
	bonusGroup.AnchorPoint = Vector2.new(0.5, 1)
	bonusGroup.Position = UDim2.new(0.5, 0, 1, -70) -- acima da mochila
	bonusGroup.Visible = false
	HudKit.scale(bonusGroup)
	HudKit.icon(bonusGroup, Icons.velocidadeGold, 56)
	bonusLabel = HudKit.text(bonusGroup, "", 40, HudKit.colors.bonus)

	RunService.RenderStepped:Connect(function()
		local current = bubble
		if not current then
			return
		end
		local now = os.clock()
		local hurry = current.expiresAt - Workspace:GetServerTimeNow() < HURRY_SECONDS
		button.Rotation = if hurry then math.sin(now * 38) * 5 else math.sin(now * 3) * 3
		-- O cursor "clica" na bolha.
		local tap = math.max(0, math.sin(now * 7)) * 0.05
		cursor.Position = UDim2.fromScale(0.76 - tap, 0.62 - tap)
	end)
end

function Bubble.spawned(bubbleId: number, expiresAt: number)
	bubble = { id = bubbleId, expiresAt = expiresAt }
	local place = pickPlace()
	holder.Position = UDim2.fromScale(place.X, place.Y)
	button.Active = true
	pop.Scale = 0
	TweenService:Create(pop, OPEN, { Scale = 1 }):Play()
	Bubble.tick()
end

function Bubble.update(state: Types.PlayerState)
	bonusEndsAt = state.bubbleBonusEndsAt
	Bubble.tick()
end

function Bubble.tick()
	local now = Workspace:GetServerTimeNow()
	if bubble and bubble.expiresAt <= now then
		hide()
	end
	local left = if bonusEndsAt then bonusEndsAt - now else 0
	bonusGroup.Visible = left > 0
	if left > 0 then
		bonusLabel.Text = `Velocidade {SpeedConfig.bubbleMultiplier}x: {Format.duration(left)}`
	end
end

return Bubble
