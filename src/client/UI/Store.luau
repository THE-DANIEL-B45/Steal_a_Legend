--!strict
-- Loja de Robux: passes e pacotes. Os preços vêm do Roblox, porque mudam de um jogador para outro.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local DeerConfig = require(Shared.Config:WaitForChild("DeerConfig"))
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local RegionArtConfig = require(Shared.Config:WaitForChild("RegionArtConfig"))
local RegionConfig = require(Shared.Config.RegionConfig)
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
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))

local LOAD_ATTEMPTS = 3
local SHORTCUT_KEY = "doubleMoney"
local GAP = 14
local FOOTER = 78
local HALF = 429 -- meia linha
local QUARTER = 207 -- um quarto
local PACK_HEIGHT = 206
local OPEN_SECONDS = 0.36
local SCROLL = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local PACK_NAMES = { "PEQUENO", "MÉDIO", "GRANDE", "ENORME", "GIGANTE", "DIVINO" }
local BALLOON, CHEST = "rbxassetid://97965574919706", "rbxassetid://96112047202196"
local ICONS = MenuKit.icons
local TEXT = MenuFx.text
-- `colors`: dos textos; `glow`: do brilho atrás da imagem. O passe do cervo tem um banner só dele.
local PASS_LOOKS: { [string]: { icon: string, theme: string, colors: { Color3 }, glow: Color3 } } = {
	vip = { icon = ICONS.vip, theme = "red", colors = TEXT.sun, glow = Color3.fromRGB(255, 255, 170) },
	fastHatch = { icon = "rbxassetid://110045546479942", theme = "orange", colors = TEXT.sun, glow = Color3.fromRGB(255, 240, 150) },
	extraSlots = { icon = ICONS.house, theme = "purple", colors = TEXT.rose, glow = Color3.fromRGB(255, 205, 255) },
	autoCollect = { icon = Icons.moneyBlue, theme = "blue", colors = TEXT.sky, glow = Color3.fromRGB(190, 245, 255) },
}
local AURORA = { Color3.fromRGB(35, 215, 140), Color3.fromRGB(10, 135, 155), Color3.fromRGB(85, 45, 185) }

