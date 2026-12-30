--!strict
-- Cena da fusão, no lugar da lista da janela: as fotos tremem, se batem, e a criatura nova aparece com a chance subindo.
-- O servidor já fundiu: fechar a janela no meio não perde nada. Um toque adianta a parte que está passando.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local EggConfig = require(Shared.Config.EggConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local FusionShowConfig = require(Shared.Config:WaitForChild("FusionShowConfig"))
local ItemText = require(Shared.ItemText)
local Label = require(Shared:WaitForChild("Label"))
local NameTagConfig = require(Shared.Config.NameTagConfig)
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared.Types)

local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local burst = require(script.Parent:WaitForChild("burst"))
local itemTile = require(script.Parent:WaitForChild("itemTile"))

local MARGIN = 14
local TILE = 220
local TILE_RESULT = 240
local SIDE = 215 -- do centro da cena ao centro de cada foto
local TILES_Y = 247 -- enquanto tremem
local RESULT_Y = 162
local TOUCH = 70 -- distância do centro em que as fotos se batem
local CHEER_WIDTH = 290
local LETTER_WIDTH = 0.46 -- parte do tamanho da letra
local WHITE = Color3.new(1, 1, 1)
local THEME = { Color3.fromRGB(88, 52, 150), Color3.fromRGB(36, 24, 74) }
local POP = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

type Tile = { holder: Frame, scale: UIScale, glow: Frame }

local FusionShow = {}

local cancelled = false
local skipped = false

local function pop(scale: UIScale, from: number)
	scale.Scale = from
	TweenService:Create(scale, POP, { Scale = 1 }):Play()
end

local function newScale(object: GuiObject, value: number): UIScale
	local scale = Instance.new("UIScale")
	scale.Scale = value
	scale.Parent = object
	return scale
end

local function newHolder(parent: Instance, name: string, size: Vector2, at: Vector2, z: number): Frame
	local holder = Instance.new("Frame")
	holder.Name = name
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.fromOffset(size.X, size.Y)
	holder.Position = UDim2.fromOffset(at.X, at.Y)
	holder.ZIndex = z
	holder.Parent = parent
	return holder
end

-- Clarão branco por cima de `parent`.
local function newGlow(parent: Instance, corner: number, z: number): Frame
	local glow = Instance.new("Frame")
	glow.Name = "Glow"
	glow.BackgroundColor3 = WHITE
	glow.BackgroundTransparency = 1
	glow.BorderSizePixel = 0
	glow.Size = UDim2.fromScale(1, 1)
	glow.ZIndex = z
	MenuKit.corner(glow, corner)
	glow.Parent = parent
	return glow
end

-- Foto presa pelo centro, que começa invisível, com tamanho zero.
local function newTile(parent: Instance, creature: Types.Creature, pixels: number, at: Vector2): Tile
	local holder = newHolder(parent, "Photo", Vector2.new(pixels, pixels), at, 5)
	local scale = newScale(holder, 0)
	itemTile(holder, creature, pixels)
	local modifier = NameTagConfig.modifiers[creature.modifier]
	if modifier then
		MenuKit.sticker(holder, Label.of(creature.modifier), {
			size = Vector2.new(132, 40),
			at = Vector2.new(-26, -14),
			theme = modifier.colors,
			rotation = -8,
		})
	end
	return { holder = holder, scale = scale, glow = newGlow(holder, 12, 8) }
end

local function newLabel(parent: Instance, size: number, colors: { Color3 }, at: Vector2): (TextLabel, UIScale)
	local label = HudKit.text(parent, "", size, colors)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromOffset(at.X, at.Y)
	label.ZIndex = 9
	return label, newScale(label, 1)
end

-- Chama `step` a cada quadro, de 0 a 1. Um toque pula para o fim. Devolve false se a janela fechou.
local function animate(seconds: number, step: ((progress: number, delta: number) -> ())?): boolean
	local elapsed = 0
	skipped = false
	repeat
		local delta = RunService.RenderStepped:Wait()
		elapsed += delta
		if cancelled then
			return false
		end
		if step then
			step(if skipped then 1 else math.min(elapsed / seconds, 1), delta)
		end
	until skipped or elapsed >= seconds
	return true
end

