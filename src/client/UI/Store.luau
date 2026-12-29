--!strict
-- Loja de Robux: passes e pacotes. Os preços vêm do Roblox, porque mudam de um jogador para outro.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local DeerConfig = require(Shared.Config:WaitForChild("DeerConfig"))
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local RewardConfig = require(Shared.Config.RewardConfig)
local StoreConfig = require(Shared.Config.StoreConfig)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local Toast = require(script.Parent.Toast)
local MenuFx = require(script.Parent:WaitForChild("MenuFx"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local Translate = require(script.Parent:WaitForChild("Translate"))
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))

local LOAD_ATTEMPTS = 3
local SHORTCUT_KEY = "doubleMoney"
local GAP = 14
local CARDS = 3 -- por linha
local CARD_WIDTH = 281
local ICONS = MenuKit.icons
local TEXT = MenuFx.text
-- `colors`: dos textos; `glow`: do brilho atrás da imagem. O passe do cervo tem um banner só dele.
local PASS_LOOKS: { [string]: { icon: string, theme: string, colors: { Color3 }, glow: Color3 } } = {
	vip = { icon = ICONS.vip, theme = "orange", colors = TEXT.sun, glow = Color3.fromRGB(255, 255, 170) },
	extraSlots = { icon = ICONS.house, theme = "purple", colors = TEXT.rose, glow = Color3.fromRGB(255, 205, 255) },
	autoCollect = { icon = Icons.moneyBlue, theme = "blue", colors = TEXT.sky, glow = Color3.fromRGB(190, 245, 255) },
}
local AURORA = { Color3.fromRGB(35, 215, 140), Color3.fromRGB(10, 135, 155), Color3.fromRGB(85, 45, 185) }

type Offer = {
	id: number,
	infoType: Enum.InfoType,
	button: MenuKit.Button,
	pulses: boolean, -- o botão pulsa, com a compra liberada
	gleam: Frame, -- reflexo no botão, só com a compra liberada
	price: number?, -- nil = ainda não carregado ou fora de venda
	loaded: boolean,
	isOwned: (state: Types.PlayerState) -> boolean,
}

local Store = {}

Store.title = "Loja"

local player = Players.LocalPlayer
local window: Kit.Window
local shortcut: TextButton
local shortcutPrice: TextLabel
-- Banners que vão para o fim da loja depois de comprados.
local banners: { { page: Frame, key: string, order: number } } = {}
local offers: { [string]: Offer } = {}
local moneyLabels: { { label: TextLabel, seconds: number } } = {} -- valores que acompanham a renda
local current: Types.PlayerState?

local function draw()
	local state = current
	if not state then
		return
	end
	local inTutorial = state.tutorialStep ~= "done"
	local shortcutOffer = offers[SHORTCUT_KEY]
	shortcut.Visible = shortcutOffer.price ~= nil and not inTutorial and not shortcutOffer.isOwned(state)
	shortcutPrice.Text = `Só {shortcutOffer.price or 0} Robux`
	if not window.isOpen() then
		return
	end
	for _, banner in banners do
		banner.page.LayoutOrder = banner.order + (if offers[banner.key].isOwned(state) then 1000 else 0)
	end
	for _, entry in moneyLabels do
		entry.label.Text = `${Format.number(Formulas.moneyReward(state.incomePerSecond, entry.seconds))}`
	end
	for _, offer in offers do
		local available = offer.price ~= nil and not inTutorial and not offer.isOwned(state)
		offer.gleam.Visible = available
		offer.button.setPulse(offer.pulses and available)
		if offer.isOwned(state) then
			offer.button.set("Comprado", "gray", false, ICONS.check)
		elseif not offer.loaded then
			offer.button.set("...", "gray", false)
		elseif not offer.price then
			offer.button.set("Em breve", "gray", false)
		elseif inTutorial then
			offer.button.set("Após o tutorial", "gray", false, ICONS.lock)
		else
			offer.button.set(tostring(offer.price), "green", true, ICONS.robux)
		end
	end
