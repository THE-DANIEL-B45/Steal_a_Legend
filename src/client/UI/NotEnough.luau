--!strict
-- Faltou dinheiro ou diamante para uma compra: mostra quanto falta e um botão que abre a loja nos pacotes certos.
-- Só abre depois que o próprio jogador tenta comprar.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Format = require(ReplicatedStorage.Shared:WaitForChild("Format"))

local Kit = require(script.Parent.Kit)
local MenuFx = require(script.Parent:WaitForChild("MenuFx"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))

local SIZE = Vector2.new(520, 372)
local MAX_WIDTH = 0.9 -- parte da tela
local POP = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

export type Kind = "money" | "diamonds"
type Look = { title: string, icon: string, theme: string, colors: { Color3 }, glow: Color3, hint: string }
local LOOKS: { [string]: Look } = {
	money = {
		title = "FALTA DINHEIRO!",
		icon = MenuKit.icons.money,
		theme = "green",
		colors = MenuFx.text.lime,
		glow = Color3.fromRGB(235, 255, 150),
		hint = "Suas criaturas continuam ganhando dinheiro!",
	},
	diamonds = {
		title = "FALTAM DIAMANTES!",
		icon = MenuKit.icons.diamond,
		theme = "blue",
		colors = MenuFx.text.sky,
		glow = Color3.fromRGB(190, 245, 255),
		hint = "Suas criaturas também encontram diamantes!",
	},
}

local NotEnough = {}

local screen: ScreenGui?
local openStore: (section: string) -> () = function() end

local function close()
	if screen then
		screen:Destroy()
		screen = nil
	end
end

-- `open` abre a loja em uma seção; chamado uma vez, pelo Main.
function NotEnough.start(open: (section: string) -> ())
	openStore = open
end

function NotEnough.show(kind: Kind, amount: number)
	close()
	local look = LOOKS[kind]
	local gui = Kit.screen("NotEnough", 13) -- acima das janelas
	screen = gui
	local shade = Instance.new("TextButton")
	shade.Name = "Shade"
	shade.AutoButtonColor = false
	shade.Text = ""
	shade.BackgroundColor3 = Color3.new()
	shade.BackgroundTransparency = 0.45
	shade.Position = UDim2.fromScale(0, -0.2) -- cobre também a barra do Roblox
	shade.Size = UDim2.fromScale(1, 1.4)
	shade.Activated:Connect(close)
	shade.Parent = gui

	local holder = Instance.new("Frame")
	holder.Name = "Holder"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	holder.ZIndex = 2
	local fit = Instance.new("UIScale")
	fit.Scale = math.min(gui.AbsoluteSize.X * MAX_WIDTH / SIZE.X, gui.AbsoluteSize.Y * MAX_WIDTH / SIZE.Y, 1)
	fit.Parent = holder
	holder.Parent = gui

	local card = MenuKit.plate(holder, { name = "Card", size = SIZE, theme = look.theme, corner = 16, outline = 6 })
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Active = true
	local pop = Instance.new("UIScale")
	pop.Scale = 0.6
	pop.Parent = card
	TweenService:Create(pop, POP, { Scale = 1 }):Play()

	MenuFx.halo(card, Vector2.new(120, 150), 110, look.glow)
	MenuFx.gleam(card, 16, 3)
	MenuFx.edge(card, 16, look.glow, 3)
	MenuKit.sparkles(card, Vector2.new(120, 150), 92)
	MenuFx.sway(MenuKit.image(card, look.icon, { size = Vector2.new(170, 170), at = Vector2.new(35, 65), rotation = -6 }), 8, 1.8)
	MenuFx.wave(card, look.title, {
		size = Vector2.new(400, 56),
		at = Vector2.new(60, 10),
		max = 46,
		colors = MenuFx.flow.offer,
	})
	MenuKit.text(card, "Faltam", { size = Vector2.new(270, 40), at = Vector2.new(226, 82), max = 32 })
	MenuKit.text(card, if kind == "money" then `${Format.number(math.ceil(amount))}` else Format.number(math.ceil(amount)), {
		size = Vector2.new(270, 84),
		at = Vector2.new(226, 120),
		max = 76,
		colors = look.colors,
	})
	MenuKit.text(card, look.hint, { size = Vector2.new(270, 48), at = Vector2.new(226, 208), max = 22, color = MenuKit.colors.white })
	local button = MenuKit.button(card, {
		name = "OpenStore",
		size = Vector2.new(SIZE.X - 60, 78),
		at = Vector2.new(30, SIZE.Y - 98),
		theme = "orange",
		text = "VER NA LOJA",
		icon = look.icon,
		max = 38,
		onActivated = function()
			close()
			openStore(kind)
		end,
	})
	MenuFx.gleam(button.frame, 12, 2.2)
	button.setPulse(true)
	local x = MenuKit.button(card, {
		name = "Close",
		size = Vector2.new(58, 58),
		at = Vector2.new(SIZE.X - 40, -18),
		theme = "red",
		text = "X",
		max = 38,
		z = 9,
		onActivated = close,
	})
	x.frame.ZIndex = 9
end

return NotEnough