-- Estrelinha que sai da foto e é puxada para o meio.
local function pullSpark(stage: Frame, from: Vector2, to: Vector2, color: Color3)
	local star = MenuKit.image(stage, MenuKit.icons.sparkle, { size = Vector2.new(46, 46), color = color, z = 6 })
	star.Position = UDim2.fromOffset(from.X, from.Y)
	local tween = TweenService:Create(star, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = UDim2.fromOffset(to.X, to.Y),
		Size = UDim2.fromOffset(14, 14),
		Rotation = 180,
	})
	tween.Completed:Once(function()
		star:Destroy()
	end)
	tween:Play()
end

-- Entram, tremem cada vez mais e se batem.
local function joinTiles(stage: Frame, left: Tile, right: Tile, center: Vector2, color: Color3): boolean
	local config = FusionShowConfig
	local random = Random.new()
	local function place(distance: number, shake: number, clock: number)
		for index, tile in { left, right } do
			local side = if index == 1 then -1 else 1
			-- Frequências diferentes, para as duas não tremerem juntas.
			local x = math.sin(clock * (62 + index * 7)) * shake * config.shakePixels
			local y = math.cos(clock * (71 - index * 6)) * shake * config.shakePixels * 0.7
			tile.holder.Position = UDim2.fromOffset(center.X + side * distance + x, center.Y + y)
			tile.holder.Rotation = math.sin(clock * (54 + index * 5)) * shake * config.shakeDegrees
		end
	end

	place(SIDE, 0, 0)
	pop(left.scale, 0)
	pop(right.scale, 0)
	if not animate(config.appearSeconds) then
		return false
	end

	local clock, untilTick = 0, 0
	if not animate(config.shakeSeconds, function(progress, delta)
		clock += delta
		untilTick -= delta
		place(SIDE, 0.15 + 0.85 * progress ^ 1.5, clock)
		left.glow.BackgroundTransparency = 1 - 0.55 * progress ^ 2
		right.glow.BackgroundTransparency = left.glow.BackgroundTransparency
		if untilTick <= 0 then
			untilTick = config.firstTickSeconds + (config.lastTickSeconds - config.firstTickSeconds) * progress
			GameSounds.play("fuseShake", progress)
			for _, side in { -1, 1 } do
				local offset = Vector2.new(random:NextNumber(-90, 90), random:NextNumber(-100, 100))
				pullSpark(stage, center + Vector2.new(side * SIDE, 0) + offset, center, color)
			end
		end
	end) then
		return false
	end

	if not animate(config.pullSeconds, function(progress, delta)
		clock += delta
		place(SIDE + config.pullPixels * (1 - (1 - progress) ^ 2), 1 - progress, clock)
	end) then
		return false
	end
	return animate(config.slamSeconds, function(progress)
		place(SIDE + config.pullPixels + (TOUCH - SIDE - config.pullPixels) * progress ^ 2, 0, 0)
	end)
end

