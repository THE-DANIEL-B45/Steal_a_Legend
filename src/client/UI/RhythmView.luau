--!strict
-- Desenho do jogo de ritmo da esteira: a trilha, a moldura, os tênis que caem e a barra de perfeição.
-- As medidas são em pixels do desenho, a partir do centro da moldura; um UIScale encolhe tudo junto.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RhythmConfig = require(Shared.Config:WaitForChild("RhythmConfig"))
local TextStyle = require(Shared:WaitForChild("TextStyle"))

local Hotbar = require(script.Parent:WaitForChild("Hotbar"))
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local burst = require(script.Parent:WaitForChild("burst"))

local rgb = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local CENTER = UDim2.fromScale(0.5, 0.5)
local MIDDLE = Vector2.new(0.5, 0.5)

-- `target` é parte da altura da tela; o resto, a distância do meio da moldura. No celular deitado tudo se junta.
-- Os botões ficam logo acima da barra de itens: `gap` é o espaço até ela, e `button`, a menor altura deles em pixels.
type Layout = {
	target: number,
	judgement: number,
	auto: number,
	hint: number,
	meter: number,
	meterScale: number,
	gap: number,
	button: number,
}
local TALL: Layout =
	{ target = 0.6, judgement = 98, auto = 92, hint = 146, meter = 78, meterScale = 1, gap = 22, button = 34 }
local SHORT: Layout =
	{ target = 0.42, judgement = -100, auto = 40, hint = 82, meter = 40, meterScale = 0.86, gap = 10, button = 38 }
local TARGET = 116 -- lado da moldura
local TARGET_CORNER = 30
local TARGET_COLORS = { rgb(255, 248, 190), rgb(255, 190, 40) }
local NOTE = 92
local METER = Vector2.new(50, 440)
local METER_X = 230
local METER_ROOM = 235 -- da barra até o fim dos nomes
local ROWS_X = 40
local MISS_COLORS = { rgb(255, 170, 150), rgb(235, 60, 70) }
local GOOD_COLORS = { rgb(200, 255, 150), rgb(60, 200, 90) }

-- Os níveis, com as cores prontas.
local LEVELS: { { name: string, from: number, multiplier: number, colors: { Color3 } } } = {}
for index, level in RhythmConfig.levels do
	local colors = {}
	for _, color in level.colors do
		table.insert(colors, rgb(color[1], color[2], color[3]))
	end
	LEVELS[index] = { name = level.name, from = level.from, multiplier = level.multiplier, colors = colors }
end

local MODE_BUTTON = Vector2.new(250, 54)
local LEAVE_BUTTON = Vector2.new(170, 54)
local BUTTON_GAP = 16

export type Mode = "hidden" | "game" | "auto"
export type Note = { frame: Frame, icon: ImageLabel, trail: Frame }

local RhythmView = {}

local root: Frame
local length = 600 -- da moldura até o alto da tela
local lane: Frame
local target: Frame
local targetScale: UIScale
local targetGradient: UIGradient
local effects: Frame
local judgement: TextLabel
local judgementScale: UIScale
local comboLabel: TextLabel
local hint: TextLabel
local meterHolder: Frame
local fill: Frame
local fillScale: UIScale
local rows: { { label: TextLabel, scale: UIScale, mark: Frame } } = {}
local banner: TextLabel
local bannerScale: UIScale
local autoLabel: TextLabel
local buttons: Frame
local meterScale: UIScale
local buttonsScale: UIScale
local modeButton: MenuKit.Button
local shownLevel = -1
local shownMeter = 0

local function tween(object: Instance, seconds: number, goal: { [string]: any }, style: Enum.EasingStyle?): Tween
	local info = TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local created = TweenService:Create(object, info, goal)
	created:Play()
	return created
end

local function newScale(parent: Instance): UIScale
	local scale = Instance.new("UIScale")
	scale.Parent = parent
	return scale
end

