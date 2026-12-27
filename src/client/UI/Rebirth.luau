--!strict
-- Janela do rebirth: o que o jogador tem agora, o que terá depois, o que zera e o que fica.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local RebirthConfig = require(Shared.Config.RebirthConfig)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local request = require(script.Parent.request)

local CONFIRM_SECONDS = 4
local SIZE = Vector2.new(760, 616)
local ICONS = MenuKit.icons
local CARD = Vector2.new(306, 100)
local LEFT = 20
local RIGHT = SIZE.X - 20 - CARD.X

type Comparison = { now: TextLabel, after: TextLabel }

local Rebirth = {}

Rebirth.title = "Rebirth"

local window: Kit.Window
local steps: TextLabel
local comparison: Frame -- tudo o que some depois do último rebirth
local finished: TextLabel
local money: Comparison
local treadmill: Comparison
local setProgress: (number, string) -> ()
local button: MenuKit.Button
local current: Types.PlayerState?
local confirmUntil = 0 -- os.clock(); enquanto valer, o próximo toque faz o rebirth
local sending = false

local function getNext(): RebirthConfig.Rebirth?
	return current and RebirthConfig.rebirths[current.rebirths + 1]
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
		finished.Text = `Todos os {total} rebirths feitos!\n{moneyNow}x dinheiro\n{treadmillNow}x esteira`
		return
	end
	money.now.Text = `{moneyNow}x`
	money.after.Text = `{nextRebirth.money}x`
	treadmill.now.Text = `{treadmillNow}x`
	treadmill.after.Text = `{nextRebirth.treadmill}x`

	setProgress(
		state.money / nextRebirth.price,
		`${Format.number(math.min(state.money, nextRebirth.price))} / ${Format.number(nextRebirth.price)}`
	)
	if not canPay then
		button.set("Junte mais dinheiro", "gray", false, ICONS.lock)
	elseif inTutorial then
		button.set("Após o tutorial", "gray", false, ICONS.lock)
	elseif os.clock() < confirmUntil then
		button.set("Tem certeza?", "red", true)
	else
		button.set("RENASCER!", "green", true)
	end
	button.setPulse(canPay and not inTutorial)
end

local function press()
	local nextRebirth = getNext()
	if sending or not current or not nextRebirth or current.money < nextRebirth.price then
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

local function addCard(x: number, y: number, theme: string, icon: string, label: string, rays: boolean): TextLabel
	local card = MenuKit.plate(comparison, { size = CARD, at = Vector2.new(x, y), theme = theme, rays = rays })
	MenuKit.image(card, icon, { size = Vector2.new(92, 92), at = Vector2.new(8, 2), rotation = -8 })
	MenuKit.text(card, label, { size = Vector2.new(CARD.X - 116, 28), at = Vector2.new(106, 6), max = 24 })
	return MenuKit.text(card, "", { size = Vector2.new(CARD.X - 116, 62), at = Vector2.new(106, 32), max = 58 })
end

local function addComparison(y: number, icon: string, label: string): Comparison
	local now = addCard(LEFT, y, "gray", icon, label, false)
	local after = addCard(RIGHT, y, "orange", icon, label, true)
	MenuKit.image(comparison, ICONS.arrow, { size = Vector2.new(76, 76), at = Vector2.new(SIZE.X / 2 - 38, y + 12) })
	return { now = now, after = after }
end

local function addList(x: number, title: string, theme: string, entries: { { icon: string, text: string } })
	local plate = MenuKit.plate(comparison, { size = Vector2.new(350, 118), at = Vector2.new(x, 270), theme = theme })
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

	MenuKit.text(comparison, "AGORA", { size = Vector2.new(CARD.X, 36), at = Vector2.new(LEFT, 6), max = 32 })
	MenuKit.text(comparison, "DEPOIS", {
		size = Vector2.new(CARD.X, 36),
		at = Vector2.new(RIGHT, 6),
		max = 32,
		color = MenuKit.colors.gold,
	})
	money = addComparison(44, ICONS.money, "Dinheiro")
	treadmill = addComparison(156, ICONS.velocidade, "Esteira")
	addList(20, "ZERA", "red", {
		{ icon = ICONS.money, text = "Dinheiro" },
		{ icon = ICONS.velocidade, text = "Velocidade" },
		{ icon = ICONS.treadmill, text = "Esteira" },
	})
	addList(390, "VOCÊ MANTÉM", "teal", {
		{ icon = ICONS.house, text = "Templo" },
		{ icon = ICONS.paw, text = "Criaturas" },
		{ icon = ICONS.egg, text = "Ovos" },
		{ icon = ICONS.diamond, text = "O resto" },
	})
	setProgress = MenuKit.progress(comparison, {
		size = Vector2.new(SIZE.X - 40, 44),
		at = Vector2.new(20, 400),
		theme = "green",
		icon = ICONS.money,
	})
	button = MenuKit.button(comparison, {
		size = Vector2.new(400, 66),
		at = Vector2.new(SIZE.X / 2 - 200, 454),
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
