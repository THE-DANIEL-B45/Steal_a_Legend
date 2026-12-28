--!strict
-- As duas telas do Cervo Celestial, dentro das cenas dele (World/DeerScene): "você o domou" e a oferta da despedida.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local DeerConfig = require(Shared.Config:WaitForChild("DeerConfig"))
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local StoreConfig = require(Shared.Config.StoreConfig)

local MenuFx = require(script.Parent:WaitForChild("MenuFx"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local Store = require(script.Parent:WaitForChild("Store"))
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))

local rgb = Color3.fromRGB
local ICONS = MenuKit.icons
local AURORA = { rgb(25, 190, 130), rgb(10, 120, 145), rgb(70, 45, 165) }
local HALO = rgb(190, 255, 110)
local PHOTO_CENTER = Vector2.new(225, 306)
local OPEN = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local MARGIN = 0.92 -- parte da tela que o painel ocupa
local MAX_SCALE = 1.25
local WIDTH, HEIGHT = 900, 540

export type Offer = {
	getChoice: () -> ("leave" | "waiting")?, -- "waiting": o Roblox está com a compra aberta ou a confirmando
	close: () -> (),
}

local DeerPanels = {}

local function getDeer(): CreatureConfig.Creature
	for _, creature in CreatureConfig do
		if creature.id == DeerConfig.creatureId then
			return creature
		end
	end
	error("falta o Cervo Celestial em CreatureConfig")
end

local function newPanel(gui: ScreenGui): (Frame, () -> ())
	local holder = Instance.new("Frame")
	holder.Name = "DeerPanel"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(WIDTH, HEIGHT)
	holder.ZIndex = 5
	local fit = Instance.new("UIScale")
	fit.Parent = holder
	local function resize()
		local available = gui.AbsoluteSize * MARGIN
		fit.Scale = math.min(available.X / WIDTH, available.Y / HEIGHT, MAX_SCALE)
	end
	resize()
	local connection = gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	local panel = MenuKit.plate(holder, { size = Vector2.new(WIDTH, HEIGHT), theme = AURORA, corner = 13, outline = 6 })
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	local pop = Instance.new("UIScale")
	pop.Scale = 0.5
	pop.Parent = panel
	holder.Parent = gui
	TweenService:Create(pop, OPEN, { Scale = 1 }):Play()

	MenuFx.halo(panel, PHOTO_CENTER, 235, HALO)
	MenuFx.gleam(panel, 13, 4)
	MenuKit.sparkles(panel, PHOTO_CENTER, 175)
	local photo = Instance.new("ViewportFrame")
	photo.Size = UDim2.fromOffset(420, 430)
	photo.Position = UDim2.fromOffset(15, 92)
	photo.ZIndex = 5
	photo.Parent = panel
	fillPhoto(photo, DeerConfig.creatureId, nil, 1.35, true)
	MenuFx.float(photo, 7, 3.2)
	return panel, function()
		connection:Disconnect()
		holder:Destroy()
	end
end

local function addTitle(panel: Frame, text: string, max: number)
	MenuFx.wave(panel, text, { size = Vector2.new(WIDTH - 50, 84), at = Vector2.new(25, 12), max = max, colors = MenuFx.flow.offer })
end

local function addText(panel: Frame, text: string, top: number, height: number, max: number, colors: { Color3 })
	MenuKit.text(panel, text, {
		size = Vector2.new(430, height),
		at = Vector2.new(446, top),
		max = max,
		colors = colors,
	})
end

local function addChip(panel: Frame, text: string, icon: string, top: number, theme: string, colors: { Color3 })
	MenuKit.chip(panel, text, { size = Vector2.new(410, 50), at = Vector2.new(456, top), theme = theme, icon = icon, max = 27, colors = colors })
end