local function toSequence(colors: { Color3 }): ColorSequence
	return ColorSequence.new(colors[1], colors[#colors])
end

local function newText(name: string, size: number, at: Vector2, colors: { Color3 }): (TextLabel, UIScale)
	local label = HudKit.text(root, "", size, colors)
	label.Name = name
	label.AnchorPoint = MIDDLE
	label.Position = CENTER + UDim2.fromOffset(at.X, at.Y)
	label.ZIndex = 8
	return label, newScale(label)
end

-- Moldura só com a borda, sem nada dentro.
local function newOutline(parent: Instance, pixels: number, thickness: number, color: Color3): (Frame, UIStroke)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = MIDDLE
	frame.Position = CENTER
	frame.Size = UDim2.fromOffset(pixels, pixels)
	frame.BackgroundTransparency = 1
	MenuKit.corner(frame, TARGET_CORNER)
	local stroke = MenuKit.stroke(frame, color, thickness)
	frame.Parent = parent
	return frame, stroke
end

local function createLane()
	lane = Instance.new("Frame")
	lane.Name = "Lane"
	lane.AnchorPoint = Vector2.new(0.5, 1)
	lane.Position = CENTER - UDim2.fromOffset(0, TARGET / 2 + 8)
	lane.BackgroundColor3 = WHITE
	lane.BorderSizePixel = 0
	local fade = Instance.new("UIGradient")
	fade.Rotation = 90
	fade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.45),
		NumberSequenceKeypoint.new(1, 0.1),
	})
	fade.Parent = lane
	lane.Parent = root
end

local function createTarget()
	target = Instance.new("Frame")
	target.Name = "Target"
	target.AnchorPoint = MIDDLE
	target.Position = CENTER
	target.Size = UDim2.fromOffset(TARGET, TARGET)
	target.BackgroundTransparency = 1
	target.ZIndex = 4
	targetScale = newScale(target)
	newOutline(target, TARGET, 15, MenuKit.outline).Name = "Outline"
	newOutline(target, TARGET - 8, 4, MenuKit.outline).Name = "Inside"
	local gold, stroke = newOutline(target, TARGET, 10, WHITE)
	gold.Name = "Gold"
	gold.ZIndex = 2
	targetGradient = Instance.new("UIGradient")
	targetGradient.Rotation = 90
	targetGradient.Color = toSequence(TARGET_COLORS)
	targetGradient.Parent = stroke
	target.Parent = root
end

local function meterY(fraction: number): number
	return (METER.Y - 8) * (1 - fraction)
end

local function createMeter()
	meterHolder = Instance.new("Frame")
	meterHolder.Name = "Perfection"
	meterHolder.AnchorPoint = Vector2.new(0.5, 1)
	meterHolder.Size = UDim2.fromOffset(METER.X, METER.Y)
	meterHolder.BackgroundTransparency = 1
	meterScale = newScale(meterHolder)
	local plate = MenuKit.plate(meterHolder, {
		size = METER,
		at = Vector2.zero,
		theme = { rgb(22, 23, 34), rgb(34, 36, 52) },
		corner = 22,
		studs = false,
	})
	fill = MenuKit.plate(plate, { name = "Fill", size = Vector2.zero, theme = "gray", corner = 17, outline = 0, studs = false })
	fill.AnchorPoint = Vector2.new(0.5, 1)
	fill.Position = UDim2.new(0.5, 0, 1, -4)
	fillScale = newScale(fill)
	local icon = HudKit.icon(meterHolder, Icons.velocidadeGold, 78)
	icon.AnchorPoint = MIDDLE
	icon.Position = UDim2.new(0.5, 0, 1, 6)
	icon.Rotation = -10
	icon.ZIndex = 9
	for index, level in LEVELS do
		local mark = Instance.new("Frame")
		mark.Name = "Mark"
		mark.AnchorPoint = MIDDLE
		mark.Position = UDim2.new(0.5, 0, 0, 4 + meterY(level.from))
		mark.Size = UDim2.new(1, -8, 0, 4)
		mark.BackgroundColor3 = WHITE
		mark.BorderSizePixel = 0
		mark.ZIndex = 8
		mark.Parent = plate
		local label = HudKit.text(meterHolder, `{level.multiplier}x {level.name}`, 27, HudKit.colors.white)
		label.AnchorPoint = Vector2.new(0, 0.5)
		label.Position = UDim2.new(0.5, ROWS_X, 0, 4 + meterY(level.from))
		label.ZIndex = 9
		rows[index] = { label = label, scale = newScale(label), mark = mark }
	end
	meterHolder.Parent = root
