--!strict
-- Loja de Robux: passes e pacotes. Os preços vêm do Roblox, porque mudam de um jogador para outro.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Formulas = require(Shared.Formulas)
local PrizeText = require(Shared.PrizeText)
local StoreConfig = require(Shared.Config.StoreConfig)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)

local LOAD_ATTEMPTS = 3
local SHORTCUT_KEY = "doubleMoney"

type Row = {
	details: TextLabel,
	button: TextButton,
	price: number?, -- nil = ainda não carregado ou fora de venda
	loaded: boolean,
	describe: (state: Types.PlayerState) -> string,
	isOwned: (state: Types.PlayerState) -> boolean,
}

local Store = {}

Store.title = "Loja"

local player = Players.LocalPlayer
local window: Kit.Window
local shortcut: TextButton
local shortcutPrice: TextLabel
local rows: { [string]: Row } = {}
local current: Types.PlayerState?

local function draw()
	local state = current
	if not state then
		return
	end
	local inTutorial = state.tutorialStep ~= "done"
	local shortcutRow = rows[SHORTCUT_KEY]
	shortcut.Visible = shortcutRow.price ~= nil and not inTutorial and not shortcutRow.isOwned(state)
	shortcutPrice.Text = `Só {shortcutRow.price or 0} Robux`
	if not window.isOpen() then
		return
	end
	for _, row in rows do
		local owned = row.isOwned(state)
		local canBuy = row.price ~= nil and not owned and not inTutorial
		row.details.Text = row.describe(state)
		row.button.Active = canBuy
		row.button.AutoButtonColor = canBuy
		row.button.BackgroundColor3 = if canBuy then Kit.colors.buy else Kit.colors.disabled
		row.button.Text = if owned
			then "Comprado"
			elseif not row.loaded then "..."
			elseif not row.price then "Em breve"
			elseif inTutorial then "Termine o tutorial"
			else `{row.price} Robux`
	end
end

local function load(row: Row, id: number, infoType: Enum.InfoType)
	for attempt = 1, LOAD_ATTEMPTS do
		local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, id, infoType)
		if ok then
			row.price = if info.IsForSale then info.PriceInRobux else nil
			break
		end
		task.wait(attempt)
	end
	row.loaded = true
	draw()
end

local function addRow(
	key: string,
	name: string,
	id: number,
	infoType: Enum.InfoType,
	describe: (state: Types.PlayerState) -> string,
	isOwned: (state: Types.PlayerState) -> boolean
)
	local function buy()
		local state = current
		local row = rows[key]
		if not state or not row.price or row.isOwned(state) or state.tutorialStep ~= "done" then
			return
		elseif infoType == Enum.InfoType.GamePass then
			MarketplaceService:PromptGamePassPurchase(player, id)
		else
			MarketplaceService:PromptProductPurchase(player, id)
		end
	end
	local details, buttons = Kit.row(window.body, name, "", {
		{ text = "...", color = Kit.colors.disabled, onActivated = buy },
	})
	local row: Row = {
		details = details,
		button = buttons[1],
		price = nil,
		loaded = false,
		describe = describe,
		isOwned = isOwned,
	}
	rows[key] = row
	task.spawn(load, row, id, infoType)
end

local function createShortcut()
	shortcut = Instance.new("TextButton")
	shortcut.Name = "StoreShortcut"
	shortcut.Size = UDim2.fromOffset(224, 80)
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
	title.Position = UDim2.fromOffset(10, 8)
	shortcutPrice = HudKit.text(shortcut, "", 20, HudKit.colors.bonus)
	shortcutPrice.Position = UDim2.fromOffset(10, 45)
	local icon = HudKit.icon(shortcut, Icons.money, 70)
	icon.AnchorPoint = Vector2.new(1, 0.5)
	icon.Position = UDim2.new(1, 6, 0.5, 0)
	icon.ZIndex = 0
	HudKit.bounce(shortcut, icon)
	Hud.addToRightMenu(shortcut)
end

function Store.start()
	window = Kit.window(Store.title)
	createShortcut()
	Kit.text(window.body, "Para sempre", Kit.textSize.large)
	for _, pass in StoreConfig.passes do
		addRow(pass.key, pass.name, pass.id, Enum.InfoType.GamePass, function()
			return pass.text
		end, function(state)
			return state.passes[pass.key] == true
		end)
	end
	Kit.text(window.body, "Pacotes", Kit.textSize.large)
	Kit.text(window.body, "O rebirth zera o dinheiro: gaste antes de fazer um.", Kit.textSize.small)
	for _, product in StoreConfig.products do
		addRow(product.key, product.name, product.id, Enum.InfoType.Product, function(state)
			local prize = PrizeText.describe(
				product.prize,
				state.incomePerSecond,
				state.velocidadePerSecond,
				Formulas.farthestRegion(state.items)
			)
			return if product.text then `{prize}\n{product.text}` else `{prize}\nUma vez por jogador.`
		end, function(state)
			return product.once == true and state.starterPack
		end)
	end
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
