--!strict
-- Recarga do bastão: aparece depois de cada golpe, em cima da barra de itens, enche até poder bater de novo e some.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Hotbar = require(script.Parent:WaitForChild("Hotbar"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))

local HEIGHT = 24
local MIN_WIDTH = 250
local CHARGING = { Color3.fromRGB(120, 225, 255), Color3.fromRGB(40, 120, 245) }
local READY = { Color3.fromRGB(215, 255, 130), Color3.fromRGB(80, 205, 70) }
local READY_SECONDS = 0.35 -- cheia na tela, antes de sumir
local POP = TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local BatBar = {}

local frame: Frame
local bar: Frame
local glow: Frame
local scale: UIScale
local startedAt = 0
local seconds = 1
local ready = true
local shown = false

local function update()
	if not shown then
		return
	end
	local elapsed = os.clock() - startedAt
	local progress = math.clamp(elapsed / seconds, 0, 1)
	bar.Size = UDim2.new(progress, 0, 1, 0)
	bar.Visible = progress > 0.03
	-- Um brilho corre pela parte cheia, como energia.
	glow.Position = UDim2.fromScale(elapsed * 1.6 % 1.3 - 0.15, 0.5)
	if progress >= 1 and not ready then
		ready = true
		MenuKit.setTheme(bar, READY)
		scale.Scale = 1.08
		TweenService:Create(scale, POP, { Scale = 1 }):Play()
	end
	if elapsed > seconds + READY_SECONDS then
		shown = false
		Hotbar.setAbove(1, nil)
	end
end

-- `clickedAt`: os.clock() do clique que o servidor aceitou.
function BatBar.show(clickedAt: number, cooldown: number)
	startedAt, seconds, ready = clickedAt, cooldown, false
	frame.Size = UDim2.fromOffset(math.max(Hotbar.getWidth(), MIN_WIDTH), HEIGHT)
	MenuKit.setTheme(bar, CHARGING)
	if not shown then
		shown = true
		Hotbar.setAbove(1, frame)
		scale.Scale = 0.85
		TweenService:Create(scale, POP, { Scale = 1 }):Play()
	end
	update()
end

function BatBar.start()
	frame = Instance.new("Frame")
	frame.Name = "Bat"
	frame.BackgroundTransparency = 1
	scale = Instance.new("UIScale")
	scale.Parent = frame
	local plate = MenuKit.plate(frame, {
		size = Vector2.new(MIN_WIDTH, HEIGHT),
		theme = { Color3.fromRGB(22, 23, 34), Color3.fromRGB(34, 36, 52) },
		corner = 10,
		studs = false,
	})
	plate.Size = UDim2.fromScale(1, 1)
	local track = Instance.new("Frame")
	track.BackgroundTransparency = 1
	track.Position = UDim2.fromOffset(4, 4)
	track.Size = UDim2.new(1, -8, 1, -8)
	track.ZIndex = 4
	track.Parent = plate
	bar = MenuKit.plate(track, { name = "Bar", size = Vector2.zero, at = Vector2.zero, theme = CHARGING, corner = 7, outline = 0, studs = false })
	bar.ClipsDescendants = true
	glow = Instance.new("Frame")
	glow.Name = "Glow"
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.BackgroundColor3 = Color3.new(1, 1, 1)
	glow.BorderSizePixel = 0
	glow.Size = UDim2.new(0, 60, 1, 0)
	glow.ZIndex = 5
	local fade = Instance.new("UIGradient")
	fade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	fade.Parent = glow
	glow.Parent = bar
	RunService.RenderStepped:Connect(update)
end

return BatBar