end

-- Trocar de modo e sair, embaixo de tudo.
local function createButtons(onMode: () -> (), onLeave: () -> ())
	local holder = Instance.new("Frame")
	buttons = holder
	holder.Name = "Buttons"
	holder.AnchorPoint = Vector2.new(0.5, 1)
	holder.Size = UDim2.fromOffset(MODE_BUTTON.X + BUTTON_GAP + LEAVE_BUTTON.X, MODE_BUTTON.Y)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 10
	buttonsScale = newScale(holder)
	modeButton = MenuKit.button(holder, { name = "Mode", size = MODE_BUTTON, at = Vector2.zero, theme = "blue", text = "Auto", max = 30, onActivated = onMode })
	MenuKit.button(holder, {
		name = "Leave",
		size = LEAVE_BUTTON,
		at = Vector2.new(MODE_BUTTON.X + BUTTON_GAP, 0),
		theme = "red",
		text = "Leave",
		max = 30,
		onActivated = onLeave,
	})
	holder.Parent = root
end

local function resize()
	local screen = root.Parent :: ScreenGui
	local scale = HudKit.getScale()
	local layout = if HudKit.isShort() then SHORT else TALL
	root.Position = UDim2.fromScale(0.5, layout.target)
	judgement.Position = CENTER + UDim2.fromOffset(0, layout.judgement)
	autoLabel.Position = CENTER + UDim2.fromOffset(0, layout.auto)
	hint.Position = CENTER + UDim2.fromOffset(0, layout.hint)
	local bottom = screen.AbsoluteSize.Y * (1 - layout.target) - Hotbar.getHeight()
	buttons.Position = CENTER + UDim2.fromOffset(0, bottom / scale - layout.gap)
	meterScale.Scale = layout.meterScale
	buttonsScale.Scale = math.max(1, layout.button / (MODE_BUTTON.Y * scale))
	length = screen.AbsoluteSize.Y * layout.target / scale
	lane.Size = UDim2.fromOffset(8, math.max(length - TARGET / 2, 0))
	local half = screen.AbsoluteSize.X / 2 / scale
	meterHolder.Position = CENTER + UDim2.fromOffset(math.min(METER_X, half - METER_ROOM), layout.meter)
end

function RhythmView.start(onMode: () -> (), onLeave: () -> ())
	local screen = Kit.screen("Rhythm", 1)
	root = Instance.new("Frame")
	root.Name = "Root"
	root.AnchorPoint = MIDDLE
	root.Size = UDim2.fromOffset(TARGET, TARGET)
	root.BackgroundTransparency = 1
	root.Visible = false
	HudKit.scale(root)
	createLane()
	createTarget()
	effects = Instance.new("Frame")
	effects.Name = "Effects"
	effects.AnchorPoint = MIDDLE
	effects.Position = CENTER
	effects.Size = UDim2.fromOffset(490, 570) -- o quadro de UI/burst
	effects.BackgroundTransparency = 1
	effects.ZIndex = 7
	newScale(effects).Scale = 0.6
	effects.Parent = root
	judgement, judgementScale = newText("Judgement", 46, Vector2.zero, GOOD_COLORS)
	comboLabel = newText("Combo", 34, Vector2.new(-125, 0), HudKit.colors.bonus)
	hint = newText("Hint", 27, Vector2.zero, HudKit.colors.white)
	banner, bannerScale = newText("Banner", 78, Vector2.new(0, -190), HudKit.colors.bonus)
	banner.Visible = false
	autoLabel = newText("Auto", 46, Vector2.zero, HudKit.colors.bonus)
	autoLabel.Text = `Auto training: {RhythmConfig.autoMultiplier}x`
	createMeter()
	createButtons(onMode, onLeave)
	root.Parent = screen
	-- Os dois: a tela pode mudar antes da câmera, e aí a escala e o arranjo ainda seriam os antigos.
	HudKit.onResize(resize)
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	RhythmView.setMeter(0, 0, 0)
end

