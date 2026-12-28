--!strict
-- Explosão de anéis, brilhos e confete no centro de um quadro. Usada pela roleta de qualidade e pela fusão.
-- As medidas são para um quadro de 490 x 570; um UIScale nele muda o tamanho de tudo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local HatchShowConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("HatchShowConfig"))

local MenuKit = require(script.Parent:WaitForChild("MenuKit"))

local function newImage(parent: Instance, name: string, image: string, size: UDim2, position: UDim2): ImageLabel
	local label = Instance.new("ImageLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Image = image
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Size = size
	label.Position = position
	label.Parent = parent
	return label
end

-- Brilhos que piscam em volta do centro.
local function twinkle(effects: Frame, colors: { Color3 }, count: number)
	local random = Random.new()
	for index = 1, count do
		local position = UDim2.new(random:NextNumber(-0.08, 1.08), 0, 0.5, random:NextNumber(-150, 150))
		local star = newImage(effects, "Star", HatchShowConfig.images.sparkle, UDim2.new(), position)
		star.ImageColor3 = if index % 2 == 0 then Color3.new(1, 1, 1) else colors[1]
		star.Rotation = random:NextNumber(-20, 20)
		local size = random:NextInteger(50, 110)
		local grow = TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true, random:NextNumber(0, 1.6))
		local tween = TweenService:Create(star, grow, { Size = UDim2.fromOffset(size, size), Rotation = star.Rotation + 40 })
		tween.Completed:Once(function()
			star:Destroy()
		end)
		tween:Play()
	end
end

local function burst(effects: Frame, colors: { Color3 }, rings: number, confetti: number)
	local center = UDim2.fromScale(0.5, 0.5)
	local tint = colors[1]:Lerp(Color3.new(1, 1, 1), 0.15)
	-- O primeiro anel para em volta do centro e some devagar; os outros abrem e passam.
	for index = 1, rings + 1 do
		local ring = newImage(effects, "Ring", HatchShowConfig.images.ring, UDim2.fromOffset(180, 180), center)
		ring.ImageColor3 = tint
		local stays = index == 1
		local size = if stays then 690 else 800 + index * 130
		local delay = (index - 1) * 0.14
		local open = TweenInfo.new(
			if stays then 0.45 else 0.85,
			if stays then Enum.EasingStyle.Back else Enum.EasingStyle.Quart,
			Enum.EasingDirection.Out,
			0,
			false,
			delay
		)
		ring.ImageTransparency = if stays then 0.05 else 0.4
		TweenService:Create(ring, open, { Size = UDim2.fromOffset(size, size) }):Play()
		local fade = TweenService:Create(
			ring,
			if stays then TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.7) else open,
			{ ImageTransparency = 1 }
		)
		fade.Completed:Once(function()
			ring:Destroy()
		end)
		fade:Play()
	end
	twinkle(effects, colors, 6 + rings * 4)
	local random = Random.new()
	for index = 1, confetti do
		local bit = Instance.new("Frame")
		bit.Name = "Confetti"
		bit.AnchorPoint = Vector2.new(0.5, 0.5)
		bit.BorderSizePixel = 0
		bit.Size = UDim2.fromOffset(random:NextInteger(12, 24), random:NextInteger(12, 24))
		bit.Position = center
		bit.Parent = effects
		bit.BackgroundColor3 = if index % 4 == 0 then Color3.new(1, 1, 1) else colors[index % #colors + 1]
		bit.Rotation = random:NextNumber(0, 360)
		MenuKit.stroke(bit, MenuKit.outline, 2)
		local angle = random:NextNumber(0, math.pi * 2)
		local reach = random:NextNumber(200, 460)
		local seconds = random:NextNumber(0.8, 1.5)
		local move = TweenService:Create(bit, TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = center + UDim2.fromOffset(math.cos(angle) * reach, math.sin(angle) * reach * 0.8 + 60),
			Rotation = bit.Rotation + random:NextNumber(-360, 360),
		})
		move:Play()
		local shrink = TweenService:Create(bit, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, seconds - 0.35), {
			Size = UDim2.new(),
		})
		shrink.Completed:Once(function()
			bit:Destroy()
		end)
		shrink:Play()
	end
end

return burst
