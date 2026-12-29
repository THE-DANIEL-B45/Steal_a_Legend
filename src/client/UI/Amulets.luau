--!strict
-- Loja de amuletos, aberta no aro dela no spawn (World/ShopRings): um tipo por aba, cinco anéis em cada.
-- Compra com diamantes e equipa ali mesmo; sem diamantes, UI/NotEnough leva aos pacotes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local AmuletConfig = require(Shared.Config.AmuletConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local Types = require(Shared.Types)

local Kit = require(script.Parent.Kit)
local MenuFx = require(script.Parent:WaitForChild("MenuFx"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local request = require(script.Parent.request)

local rgb = Color3.fromRGB

type KindLook = {
	tab: string,
	title: string,
	effect: string, -- embaixo do multiplicador
	icon: string,
	theme: string,
	color: Color3,
	result: (state: Types.PlayerState, multiplier: number, current: number) -> string, -- o que o jogador passa a ter
}
local LOOKS: { [string]: KindLook } = {
	treadmill = {
		tab = "Esteira",
		title = "TREINE MAIS RÁPIDO",
		effect = "Velocidade na esteira",
		icon = MenuKit.icons.velocidade,
		theme = "orange",
		color = rgb(255, 190, 60),
		result = function(state, multiplier, current)
			return `+{Format.gain(state.velocidadePerSecond / current * multiplier)}/s`
		end,
	},
	money = {
		tab = "Dinheiro",
		title = "GANHE MAIS DINHEIRO",
		effect = "dinheiro",
		icon = MenuKit.icons.money,
		theme = "green",
		color = rgb(110, 255, 130),
		result = function(state, multiplier, current)
			return `+${Format.number(state.incomePerSecond / current * multiplier)}/s`
		end,
	},
	diamonds = {
		tab = "Diamantes",
		title = "ACHE MAIS DIAMANTES",
		effect = "diamantes",
		icon = MenuKit.icons.diamond,
		theme = "blue",
		color = rgb(100, 215, 255),
		result = function(_, multiplier)
			return `+{math.round((multiplier - 1) * 100)}%`
		end,
	},
	hatch = {
		tab = "Incubar",
		title = "CHOQUE OVOS MAIS RÁPIDO",
		effect = "mais rápido",
		icon = MenuKit.icons.egg,
		theme = "pink",
		color = rgb(255, 135, 220),
		result = function(_, multiplier)
			return `60 → {math.ceil(60 / multiplier)} min`
		end,
	},
}
-- Placa de cada nível, do Mortal ao Caos.
local CHAOS = 5
local THEMES: { MenuKit.Theme } = { "green", "purple", "red", "cosmic", { rgb(58, 22, 105), rgb(12, 5, 28) } }
local RAINBOW = { rgb(255, 80, 120), rgb(255, 210, 60), rgb(90, 255, 140), rgb(70, 200, 255), rgb(190, 100, 255) }

local SHOWN_LEVEL = 3 -- o anel que ilustra a aba de quem não tem nenhum em uso
local SHADE = 0.5 -- quanto escurece a cor das abas fechadas

local SIZE = Vector2.new(1180, 640)
local TAB = Vector2.new(214, 122)
local LEFT = TAB.X + 32 -- onde começa a página
local TOP = 70 -- do título até as placas
local GAP = 10
local CARD_HEIGHT = 464
local CHAOS_WIDTH = 244 -- o último é maior que os outros
local CARD_WIDTH = math.floor((SIZE.X - LEFT - 16 - CHAOS_WIDTH - 4 * GAP) / 4)

type Card = { amulet: AmuletConfig.Amulet, button: MenuKit.Button, equipped: Frame, result: TextLabel }
type Tab = {
	kind: AmuletConfig.Kind,
	button: MenuKit.Button,
	ring: ImageLabel,
	open: Frame, -- borda clara da aba aberta
	closed: { Color3 },
	multiplier: TextLabel,
}

local Amulets = { window = {} :: Kit.Handle }

local window: Kit.Window
local balance: TextLabel
local count: TextLabel
local tabs: { Tab } = {}
local pages: { [string]: { frame: Frame, cards: { Card } } } = {}
local selected: AmuletConfig.Kind = AmuletConfig.kinds[1]
local current: Types.PlayerState?
local waiting = false

local addPage: (kind: AmuletConfig.Kind) -> ()

local function findAmulet(kind: AmuletConfig.Kind, level: number): AmuletConfig.Amulet
	for _, amulet in AmuletConfig.amulets do
		if amulet.kind == kind and amulet.level == level then
			return amulet
		end
	end
	error(`não há amuleto {kind} de nível {level}`)
end

local function draw()
	local state = current
	if not state or not window.isOpen() then
		return
	end
	if not pages[selected] then
		addPage(selected)
	end
	balance.Text = Format.number(state.diamonds)
	local using = 0
	for _, tab in tabs do
		local amulet = Formulas.equippedAmulet(state.equippedAmulets, tab.kind)
		using += if amulet then 1 else 0
		tab.button.set("", if tab.kind == selected then LOOKS[tab.kind].theme else tab.closed, true)
		tab.open.Visible = tab.kind == selected
		tab.ring.Image = MenuKit.amuletImage(amulet or findAmulet(tab.kind, SHOWN_LEVEL));
		(tab.multiplier.Parent :: Frame).Visible = amulet ~= nil
		tab.multiplier.Text = if amulet then `{amulet.multiplier}x` else ""
	end
	count.Text = `{using}/{#AmuletConfig.kinds}`

	local worn = Formulas.equippedAmulet(state.equippedAmulets, selected)
	for kind, page in pages do
		page.frame.Visible = kind == selected
	end
	for _, card in pages[selected].cards do
		local amulet, button = card.amulet, card.button
		local equipped = worn == amulet
		card.equipped.Visible = equipped
		card.result.Text = LOOKS[selected].result(state, amulet.multiplier, if worn then worn.multiplier else 1)
		if equipped then
			button.set("Tirar", "gray", true)
		elseif state.amulets[amulet.id] then
			button.set("Equipar", "blue", true)
		else
			local canPay = state.diamonds >= amulet.price
			button.set(Format.number(amulet.price), if canPay then "green" else "gray", true, MenuKit.icons.diamond)
		end
	end
end

local function press(amulet: AmuletConfig.Amulet)
	local state = current
	if not state or waiting then
		return
	end
	waiting = true
	request(if state.amulets[amulet.id] then "EquipAmulet" else "BuyAmulet", amulet.id)
	waiting = false
end

local function addCard(page: Frame, amulet: AmuletConfig.Amulet): Card
	local look = LOOKS[amulet.kind]
	local level = amulet.level
	local chaos = level == CHAOS
	local width = if chaos then CHAOS_WIDTH else CARD_WIDTH
	local plate = MenuKit.plate(page, {
		name = amulet.id,
		size = Vector2.new(width, CARD_HEIGHT),
		at = Vector2.new((level - 1) * (CARD_WIDTH + GAP), TOP),
		theme = THEMES[level],
	})
	local photo = if chaos then width - 48 else width + 6
	local photoAt = Vector2.new((width - photo) / 2, if chaos then 76 else 48)
	local center = photoAt + Vector2.new(photo, photo) / 2
	if level >= 3 then
		MenuFx.halo(plate, center, photo * 0.55, if chaos then rgb(170, 80, 255) else look.color)
	end
	MenuFx.gleam(plate, 12, 5 - level * 0.5, level * 0.6)

	local name = AmuletConfig.levels[level].name
	if chaos then
		for index, color in RAINBOW do
			MenuFx.edge(plate, 12, color, 2.6, index * 2.6 / #RAINBOW)
		end
		-- Uma palavra por linha: é o maior nome e o mais chamativo.
		for line, word in string.split(name, " ") do
			MenuFx.wave(plate, word, {
				size = Vector2.new(width - 16, 44),
				at = Vector2.new(8, 4 + (line - 1) * 38),
				max = if line == 1 then 48 else 36,
				colors = RAINBOW,
			})
		end
	else
		MenuFx.wave(plate, name, {
			size = Vector2.new(width - 14, 42),
			at = Vector2.new(7, 6),
			max = 34,
			colors = if level == 4 then MenuFx.flow.offer else MenuFx.flow.gold,
			still = level < 3,
		})
	end
	local ring = MenuKit.image(plate, MenuKit.amuletImage(amulet), { name = "Ring", size = Vector2.new(photo, photo), at = photoAt })
	if level >= 3 then
		MenuFx.float(ring, 2 + level, 3)
	end
	if level >= 4 then
		MenuKit.sparkles(plate, center, photo * 0.42)
	end

	local top = if chaos then 272 else 226
	MenuKit.text(plate, amulet.name, {
		size = Vector2.new(width - 12, 26),
		at = Vector2.new(6, top - 8),
		max = 20,
		color = MenuKit.colors.soft,
	})
	local multiplier = MenuKit.text(plate, `{amulet.multiplier}x`, {
		size = Vector2.new(width - 12, if chaos then 62 else 66),
		at = Vector2.new(6, top + 12),
		max = if chaos then 66 else 50,
		colors = MenuFx.text.sun,
	})
	if chaos then
		MenuFx.flowText(multiplier, RAINBOW)
	else
		MenuKit.text(plate, look.effect, { size = Vector2.new(width - 12, 28), at = Vector2.new(6, top + 76), max = 22 })
	end
	local result = MenuKit.chip(plate, "", {
		size = Vector2.new(width - 16, 40),
		at = Vector2.new(8, CARD_HEIGHT - 116),
		theme = "night",
		icon = if amulet.kind == "hatch" then MenuKit.icons.clock else look.icon,
		max = 24,
	})
	local button = MenuKit.button(plate, {
		name = "Buy",
		size = Vector2.new(width - 16, 58),
		at = Vector2.new(8, CARD_HEIGHT - 67),
		theme = "gray",
		text = "",
		max = 30,
		onActivated = function()
			press(amulet)
		end,
	})
	MenuFx.gleam(button.frame, 12, 3, level * 0.5)

	local equipped = Instance.new("Frame")
	equipped.Name = "Equipped"
	equipped.BackgroundTransparency = 1
	equipped.Position = UDim2.fromOffset(3, 3)
	equipped.Size = UDim2.new(1, -6, 1, -6)
	equipped.Visible = false
	equipped.ZIndex = 8
	MenuKit.corner(equipped, 9)
	MenuKit.stroke(equipped, MenuKit.colors.gold, 5)
	equipped.Parent = plate
	MenuKit.sticker(equipped, "EM USO", { size = Vector2.new(104, 36), at = Vector2.new(width - 102, 40), theme = "gold" })
	return { amulet = amulet, button = button, equipped = equipped, result = result }
end

-- Cada página só é montada na primeira vez que aparece.
function addPage(kind: AmuletConfig.Kind)
	local look = LOOKS[kind]
	local frame = Instance.new("Frame")
	frame.Name = kind
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromOffset(LEFT, 0)
	frame.Size = UDim2.fromOffset(SIZE.X - LEFT - 16, window.size.Y)
	frame.ZIndex = 2
	frame.Parent = window.body
	MenuKit.image(frame, look.icon, { size = Vector2.new(58, 58), at = Vector2.new(2, 4), rotation = -10 })
	MenuFx.wave(frame, look.title, {
		size = Vector2.new(540, 56),
		at = Vector2.new(68, 5),
		max = 40,
		colors = { look.color, rgb(255, 255, 235) },
		align = Enum.HorizontalAlignment.Left,
	})
	MenuKit.text(frame, "Um de cada tipo por vez. O rebirth não tira!", {
		size = Vector2.new(304, 50),
		at = Vector2.new(SIZE.X - LEFT - 324, 8),
		max = 20,
		color = MenuKit.colors.soft,
		align = Enum.TextXAlignment.Right,
	})
	local cards = {}
	for _, amulet in AmuletConfig.amulets do
		if amulet.kind == kind then
			table.insert(cards, addCard(frame, amulet))
		end
	end
	pages[kind] = { frame = frame, cards = cards }
end

local function addTab(kind: AmuletConfig.Kind, index: number)
	local look = LOOKS[kind]
	local button = MenuKit.button(window.body, {
		name = kind,
		size = TAB,
		at = Vector2.new(16, 6 + (index - 1) * (TAB.Y + 13)),
		theme = "slate",
		text = "",
		onActivated = function()
			selected = kind
			draw()
		end,
	})
	-- O ícone e o anel, um ao lado do outro, no meio da aba
	MenuKit.image(button.frame, look.icon, { size = Vector2.new(58, 58), at = Vector2.new(TAB.X / 2 - 68, 12), rotation = -8 })
	MenuKit.text(button.frame, look.tab, {
		size = Vector2.new(TAB.X - 20, 36),
		at = Vector2.new(10, TAB.Y - 48),
		max = 30,
	})
	local ring = MenuKit.image(button.frame, "", { name = "Ring", size = Vector2.new(80, 80), at = Vector2.new(TAB.X / 2 - 8, 0) })
	local open = Instance.new("Frame")
	open.Name = "Open"
	open.BackgroundTransparency = 1
	open.Position = UDim2.fromOffset(3, 3)
	open.Size = UDim2.new(1, -6, 1, -6)
	open.ZIndex = 5
	MenuKit.corner(open, 9)
	MenuKit.stroke(open, MenuKit.colors.white, 4)
	open.Parent = button.frame
	-- O multiplicador do anel em uso, no canto
	local multiplier = MenuKit.chip(button.frame, "", {
		name = "Using",
		size = Vector2.new(68, 32),
		at = Vector2.new(TAB.X - 60, -8),
		z = 9,
		theme = "night",
		max = 24,
		colors = MenuFx.text.sun,
	})
	local closed = {}
	for _, color in MenuKit.themes[look.theme] do
		table.insert(closed, color:Lerp(MenuKit.outline, SHADE))
	end
	table.insert(tabs, { kind = kind, button = button, ring = ring, open = open, closed = closed, multiplier = multiplier })
end

-- `openStore` leva aos pacotes de diamantes.
function Amulets.start(openStore: () -> ())
	window = Kit.window("Amuletos", { maxSize = SIZE, icon = MenuKit.amuletImage(findAmulet("money", 4)), theme = "purple", drawn = true })
	MenuKit.text(window.header, "Equipados", { size = Vector2.new(150, 40), at = Vector2.new(SIZE.X - 640, 22), max = 26 })
	count = MenuKit.chip(window.header, "", { size = Vector2.new(96, 54), at = Vector2.new(SIZE.X - 480, 15), theme = "night", max = 32 })
	balance = MenuKit.chip(window.header, "", {
		size = Vector2.new(190, 54),
		at = Vector2.new(SIZE.X - 354, 15),
		theme = "night",
		icon = MenuKit.icons.diamond,
		max = 32,
	})
	MenuKit.button(window.header, {
		name = "BuyDiamonds",
		size = Vector2.new(58, 56),
		at = Vector2.new(SIZE.X - 154, 14),
		theme = "green",
		text = "+",
		max = 44,
		onActivated = openStore,
	})
	for index, kind in AmuletConfig.kinds do
		addTab(kind, index)
	end
	Amulets.window.isOpen, Amulets.window.close = window.isOpen, window.close
	Amulets.window.open = function()
		window.open()
		draw()
	end
end

function Amulets.update(state: Types.PlayerState)
	current = state
	draw()
end

return Amulets
