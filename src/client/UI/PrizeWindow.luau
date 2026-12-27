--!strict
-- Janela com uma lista de prêmios para resgatar. Usada pelas Recompensas e pelo Diário.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local prizeLook = require(script.Parent:WaitForChild("prizeLook"))
local request = require(script.Parent.request)

local SIZE = Vector2.new(900, 590)
local GAP = 14
local GRID_WIDTH = 600 -- os prêmios comuns, em duas linhas
local COLUMNS = 3
local CARD_HEIGHT = 232
local LAST_WIDTH = SIZE.X - GRID_WIDTH - GAP * 3

type Card = { labels: { TextLabel }, button: MenuKit.Button, cover: Frame, badge: Frame }

-- "ready": pode resgatar. "claimed": já resgatado. "locked": `text` diz o que falta; sem ele, um cadeado.
export type Status = { kind: "ready" | "claimed" | "locked", text: string? }

export type Options = {
	title: string, -- o mesmo do botão no HUD
	icon: string,
	theme: string, -- do cabeçalho
	note: (now: number) -> string,
	remote: string,
	prizes: { Types.Prize },
	getName: (index: number) -> string,
	getKey: (index: number) -> any, -- enviado ao servidor
	getStatus: (state: Types.PlayerState, index: number, now: number) -> Status,
}

export type PrizeWindow = {
	title: string,
	open: () -> (),
	update: (state: Types.PlayerState) -> (),
	tick: () -> (),
}

local PrizeWindow = {}

-- `big`: o último prêmio, que ocupa a altura toda.
local function addCard(
	parent: Instance,
	name: string,
	prize: Types.Prize,
	place: MenuKit.Place,
	big: boolean,
	onActivated: () -> ()
): Card
	local size = place.size
	-- As quantidades mudam com a renda; os ícones, não.
	local pieces = prizeLook(prize, { incomePerSecond = 0, velocidadePerSecond = 0 } :: any)
	local card = MenuKit.plate(parent, {
		name = name,
		size = size,
		at = place.at,
		theme = if big then "cosmic" else pieces[1].theme,
		rays = true,
	})
	MenuKit.text(card, name, { size = Vector2.new(size.X - 20, 36), at = Vector2.new(10, 5), max = if big then 34 else 28 })
	local pixels = if big then 176 else 92
	local top = if big then 50 else 36
	MenuKit.sparkles(card, Vector2.new(size.X / 2, top + pixels / 2), pixels * 0.62)
	MenuKit.image(card, pieces[1].icon, {
		size = Vector2.new(pixels, pixels),
		at = Vector2.new((size.X - pixels) / 2, top),
	})
	local labels = {}
	if #pieces == 1 then
		labels[1] = MenuKit.text(card, "", {
			size = Vector2.new(size.X - 16, if big then 60 else 40),
			at = Vector2.new(8, top + pixels + (if big then 30 else -2)),
			max = if big then 44 else 32,
		})
	else
		for index, piece in pieces do
			labels[index] = MenuKit.chip(card, "", {
				size = Vector2.new(size.X - 36, 46),
				at = Vector2.new(18, top + pixels + 8 + (index - 1) * 54),
				theme = piece.theme,
				icon = piece.icon,
				max = 28,
			})
		end
	end
	local cover = Instance.new("Frame")
	cover.Name = "Cover"
	cover.BackgroundColor3 = MenuKit.outline
	cover.BackgroundTransparency = 0.45
	cover.BorderSizePixel = 0
	cover.Size = UDim2.fromScale(1, 1)
	cover.ZIndex = 7
	cover.Visible = false
	MenuKit.corner(cover, 12)
	MenuKit.image(cover, MenuKit.icons.check, {
		size = Vector2.new(pixels, pixels) * 0.8,
		at = Vector2.new((size.X - pixels * 0.8) / 2, top + pixels * 0.1),
	})
	cover.Parent = card
	local height = if big then 64 else 50
	local button = MenuKit.button(card, {
		size = Vector2.new(size.X - 24, height),
		at = Vector2.new(12, size.Y - height - 10),
		theme = "gray",
		text = "",
		max = if big then 34 else 28,
		z = 8,
		onActivated = onActivated,
	})
	local badge = MenuKit.badge(card, Vector2.new(size.X - 26, -10))
	return { labels = labels, button = button, cover = cover, badge = badge }
end

function PrizeWindow.create(options: Options): PrizeWindow
	local window = Kit.window(options.title, {
		maxSize = SIZE,
		icon = options.icon,
		theme = options.theme,
		drawn = true,
	})
	local note = MenuKit.text(window.header, "", {
		size = Vector2.new(320, 34),
		at = Vector2.new(SIZE.X - 414, 24),
		max = 23,
		align = Enum.TextXAlignment.Right,
	})
	local cards: { Card } = {}
	local state: Types.PlayerState?
	local claiming = false

	local last = #options.prizes
	for index, prize in options.prizes do
		local place: MenuKit.Place
		if index == last then
			place = {
				size = Vector2.new(LAST_WIDTH, CARD_HEIGHT * 2 + GAP),
				at = Vector2.new(GRID_WIDTH + GAP * 2, GAP - 4),
			}
		else
			-- Uma linha incompleta tem cartões mais largos.
			local line, column = (index - 1) // COLUMNS, (index - 1) % COLUMNS
			local inLine = math.min(COLUMNS, last - 1 - line * COLUMNS)
			local width = (GRID_WIDTH - GAP * (inLine - 1)) / inLine
			place = {
				size = Vector2.new(width, CARD_HEIGHT),
				at = Vector2.new(GAP + column * (width + GAP), GAP - 4 + line * (CARD_HEIGHT + GAP)),
			}
		end
		cards[index] = addCard(window.body, options.getName(index), prize, place, index == last, function()
			if not claiming then
				claiming = true
				request(options.remote, options.getKey(index))
				claiming = false
			end
		end)
	end

	local function draw()
		local current = state
		if not current then
			return
		end
		local now = Workspace:GetServerTimeNow()
		local inTutorial = current.tutorialStep ~= "done"
		local open = window.isOpen()
		local ready = 0
		if open then
			note.Text = options.note(now)
		end
		for index, card in cards do
			local status = options.getStatus(current, index, now)
			local canClaim = status.kind == "ready" and not inTutorial
			if canClaim then
				ready += 1
			end
			if not open then
				continue
			end
			for piece, look in prizeLook(options.prizes[index], current) do
				card.labels[piece].Text = look.text
			end
			card.cover.Visible = status.kind == "claimed"
			card.badge.Visible = canClaim
			if status.kind == "claimed" then
				card.button.set("Resgatado", "gray", false)
			elseif status.kind == "locked" then
				card.button.set(status.text or "", "slate", false, if status.text then nil else MenuKit.icons.lock)
			elseif inTutorial then
				card.button.set("Após o tutorial", "gray", false)
			else
				card.button.set("RESGATAR!", "green", true)
			end
			card.button.setPulse(canClaim)
		end
		Hud.setButtonCount(options.title, ready)
	end

	return {
		title = options.title,
		open = function()
			window.open()
			draw()
		end,
		update = function(newState: Types.PlayerState)
			state = newState
			draw()
		end,
		tick = draw,
	}
end

return PrizeWindow
