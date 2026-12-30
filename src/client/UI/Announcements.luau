--!strict
-- Avisos grandes que aparecem no meio da tela e somem sozinhos: os ovos com modificador, quando o
-- corredor reabre depois da noite, e o nome da região em que o jogador entrou.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local AnnouncementConfig = require(Shared.Config.AnnouncementConfig)
local Formulas = require(Shared.Formulas)
local Label = require(Shared:WaitForChild("Label"))
local NameTagConfig = require(Shared.Config.NameTagConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Kit = require(script.Parent.Kit)

-- Medidas feitas para uma tela com este espaço; nas menores, tudo encolhe junto.
local DESIGN_SIZE = Vector2.new(1000, 420)
local MIN_SCALE = 0.5
local BAND_HEIGHT = 46 -- faixa com o nome da região
local BAND_TEXT = 32
local TITLE_HEIGHT = 58
local LINE_HEIGHT = 42
local SHORT_TITLE_HEIGHT = 40 -- no celular deitado: o título e, embaixo, um ovo de cada vez
local SHORT_TITLE_TEXT = 34
local EMOJI_COLORS = { Color3.new(1, 1, 1), Color3.new(1, 1, 1) }

local POP = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local FADE = TweenInfo.new(0.5)
local LINE_DELAY = 0.12 -- entre uma linha e a seguinte

type Piece = { text: string, colors: { Color3 } }

local Announcements = {}

local container: Frame
local scale: UIScale
local eggList: Frame?
local band: Frame?
local fighting = false
local lastRegion: number?

-- Encolhe os avisos conforme a tela. Devolve quantas linhas cabem abaixo do título.
local function fit(): number
	local screen = (container.Parent :: ScreenGui).AbsoluteSize -- já sem a barra do Roblox
	local top = Hud.getAlertsBottom() + Kit.gap
	local height = screen.Y - top
	-- Em telas baixas, para em MIN_SCALE e mostra menos linhas: menor que isso não dá para ler.
	local factor = math.min(screen.X / DESIGN_SIZE.X, math.max(height / DESIGN_SIZE.Y, MIN_SCALE), 1)
	scale.Scale = factor
	container.Position = UDim2.new(0.5, 0, 0, top)
	-- Continua com a largura da tela depois de encolher.
	container.Size = UDim2.fromScale(1 / factor, 0)
	return math.floor((height / factor - BAND_HEIGHT - Kit.gap - TITLE_HEIGHT) / LINE_HEIGHT)
end

-- Uma linha de textos, cada um com seu degradê. Entra crescendo, depois de `delaySeconds`.
local function addLine(parent: Instance, pieces: { Piece }, y: number, height: number, textSize: number, delaySeconds: number): Frame
	local line = Instance.new("Frame")
	line.BackgroundTransparency = 1
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Position = UDim2.new(0.5, 0, 0, y + height / 2)
	line.Size = UDim2.new(1, 0, 0, height)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, math.round(textSize * 0.28))
	layout.Parent = line
	for index, piece in pieces do
		local label = Instance.new("TextLabel")
		label.LayoutOrder = index
		label.AutomaticSize = Enum.AutomaticSize.X
		label.Size = UDim2.fromScale(0, 1)
		label.TextSize = textSize
		label.Text = piece.text
		TextStyle.apply(label, piece.colors)
		label.Parent = line
	end
	local pop = Instance.new("UIScale")
	pop.Scale = 0
	pop.Parent = line
	line.Parent = parent
	TweenService:Create(
		pop,
		TweenInfo.new(POP.Time, POP.EasingStyle, POP.EasingDirection, 0, false, delaySeconds),
		{ Scale = 1 }
	):Play()
	return line
end

local function fadeOut(frame: Frame)
	TweenService:Create(frame, FADE, { BackgroundTransparency = 1 }):Play()
	for _, object in frame:GetDescendants() do
		if object:IsA("TextLabel") then
			TweenService:Create(object, FADE, { TextTransparency = 1 }):Play()
		elseif object:IsA("UIStroke") then
			TweenService:Create(object, FADE, { Transparency = 1 }):Play()
		end
	end
	task.delay(FADE.Time, frame.Destroy, frame)
end

local function newFrame(y: number, height: number): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Position = UDim2.fromOffset(0, y)
	frame.Size = UDim2.new(1, 0, 0, height)
	frame.Parent = container
	return frame
end

function Announcements.start()
	container = Instance.new("Frame")
	container.Name = "Announcements"
	container.BackgroundTransparency = 1
	container.AnchorPoint = Vector2.new(0.5, 0)
	scale = Instance.new("UIScale")
	scale.Parent = container
	container.Parent = Kit.screen("Announcements", 5) -- atrás das janelas
end

local function describeEgg(egg: Types.NestEgg): { Piece }
	local white = AnnouncementConfig.white
	local modifier = NameTagConfig.modifiers[egg.modifier]
	local region = AnnouncementConfig.regions[egg.regionId]
	return {
		{ text = AnnouncementConfig.modifierEmojis[egg.modifier], colors = EMOJI_COLORS },
		{ text = "One", colors = white },
		{ text = Label.egg(egg.rarity), colors = NameTagConfig.rarities[egg.rarity] },
		{ text = modifier.text, colors = modifier.colors },
		{ text = "appeared in", colors = white },
		{ text = `{RegionConfig[egg.regionId].name}!`, colors = region.colors },
	}