end

local function load(offer: Offer)
	for attempt = 1, LOAD_ATTEMPTS do
		local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, offer.id, offer.infoType)
		if ok then
			offer.price = if info.IsForSale then info.PriceInRobux else nil
			break
		end
		task.wait(attempt)
	end
	offer.loaded = true
	draw()
end

local function addOffer(
	parent: Instance,
	place: MenuKit.Place,
	key: string,
	id: number,
	infoType: Enum.InfoType,
	isOwned: (state: Types.PlayerState) -> boolean
)
	local button = MenuKit.button(parent, {
		name = "Buy",
		size = place.size,
		at = place.at,
		theme = "gray",
		text = "...",
		max = 36,
		onActivated = function()
			Store.buy(key)
		end,
	})
	local offer: Offer = {
		id = id,
		infoType = infoType,
		button = button,
		pulses = false,
		gleam = MenuFx.gleam(button.frame, 12, 2.6),
		price = nil,
		loaded = false,
		isOwned = isOwned,
	}
	offers[key] = offer
	task.spawn(load, offer)
end

local function addProduct(parent: Instance, place: MenuKit.Place, product: StoreConfig.Product)
	addOffer(parent, place, product.key, product.id, Enum.InfoType.Product, function(state)
		return product.once == true and state.starterPack
	end)
end

local function addTitle(text: string, icon: string, colors: { Color3 }, warning: string?)
	local page, width = Kit.page(window, 48)
	MenuFx.sway(MenuKit.image(page, icon, { size = Vector2.new(52, 52), at = Vector2.new(2, -2), rotation = -4 }), 9, 2)
	MenuFx.wave(page, text, {
		size = Vector2.new(400, 46),
		at = Vector2.new(64, 1),
		max = 40,
		colors = colors,
		align = Enum.HorizontalAlignment.Left,
	})
	if warning then
		MenuKit.text(page, warning, {
			size = Vector2.new(400, 34),
			at = Vector2.new(width - 404, 8),
			max = 22,
			color = MenuKit.colors.warning,
			align = Enum.TextXAlignment.Right,
		})
	end
end

-- O pacote inicial, em destaque, com a foto da criatura exclusiva.
local function addStarter(product: StoreConfig.Product)
	local prize = product.prize
	local page, width = Kit.page(window, 250)
	table.insert(banners, { page = page, key = product.key, order = page.LayoutOrder })
	local banner = MenuKit.plate(page, { size = Vector2.new(width, 250), theme = "cosmic", corner = 13 })
	MenuFx.halo(banner, Vector2.new(140, 125), 140, Color3.fromRGB(255, 225, 110))
	MenuFx.gleam(banner, 13, 4.2, 2)
	MenuKit.sparkles(banner, Vector2.new(140, 125), 112)
	local photo = Instance.new("ViewportFrame")
	photo.Size = UDim2.fromOffset(270, 242)
	photo.Position = UDim2.fromOffset(4, 4)
	photo.ZIndex = 5
	photo.Parent = banner
	MenuKit.whenVisible(banner, function()
		fillPhoto(photo, prize.exclusive :: string, nil, 1.25, true)
	end)
	MenuFx.float(photo, 5, 3)
	MenuFx.wave(banner, "PACOTE INICIAL", {
		size = Vector2.new(400, 62),
		at = Vector2.new(276, 8),
		max = 48,
		colors = MenuFx.flow.gold,
		align = Enum.HorizontalAlignment.Left,
	})
	for _, creature in CreatureConfig do
		if creature.id == prize.exclusive and creature.exclusiveQuality then
			local income =
				Formulas.incomePerSecond(creature.regionId, creature.rarity, "Nenhum", creature.exclusiveQuality)
			MenuKit.text(banner, creature.name, {
				size = Vector2.new(330, 44),
				at = Vector2.new(276, 72),
				max = 34,
				colors = TEXT.rose,
				align = Enum.TextXAlignment.Left,
			})
			MenuKit.chip(banner, `${Format.number(income)}/s`, {
				size = Vector2.new(168, 46),
				at = Vector2.new(276, 124),
				theme = "night",
				icon = ICONS.money,
				max = 26,
				colors = TEXT.lime,
			})
			MenuKit.chip(banner, creature.exclusiveQuality, {
				size = Vector2.new(168, 46),
				at = Vector2.new(454, 124),
				theme = "gold",
				icon = ICONS.star,
				max = 26,
				colors = TEXT.sun,
			})
		end
	end
	local moneyLabel = MenuKit.chip(banner, "", {
		size = Vector2.new(168, 46),
		at = Vector2.new(276, 184),
		theme = "green",
		icon = ICONS.money,
		max = 26,
		colors = TEXT.lime,
	})
	table.insert(moneyLabels, { label = moneyLabel, seconds = prize.moneySeconds or 0 })
	MenuKit.chip(banner, `{RewardConfig.boostMultiplier}x {(prize.boostSeconds or 0) // 60} min`, {
		size = Vector2.new(168, 46),
		at = Vector2.new(454, 184),
		theme = "blue",
		icon = ICONS.boost,
		max = 26,
		colors = TEXT.sky,
	})
	MenuFx.sway(
		MenuKit.sticker(banner, "SÓ 1 VEZ!", { size = Vector2.new(168, 48), at = Vector2.new(width - 186, 44), theme = "red" }),
		4,
		1.7
	)
	addProduct(banner, { size = Vector2.new(214, 84), at = Vector2.new(width - 230, 144) }, product)
	offers[product.key].pulses = true
