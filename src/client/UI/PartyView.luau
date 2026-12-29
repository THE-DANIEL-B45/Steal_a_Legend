--!strict
-- Festa do Servidor (BoostService). Quando alguém compra, todos veem um banner com a foto e o nome de quem deu,
-- com confete; depois, a foto e o tempo que resta ficam acima dos recursos até a festa acabar.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local RewardConfig = require(Shared.Config.RewardConfig)
local Types = require(Shared.Types)

local EventScene = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("EventScene"))
local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local Hud = require(script.Parent.Hud)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Kit = require(script.Parent.Kit)
local MenuFx = require(script.Parent:WaitForChild("MenuFx"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local Translate = require(script.Parent:WaitForChild("Translate"))

local rgb = Color3.fromRGB
local SIZE = Vector2.new(860, 210)
local PHOTO = 168
local TOP = 0.17 -- parte da altura da tela
local SHOW_SECONDS = 7
local CONFETTI = 60
local IN = TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local OUT = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In)
local COLORS = { rgb(255, 80, 120), rgb(255, 205, 50), rgb(90, 225, 110), rgb(70, 180, 255), rgb(190, 100, 255) }
local BALLOONS = { "rbxassetid://97965574919706", "rbxassetid://106460466413117" }
local STAGE = { rgb(255, 70, 160), rgb(150, 50, 240), rgb(50, 110, 255) }

local PartyView = {}

local screen: ScreenGui
local row: Frame
local rowPhoto: ImageLabel
local timeLabel: TextLabel
local nameLabel: TextLabel
local party: Types.Party?
local queue: { { id: number, name: string, seconds: number } } = {}
local playing = false
local random = Random.new()

local function loadPhoto(label: ImageLabel, userId: number)
	label.Image = `rbxthumb://type=AvatarHeadShot&id={userId}&w=150&h=150`
end

local function addPhoto(parent: Instance, pixels: number, at: Vector2?): ImageLabel
	local ring = Instance.new("Frame")
	ring.Name = "Photo"
	ring.Size = UDim2.fromOffset(pixels, pixels)
	ring.Position = if at then UDim2.fromOffset(at.X, at.Y) else UDim2.new()
	ring.BackgroundColor3 = rgb(70, 40, 130)
	ring.BorderSizePixel = 0
	ring.ZIndex = 6
	MenuKit.corner(ring, pixels)
	MenuKit.stroke(ring, MenuKit.colors.gold, math.max(3, pixels / 24))
	local photo = Instance.new("ImageLabel")
	photo.BackgroundTransparency = 1
	photo.Size = UDim2.fromScale(1, 1)
	photo.ZIndex = 6
	MenuKit.corner(photo, pixels)
	photo.Parent = ring
	ring.Parent = parent
	return photo
end

-- Papéis coloridos que caem pela tela inteira.
local function dropConfetti()
	for index = 1, CONFETTI do
		local bit = Instance.new("Frame")
		bit.Name = "Confetti"
		bit.AnchorPoint = Vector2.new(0.5, 0.5)
		bit.BorderSizePixel = 0
		bit.BackgroundColor3 = COLORS[index % #COLORS + 1]
		bit.Size = UDim2.fromOffset(random:NextInteger(8, 15), random:NextInteger(12, 22))
		local x = random:NextNumber(0, 1)
		bit.Position = UDim2.fromScale(x, -0.1)
		bit.Rotation = random:NextNumber(0, 360)
		bit.Parent = screen
		local info = TweenInfo.new(
			random:NextNumber(2.4, 4.5),
			Enum.EasingStyle.Sine,
			Enum.EasingDirection.In,
			0,
			false,
			random:NextNumber(0, 1.5)
		)
		local tween = TweenService:Create(bit, info, {
			Position = UDim2.fromScale(x + random:NextNumber(-0.12, 0.12), 1.1),
			Rotation = bit.Rotation + random:NextNumber(-900, 900),
		})
		tween.Completed:Once(function()
			bit:Destroy()
		end)
		tween:Play()
	end
end

local function build(id: number, name: string, seconds: number)
	local holder = Instance.new("Frame")
	holder.Name = "PartyBanner"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.Position = UDim2.fromScale(0.5, TOP)
	holder.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	local fit = Instance.new("UIScale")
	fit.Scale = math.min(screen.AbsoluteSize.X * 0.94 / SIZE.X, screen.AbsoluteSize.Y * 0.4 / SIZE.Y, 1.1)
	fit.Parent = holder

	local card = MenuKit.plate(holder, { name = "Card", size = SIZE, theme = STAGE, corner = 18, outline = 6 })
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	local center = Vector2.new(118, SIZE.Y / 2)
	MenuFx.halo(card, center, 130, rgb(255, 235, 140))
	MenuFx.gleam(card, 18, 2.4)
	MenuFx.edge(card, 18, rgb(255, 215, 90), 2.5)
	loadPhoto(addPhoto(card, PHOTO, center - Vector2.one * PHOTO / 2), id)
	MenuKit.sparkles(card, center, 104)
	for index, image in BALLOONS do
		local at = if index == 1 then Vector2.new(-34, -46) else Vector2.new(SIZE.X - 82, -44)
		MenuFx.float(MenuKit.image(card, image, { size = Vector2.new(112, 112), at = at, rotation = index * 20 - 30, z = 8 }), 7, 2 + index * 0.4)
	end
	MenuFx.wave(card, "FESTA DO SERVIDOR!", {
		size = Vector2.new(570, 66),
		at = Vector2.new(222, 8),
		max = 54,
		colors = MenuFx.flow.offer,
	})
	-- O nome fica em um texto só dele: não se traduz.
	local nameText = MenuKit.text(card, name, { size = Vector2.new(570, 50), at = Vector2.new(222, 74), max = 44 })
	nameText.AutoLocalize = false
	MenuFx.flowText(nameText, MenuFx.flow.gold)
	MenuKit.text(card, `deu {RewardConfig.boostMultiplier}x dinheiro e Velocidade para todos por {seconds // 60} minutos!`, {
		size = Vector2.new(590, 58),
		at = Vector2.new(214, 128),
		max = 25,
	})
	holder.Parent = screen

	local pop = Instance.new("UIScale")
	pop.Scale = 0
	pop.Parent = card
	TweenService:Create(pop, IN, { Scale = 1 }):Play()
	task.delay(SHOW_SECONDS, function()
		TweenService:Create(pop, OUT, { Scale = 0 }):Play()
		task.wait(OUT.Time)
		holder:Destroy()
	end)
end

local function playNext()
	if playing or #queue == 0 then
		return
	end
	playing = true
	EventScene.whenDone(function()
		local entry = table.remove(queue, 1)
		if entry then
			build(entry.id, entry.name, entry.seconds)
			dropConfetti()
			GameSounds.play("party")
		end
		task.delay(SHOW_SECONDS + OUT.Time, function()
			playing = false
			playNext()
		end)
	end)
end

local function tellChat(name: string, seconds: number)
	local channels = TextChatService:FindFirstChild("TextChannels")
	local general = channels and channels:FindFirstChild("RBXGeneral")
	if general and general:IsA("TextChannel") then
		-- O nome pode ter sinais que o RichText entenderia como marcação.
		local safe = string.gsub(string.gsub(string.gsub(name, "&", "&amp;"), "<", "&lt;"), ">", "&gt;")
		local text = Translate.text(`{safe} deu {RewardConfig.boostMultiplier}x para todos por {seconds // 60} minutos!`)
		pcall(general.DisplaySystemMessage, general, `<font color="#FFD24A"><b>🎉 {text}</b></font>`)
	end
end

function PartyView.start()
	screen = Kit.screen("Party", 12) -- acima das janelas, como os eventos
	row = HudKit.group(nil :: any, "Party", Enum.FillDirection.Horizontal, 10)
	row.Visible = false
	rowPhoto = addPhoto(row, 58)
	local texts = HudKit.group(row, "Texts", Enum.FillDirection.Vertical, 0)
	timeLabel = HudKit.text(texts, "", 30, HudKit.colors.bonus)
	nameLabel = HudKit.text(texts, "", 22, HudKit.colors.white)
	nameLabel.AutoLocalize = false
	Hud.addToTimed(row)
end

function PartyView.show(id: number, name: string, seconds: number)
	table.insert(queue, { id = id, name = name, seconds = seconds })
	tellChat(name, seconds)
	playNext()
end

function PartyView.update(state: Types.PlayerState)
	local before = party
	party = state.party
	if party and (not before or before.giverId ~= party.giverId) then
		loadPhoto(rowPhoto, party.giverId)
		nameLabel.Text = party.giverName
	end
	PartyView.tick()
end

function PartyView.tick()
	local left = if party then party.endsAt - Workspace:GetServerTimeNow() else 0
	row.Visible = left > 0
	if left > 0 then
		timeLabel.Text = `Festa: {RewardConfig.boostMultiplier}x dinheiro {Format.duration(left)}`
	end
end

return PartyView