function RhythmView.setMode(mode: Mode)
	root.Visible = mode ~= "hidden"
	local game = mode == "game"
	for _, object: GuiObject in { lane, target, effects, meterHolder, judgement, comboLabel } do
		object.Visible = game
	end
	autoLabel.Visible = mode == "auto"
	judgement.Text, comboLabel.Text = "", ""
	banner.Visible = false
	modeButton.setPulse(false)
	if game then
		modeButton.set("Auto", "blue", true)
	else
		modeButton.set(`Play: up to {LEVELS[#LEVELS].multiplier}x`, "green", true)
	end
end

-- O botão do modo automático pulsa para quem está parado sem jogar.
function RhythmView.suggestAuto(on: boolean)
	modeButton.setPulse(on)
end

function RhythmView.newNote(): Note
	local frame = Instance.new("Frame")
	frame.Name = "Note"
	frame.AnchorPoint = MIDDLE
	frame.Size = UDim2.fromOffset(NOTE, NOTE)
	frame.BackgroundTransparency = 1
	frame.ZIndex = 5
	newScale(frame)
	local trail = Instance.new("Frame")
	trail.Name = "Trail"
	trail.AnchorPoint = Vector2.new(0.5, 1)
	trail.Position = CENTER
	trail.Size = UDim2.fromOffset(34, 130)
	trail.BackgroundColor3 = WHITE
	trail.BorderSizePixel = 0
	MenuKit.corner(trail, 17)
	local fade = Instance.new("UIGradient")
	fade.Rotation = 90
	local level = LEVELS[shownLevel]
	fade.Color = ColorSequence.new(if level then level.colors[1] else rgb(150, 225, 255))
	fade.Transparency = NumberSequence.new(1, 0.35)
	fade.Parent = trail
	trail.Parent = frame
	local icon = HudKit.icon(frame, if shownLevel >= #LEVELS then Icons.velocidadeGold else Icons.velocidade, NOTE)
	icon.AnchorPoint = MIDDLE
	icon.Position = CENTER
	icon.ZIndex = 2
	frame.Parent = root
	return { frame = frame, icon = icon, trail = trail }
end

-- `progress`: 0 = no alto da tela, 1 = dentro da moldura; continua um pouco depois.
function RhythmView.moveNote(note: Note, progress: number)
	note.frame.Position = CENTER - UDim2.fromOffset(0, length * (1 - progress))
	local shown = math.clamp(progress / 0.22, 0, 1)
	local gone = math.clamp((progress - 1) / 0.13, 0, 1)
	note.icon.ImageTransparency = math.max(1 - shown, gone)
	note.trail.BackgroundTransparency = math.max(1 - shown, gone)
	local scale = note.frame:FindFirstChildOfClass("UIScale") :: UIScale
	scale.Scale = 0.62 + 0.38 * math.min(progress, 1)
	note.icon.Rotation = -10 + 8 * math.sin(progress * 14)
end

function RhythmView.removeNote(note: Note)
	note.frame:Destroy()
end

local function judge(text: string, colors: { Color3 })
	judgement.Text = text
	TextStyle.setColors(judgement, colors)
	judgementScale.Scale = 1.35
	tween(judgementScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function sparks(count: number, colors: { Color3 })
	local random = Random.new()
	for index = 1, count do
		local star = HudKit.icon(root, MenuKit.icons.sparkle, random:NextInteger(34, 58))
		star.AnchorPoint = MIDDLE
		star.Position = CENTER
		star.ImageColor3 = colors[index % #colors + 1]
		star.ZIndex = 6
		local angle = (index + random:NextNumber(-0.3, 0.3)) / count * math.pi * 2
		local reach = random:NextNumber(95, 165)
		tween(star, 0.45, {
			Position = CENTER + UDim2.fromOffset(math.cos(angle) * reach, math.sin(angle) * reach),
			Rotation = random:NextNumber(-120, 120),
			ImageTransparency = 1,
		}).Completed:Once(function()
			star:Destroy()
		end)
	end
end

function RhythmView.hit(note: Note, perfect: boolean, combo: number)
	local level = LEVELS[shownLevel]
	local colors = if level then level.colors else TARGET_COLORS
	judge(if perfect then "PERFECT!" else "NICE!", if perfect then colors else GOOD_COLORS)
	comboLabel.Text = if combo >= 3 then `x{combo}` else ""

	-- O tênis encaixa na moldura, cresce e some; um anel abre em volta.
	note.trail:Destroy()
	note.frame.Position = CENTER
	note.icon.Rotation = 0
	tween(note.icon, 0.28, { ImageTransparency = 1 })
	tween(note.frame:FindFirstChildOfClass("UIScale") :: UIScale, 0.28, { Scale = 1.7 }).Completed:Once(function()
		note.frame:Destroy()
	end)
	local ring, stroke = newOutline(root, TARGET, if perfect then 9 else 5, colors[1])
	ring.ZIndex = 3
	tween(newScale(ring), 0.4, { Scale = if perfect then 1.9 else 1.5 })
	tween(stroke, 0.4, { Transparency = 1 }).Completed:Once(function()
		ring:Destroy()
	end)
	targetScale.Scale = if perfect then 1.22 else 1.12
	tween(targetScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	fillScale.Scale = 1.12
	tween(fillScale, 0.25, { Scale = 1 })
	sparks(if perfect then 9 else 4, colors)
end

function RhythmView.miss(text: string)
	judge(text, MISS_COLORS)
	comboLabel.Text = ""
	targetScale.Scale = 0.86
	tween(targetScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
end

function RhythmView.clearCombo()
	comboLabel.Text, judgement.Text = "", ""
end

function RhythmView.levelUp(index: number)
	local level = LEVELS[index]
	banner.Text = `{level.name}! {level.multiplier}x`
	TextStyle.setColors(banner, level.colors)
	banner.Visible = true
	bannerScale.Scale = 0.3
	tween(bannerScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	local text = banner.Text
	task.delay(1.3, function()
		if banner.Text == text then
			tween(bannerScale, 0.2, { Scale = 0 }).Completed:Once(function()
				banner.Visible = bannerScale.Scale > 0
			end)
		end
	end)
	burst(effects, level.colors, math.max(index - 3, 0), index * 6)
end

function RhythmView.setHint(text: string)
	hint.Text = text
end

-- A cada quadro. A barra desliza até `meter`.
function RhythmView.setMeter(meter: number, level: number, deltaTime: number)
	shownMeter += (meter - shownMeter) * (1 - math.exp(-10 * deltaTime))
	local height = (METER.Y - 8) * shownMeter
	fill.Visible = height > 3
	fill.Size = UDim2.new(1, -8, 0, math.max(height, 20))
	local now = os.clock()
	if level ~= shownLevel then
		shownLevel = level
		local current = LEVELS[level]
		MenuKit.setTheme(fill, if current then current.colors else "gray")
		targetGradient.Color = toSequence(if current then current.colors else TARGET_COLORS)
		lane.BackgroundColor3 = if current then current.colors[1]:Lerp(WHITE, 0.5) else WHITE
		for index, row in rows do
			local reached = index <= level
			TextStyle.setColors(row.label, if reached then LEVELS[index].colors else HudKit.colors.white)
			row.label.TextTransparency = if reached then 0 else 0.35
			row.mark.BackgroundTransparency = if reached then 0.2 else 0.7
		end
	end
	for index, row in rows do
		row.scale.Scale = if index == level then 1.3 + 0.05 * math.sin(now * 8) else 1
	end
	-- No Divino, a moldura e a barra brilham sem parar.
	targetGradient.Rotation = if level >= #LEVELS then now * 260 % 360 else 90
end

return RhythmView