end

local function addPass(parent: Instance, place: MenuKit.Place, pass: StoreConfig.Pass)
	addOffer(parent, place, pass.key, pass.id, Enum.InfoType.GamePass, function(state)
		return state.passes[pass.key] == true
	end)
end

-- O passe 2x Dinheiro com o Cervo Celestial: o maior destaque da loja.
local function addDeer(pass: StoreConfig.Pass)
	local page, width = Kit.page(window, 304)
	table.insert(banners, { page = page, key = pass.key, order = page.LayoutOrder })
	local banner = MenuKit.plate(page, { size = Vector2.new(width, 304), theme = AURORA, corner = 13 })
	local center = Vector2.new(168, 158)
	MenuFx.halo(banner, center, 175, Color3.fromRGB(200, 255, 100))
	MenuFx.gleam(banner, 13, 4.2)
	MenuKit.sparkles(banner, center, 134)
	local photo = Instance.new("ViewportFrame")
	photo.Size = UDim2.fromOffset(316, 296)
	photo.Position = UDim2.fromOffset(10, 4)
	photo.ZIndex = 5
	photo.Parent = banner
	MenuKit.whenVisible(banner, function()
		fillPhoto(photo, DeerConfig.creatureId, nil, 1.35, true)
	end)
	MenuFx.float(photo, 6, 3.2)
	for index, at in { Vector2.new(222, 196), Vector2.new(14, 214) } do
		local pixels = 104 - index * 14
		local money = MenuKit.image(banner, ICONS.money, { size = Vector2.new(pixels, pixels), at = at, rotation = 24 - index * 16, z = 6 })
		MenuFx.sway(money, 7, 1.8 + index * 0.4)
	end

	local left = 338
	MenuFx.wave(banner, "SUPER OFERTA!", {
		size = Vector2.new(330, 50),
		at = Vector2.new(left, 8),
		max = 38,
		colors = MenuFx.flow.offer,
		align = Enum.HorizontalAlignment.Left,
	})
	MenuKit.text(banner, "2x DINHEIRO", {
		size = Vector2.new(520, 72),
		at = Vector2.new(left, 52),
		max = 68,
		colors = TEXT.lime,
		align = Enum.TextXAlignment.Left,
	})
	for _, creature in CreatureConfig do
		if creature.id == DeerConfig.creatureId and creature.exclusiveQuality then
			local income =
				Formulas.incomePerSecond(creature.regionId, creature.rarity, "Nenhum", creature.exclusiveQuality)
			MenuKit.text(banner, `+ {string.upper(creature.name)}`, {
				size = Vector2.new(520, 48),
				at = Vector2.new(left, 120),
				max = 40,
				colors = TEXT.mint,
				align = Enum.TextXAlignment.Left,
			})
			local chips = {
				{ `${Format.number(income)}/s`, ICONS.money, TEXT.lime },
				{ `x{Formulas.followerMultiplier(creature)}`, ICONS.velocidade, TEXT.sky },
				{ creature.exclusiveQuality, ICONS.star, TEXT.gold },
			}
			for index, chip in chips do
				MenuKit.chip(banner, chip[1] :: string, {
					size = Vector2.new(164, 44),
					at = Vector2.new(left + (index - 1) * 174, 174),
					theme = "night",
					icon = chip[2] :: string,
					max = 26,
					colors = chip[3] :: { Color3 },
				})
			end
		end
	end
	MenuFx.sway(
		MenuKit.sticker(banner, "PARA SEMPRE!", { size = Vector2.new(178, 48), at = Vector2.new(width - 192, 16), theme = "red" }),
		4,
		1.6
	)
	addPass(banner, { size = Vector2.new(496, 58), at = Vector2.new(left + 8, 232) }, pass)
	offers[pass.key].pulses = true
