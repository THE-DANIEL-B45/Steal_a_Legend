--!strict
-- Aviso grande de que um evento começou, com o efeito nos ovos e o perigo. Depois dele, um lembrete
-- fica no topo da tela até o evento acabar, e outro avisa que os ovos voltaram ao normal. Não segura toques: o jogador continua jogando.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local EventNoticeConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("EventNoticeConfig"))

local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local Hud = require(script.Parent.Hud)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))

local SIZE = Vector2.new(880, 368)
local BAND_HEIGHT = 116
local CARD = Vector2.new(433, 160)
local TOP = 0.15 -- parte da altura da tela
local HURRY = Vector2.new(560, 60)
local MAX_HEIGHT = 0.6
local POP = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local LAST_STEP = 3 -- o último cartão a chegar
local LEAVE = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In)

local EventNotice = {}

local screen: ScreenGui
local flash: Frame
local fitScale: UIScale
local holder: Frame
local reminders: { [string]: HudKit.Alert } = {}
local ended: HudKit.Alert
local shown: Frame?
local active: string?

local function fit()
	local available = screen.AbsoluteSize
	fitScale.Scale = math.min(available.X * 0.94 / SIZE.X, available.Y * MAX_HEIGHT / SIZE.Y, 1.1)
end

local function pop(object: GuiObject, delaySeconds: number)
	local scale = Instance.new("UIScale")
	scale.Scale = 0
	scale.Parent = object
	task.delay(delaySeconds, function()
		TweenService:Create(scale, POP, { Scale = 1 }):Play()
	end)
end

-- Preso pelo centro, para crescer sem sair do lugar.
local function centerAnchor(object: GuiObject)
	local size, at = object.Size, object.Position
	object.AnchorPoint = Vector2.new(0.5, 0.5)
	object.Position = at + UDim2.fromOffset(size.X.Offset / 2, size.Y.Offset / 2)
end

local function build(notice: EventNoticeConfig.Notice): Frame
	local frame = Instance.new("Frame")
	frame.Name = "Notice"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)

	local band = MenuKit.plate(frame, {
		name = "Band",
		size = Vector2.new(SIZE.X, BAND_HEIGHT),
		at = Vector2.zero,
		theme = notice.colors,
		rays = true,
		corner = 16,
		outline = 6,
	})
	MenuKit.image(band, notice.icon, { size = Vector2.new(150, 150), at = Vector2.new(-10, -20), rotation = -8, z = 7 })
	MenuKit.text(band, notice.title, {
		size = Vector2.new(SIZE.X - 190, BAND_HEIGHT - 16),
		at = Vector2.new(150, 6),
		max = 72,
		colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 225, 120) },
	})
	centerAnchor(band)
	pop(band, 0)

	local eggs = MenuKit.plate(frame, {
		name = "Effect",
		size = CARD,
		at = Vector2.new(0, BAND_HEIGHT + 16),
		theme = "green",
		rays = true,
	})
	for index, colors in notice.eggs do
		local left = 16 + (index - 1) * 142
		local tile = MenuKit.plate(eggs, { size = Vector2.new(92, 92), at = Vector2.new(left, 10), theme = colors })
		MenuKit.image(tile, MenuKit.icons.egg, { size = Vector2.new(72, 72), at = Vector2.new(10, 10) })
		if index == #notice.eggs and notice.sparkles then
			MenuKit.sparkles(tile, Vector2.new(46, 46), 44)
		end
	end
	MenuKit.image(eggs, MenuKit.icons.arrow, { size = Vector2.new(42, 42), at = Vector2.new(112, 36) })
	MenuKit.text(eggs, "OVOS", { size = Vector2.new(160, 64), at = Vector2.new(262, 24), max = 50 })
	MenuKit.text(eggs, notice.effect, {
		size = Vector2.new(CARD.X - 24, 48),
		at = Vector2.new(12, 106),
		max = 42,
		color = MenuKit.colors.gold,
	})
	centerAnchor(eggs)
	pop(eggs, EventNoticeConfig.stepSeconds)

	local danger = MenuKit.plate(frame, {
		name = "Danger",
		size = CARD,
		at = Vector2.new(SIZE.X - CARD.X, BAND_HEIGHT + 16),
		theme = "red",
		rays = true,
	})
	MenuKit.image(danger, notice.dangerIcon, { size = Vector2.new(100, 100), at = Vector2.new(CARD.X / 2 - 50, 4) })
	MenuKit.text(danger, notice.danger, { size = Vector2.new(CARD.X - 24, 48), at = Vector2.new(12, 106), max = 38 })
	centerAnchor(danger)
	pop(danger, 2 * EventNoticeConfig.stepSeconds)

	local hurry = MenuKit.plate(frame, {
		name = "Hurry",
		size = HURRY,
		at = Vector2.new((SIZE.X - HURRY.X) / 2, SIZE.Y - HURRY.Y),
		theme = "orange",
	})
	MenuKit.image(hurry, MenuKit.icons.clock, { size = Vector2.new(72, 72), at = Vector2.new(-20, -8), rotation = -10, z = 7 })
	MenuKit.text(hurry, EventNoticeConfig.hurry, { size = Vector2.new(HURRY.X - 80, 48), at = Vector2.new(60, 5), max = 40 })
	centerAnchor(hurry)
	pop(hurry, LAST_STEP * EventNoticeConfig.stepSeconds)
	return frame