-- A chance sobe até a da criatura, com a cor passando pelos modificadores até o dela.
local function countChance(label: TextLabel, scale: UIScale, result: Types.Creature): boolean
	local config = FusionShowConfig
	local chance = Formulas.creatureChance(result)
	local goal = if chance then math.max(1, math.round(1 / chance)) else 1
	local steps: { { Color3 } } = {}
	for _, modifier in EggConfig.modifiers do
		local look = NameTagConfig.modifiers[modifier.id]
		table.insert(steps, if look then look.colors else HudKit.colors.white)
		if modifier.id == result.modifier then
			break
		end
	end
	local seconds = math.min(config.countBaseSeconds + config.countSecondsPerDigit * math.log10(goal), config.countMaxSeconds)
	local shown, shownStep = 0, 1
	if not animate(seconds, function(progress)
		local value = Formulas.countUp(goal, progress)
		scale.Scale = math.max(0.8 + 0.2 * progress, scale.Scale - 0.02)
		if value ~= shown then
			shown = value
			label.Text = `1 in {Format.odds(value)}`
			scale.Scale = 0.88 + 0.22 * progress
			GameSounds.play("hatchCount", progress)
		end
		local step = math.clamp(math.ceil(progress * #steps), 1, #steps)
		if step ~= shownStep then
			shownStep = step
			TextStyle.setColors(label, steps[step])
		end
	end) then
		return false
	end
	GameSounds.play("hatchCountEnd")
	pop(scale, 1.4)
	return true
end

local function run(stage: Frame, stageScale: UIScale, size: Vector2, best: Types.Creature, worst: Types.Creature, result: Types.Creature): boolean
	local config = FusionShowConfig
	local settings = config.results[result.modifier]
	local colors = NameTagConfig.modifiers[result.modifier].colors
	local joinAt = Vector2.new(size.X / 2, TILES_Y)
	local resultAt = Vector2.new(size.X / 2, RESULT_Y)

	local left, right = newTile(stage, best, TILE, joinAt), newTile(stage, worst, TILE, joinAt)
	local fused = newTile(stage, result, TILE_RESULT, joinAt)
	local flash = newGlow(stage, 12, 10)
	if not joinTiles(stage, left, right, joinAt, colors[1]) then
		return false
	end

	-- Pum.
	GameSounds.play("fuse")
	left.holder:Destroy()
	right.holder:Destroy()
	flash.BackgroundTransparency = 0
	TweenService:Create(flash, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
	pop(stageScale, 1.07)
	MenuKit.rays(stage, 0.5, colors[1])
	fused.glow.BackgroundTransparency = 0
	TweenService:Create(fused.glow, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
	pop(fused.scale, 0.3)
	TweenService:Create(fused.holder, POP, { Position = UDim2.fromOffset(resultAt.X, resultAt.Y) }):Play()
	local effects = newHolder(stage, "Effects", Vector2.new(490, 570), joinAt, 4) -- atrás da foto
	newScale(effects, 0.85)
	burst(effects, colors, settings.rings, settings.confetti)

	local name, nameScale = newLabel(
		stage,
		58,
		NameTagConfig.rarities[ItemText.rarity(result.creatureId, result.rarity)],
		Vector2.new(size.X / 2, 322)
	)
	name.Text = ItemText.title(result)
	pop(nameScale, 0.3)
	local odds, oddsScale = newLabel(stage, 62, HudKit.colors.white, Vector2.new(size.X / 2, 388))
	if not animate(config.countDelaySeconds) or not countChance(odds, oddsScale, result) then
		return false
	end

	local income = Formulas.incomePerSecond(result.regionId, result.rarity, result.modifier, result.quality)
	local incomeLabel, incomeScale = newLabel(stage, 40, NameTagConfig.income, Vector2.new(size.X / 2, 450))
	incomeLabel.Text = `${Format.number(income)}/s`
	pop(incomeScale, 0.3)
	local letters = utf8.len(settings.cheer) or 1
	local cheerSize = math.min(62, CHEER_WIDTH / (letters * LETTER_WIDTH)) -- cabe ao lado da foto
	local cheer, cheerScale = newLabel(stage, cheerSize, colors, Vector2.new(size.X - 160, 96))
	cheer.Text = settings.cheer
	cheer.Rotation = 7
	pop(cheerScale, 0.2)
	GameSounds.play("hatchResult")
	burst(effects, colors, 0, math.floor(settings.confetti / 2))
	return animate(config.holdSeconds)
end

-- Mostra a cena no lugar da lista e espera acabar.
function FusionShow.play(window: Kit.Window, best: Types.Creature, worst: Types.Creature, result: Types.Creature)
	cancelled = false
	local body = window.body
	local size = window.size - Vector2.one * MARGIN * 2
	local stage = MenuKit.plate(body.Parent :: Instance, {
		name = "FusionShow",
		size = size,
		theme = THEME,
		z = 2, -- atrás do cabeçalho, que as partículas podem alcançar
	})
	stage.AnchorPoint = Vector2.new(0.5, 0.5)
	stage.Position = UDim2.new(0.5, 0, 0, body.Position.Y.Offset + window.size.Y / 2)
	local stageScale = newScale(stage, 1)
	pop(stageScale, 0.9)
	local touch = Instance.new("TextButton")
	touch.Name = "Skip"
	touch.BackgroundTransparency = 1
	touch.Text = ""
	touch.Size = UDim2.fromScale(1, 1)
	touch.ZIndex = 20
	touch.Activated:Connect(function()
		skipped = true
	end)
	touch.Parent = stage
	body.Visible = false

	if run(stage, stageScale, size, best, worst, result) then
		local info = TweenInfo.new(FusionShowConfig.closeSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		TweenService:Create(stageScale, info, { Scale = 0 }):Play()
		animate(FusionShowConfig.closeSeconds)
	end
	stage:Destroy()
	body.Visible = true
end

-- A janela fechou no meio.
function FusionShow.cancel()
	cancelled = true
end

return FusionShow