end

local function describeOthers(count: number): { Piece }
	local text = if count == 1 then "And 1 more special egg!" else `And {count} more special eggs!`
	return { { text = text, colors = AnnouncementConfig.white } }
end

local function closeEggs(list: Frame)
	if eggList == list then
		eggList = nil
		fadeOut(list)
	end
end

-- Celular deitado: a lista inteira taparia a tela, então os ovos passam um de cada vez em uma linha só.
local function showEggsShort(eggs: { Types.NestEgg })
	fit()
	local list = newFrame(if band then BAND_HEIGHT + Kit.gap else 0, 0)
	eggList = list
	addLine(
		list,
		{ { text = "ALL EGGS HAVE RESPAWNED!", colors = AnnouncementConfig.white } },
		0,
		SHORT_TITLE_HEIGHT,
		SHORT_TITLE_TEXT,
		0
	)
	local lines: { { Piece } } = {}
	local shown = Formulas.rarestEggs(eggs, AnnouncementConfig.maxEggs)
	for _, egg in shown do
		table.insert(lines, describeEgg(egg))
	end
	if #eggs > #shown then
		table.insert(lines, describeOthers(#eggs - #shown))
	end
	task.spawn(function()
		local current: Frame?
		for _, pieces in lines do
			if eggList ~= list then
				return
			end
			if current then
				current:Destroy()
			end
			current = addLine(list, pieces, SHORT_TITLE_HEIGHT, LINE_HEIGHT, 30, 0)
			task.wait(AnnouncementConfig.shortEggSeconds)
		end
		if #lines == 0 then
			task.wait(AnnouncementConfig.shortEggSeconds)
		end
		closeEggs(list)
	end)
end

-- `eggs`: os que nasceram com modificador nesta noite.
function Announcements.showEggs(eggs: { Types.NestEgg })
	if eggList then
		eggList:Destroy()
		eggList = nil
	end
	if fighting then
		return -- não cobre a luta com o chefe
	end
	if HudKit.isShort() then
		showEggsShort(eggs)
		return
	end
	local rows = fit()
	-- Abaixo da faixa da região, para as duas caberem juntas.
	local list = newFrame(BAND_HEIGHT + Kit.gap, 0)
	eggList = list
	local white = AnnouncementConfig.white
	addLine(list, { { text = "ALL EGGS HAVE RESPAWNED!", colors = white } }, 0, TITLE_HEIGHT, 46, 0)

	local limit = AnnouncementConfig.maxEggs
	if math.min(#eggs, limit + 1) > rows then
		limit = math.max(1, rows - 1) -- a última linha é a do "E mais"
	end
	local shown = Formulas.rarestEggs(eggs, limit)
	for index, egg in shown do
		addLine(list, describeEgg(egg), TITLE_HEIGHT + (index - 1) * LINE_HEIGHT, LINE_HEIGHT, 30, index * LINE_DELAY)
	end
	local others = #eggs - #shown
	if others > 0 then
		addLine(
			list,
			describeOthers(others),
			TITLE_HEIGHT + #shown * LINE_HEIGHT,
			LINE_HEIGHT,
			26,
			(#shown + 1) * LINE_DELAY
		)
	end

	task.delay(AnnouncementConfig.eggSeconds, closeEggs, list)
end

local function showRegion(regionId: number)
	if band then
		band:Destroy()
	end
	fit()
	local frame = newFrame(0, BAND_HEIGHT)
	band = frame
	if eggList then
		eggList.Position = UDim2.fromOffset(0, BAND_HEIGHT + Kit.gap)
	end
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	-- O fundo só escurece atrás do nome e some para os lados.
	local fade = Instance.new("UIGradient")
	fade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 1),
		NumberSequenceKeypoint.new(0.4, 0),
		NumberSequenceKeypoint.new(0.6, 0),
		NumberSequenceKeypoint.new(0.75, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	fade.Parent = frame
	TweenService:Create(frame, FADE, { BackgroundTransparency = 0.5 }):Play()
	local look = AnnouncementConfig.regions[regionId]
	addLine(frame, {
		{ text = RegionConfig[regionId].name, colors = look.colors },
		{ text = look.emoji, colors = EMOJI_COLORS },
	}, 0, BAND_HEIGHT, BAND_TEXT, 0)
	task.delay(AnnouncementConfig.regionSeconds, function()
		if band == frame then
			band = nil
			fadeOut(frame)
		end
	end)
end

function Announcements.setFight(fight: Types.BossFight?)
	fighting = fight ~= nil
end

-- Percebe quando o jogador muda de região.
function Announcements.tick()
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local depth = -root.Position.Z
	local regionId = Formulas.regionAt(depth)
	if regionId == lastRegion then
		return
	end
	-- Perto da divisa, espera ele entrar de verdade.
	local margin = AnnouncementConfig.regionMargin
	if Formulas.regionAt(depth - margin) ~= regionId or Formulas.regionAt(depth + margin) ~= regionId then
		return
	end
	lastRegion = regionId
	if regionId then
		showRegion(regionId)
	end
end

return Announcements
