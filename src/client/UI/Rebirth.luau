--!strict
-- Janela do rebirth: o que o jogador tem agora, o que terá depois, o que zera e o que fica.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CombatConfig = require(Shared.Config.CombatConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local RebirthConfig = require(Shared.Config.RebirthConfig)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local NotEnough = require(script.Parent:WaitForChild("NotEnough"))
local Translate = require(script.Parent:WaitForChild("Translate"))
local request = require(script.Parent.request)
local toolPhoto = require(script.Parent:WaitForChild("toolPhoto"))

local CONFIRM_SECONDS = 4
local SIZE = Vector2.new(760, 670)
local ICONS = MenuKit.icons
local CARD = Vector2.new(306, 84)
local LEFT = 20
local RIGHT = SIZE.X - 20 - CARD.X

type Comparison = { now: TextLabel, after: TextLabel }
type BatCard = { photo: ViewportFrame, name: TextLabel }

local Rebirth = {}

Rebirth.title = "Rebirth"

local window: Kit.Window
local steps: TextLabel
local comparison: Frame -- tudo o que some depois do último rebirth
local finished: TextLabel
local money: Comparison
local treadmill: Comparison
local batNow: BatCard
local batAfter: BatCard
local drawnBat: number? -- rebirths dos bastões que estão nas fotos
local setProgress: (number, string) -> ()
local button: MenuKit.Button
local current: Types.PlayerState?
local confirmUntil = 0 -- os.clock(); enquanto valer, o próximo toque faz o rebirth
local sending = false

local function getNext(): RebirthConfig.Rebirth?
	return current and RebirthConfig.rebirths[current.rebirths + 1]
end

local function showBat(card: BatCard, level: number)
	card.name.Text = CombatConfig.bats[level].short
	card.photo:ClearAllChildren()
	toolPhoto(card.photo, ReplicatedStorage:WaitForChild("Bats"):WaitForChild(tostring(level)), true)
end

local function draw()
	local state = current
	if not state then
		return
	end
	local total = #RebirthConfig.rebirths
	local moneyNow, treadmillNow = Formulas.rebirthMultipliers(state.rebirths)
	local nextRebirth = getNext()
	local canPay = nextRebirth ~= nil and state.money >= nextRebirth.price
	local inTutorial = state.tutorialStep ~= "done"
	Hud.setButtonReady(Rebirth.title, canPay and not inTutorial)
	if not window.isOpen() then
		return
	end

	steps.Text = `{state.rebirths} / {total}`
	comparison.Visible = nextRebirth ~= nil
	finished.Visible = nextRebirth == nil
	if not nextRebirth then
		Translate.set(
			finished,
			`All {total} rebirths done!\n{moneyNow}x money\n{treadmillNow}x treadmill\n{CombatConfig.bats[state.rebirths + 1].name}`
		)
		return
	end
	money.now.Text = `{moneyNow}x`
	money.after.Text = `{nextRebirth.money}x`
	treadmill.now.Text = `{treadmillNow}x`
	treadmill.after.Text = `{nextRebirth.treadmill}x`
	if drawnBat ~= state.rebirths then
		drawnBat = state.rebirths
		showBat(batNow, state.rebirths + 1)
		showBat(batAfter, state.rebirths + 2)
	end

	setProgress(
		state.money / nextRebirth.price,
		`${Format.number(math.min(state.money, nextRebirth.price))} / ${Format.number(nextRebirth.price)}`
	)
	if not canPay then
		button.set("Get more money", "gray", not inTutorial, ICONS.lock)
	elseif inTutorial then
		button.set("After the tutorial", "gray", false, ICONS.lock)
	elseif os.clock() < confirmUntil then
		button.set("Are you sure?", "red", true)
	else
		button.set("REBIRTH!", "green", true)
	end
	button.setPulse(canPay and not inTutorial)
end

local function press()
	local nextRebirth = getNext()
	if sending or not current or not nextRebirth then
		return
	elseif current.money < nextRebirth.price then
		NotEnough.show("money", nextRebirth.price - current.money)
		return
	end
	if os.clock() >= confirmUntil then
		confirmUntil = os.clock() + CONFIRM_SECONDS
		draw()
		task.delay(CONFIRM_SECONDS, draw)
		return
	end
	confirmUntil = 0
	sending = true
	if request("Rebirth") then
		window.close()
	end
	sending = false
	draw()
end

local function addCard(x: number, y: number, theme: string, label: string, rays: boolean): (Frame, TextLabel)
	local card = MenuKit.plate(comparison, { size = CARD, at = Vector2.new(x, y), theme = theme, rays = rays })
	MenuKit.text(card, label, { size = Vector2.new(CARD.X - 116, 24), at = Vector2.new(106, 5), max = 22 })
	return card, MenuKit.text(card, "", { size = Vector2.new(CARD.X - 116, 52), at = Vector2.new(106, 28), max = 50 })
end

-- Os dois cartões de uma linha, com a seta no meio.
local function addRow(y: number, label: string): (Frame, TextLabel, Frame, TextLabel)
	local now, nowText = addCard(LEFT, y, "gray", label, false)
	local after, afterText = addCard(RIGHT, y, "orange", label, true)
	MenuKit.image(comparison, ICONS.arrow, { size = Vector2.new(76, 76), at = Vector2.new(SIZE.X / 2 - 38, y + 4) })
	return now, nowText, after, afterText
end

local function addComparison(y: number, icon: string, label: string): Comparison
	local now, nowText, after, afterText = addRow(y, label)
	for _, card in { now, after } do
		MenuKit.image(card, icon, { size = Vector2.new(78, 78), at = Vector2.new(14, 2), rotation = -8 })
	end
	return { now = nowText, after = afterText }
end

local function addPhoto(card: Frame): ViewportFrame
	local photo = Instance.new("ViewportFrame")
	photo.BackgroundTransparency = 1
	photo.Position = UDim2.fromOffset(6, 0)
	photo.Size = UDim2.fromOffset(94, 84)
	photo.ZIndex = 4
	photo.Parent = card
	return photo
end

local function addList(x: number, title: string, theme: string, entries: { { icon: string, text: string } })
	local plate = MenuKit.plate(comparison, { size = Vector2.new(350, 118), at = Vector2.new(x, 324), theme = theme })
	MenuKit.text(plate, title, { size = Vector2.new(330, 32), at = Vector2.new(10, 4), max = 26 })
	local width = 340 / #entries
	for index, entry in entries do
		local left = 5 + (index - 1) * width
		MenuKit.image(plate, entry.icon, { size = Vector2.new(48, 48), at = Vector2.new(left + width / 2 - 24, 36) })
		MenuKit.text(plate, entry.text, { size = Vector2.new(width - 4, 26), at = Vector2.new(left + 2, 84), max = 20 })
	end
end

function Rebirth.start()
	window = Kit.window(Rebirth.title, {
		maxSize = SIZE,
		icon = Icons.rebirth,
		theme = "pink",
		drawn = true,
	})
	steps = MenuKit.chip(window.header, "", {
		size = Vector2.new(130, 50),
		at = Vector2.new(SIZE.X - 224, 17),
		theme = "night",
		icon = ICONS.star,
		max = 28,
	})
	comparison = Instance.new("Frame")
	comparison.BackgroundTransparency = 1
	comparison.Size = UDim2.fromScale(1, 1)
	comparison.Parent = window.body

	MenuKit.text(comparison, "NOW", { size = Vector2.new(CARD.X, 36), at = Vector2.new(LEFT, 6), max = 32 })
	MenuKit.text(comparison, "AFTER", {
		size = Vector2.new(CARD.X, 36),
		at = Vector2.new(RIGHT, 6),
		max = 32,
		color = MenuKit.colors.gold,
	})
	money = addComparison(44, ICONS.money, "Money")
	treadmill = addComparison(136, ICONS.velocidade, "Treadmill")
	local now, nowText, after, afterText = addRow(228, "Bat")
	batNow = { photo = addPhoto(now), name = nowText }
	batAfter = { photo = addPhoto(after), name = afterText }
	addList(20, "RESETS", "red", {
		{ icon = ICONS.money, text = "Money" },
		{ icon = ICONS.velocidade, text = "Speed" },
		{ icon = ICONS.treadmill, text = "Treadmill" },
	})
	addList(390, "YOU KEEP", "teal", {
		{ icon = ICONS.house, text = "Temple" },
		{ icon = ICONS.paw, text = "Creatures" },
		{ icon = ICONS.egg, text = "Eggs" },
		{ icon = ICONS.diamond, text = "Everything else" },
	})
	setProgress = MenuKit.progress(comparison, {
		size = Vector2.new(SIZE.X - 40, 44),
		at = Vector2.new(20, 454),
		theme = "green",
		icon = ICONS.money,
	})
	button = MenuKit.button(comparison, {
		size = Vector2.new(400, 66),
		at = Vector2.new(SIZE.X / 2 - 200, 508),
		theme = "gray",
		text = "",
		max = 38,
		onActivated = press,
	})
	finished = MenuKit.text(window.body, "", {
		size = Vector2.new(SIZE.X - 80, 300),
		at = Vector2.new(40, 100),
		max = 54,
		color = MenuKit.colors.gold,
	})
end

function Rebirth.open()
	confirmUntil = 0
	window.open()
	draw()
end

function Rebirth.update(state: Types.PlayerState)
	current = state
	draw()
end

return Rebirth
