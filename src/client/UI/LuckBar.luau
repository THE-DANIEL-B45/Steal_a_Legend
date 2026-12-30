--!strict
-- Barra da sorte: desce do alto da tela a cada ovo aberto e sobe um passo. Cheia, este ovo vem Ótimo ou melhor.
-- Quem conta e sorteia é o servidor (TempleService); aqui é só o desenho.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EggConfig = require(Shared.Config.EggConfig)
local Formulas = require(Shared.Formulas)
local Label = require(Shared.Label)
local NameTagConfig = require(Shared.Config.NameTagConfig)

local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local Hud = require(script.Parent.Hud)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local StudUI = require(script.Parent:WaitForChild("StudUI"))
local burst = require(script.Parent:WaitForChild("burst"))

local rgb = Color3.fromRGB
local SIZE = Vector2.new(540, 100)
local BAR = Vector2.new(352, 34)
local BAR_AT = Vector2.new(84, 54)
local GAP = 12 -- abaixo dos avisos do topo
local MIN_SCALE = 0.62
local SECONDS = 3.5 -- [TESTAR] na tela: sai quando a roleta da qualidade chega
local FILL_DELAY = 0.4 -- a barra chega e só depois sobe
local OUTLINE = rgb(45, 8, 85)
local FILL = StudUI.seq(rgb(255, 240, 110), rgb(255, 160, 20))
local OPEN = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local CLOSE = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local GROW = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local LuckBar = {}

local screen: ScreenGui
local holder: Frame
local fill: Frame
local label: TextLabel
local shadow: TextLabel
local starScale: UIScale
local rays: ImageLabel
local effects: Frame
local shownAt = 0

local function getText(opened: number): string
	local left = EggConfig.luck.eggs - opened
	if left <= 0 then
		return "GUARANTEED LUCK!"
	end
	return if left == 1 then "Luck on the next egg!" else `Luck in {left} eggs`
end

local function setText(text: string)
	label.Text = text
	shadow.Text = text
end

local function place(open: boolean): UDim2
	return UDim2.new(0.5, 0, 0, if open then Hud.getAlertsBottom() + GAP else -SIZE.Y * 2)
end

function LuckBar.start()
	screen = Kit.screen("LuckBar", 11)
	screen.Enabled = false
	holder = Instance.new("Frame")
	holder.Name = "Holder"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	holder.Position = place(false)
	HudKit.scale(holder, MIN_SCALE, SIZE.X + 40)
	holder.Parent = screen

	local panel = StudUI.StudPanel(holder, { Size = UDim2.fromScale(1, 1), Gradient = "violet", Corner = 10, Stroke = 4 })
	StudUI.Image(panel, Icons.luck, { Size = UDim2.fromOffset(92, 92), Position = UDim2.fromOffset(34, 46), Rotation = -12, ZIndex = 8 })
	label, shadow = StudUI.ShadowText(panel, "", {
		Max = 34,
		Size = UDim2.fromOffset(BAR.X, 40),
		Position = UDim2.fromOffset(BAR_AT.X + BAR.X / 2, 30),
		Stroke = OUTLINE,
		Thickness = 3,
	})

	local bar = StudUI.ProgressBar(panel, {
		Size = UDim2.fromOffset(BAR.X, BAR.Y),
		Position = UDim2.fromOffset(BAR_AT.X, BAR_AT.Y),
		Progress = 0,
		Fill = FILL,
		Text = "",
		ZIndex = 5,
	})
	fill = bar:FindFirstChild("Remplissage") :: Frame -- nome do kit
	-- Um risco entre um ovo e o seguinte.
	for index = 1, EggConfig.luck.eggs - 1 do
		StudUI.new("Frame", {
			Name = "Step",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = rgb(8, 12, 14),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(index / EggConfig.luck.eggs, 0),
			Size = UDim2.new(0, 3, 1, 0),
			ZIndex = 8,
		}, bar)
	end

	-- O prêmio no fim da barra: a estrela e a qualidade que ela garante.
	local star = StudUI.new("Frame", {
		Name = "Star",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(SIZE.X - 48, 46),
		Size = UDim2.fromOffset(110, 110),
		ZIndex = 9,
	}, panel)
	starScale = StudUI.new("UIScale", {}, star)
	rays = StudUI.Sunburst(star, 170, { Position = UDim2.fromScale(0.5, 0.5), Transparency = 1, Color = rgb(255, 235, 120), ZIndex = 9 })
	StudUI.Image(star, Icons.star, { Size = UDim2.fromOffset(104, 104), Rotation = 8, ZIndex = 10 })
	local colors = NameTagConfig.qualities[EggConfig.luck.quality]
	StudUI.Text(star, `{Label.of(EggConfig.luck.quality)}+`, {
		Max = 30,
		Size = UDim2.fromOffset(110, 34),
		Position = UDim2.fromOffset(55, 92),
		Gradient = ColorSequence.new(colors[1], colors[#colors]),
		Stroke = OUTLINE,
		Thickness = 3.5,
		ZIndex = 11,
	})
	effects = StudUI.new("Frame", {
		Name = "Effects",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 12,
	}, star)
	StudUI.new("UIScale", { Scale = 0.34 }, effects)

	RunService.RenderStepped:Connect(function()
		if screen.Enabled then
			rays.Rotation = os.clock() * 60 % 360
		end
	end)
end

local function hide()
	shownAt = 0
	local tween = TweenService:Create(holder, CLOSE, { Position = place(false) })
	tween.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed and shownAt == 0 then
			screen.Enabled = false
		end
	end)
	tween:Play()
end

-- `opened`: a posição deste ovo na barra, de 1 até EggConfig.luck.eggs.
function LuckBar.show(opened: number)
	local now = os.clock()
	shownAt = now
	local total = EggConfig.luck.eggs
	local lucky = Formulas.isLucky(opened)
	effects:ClearAllChildren()
	rays.ImageTransparency = 1
	starScale.Scale = 1
	fill.Size = UDim2.fromScale((opened - 1) / total, 1)
	setText(getText(opened - 1))
	screen.Enabled = true
	TweenService:Create(holder, OPEN, { Position = place(true) }):Play()

	task.delay(FILL_DELAY, function()
		if shownAt ~= now then
			return
		end
		TweenService:Create(fill, GROW, { Size = UDim2.fromScale(opened / total, 1) }):Play()
		setText(getText(opened))
		starScale.Scale = if lucky then 1.7 else 1.25
		TweenService:Create(starScale, GROW, { Scale = if lucky then 1.2 else 1 }):Play()
		if lucky then
			rays.ImageTransparency = 0.25
			GameSounds.play("luckFull")
			burst(effects, { rgb(255, 245, 150), rgb(255, 180, 30) }, 2, 24)
		else
			GameSounds.play("luck", opened / total)
		end
	end)
	task.delay(SECONDS, function()
		if shownAt == now then
			hide()
		end
	end)
end

return LuckBar