-- Fica até o jogador fechar; `isOpen` diz se ainda está na tela.
function DeerPanels.showTamed(gui: ScreenGui): { isOpen: () -> boolean, close: () -> () }
	local panel, destroy = newPanel(gui)
	local open = true
	local function close()
		if open then
			open = false
			destroy()
		end
	end
	local minutes = DeerConfig.trialSeconds // 60
	addTitle(panel, "PARABÉNS!", 72)
	addText(panel, "Você domou o", 106, 36, 30, MenuFx.text.sun)
	addText(panel, "CERVO CELESTIAL", 142, 62, 48, MenuFx.text.lime)
	addText(panel, "da deusa Ártemis!", 204, 36, 30, MenuFx.text.mint)
	addChip(panel, `Fica com você por {minutes} minutos`, ICONS.clock, 256, "night", MenuFx.text.sky)
	addChip(panel, `{StoreConfig.moneyMultiplier}x dinheiro enquanto isso`, ICONS.money, 316, "night", MenuFx.text.lime)
	addChip(panel, "Ele está na sua mochila", ICONS.paw, 376, "night", MenuFx.text.gold)
	local button = MenuKit.button(panel, {
		size = Vector2.new(410, 78),
		at = Vector2.new(456, 440),
		theme = "green",
		text = "OBA!",
		max = 46,
		onActivated = close,
	})
	button.setPulse(true)
	MenuFx.gleam(button.frame, 12, 2.4)
	return {
		isOpen = function()
			return open
		end,
		close = close,
	}
end

-- A oferta: o preço de verdade no botão, e a recusa sempre à vista.
function DeerPanels.showOffer(gui: ScreenGui): Offer
	local panel, destroy = newPanel(gui)
	local deer = getDeer()
	local income = Formulas.incomePerSecond(deer.regionId, deer.rarity, "Nenhum", deer.exclusiveQuality :: string)
	local choice: ("leave" | "waiting")? = nil
	local open, bought = true, false
	addTitle(panel, "NÃO DEIXE ELE IR EMBORA!", 62)
	addText(panel, "Tenha o Cervo Celestial", 100, 40, 32, MenuFx.text.mint)
	addText(panel, "PARA SEMPRE", 138, 62, 56, MenuFx.text.lime)
	addChip(panel, `{StoreConfig.moneyMultiplier}x dinheiro para sempre`, ICONS.money, 210, "night", MenuFx.text.lime)
	addChip(panel, `Ele rende ${Format.number(income)}/s`, ICONS.star, 268, "night", MenuFx.text.gold)
	addChip(panel, `x{Formulas.followerMultiplier(deer)} de Velocidade ao seguir você`, ICONS.velocidade, 326, "night", MenuFx.text.sky)
	local sticker = MenuKit.sticker(panel, "EXCLUSIVO!", { size = Vector2.new(190, 50), at = Vector2.new(22, 108), theme = "red", rotation = -10 })
	MenuFx.sway(sticker, 4, 1.6)

	local passId = 0
	for _, pass in StoreConfig.passes do
		if pass.key == DeerConfig.pass then
			passId = pass.id
		end
	end
	local buy = MenuKit.button(panel, {
		name = "Buy",
		size = Vector2.new(410, 80),
		at = Vector2.new(456, 386),
		theme = "gray",
		text = "...",
		max = 50,
		onActivated = function()
			choice = "waiting"
			Store.buy(DeerConfig.pass)
		end,
	})
	MenuKit.button(panel, {
		name = "Leave",
		size = Vector2.new(410, 50),
		at = Vector2.new(456, 476),
		theme = "slate",
		text = "Deixar ele ir",
		max = 26,
		onActivated = function()
			if not bought then
				choice = "leave"
			end
		end,
	})
	-- `bought`: o servidor ainda confere a compra com o Roblox; DeerScene espera o passe chegar.
	local connection = MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id, purchased)
		if player == Players.LocalPlayer and id == passId then
			bought = purchased
			choice = if purchased then "waiting" else nil
			if purchased then
				buy.set("Confirmando...", "gray", false)
			end
		end
	end)
	task.spawn(function()
		local price, loaded
		repeat
			price, loaded = Store.getPrice(DeerConfig.pass)
			if not loaded then
				task.wait(0.2)
			end
		until loaded or not open
		if not open then
			return
		elseif price then
			buy.set(tostring(price), "green", true, ICONS.robux)
			buy.setPulse(true)
			MenuFx.gleam(buy.frame, 12, 2.4)
		else
			buy.set("Em breve", "gray", false)
		end
	end)
	return {
		getChoice = function()
			return choice
		end,
		close = function()
			if open then
				open = false
				connection:Disconnect()
				destroy()
			end
		end,
	}
end

return DeerPanels