end

-- Faixa da largura da loja, com a imagem à esquerda e o botão à direita.
local function addBanner(icon: string, theme: string, title: string, details: string, colors: { Color3 }): (Frame, MenuKit.Place)
	local page, width = Kit.page(window, 124)
	local banner = MenuKit.plate(page, { size = Vector2.new(width, 124), theme = theme })
	MenuFx.halo(banner, Vector2.new(66, 60), 80, Color3.fromRGB(255, 255, 190))
	MenuFx.gleam(banner, 12, 4.2, 3)
	MenuFx.sway(MenuKit.image(banner, icon, { size = Vector2.new(124, 124), at = Vector2.new(4, -4), rotation = -8 }), 7, 1.8)
	MenuKit.text(banner, title, {
		size = Vector2.new(480, 58),
		at = Vector2.new(134, 10),
		max = 44,
		colors = colors,
		align = Enum.TextXAlignment.Left,
	})
	local detailsLabel = MenuKit.text(banner, "", {
		size = Vector2.new(490, 34),
		at = Vector2.new(134, 70),
		max = 22,
		colors = TEXT.sun,
		align = Enum.TextXAlignment.Left,
	})
	-- A loja é montada ao entrar, talvez antes de as traduções chegarem.
	Translate.whenReady(function()
		Translate.set(detailsLabel, details)
	end)
	return banner, { size = Vector2.new(214, 76), at = Vector2.new(width - 230, 24) }
end

