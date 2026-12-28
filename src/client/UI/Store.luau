--!strict
-- Loja de Robux: passes e pacotes. Os preços vêm do Roblox, porque mudam de um jogador para outro.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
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
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))

local LOAD_ATTEMPTS = 3
local SHORTCUT_KEY = "doubleMoney"
local GAP = 14
local CARDS = 3 -- por linha
local CARD_WIDTH = 281
local ICONS = MenuKit.icons
local PASS_LOOKS: { [string]: { icon: string, theme: string } } = {
	doubleMoney = { icon = ICONS.money, theme = "green" },
	vip = { icon = ICONS.vip, theme = "orange" },
	extraSlots = { icon = ICONS.house, theme = "purple" },
	autoCollect = { icon = Icons.moneyBlue, theme = "blue" },
}

type Offer = {
	id: number,
	infoType: Enum.InfoType,
	button: MenuKit.Button,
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
local starterPage: Frame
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
	starterPage.LayoutOrder = if state.starterPack then 1000 else 0 -- depois de comprado, vai para o fim
	for _, entry in moneyLabels do
		entry.label.Text = `${Format.number(Formulas.moneyReward(state.incomePerSecond, entry.seconds))}`
	end
	for _, offer in offers do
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
	local offer: Offer = { id = id, infoType = infoType, button = button, price = nil, loaded = false, isOwned = isOwned }
	offers[key] = offer
	task.spawn(load, offer)
end

local function addProduct(parent: Instance, place: MenuKit.Place, product: StoreConfig.Product)
	addOffer(parent, place, product.key, product.id, Enum.InfoType.Product, function(state)
		return product.once == true and state.starterPack
	end)
end

local function addTitle(text: string, icon: string, color: Color3, warning: string?)
	local page, width = Kit.page(window, 48)
	MenuKit.image(page, icon, { size = Vector2.new(52, 52), at = Vector2.new(2, -2), rotation = -8 })
	MenuKit.text(page, text, {
		size = Vector2.new(360, 46),
		at = Vector2.new(64, 1),
		max = 38,
		color = color,
		align = Enum.TextXAlignment.Left,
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
	starterPage = page
	local banner = MenuKit.plate(page, { size = Vector2.new(width, 250), theme = "cosmic", rays = true, corner = 16 })
	MenuKit.sparkles(banner, Vector2.new(140, 125), 112)
	local photo = Instance.new("ViewportFrame")
	photo.Size = UDim2.fromOffset(270, 242)
	photo.Position = UDim2.fromOffset(4, 4)
	photo.ZIndex = 5
	photo.Parent = banner
	MenuKit.whenVisible(banner, function()
		fillPhoto(photo, prize.exclusive :: string, nil, 1.25)
	end)
	MenuKit.text(banner, "PACOTE INICIAL", {
		size = Vector2.new(400, 62),
		at = Vector2.new(276, 8),
		max = 50,
		colors = { Color3.fromRGB(255, 255, 170), Color3.fromRGB(255, 200, 40) },
		align = Enum.TextXAlignment.Left,
	})
	for _, creature in CreatureConfig do
		if creature.id == prize.exclusive and creature.exclusiveQuality then
			local income =
				Formulas.incomePerSecond(creature.regionId, creature.rarity, "Nenhum", creature.exclusiveQuality)
			MenuKit.text(banner, creature.name, {
				size = Vector2.new(330, 44),
				at = Vector2.new(276, 72),
				max = 34,
				align = Enum.TextXAlignment.Left,
			})
			MenuKit.chip(banner, `${Format.number(income)}/s`, {
				size = Vector2.new(168, 46),
				at = Vector2.new(276, 124),
				theme = "night",
				icon = ICONS.money,
				max = 26,
			})
			MenuKit.chip(banner, creature.exclusiveQuality, {
				size = Vector2.new(168, 46),
				at = Vector2.new(454, 124),
				theme = "gold",
				icon = ICONS.star,
				max = 26,
			})
		end
	end
	local moneyLabel = MenuKit.chip(banner, "", {
		size = Vector2.new(168, 46),
		at = Vector2.new(276, 184),
		theme = "green",
		icon = ICONS.money,
		max = 26,
	})
	table.insert(moneyLabels, { label = moneyLabel, seconds = prize.moneySeconds or 0 })
	MenuKit.chip(banner, `{RewardConfig.boostMultiplier}x {(prize.boostSeconds or 0) // 60} min`, {
		size = Vector2.new(168, 46),
		at = Vector2.new(454, 184),
		theme = "blue",
		icon = ICONS.boost,
		max = 26,
	})
	MenuKit.sticker(banner, "SÓ 1 VEZ!", { size = Vector2.new(168, 48), at = Vector2.new(width - 200, 34), theme = "red" })
	addProduct(banner, { size = Vector2.new(214, 84), at = Vector2.new(width - 230, 144) }, product)
	offers[product.key].button.setPulse(true)
end

local function addPass(parent: Instance, place: MenuKit.Place, pass: StoreConfig.Pass)
	addOffer(parent, place, pass.key, pass.id, Enum.InfoType.GamePass, function(state)
		return state.passes[pass.key] == true
	end)
end

-- Faixa da largura da loja, com a imagem à esquerda e o botão à direita.
local function addBanner(icon: string, theme: string, title: string, details: string): (Frame, MenuKit.Place)
	local page, width = Kit.page(window, 124)
	local banner = MenuKit.plate(page, { size = Vector2.new(width, 124), theme = theme, rays = true })
	MenuKit.image(banner, icon, { size = Vector2.new(124, 124), at = Vector2.new(4, -4), rotation = -8 })
	MenuKit.text(banner, title, {
		size = Vector2.new(480, 58),
		at = Vector2.new(134, 10),
		max = 44,
		align = Enum.TextXAlignment.Left,
	})
	MenuKit.text(banner, details, {
		size = Vector2.new(490, 34),
		at = Vector2.new(134, 70),
		max = 22,
		align = Enum.TextXAlignment.Left,
	})
	return banner, { size = Vector2.new(214, 76), at = Vector2.new(width - 230, 24) }
end

local function addPasses()
	addTitle("PARA SEMPRE", ICONS.crown, MenuKit.colors.gold)
	local page = Kit.page(window, 330)
	for index, pass in StoreConfig.passes do
		if index > CARDS then
			break
		end
		local look = PASS_LOOKS[pass.key]
		local card = MenuKit.plate(page, {
			name = pass.key,
			size = Vector2.new(CARD_WIDTH, 330),
			at = Vector2.new((index - 1) * (CARD_WIDTH + GAP), 0),
			theme = look.theme,
			rays = true,
		})
		MenuKit.sparkles(card, Vector2.new(CARD_WIDTH / 2, 72), 76)
		MenuKit.image(card, look.icon, { size = Vector2.new(136, 136), at = Vector2.new(CARD_WIDTH / 2 - 68, 4) })
		MenuKit.text(card, pass.name, {
			size = Vector2.new(CARD_WIDTH - 16, 52),
			at = Vector2.new(8, 132),
			max = 42,
		})
		local top = 188 + (3 - #pass.perks) * 11
		for line, perk in pass.perks do
			MenuKit.text(card, perk, {
				size = Vector2.new(CARD_WIDTH - 20, 24),
				at = Vector2.new(10, top + (line - 1) * 22),
				max = 20,
				outline = 2.5,
			})
		end
		addPass(card, { size = Vector2.new(CARD_WIDTH - 32, 58), at = Vector2.new(16, 260) }, pass)
	end
	-- Os que não cabem na linha.
	for index = CARDS + 1, #StoreConfig.passes do
		local pass = StoreConfig.passes[index]
		local look = PASS_LOOKS[pass.key]
		local banner, place = addBanner(look.icon, look.theme, pass.name, table.concat(pass.perks, ". "))
		addPass(banner, place, pass)
	end
end

local function addBoost(product: StoreConfig.Product)
	local minutes = (product.prize.boostSeconds or 0) // 60
	local title = `{RewardConfig.boostMultiplier}x TUDO POR {minutes} MIN`
	local banner, place = addBanner(ICONS.boost, "orange", title, "Dinheiro e Velocidade. Só conta enquanto você joga.")
	addProduct(banner, place, product)
end

-- Três pacotes do mesmo tipo, do menor para o maior, com a pilha de ícones crescendo.
local function addPacks(products: { StoreConfig.Product }, icon: string, theme: string)
	local page = Kit.page(window, 270)
	for index, product in products do
		local card = MenuKit.plate(page, {
			name = product.key,
			size = Vector2.new(CARD_WIDTH, 270),
			at = Vector2.new((index - 1) * (CARD_WIDTH + GAP), 0),
			theme = theme,
			rays = true,
		})
		local center = CARD_WIDTH / 2
		MenuKit.sparkles(card, Vector2.new(center, 66), 60 + index * 8)
		for copy = index, 1, -1 do
			local side = if copy == 1 then 0 elseif copy == 2 then -1 else 1
			local pixels = 104 - math.abs(side) * 18
			MenuKit.image(card, icon, {
				size = Vector2.new(pixels, pixels),
				at = Vector2.new(center + side * 58 - pixels / 2, 14 + math.abs(side) * 22),
				rotation = side * 14,
				z = if side == 0 then 6 else 5,
			})
		end
		local amount = MenuKit.text(card, if product.prize.diamonds then Format.number(product.prize.diamonds) else "", {
			size = Vector2.new(CARD_WIDTH - 24, 54),
			at = Vector2.new(12, 116),
			max = 48,
		})
		local seconds = product.prize.moneySeconds
		if seconds then
			table.insert(moneyLabels, { label = amount, seconds = seconds })
			local time = if seconds >= 3600 then `{seconds // 3600} h de renda` else `{seconds // 60} min de renda`
			MenuKit.text(card, time, { size = Vector2.new(CARD_WIDTH - 24, 28), at = Vector2.new(12, 166), max = 22 })
		end
		addProduct(card, { size = Vector2.new(CARD_WIDTH - 32, 60), at = Vector2.new(16, 200) }, product)
		if index == #products then
			-- O pacote maior é o que dá mais por Robux: conferir ao mudar os preços no Creator Hub.
			MenuKit.sticker(card, "VALE MAIS!", { size = Vector2.new(150, 42), at = Vector2.new(CARD_WIDTH - 146, 6), theme = "red" })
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
	addStarter(starter :: StoreConfig.Product)
	addPasses()
	addBoost(boost :: StoreConfig.Product)
	addTitle("DIAMANTES", ICONS.diamond, MenuKit.colors.diamond)
	addPacks(diamonds, ICONS.diamond, "blue")
	addTitle("DINHEIRO", ICONS.money, MenuKit.colors.money, "O rebirth zera o dinheiro!")
	addPacks(money, ICONS.money, "green")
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
