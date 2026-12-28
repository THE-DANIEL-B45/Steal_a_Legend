--!strict
-- Códigos do playtest (PlaytestConfig): o botão no canto de baixo, a janela e o aviso do modo de teste.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local PlaytestConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("PlaytestConfig"))

local Hud = require(script.Parent.Hud)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local request = require(script.Parent.request)

local NOTICE = "Você está no modo de teste,\nseu progresso não será salvo"
local EXAMPLES = "dinheiro 1M\nvelocidade 5000\ndiamantes 100\nrachar 2  (o ovo do seu slot 2)\nrachar 2 Nome  (na base de outro jogador em modo de teste)"

local Cheats = {}

local function createNotice()
	local label = HudKit.text(nil :: any, NOTICE, 13, HudKit.colors.warning)
	label.Name = "TestMode"
	label.TextXAlignment = Enum.TextXAlignment.Right
	Hud.addToTopRight(label)
	label.LayoutOrder = 1 -- à esquerda do troféu
	local player = Players.LocalPlayer
	local function refresh()
		label.Visible = player:GetAttribute("TestMode") == true
	end
	refresh()
	player:GetAttributeChangedSignal("TestMode"):Connect(refresh)
end

local function createWindow(): Kit.Window
	local window = Kit.window("Cheat", { maxSize = Vector2.new(520, 500), theme = "purple" })
	local warning = Kit.text(
		window.body,
		"Depois de usar um código, nada do que você fizer será salvo até sair do jogo.",
		Kit.textSize.normal
	)
	warning.TextColor3 = Kit.colors.ready

	local box = Instance.new("TextBox")
	box.Name = "Code"
	box.Size = UDim2.new(1, 0, 0, 56)
	box.BackgroundColor3 = Color3.fromRGB(27, 29, 42)
	box.BorderSizePixel = 0
	box.FontFace = warning.FontFace
	box.TextSize = Kit.textSize.large
	box.TextColor3 = Kit.colors.text
	box.PlaceholderText = "Digite o código"
	box.PlaceholderColor3 = Color3.fromRGB(150, 156, 180)
	box.Text = ""
	box.ClearTextOnFocus = false
	MenuKit.corner(box, 10)
	MenuKit.stroke(box, MenuKit.outline, 3)
	Kit.attach(box, window.body)

	local sending = false
	local function send()
		if sending or box.Text == "" then
			return
		end
		sending = true
		if request("UseCheat", box.Text) then
			box.Text = ""
		end
		sending = false
	end
	box.FocusLost:Connect(function(enterPressed: boolean)
		if enterPressed then
			send()
		end
	end)
	Kit.button(window.body, "Usar código", UDim2.new(1, 0, 0, 56), Kit.colors.buy, send)
	Kit.text(window.body, EXAMPLES, Kit.textSize.small)
	return window
end

function Cheats.start()
	if not PlaytestConfig.cheats then
		return
	end
	createNotice()
	local window = createWindow()
	local button = Kit.button(Kit.screen("Cheats", 1), "Cheat", UDim2.fromOffset(92, 34), Kit.colors.button, window.open)
	button.AnchorPoint = Vector2.new(1, 1)
	local function place()
		-- No celular, embaixo do Parry e ao lado do pulo; no resto, ao lado do Parry e acima do tempo até a noite.
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		button.Position = if touch then UDim2.new(1, -126, 1, -14) else UDim2.new(1, -14, 1, -72)
	end
	place()
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(place)
end

return Cheats