local function addPasses()
	addTitle("PARA SEMPRE", ICONS.crown, MenuFx.flow.gold)
	local cards: { StoreConfig.Pass } = {}
	for _, pass in StoreConfig.passes do
		if pass.key ~= DeerConfig.pass then
			table.insert(cards, pass)
		end
	end
	local page = Kit.page(window, 330)
	for index, pass in cards do
		local look = PASS_LOOKS[pass.key]
		if index > CARDS then
			-- Os que não cabem na linha.
			local banner, place = addBanner(look.icon, look.theme, pass.name, table.concat(pass.perks, ". "), look.colors)
			addPass(banner, place, pass)
			continue
		end
		local card = MenuKit.plate(page, {
			name = pass.key,
			size = Vector2.new(CARD_WIDTH, 330),
			at = Vector2.new((index - 1) * (CARD_WIDTH + GAP), 0),
			theme = look.theme,
		})
		local center = Vector2.new(CARD_WIDTH / 2, 72)
		MenuFx.halo(card, center, 92, look.glow)
		MenuFx.gleam(card, 12, 4.2, 4.2 - index * 0.35)
		MenuKit.sparkles(card, center, 76)
		local icon = MenuKit.image(card, look.icon, { size = Vector2.new(136, 136), at = center - Vector2.new(68, 68) })
		MenuFx.sway(icon, 6, 2 + index * 0.25)
		MenuKit.text(card, pass.name, {
			size = Vector2.new(CARD_WIDTH - 16, 52),
			at = Vector2.new(8, 134),
			max = 42,
			colors = look.colors,
		})
		local top = 186 + (3 - #pass.perks) * 11
		for line, perk in pass.perks do
			MenuKit.text(card, perk, {
				size = Vector2.new(CARD_WIDTH - 20, 24),
				at = Vector2.new(10, top + (line - 1) * 22),
				max = 20,
				outline = 2.5,
				colors = look.colors,
			})
		end
		addPass(card, { size = Vector2.new(CARD_WIDTH - 32, 58), at = Vector2.new(16, 260) }, pass)
	end
end

local function addBoost(product: StoreConfig.Product)
	local minutes = (product.prize.boostSeconds or 0) // 60
	local title = `{RewardConfig.boostMultiplier}x TUDO POR {minutes} MIN`
	local banner, place = addBanner(ICONS.boost, "orange", title, "Dinheiro e Velocidade. Só conta enquanto você joga.", TEXT.sun)
	addProduct(banner, place, product)
end

-- Três pacotes do mesmo tipo, do menor para o maior, com a pilha de ícones crescendo.
local function addPacks(products: { StoreConfig.Product }, icon: string, theme: string, colors: { Color3 }, glow: Color3)
	local page = Kit.page(window, 270)
	for index, product in products do
		local card = MenuKit.plate(page, {
			name = product.key,
			size = Vector2.new(CARD_WIDTH, 270),
			at = Vector2.new((index - 1) * (CARD_WIDTH + GAP), 0),
			theme = theme,
		})
		local center = CARD_WIDTH / 2
		MenuFx.halo(card, Vector2.new(center, 66), 74 + index * 10, glow)
		MenuFx.gleam(card, 12, 4.2, 4.2 - index * 0.35)
		MenuKit.sparkles(card, Vector2.new(center, 66), 60 + index * 8)
		for copy = index, 1, -1 do
			local side = if copy == 1 then 0 elseif copy == 2 then -1 else 1
			local pixels = 104 - math.abs(side) * 18
			local image = MenuKit.image(card, icon, {
				size = Vector2.new(pixels, pixels),
				at = Vector2.new(center + side * 58 - pixels / 2, 14 + math.abs(side) * 22),
				rotation = side * 14,
				z = if side == 0 then 6 else 5,
			})
			MenuFx.float(image, 4, 2.4 + copy * 0.3)
		end
		local amount = MenuKit.text(card, if product.prize.diamonds then Format.number(product.prize.diamonds) else "", {
			size = Vector2.new(CARD_WIDTH - 24, 54),
			at = Vector2.new(12, 116),
			max = 48,
			colors = colors,
		})
		local seconds = product.prize.moneySeconds
		if seconds then
			table.insert(moneyLabels, { label = amount, seconds = seconds })
			local time = if seconds >= 3600 then `{seconds // 3600} h de renda` else `{seconds // 60} min de renda`
			MenuKit.text(card, time, { size = Vector2.new(CARD_WIDTH - 24, 28), at = Vector2.new(12, 166), max = 22, colors = TEXT.sun })
		end
		addProduct(card, { size = Vector2.new(CARD_WIDTH - 32, 60), at = Vector2.new(16, 200) }, product)
		if index == #products then
			-- O pacote maior é o que dá mais por Robux: conferir ao mudar os preços no Creator Hub.
			local sticker =
				MenuKit.sticker(card, "VALE MAIS!", { size = Vector2.new(150, 42), at = Vector2.new(CARD_WIDTH - 156, 12), theme = "red" })
			MenuFx.sway(sticker, 5, 1.5)
		end
	end
end

local function createShortcut()
	shortcut = Instance.new("TextButton")
	shortcut.Name = "StoreShortcut"
	shortcut.Size = UDim2.fromOffset(224, 62)
	shortcut.BackgroundColor3 = Color3.new(1, 1, 1)
	shortcut.Text = ""
	shortcut.Visible = false
	shortcut.Activated:Connect(Store.open)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = shortcut
	local fill = Instance.new("UIGradient")
	fill.Color = ColorSequence.new(Color3.fromRGB(120, 235, 70), Color3.fromRGB(25, 160, 50))
	fill.Rotation = 90
	fill.Parent = shortcut
	local border = Instance.new("UIStroke")
	border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	border.Color = Color3.fromRGB(15, 50, 20)
	border.Thickness = 3
	border.Parent = shortcut

	local title = HudKit.text(shortcut, "2x Dinheiro", 28, HudKit.colors.white)
	title.Position = UDim2.fromOffset(10, 3)
	shortcutPrice = HudKit.text(shortcut, "", 20, HudKit.colors.bonus)
	shortcutPrice.Position = UDim2.fromOffset(10, 35)
	local icon = HudKit.icon(shortcut, Icons.money, 62)
	icon.AnchorPoint = Vector2.new(1, 0.5)
	icon.Position = UDim2.new(1, 6, 0.5, 0)
	icon.ZIndex = 0
	HudKit.bounce(shortcut, icon)
	Hud.addToRightMenu(shortcut)
end

function Store.start()
	window = Kit.window(Store.title, {
		maxSize = Vector2.new(900, 610),
		icon = Icons.store,
		theme = "pink",
		drawn = true,
		scroll = true,
	})
	createShortcut()

	local diamonds: { StoreConfig.Product } = {}
	local money: { StoreConfig.Product } = {}
	local starter: StoreConfig.Product?
	local boost: StoreConfig.Product?
	for _, product in StoreConfig.products do
		if product.once then
			starter = product
		elseif product.prize.diamonds then
			table.insert(diamonds, product)
		elseif product.prize.moneySeconds then
			table.insert(money, product)
		else
			boost = product
		end
	end
	for _, pass in StoreConfig.passes do
		if pass.key == DeerConfig.pass then
			addDeer(pass)
		end
	end
	addStarter(starter :: StoreConfig.Product)
	addPasses()
	addBoost(boost :: StoreConfig.Product)
	addTitle("DIAMANTES", ICONS.diamond, MenuFx.flow.sky)
	addPacks(diamonds, ICONS.diamond, "blue", TEXT.sky, PASS_LOOKS.autoCollect.glow)
	addTitle("DINHEIRO", ICONS.money, MenuFx.flow.lime, "O rebirth zera o dinheiro!")
	addPacks(money, ICONS.money, "green", TEXT.lime, Color3.fromRGB(235, 255, 150))
end

function Store.buy(key: string)
	local offer, state = offers[key], current
	if not state or not offer.price or offer.isOwned(state) or state.tutorialStep ~= "done" then
		return
	elseif Players.LocalPlayer:GetAttribute("TestMode") then
		Toast.show("No modo de teste não dá para comprar. Entre de novo no jogo.")
	elseif offer.infoType == Enum.InfoType.GamePass then
		MarketplaceService:PromptGamePassPurchase(player, offer.id)
	else
		MarketplaceService:PromptProductPurchase(player, offer.id)
	end
end

-- O preço, nil fora de venda, e se o Roblox já respondeu.
function Store.getPrice(key: string): (number?, boolean)
	return offers[key].price, offers[key].loaded
end

function Store.open()
	window.open()
	draw()
end

function Store.update(state: Types.PlayerState)
	current = state
	draw()
end

return Store