end

local function hide()
	local frame = shown
	if not frame then
		return
	end
	shown = nil
	for _, child in frame:GetChildren() do
		local scale = child:FindFirstChildOfClass("UIScale")
		if scale then
			TweenService:Create(scale, LEAVE, { Scale = 0 }):Play()
		end
	end
	task.delay(LEAVE.Time, frame.Destroy, frame)
end

function EventNotice.start()
	screen = Kit.screen("EventNotice", 12) -- acima das janelas: quem está na loja também precisa ver
	flash = Instance.new("Frame")
	flash.Name = "Flash"
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.Position = UDim2.fromScale(0, -0.2) -- cobre também a barra do Roblox
	flash.Size = UDim2.fromScale(1, 1.4)
	flash.Parent = screen
	holder = Instance.new("Frame")
	holder.Name = "Holder"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.Position = UDim2.fromScale(0.5, TOP)
	holder.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	fitScale = Instance.new("UIScale")
	fitScale.Parent = holder
	holder.Parent = screen
	fit()
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	for id, notice in EventNoticeConfig.notices do
		local alert = HudKit.alert(`Event_{id}`, notice.icon, "violet", Color3.fromRGB(35, 5, 60), true)
		Hud.addToTop(alert.frame)
		reminders[id] = alert
	end
	ended = HudKit.alert("EventEnded", MenuKit.icons.egg, "lime", Color3.fromRGB(20, 60, 15), true)
	Hud.addToTop(ended.frame)
end

-- `id`: o evento que está acontecendo; nil quando nenhum está.
function EventNotice.set(id: string?)
	if id == active then
		return
	end
	if active and reminders[active] then
		reminders[active].set(nil)
	end
	if active and not id then
		ended.set(EventNoticeConfig.ended)
		GameSounds.play("claim")
		task.delay(EventNoticeConfig.endedSeconds, ended.set, nil)
	end
	active = id
	hide()
	local notice = if id then EventNoticeConfig.notices[id] else nil
	if not id or not notice then
		return
	end
	local frame = build(notice)
	frame.Parent = holder
	shown = frame
	flash.BackgroundColor3 = notice.flash
	flash.BackgroundTransparency = 0.25
	TweenService:Create(flash, TweenInfo.new(EventNoticeConfig.flashSeconds), { BackgroundTransparency = 1 }):Play()
	GameSounds.play("event")
	local arrived = LAST_STEP * EventNoticeConfig.stepSeconds + POP.Time
	task.delay(arrived + EventNoticeConfig.readSeconds, function()
		if shown == frame then
			hide()
			reminders[id].set(notice.reminder)
		end
	end)
end

return EventNotice