type Offer = {
	id: number,
	infoType: Enum.InfoType,
	button: MenuKit.Button,
	pulses: boolean, -- o botão pulsa, com a compra liberada
	shine: { Frame }, -- reflexo e luz na borda do botão, só com a compra liberada
	value: number?, -- quanto o pacote dá, para comparar com o menor do mesmo tipo
	bonus: Frame?, -- selo com quanto ele dá a mais por Robux
	smallest: string?, -- chave do menor pacote do tipo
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
local velocidadeLabels: { { label: TextLabel, seconds: number } } = {} -- e o ganho da esteira
local sections: { [string]: Frame } = {} -- onde começa cada parte, para o menu de baixo
local regionPage: Frame
local drawRegion: (pack: Types.RegionPack) -> ()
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
	for _, entry in velocidadeLabels do
		entry.label.Text = Format.number(Formulas.velocidadeReward(state.velocidadePerSecond, entry.seconds))
	end
	regionPage.Visible = state.regionPack ~= nil
	if state.regionPack then
		drawRegion(state.regionPack)
	end
	for _, offer in offers do
		local first = if offer.smallest then offers[offer.smallest] else nil
		if offer.bonus and offer.value and offer.price and first and first.price and first.value then
			local more = math.floor((offer.value / offer.price) / (first.value / first.price) * 100 - 100)
			offer.bonus.Visible = more >= 5;
			(offer.bonus:FindFirstChild("Text") :: TextLabel).Text = `+{more}%`
		end
		local available = offer.price ~= nil and not inTutorial and not offer.isOwned(state)
		for _, light in offer.shine do
			light.Visible = available
		end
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
	for attempt = 1, if offer.id == 0 then 0 else LOAD_ATTEMPTS do -- 0: ainda não criado no Creator Hub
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
		shine = {
			MenuFx.gleam(button.frame, 12, 2.6, place.size.X % 7 * 0.3),
			MenuFx.edge(button.frame, 12, Color3.fromRGB(215, 255, 120), 2.2),
		},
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

local function addTitle(section: string, text: string, icon: string, colors: { Color3 }, warning: string?)
	local page, width = Kit.page(window, 48)
	sections[section] = page
	-- Risco colorido até o fim da linha.
	local line = Instance.new("Frame")
	line.Name = "Line"
	line.BackgroundColor3 = colors[1]
	line.BorderSizePixel = 0
	line.Position = UDim2.fromOffset(64, 47)
	line.Size = UDim2.fromOffset(width - 64, 4)
	local fade = Instance.new("UIGradient")
	fade.Transparency = NumberSequence.new(0.1, 0.9)
	fade.Parent = line
	line.Parent = page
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
	MenuFx.edge(banner, 13, Color3.fromRGB(255, 220, 110), 3.4)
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
	sections.offers = page
	MenuFx.edge(banner, 13, Color3.fromRGB(190, 255, 120), 3.4, 1)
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

local function setPhotoIcon(parent: Instance, look: { icon: string, glow: Color3 }, center: Vector2, pixels: number, order: number)
	MenuFx.halo(parent :: GuiObject, center, pixels * 0.68, look.glow)
	MenuKit.sparkles(parent, center, pixels * 0.56)
	local icon = MenuKit.image(parent, look.icon, {
		size = Vector2.new(pixels, pixels),
		at = center - Vector2.new(pixels, pixels) / 2,
		rotation = -6,
	})
	MenuFx.sway(icon, 6, 2 + order * 0.25)
end

-- Quadro escuro com um ícone e o valor embaixo: uma das partes de um pacote.
local function addTile(parent: Instance, at: Vector2, theme: string, icon: string, colors: { Color3 }): TextLabel
	local tile = MenuKit.plate(parent, { name = "Tile", size = Vector2.new(116, 112), at = at, theme = theme, z = 4 })
	MenuKit.rays(tile, 0.5)
	MenuFx.float(MenuKit.image(tile, icon, { size = Vector2.new(76, 76), at = Vector2.new(20, 2) }), 3, 2.2 + at.X % 5 * 0.2)
	return MenuKit.text(tile, "", { size = Vector2.new(106, 34), at = Vector2.new(5, 74), max = 28, colors = colors })
end

-- O pacote da região mais distante que o jogador alcançou, com o cenário dela atrás. Some quando não há nenhum.
local function addRegionPack(product: StoreConfig.Product)
	local page, width = Kit.page(window, 212)
	regionPage = page
	local banner = MenuKit.plate(page, { size = Vector2.new(width, 212), theme = "storm", corner = 13 })
	MenuKit.scene(banner, RegionArtConfig.regions[1], 0.3)
	local scene = banner:FindFirstChild("Scene") :: ImageLabel
	MenuFx.gleam(banner, 13, 4.2, 1)
	MenuFx.edge(banner, 13, Color3.fromRGB(255, 235, 120), 3.4, 2)
	MenuFx.wave(banner, "PACOTE DA REGIÃO", {
		size = Vector2.new(430, 50),
		at = Vector2.new(18, 6),
		max = 40,
		colors = MenuFx.flow.gold,
		align = Enum.HorizontalAlignment.Left,
	})
	local name = MenuKit.text(banner, "", {
		size = Vector2.new(350, 38),
		at = Vector2.new(20, 52),
		max = 30,
		colors = TEXT.mint,
		align = Enum.TextXAlignment.Left,
	})
	local money = addTile(banner, Vector2.new(20, 92), "green", ICONS.money, TEXT.lime)
	local velocidade = addTile(banner, Vector2.new(184, 92), "purple", ICONS.velocidade, TEXT.sky)
	local diamonds = addTile(banner, Vector2.new(348, 92), "blue", ICONS.diamond, TEXT.sky)
	for _, x in { 136, 300 } do
		MenuKit.text(banner, "+", { size = Vector2.new(48, 60), at = Vector2.new(x, 116), max = 52, colors = TEXT.sun })
	end
	MenuFx.sway(
		MenuKit.sticker(banner, "1 POR REGIÃO!", { size = Vector2.new(190, 46), at = Vector2.new(width - 218, 26), theme = "red" }),
		4,
		1.6
	)
	addOffer(
		banner,
		{ size = Vector2.new(330, 84), at = Vector2.new(width - 352, 106) },
		product.key,
		product.id,
		Enum.InfoType.Product,
		function(state)
			return state.regionPack == nil
		end
	)
	offers[product.key].pulses = true
	function drawRegion(pack: Types.RegionPack)
		scene.Image = RegionArtConfig.regions[pack.regionId]
		name.Text = RegionConfig[pack.regionId].name
		money.Text = `${Format.number(pack.money)}`
		velocidade.Text = Format.number(pack.velocidade)
		diamonds.Text = Format.number(pack.diamonds)
	end
end

local function addPasses()
	addTitle("passes", "PARA SEMPRE", ICONS.crown, MenuFx.flow.gold)
	local cards: { StoreConfig.Pass } = {}
	for _, pass in StoreConfig.passes do
		if pass.key ~= DeerConfig.pass then
			table.insert(cards, pass)
		end
	end
	local page: Frame
	for index, pass in cards do
		local column = (index - 1) % 2
		if column == 0 then
			page = Kit.page(window, 190)
		end
		local look = PASS_LOOKS[pass.key]
		local card = MenuKit.plate(page, {
			name = pass.key,
			size = Vector2.new(HALF, 190),
			at = Vector2.new(column * (HALF + GAP), 0),
			theme = look.theme,
		})
		MenuFx.gleam(card, 12, 4.2, 4.2 - index * 0.35)
		MenuFx.edge(card, 12, look.glow, 3.8, index)
		setPhotoIcon(card, look, Vector2.new(82, 92), 138, index)
		MenuFx.wave(card, pass.name, {
			size = Vector2.new(HALF - 172, 44),
			at = Vector2.new(162, 8),
			max = 34,
			colors = look.colors,
			align = Enum.HorizontalAlignment.Left,
		})
		for line, perk in pass.perks do
			MenuKit.text(card, perk, {
				size = Vector2.new(HALF - 174, 23),
				at = Vector2.new(162, 52 + (3 - #pass.perks) * 8 + (line - 1) * 23),
				max = 19,
				outline = 2.5,
				align = Enum.TextXAlignment.Left,
			})
		end
		addPass(card, { size = Vector2.new(HALF - 180, 52), at = Vector2.new(162, 128) }, pass)
	end
end

-- Bônus só para quem compra: meia linha para cada duração.
local function addBoosts(products: { StoreConfig.Product })
	local page = Kit.page(window, 138)
	for index, product in products do
		local card = MenuKit.plate(page, {
			name = product.key,
			size = Vector2.new(HALF, 138),
			at = Vector2.new((index - 1) * (HALF + GAP), 0),
			theme = "orange",
		})
		MenuFx.gleam(card, 12, 4.2, 3 - index)
		MenuFx.edge(card, 12, Color3.fromRGB(255, 245, 150), 3.8, index)
		setPhotoIcon(card, { icon = ICONS.boost, glow = Color3.fromRGB(255, 255, 190) }, Vector2.new(66, 68), 104, index)
		MenuFx.wave(card, `{RewardConfig.boostMultiplier}x TUDO`, {
			size = Vector2.new(170, 44),
			at = Vector2.new(128, 8),
			max = 36,
			colors = MenuFx.flow.gold,
			align = Enum.HorizontalAlignment.Left,
		})
		MenuKit.chip(card, `{(product.prize.boostSeconds or 0) // 60} min`, {
			size = Vector2.new(116, 40),
			at = Vector2.new(HALF - 128, 12),
			theme = "night",
			icon = ICONS.clock,
			max = 24,
		})
		addProduct(card, { size = Vector2.new(HALF - 146, 58), at = Vector2.new(130, 64) }, product)
	end
end

-- O bônus para o servidor inteiro, com um botão por duração.
local function addParty(products: { StoreConfig.Product })
	addTitle("party", "PARA TODO MUNDO", BALLOON, MenuFx.flow.offer)
	local page, width = Kit.page(window, 252)
	local banner = MenuKit.plate(page, {
		size = Vector2.new(width, 252),
		theme = { Color3.fromRGB(255, 70, 160), Color3.fromRGB(150, 50, 240), Color3.fromRGB(50, 110, 255) },
		corner = 13,
	})
	MenuFx.gleam(banner, 13, 3.4)
	MenuFx.edge(banner, 13, Color3.fromRGB(255, 215, 90), 3)
	setPhotoIcon(banner, { icon = BALLOON, glow = Color3.fromRGB(255, 235, 140) }, Vector2.new(120, 128), 200, 1)
	MenuFx.wave(banner, "FESTA DO SERVIDOR", {
		size = Vector2.new(600, 60),
		at = Vector2.new(252, 8),
		max = 52,
		colors = MenuFx.flow.offer,
		align = Enum.HorizontalAlignment.Left,
	})
	MenuKit.text(banner, `{RewardConfig.boostMultiplier}x dinheiro e Velocidade para todos os jogadores!`, {
		size = Vector2.new(596, 32),
		at = Vector2.new(254, 70),
		max = 25,
		colors = TEXT.sun,
		align = Enum.TextXAlignment.Left,
	})
	MenuKit.text(banner, "Seu nome e sua foto aparecem para o servidor inteiro.", {
		size = Vector2.new(596, 28),
		at = Vector2.new(254, 102),
		max = 21,
		align = Enum.TextXAlignment.Left,
	})
	for index, product in products do
		local left = 254 + (index - 1) * 304
		MenuKit.chip(banner, `{(product.prize.partySeconds or 0) // 60} min`, {
			size = Vector2.new(288, 40),
			at = Vector2.new(left, 138),
			theme = "night",
			icon = ICONS.clock,
			max = 26,
			colors = TEXT.sun,
		})
		addProduct(banner, { size = Vector2.new(288, 58), at = Vector2.new(left, 184) }, product)
	end
end

-- Pilha de ícones que cresce com o pacote; os maiores ganham um baú.
local PILES = {
	{ { 0, 0, 1 } },
	{ { -24, 4, 0.85 }, { 20, 0, 1 } },
	{ { -36, 8, 0.8 }, { 36, 8, 0.8 }, { 0, -2, 1 } },
	{ { -44, -6, 0.75 }, { 44, -6, 0.75 }, { -22, 12, 0.85 }, { 24, 12, 0.85 }, { 0, -12, 1 } },
}
local function addPile(card: Frame, icon: string, center: Vector2, pixels: number, level: number)
	local pile = PILES[math.min(level, #PILES)]
	if level > #PILES then
		local size = pixels * 1.75
		MenuFx.float(MenuKit.image(card, CHEST, { size = Vector2.new(size, size), at = center - Vector2.new(size / 2, size * 0.42) }), 4, 3)
	end
	local spread = pixels / 78
	for index, spot in pile do
		local size = pixels * spot[3]
		local top = if level > #PILES then -pixels * 0.72 else 0
		local image = MenuKit.image(card, icon, {
			size = Vector2.new(size, size),
			at = center + Vector2.new(spot[1] * spread - size / 2, spot[2] * spread - size / 2 + top),
			rotation = spot[1] * 0.45,
			z = if index == #pile then 6 else 5,
		})
		MenuFx.float(image, 3.5, 2.2 + index * 0.27)
	end
end

local function describeTime(seconds: number): string
	return if seconds % 3600 == 0 then `{seconds // 3600} h` else `{seconds // 60} min`
end

type PackLook = { icon: string, icons: { string }?, theme: string, colors: { Color3 }, glow: Color3 }

-- Do menor para o maior. Com seis, os quatro primeiros são pequenos, dois por linha, e os dois maiores ocupam a altura toda.
local function addPacks(products: { StoreConfig.Product }, look: PackLook)
	local many = #products > 3
	local page, width = Kit.page(window, if many then PACK_HEIGHT * 2 + GAP else 250)
	for index, product in products do
		local tall = not many or index > 4
		local size, at
		if not many then
			local each = (width - GAP * (#products - 1)) / #products
			size, at = Vector2.new(each, 250), Vector2.new((index - 1) * (each + GAP), 0)
		elseif tall then
			size = Vector2.new(QUARTER, PACK_HEIGHT * 2 + GAP)
			at = Vector2.new((index - 3) * (QUARTER + GAP), 0)
		else
			size = Vector2.new(QUARTER, PACK_HEIGHT)
			at = Vector2.new((index - 1) % 2 * (QUARTER + GAP), (index - 1) // 2 * (PACK_HEIGHT + GAP))
		end
		local best = index == #products
		local card = MenuKit.plate(page, { name = product.key, size = size, at = at, theme = if best then "gold" else look.theme })
		local full = many and tall
		local center = Vector2.new(size.X / 2, if full then 176 elseif many then 72 else 92)
		MenuFx.halo(card, center, if full then 118 else 66, look.glow)
		MenuFx.gleam(card, 12, 4.2, 4.2 - index * 0.35)
		MenuFx.edge(card, 12, if best then MenuKit.colors.gold else look.glow, 3.8, index * 0.6)
		MenuKit.sparkles(card, center, if full then 92 else 62)
		addPile(card, if look.icons then look.icons[index] else look.icon, center, if full then 92 elseif many then 62 else 78, index)
		MenuFx.wave(card, PACK_NAMES[index], {
			size = Vector2.new(size.X - 20, if full then 44 else 28),
			at = Vector2.new(10, if full then 12 else 5),
			max = if full then 34 else 23,
			colors = if best then MenuFx.flow.offer else MenuFx.flow.gold,
		})
		local bottom = size.Y - (if full then 78 else 58)
		local seconds = product.prize.moneySeconds or product.prize.velocidadeSeconds
		local amountHeight = if full then 62 else 36
		local amount = MenuKit.text(card, if product.prize.diamonds then Format.number(product.prize.diamonds) else "", {
			size = Vector2.new(size.X - 16, amountHeight),
			at = Vector2.new(8, bottom - amountHeight - (if seconds then 25 else 5)),
			max = if full then 54 else 34,
			colors = look.colors,
		})
		MenuFx.flowText(amount, look.colors)
		if seconds then
			table.insert(if product.prize.moneySeconds then moneyLabels else velocidadeLabels, { label = amount, seconds = seconds })
			local time = describeTime(seconds)
			MenuKit.text(card, if product.prize.moneySeconds then `{time} de renda` else `{time} de esteira`, {
				size = Vector2.new(size.X - 16, 22),
				at = Vector2.new(8, bottom - 26),
				max = 18,
				outline = 2.5,
			})
		end
		addProduct(card, { size = Vector2.new(size.X - 24, if full then 62 else 46), at = Vector2.new(12, bottom) }, product)
		local offer = offers[product.key]
		offer.value = product.prize.diamonds or seconds
		offer.smallest = products[1].key
		if index > 1 then
			local badge = MenuKit.sticker(card, "", {
				size = if full then Vector2.new(96, 40) else Vector2.new(72, 32),
				at = Vector2.new(size.X - (if full then 90 else 68), if full then 62 else 30),
				theme = "red",
			})
			badge.Visible = false
			offer.bonus = badge
			MenuFx.sway(badge, 5, 1.4 + index * 0.1)
		end
		offer.pulses = best
	end
end

-- Rola até a parte pedida.
local function goTo(page: Frame)
	local body = window.body
	local top = body.CanvasPosition.Y + page.AbsolutePosition.Y - body.AbsolutePosition.Y - 8
	TweenService:Create(body, SCROLL, { CanvasPosition = Vector2.new(0, math.max(0, top)) }):Play()
end

-- Um botão para cada parte da loja, sempre à vista.
local function addMenu()
	local footer = window.footer :: Frame
	local entries = {
		{ section = "offers", text = "Ofertas", icon = ICONS.gift, theme = "purple" },
		{ section = "passes", text = "Passes", icon = ICONS.crown, theme = "red" },
		{ section = "party", text = "Festa", icon = BALLOON, theme = "pink" },
		{ section = "diamonds", text = "Diamantes", icon = ICONS.diamond, theme = "blue" },
		{ section = "money", text = "Dinheiro", icon = ICONS.money, theme = "green" },
		{ section = "velocidade", text = "Velocidade", icon = ICONS.velocidade, theme = "storm" },
	}
	local each = (window.size.X - 28 - 8 * (#entries - 1)) / #entries
	for index, entry in entries do
		local button = MenuKit.button(footer, {
			name = entry.section,
			size = Vector2.new(each, 58),
			at = Vector2.new(14 + (index - 1) * (each + 8), 8),
			theme = entry.theme,
			text = entry.text,
			icon = entry.icon,
			max = 23,
			onActivated = function()
				goTo(sections[entry.section])
			end,
		})
		MenuFx.gleam(button.frame, 12, 5, 5 - index * 0.25)
	end
end

local function createShortcut()
	shortcut = Instance.new("TextButton")
	shortcut.Name = "StoreShortcut"
	shortcut.Size = UDim2.fromOffset(224, 62)
	shortcut.BackgroundColor3 = Color3.new(1, 1, 1)
	shortcut.Text = ""
	shortcut.Visible = false
	shortcut.Activated:Connect(function()
		Store.open()
	end)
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
		maxSize = Vector2.new(900, 660),
		footerHeight = FOOTER,
		icon = Icons.store,
		theme = "pink",
		drawn = true,
		scroll = true,
	})
	createShortcut()

	local groups: { [string]: { StoreConfig.Product } } = { diamonds = {}, money = {}, velocidade = {}, boost = {}, party = {} }
	local starter: StoreConfig.Product?
	local region: StoreConfig.Product?
	for _, product in StoreConfig.products do
		local prize = product.prize
		if product.once then
			starter = product
		elseif product.regionPack then
			region = product
		else
			local group = if prize.diamonds
				then "diamonds"
				elseif prize.moneySeconds then "money"
				elseif prize.velocidadeSeconds then "velocidade"
				elseif prize.partySeconds then "party"
				else "boost"
			table.insert(groups[group], product)
		end
	end
	for _, pass in StoreConfig.passes do
		if pass.key == DeerConfig.pass then
			addDeer(pass)
		end
	end
	addStarter(starter :: StoreConfig.Product)
	addRegionPack(region :: StoreConfig.Product)
	addPasses()
	addParty(groups.party)
	addBoosts(groups.boost)
	addTitle("diamonds", "DIAMANTES", ICONS.diamond, MenuFx.flow.sky)
	addPacks(groups.diamonds, { icon = ICONS.diamond, theme = "blue", colors = MenuFx.flow.sky, glow = PASS_LOOKS.autoCollect.glow })
	addTitle("money", "DINHEIRO", ICONS.money, MenuFx.flow.lime, "O rebirth zera o dinheiro!")
	addPacks(groups.money, { icon = ICONS.money, theme = "green", colors = MenuFx.flow.lime, glow = Color3.fromRGB(235, 255, 150) })
	addTitle("velocidade", "VELOCIDADE", ICONS.velocidade, MenuFx.flow.sky, "O rebirth zera a Velocidade!")
	addPacks(groups.velocidade, {
		icon = Icons.velocidade,
		icons = { Icons.velocidade, Icons.velocidadeRed, Icons.velocidadeGold },
		theme = "purple",
		colors = MenuFx.flow.sky,
		glow = PASS_LOOKS.extraSlots.glow,
	})
	addMenu()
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

-- `section`: "offers", "passes", "party", "diamonds", "money" ou "velocidade"; sem isto, começa do alto.
function Store.open(section: string?)
	window.open()
	draw()
	local page = if section then sections[section] else nil
	if page then
		-- Durante a animação de abrir, as posições na tela ainda estão encolhidas.
		task.delay(OPEN_SECONDS, goTo, page)
	end
end

function Store.update(state: Types.PlayerState)
	current = state
	draw()
end

return Store
