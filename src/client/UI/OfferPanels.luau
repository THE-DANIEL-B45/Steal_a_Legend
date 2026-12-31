--!strict
-- As telas dos dois círculos do spawn (OfferSpotConfig): as três tarefas do Baihu e o Pacote Inicial com o Thunderbird.
-- O desenho é o das telas do Cervo Celestial (DeerPanels). Quem as abre é World/ShopRings.
local AvatarEditorService = game:GetService("AvatarEditorService")
local GroupService = game:GetService("GroupService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local Label = require(Shared.Label)
local OfferSpotConfig = require(Shared.Config:WaitForChild("OfferSpotConfig"))
local Remotes = require(Shared.Remotes)
local RewardConfig = require(Shared.Config.RewardConfig)
local StoreConfig = require(Shared.Config.StoreConfig)
local Types = require(Shared.Types)

local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local Kit = require(script.Parent.Kit)
local MenuFx = require(script.Parent:WaitForChild("MenuFx"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local Store = require(script.Parent:WaitForChild("Store"))
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))
local request = require(script.Parent:WaitForChild("request"))

local rgb = Color3.fromRGB
local ICONS = MenuKit.icons
local TEXT = MenuFx.text
local SIZE = Vector2.new(900, 540)
local PHOTO_CENTER = Vector2.new(225, 276)
local RIGHT, RIGHT_WIDTH = 456, 420
local GALAXY = { rgb(95, 35, 190), rgb(60, 20, 130), rgb(25, 35, 120) }
local THUNDER = { rgb(35, 120, 235), rgb(25, 60, 170), rgb(20, 25, 85) }
local VIOLET = { rgb(250, 225, 255), rgb(205, 130, 255) }
local PEOPLE = "rbxassetid://104726247016522" -- biblioteca CheckUIIcons
local CHECK_SECONDS = 0.25
local PROMPT_SECONDS = 60 -- sem resposta da tela do Roblox, o botão volta

type Panel = { window: Kit.Window, plate: Frame }
type Row = { button: MenuKit.Button, message: TextLabel, busy: boolean, done: boolean, text: string }

local OfferPanels = {}

local rows: { [string]: Row } = {}
local claimButton: MenuKit.Button
local starterButton: MenuKit.Button
local starterMoney: TextLabel
local baihu: Panel
local starter: Panel
local current: Types.PlayerState?
local likeUntil: number? -- os.clock() em que o like volta a poder ser conferido

local function getCreature(id: string): CreatureConfig.Creature
	for _, creature in CreatureConfig do
		if creature.id == id then
			return creature
		end
	end
	error(`criatura desconhecida: {id}`)
end

local function newPanel(name: string, creatureId: string, theme: { Color3 }, halo: Color3): Panel
	local window = Kit.window(name, { maxSize = SIZE, drawn = true, bare = true })
	local plate = MenuKit.plate(window.body, { size = SIZE, theme = theme, corner = 16, outline = 6 })
	MenuKit.rays(plate, 0.86, halo, PHOTO_CENTER)
	MenuFx.halo(plate, PHOTO_CENTER, 215, halo)
	MenuFx.gleam(plate, 16, 4)
	MenuKit.sparkles(plate, PHOTO_CENTER, 175)
	local photo = Instance.new("ViewportFrame")
	photo.Size = UDim2.fromOffset(420, 350)
	photo.Position = UDim2.fromOffset(15, 100)
	photo.ZIndex = 5
	photo.Parent = plate
	MenuKit.whenVisible(plate, function()
		fillPhoto(photo, creatureId, nil, 1.3, true)
	end)
	MenuFx.float(photo, 7, 3.2)
	return { window = window, plate = plate }
end

local function addTitle(plate: Frame, text: string, max: number, colors: { Color3 })
	MenuFx.wave(plate, text, { size = Vector2.new(SIZE.X - 170, 84), at = Vector2.new(85, 8), max = max, colors = colors })
end

-- Renda, Velocidade e qualidade da criatura, embaixo da foto.
local function addStats(plate: Frame, creature: CreatureConfig.Creature)
	local income = Formulas.incomePerSecond(creature.regionId, creature.rarity, "Nenhum", creature.exclusiveQuality :: string)
	for index, chip in
		{
			{ `${Format.number(income)}/s`, ICONS.money, TEXT.lime },
			{ `x{Formulas.followerMultiplier(creature)}`, ICONS.velocidade, TEXT.sky },
			{ Label.of(creature.exclusiveQuality :: string), ICONS.star, TEXT.gold },
		} :: { any }
	do
		MenuKit.chip(plate, chip[1], {
			size = Vector2.new(134, 46),
			at = Vector2.new(16 + (index - 1) * 140, 478),
			theme = "night",
			icon = chip[2],
			max = 24,
			colors = chip[3],
			z = 7,
		})
	end
end

-- Baihu -----------------------------------------------------------------------------------------------------------

local function refreshRow(name: string)
	local row = rows[name]
	if row.done then
		row.button.set("", "green", false, ICONS.check)
		row.message.Visible = false
		return
	end
	local left = if name == "like" and likeUntil then math.ceil(likeUntil - os.clock()) else 0
	if left > 0 then
		row.button.set(`{left} s`, "gray", false, ICONS.clock)
	elseif row.busy then
		row.button.set("...", "gray", false)
	else
		row.button.set(if name == "like" and likeUntil then "Check" else row.text, "green", true)
	end
end

local function refreshBaihu()
	local state = current
	if not state then
		return
	end
	local count = 0
	for name, row in rows do
		row.done = state.baihu.tasks[name] == true
		count += if row.done then 1 else 0
		refreshRow(name)
	end
	local ready = count == #OfferSpotConfig.tasks
	claimButton.set(
		if ready then "GET BAIHU!" else `{count} of {#OfferSpotConfig.tasks}`,
		if ready then "gold" else "gray",
		ready,
		if ready then ICONS.gift else ICONS.lock
	)
	claimButton.setPulse(ready)
end

local function showError(row: Row, message: string)
	row.message.Text = message
	row.message.Visible = true
	GameSounds.play("tooWeak")
end

local function finishTask(name: string, failText: string)
	local row = rows[name]
	local ok, result = pcall(function(): Types.Result
		return Remotes.func("FinishBaihuTask"):InvokeServer(name)
	end)
	if ok and result.ok then
		row.done = true
		row.message.Visible = false
		GameSounds.play("claim")
	else
		showError(row, if ok and result.message then result.message else failText)
	end
end

-- A resposta da tela do Roblox. Quem já tinha favoritado não a recebe com sucesso: aí vale a consulta, e, se nem ela
-- responder, só o que a tela disse.
local function promptFavorite(): boolean
	local answer: Enum.AvatarPromptResult?
	local connection = AvatarEditorService.PromptSetFavoriteCompleted:Connect(function(result)
		answer = result
	end)
	local opened = pcall(function()
		-- A função é dos itens de avatar, mas aceita o id do lugar de um jogo.
		AvatarEditorService:PromptSetFavorite(game.PlaceId, Enum.AvatarItemType.Asset, true)
	end)
	local limit = os.clock() + PROMPT_SECONDS
	while opened and not answer and os.clock() < limit do
		task.wait(0.1)
	end
	connection:Disconnect()
	if answer == Enum.AvatarPromptResult.Success then
		return true
	elseif answer == Enum.AvatarPromptResult.PermissionDenied then
		return false
	end
	local ok, favorited = pcall(function()
		return AvatarEditorService:GetFavoriteAsync(game.PlaceId, Enum.AvatarItemType.Asset)
	end)
	return ok and favorited == true
end

local function promptCommunity(): boolean
	local ok, status = pcall(function()
		return (GroupService :: any):PromptJoinAsync(OfferSpotConfig.communityId)
	end)
	return ok and (status == Enum.GroupMembershipStatus.Joined or status == Enum.GroupMembershipStatus.AlreadyMember)
end

local TASKS: { [string]: () -> () } = {
	like = function()
		if not likeUntil then
			likeUntil = os.clock() + OfferSpotConfig.likeWaitSeconds
		end
		finishTask("like", "You need to like the game!")
	end,
	favorite = function()
		if promptFavorite() then
			finishTask("favorite", "You haven't favorited this game!")
		else
			showError(rows.favorite, "You haven't favorited this game!")
		end
	end,
	community = function()
		if promptCommunity() then
			finishTask("community", "You haven't joined the community!")
		else
			showError(rows.community, "You haven't joined the community!")
		end
	end,
}

local function run(name: string)
	local row = rows[name]
	if row.busy or row.done then
		return
	end
	row.busy = true
	row.message.Visible = false
	refreshRow(name)
	TASKS[name]()
	row.busy = false
	refreshBaihu()
end

local function addRow(plate: Frame, index: number, name: string, title: string, buttonText: string, icon: string?)
	local card = MenuKit.plate(plate, {
		name = name,
		size = Vector2.new(RIGHT_WIDTH, 98),
		at = Vector2.new(RIGHT, 104 + (index - 1) * 108),
		theme = "night",
	})
	if icon then
		MenuFx.sway(MenuKit.image(card, icon, { size = Vector2.new(68, 68), at = Vector2.new(12, 13) }), 6, 2 + index * 0.2)
	else
		-- A biblioteca de ícones não tem um joinha; o emoji não pode ter degradê nem contorno.
		local thumb = Instance.new("TextLabel")
		thumb.BackgroundTransparency = 1
		thumb.AnchorPoint = Vector2.new(0.5, 0.5)
		thumb.Position = UDim2.fromOffset(46, 47)
		thumb.Size = UDim2.fromOffset(68, 68)
		thumb.Text = "👍"
		thumb.TextSize = 56
		thumb.TextColor3 = Color3.new(1, 1, 1)
		thumb.ZIndex = 5
		thumb.Parent = card
		MenuFx.sway(thumb, 7, 1.9)
	end
	MenuKit.text(card, title, {
		size = Vector2.new(184, 52),
		at = Vector2.new(90, 12),
		max = 25,
		colors = VIOLET,
		align = Enum.TextXAlignment.Left,
	})
	local message = MenuKit.text(card, "", {
		size = Vector2.new(186, 28),
		at = Vector2.new(90, 64),
		max = 17,
		color = MenuKit.colors.warning,
		align = Enum.TextXAlignment.Left,
		outline = 2.5,
	})
	message.Visible = false
	local button = MenuKit.button(card, {
		size = Vector2.new(126, 58),
		at = Vector2.new(282, 20),
		theme = "green",
		text = buttonText,
		max = 27,
		onActivated = function()
			run(name)
		end,
	})
	rows[name] = { button = button, message = message, busy = false, done = false, text = buttonText }
end

local function buildBaihu()
	local creature = getCreature(OfferSpotConfig.spots.baihu.creatureId)
	baihu = newPanel("Baihu", creature.id, GALAXY, rgb(205, 130, 255))
	local plate = baihu.plate
	-- Estrelas espalhadas no fundo de galáxia.
	for _, at in { Vector2.new(60, 130), Vector2.new(400, 120), Vector2.new(440, 420), Vector2.new(860, 505) } do
		MenuKit.sparkles(plate, at, 46)
	end
	addTitle(plate, "FREE REWARD!", 66, OfferSpotConfig.spots.baihu.flow)
	MenuKit.text(plate, creature.name, {
		size = Vector2.new(420, 50),
		at = Vector2.new(15, 426),
		max = 38,
		colors = VIOLET,
		z = 7,
	})
	addStats(plate, creature)
	addRow(plate, 1, "like", "Like the game", "Like", nil)
	addRow(plate, 2, "favorite", "Favorite the game", "Favorite", ICONS.star)
	addRow(plate, 3, "community", "Join the community", "Join", PEOPLE)
	claimButton = MenuKit.button(plate, {
		name = "Claim",
		size = Vector2.new(RIGHT_WIDTH, 84),
		at = Vector2.new(RIGHT, 436),
		theme = "gray",
		text = "...",
		max = 42,
		onActivated = function()
			if request("ClaimBaihu") then
				baihu.window.close()
			end
		end,
	})
	MenuFx.gleam(claimButton.frame, 12, 2.6)
	MenuFx.sway(
		MenuKit.sticker(plate, "EXCLUSIVE!", { size = Vector2.new(170, 46), at = Vector2.new(20, 106), theme = "pink", rotation = -10 }),
		4,
		1.6
	)
end

-- Thunderbird -----------------------------------------------------------------------------------------------------

-- Raios que piscam no fundo, um de cada vez e fracos, para não incomodar os olhos.
local BOLT = { { 0, 0 }, { -34, 92 }, { 12, 150 }, { -26, 250 }, { 20, 318 }, { -10, 430 } }
local BOLT_SECONDS = 0.5
local BOLT_WAIT = { 0.5, 1.4 }
local function addThunder(plate: Frame)
	local bolts: { { Frame } } = {}
	for index, left in { 70, 330, 610, 820 } do
		local parts = {}
		local side = if index % 2 == 0 then -1 else 1
		for joint = 1, #BOLT - 1 do
			local from = Vector2.new(left + BOLT[joint][1] * side, 24 + BOLT[joint][2])
			local to = Vector2.new(left + BOLT[joint + 1][1] * side, 24 + BOLT[joint + 1][2])
			local offset = to - from
			local line = Instance.new("Frame")
			line.Name = "Bolt"
			line.AnchorPoint = Vector2.new(0.5, 0.5)
			line.BackgroundColor3 = rgb(190, 235, 255)
			line.BackgroundTransparency = 1
			line.BorderSizePixel = 0
			line.Position = UDim2.fromOffset((from.X + to.X) / 2, (from.Y + to.Y) / 2)
			line.Size = UDim2.fromOffset(offset.Magnitude + 5, 12 - joint * 1.6)
			line.Rotation = math.deg(math.atan2(offset.Y, offset.X))
			line.ZIndex = 2
			line.Parent = plate
			parts[joint] = line
		end
		bolts[index] = parts
	end
	task.spawn(function()
		local index = 1
		while true do
			task.wait(BOLT_WAIT[1] + math.random() * (BOLT_WAIT[2] - BOLT_WAIT[1]))
			if not starter.window.isOpen() then
				continue
			end
			index = (index + math.random(1, #bolts - 1) - 1) % #bolts + 1
			local start = os.clock()
			local progress = 0
			while progress < 1 do
				progress = math.min(1, (os.clock() - start) / BOLT_SECONDS)
				for _, line in bolts[index] do
					line.BackgroundTransparency = 0.25 + 0.75 * progress
				end
				task.wait()
			end
		end
	end)
end

local function buildStarter()
	local product: StoreConfig.Product
	for _, entry in StoreConfig.products do
		if entry.key == OfferSpotConfig.starterProduct then
			product = entry
		end
	end
	local creature = getCreature(OfferSpotConfig.spots.starter.creatureId)
	starter = newPanel("Starter Pack", creature.id, THUNDER, rgb(130, 220, 255))
	local plate = starter.plate
	addThunder(plate)
	addTitle(plate, "GREAT DEAL!", 70, OfferSpotConfig.spots.starter.flow)
	MenuKit.text(plate, "STARTER PACK", { size = Vector2.new(RIGHT_WIDTH, 62), at = Vector2.new(RIGHT, 98), max = 52, colors = TEXT.gold })
	MenuKit.text(plate, creature.name, { size = Vector2.new(420, 50), at = Vector2.new(15, 426), max = 42, colors = TEXT.sky, z = 7 })
	addStats(plate, creature)
	local minutes = (product.prize.boostSeconds or 0) // 60
	local gains = {
		{ creature.name, ICONS.paw, TEXT.sky },
		{ "", ICONS.money, TEXT.lime },
		{ `{RewardConfig.boostMultiplier}x money + Speed: {minutes} min`, ICONS.boost, TEXT.gold },
	} :: { any }
	for index, gain in gains do
		local label = MenuKit.chip(plate, gain[1], {
			size = Vector2.new(RIGHT_WIDTH, 62),
			at = Vector2.new(RIGHT, 172 + (index - 1) * 74),
			theme = "night",
			icon = gain[2],
			max = if index == 3 then 22 else 30,
			colors = gain[3],
		})
		if index == 2 then
			starterMoney = label
		end
	end
	starterButton = MenuKit.button(plate, {
		name = "Buy",
		size = Vector2.new(RIGHT_WIDTH, 100),
		at = Vector2.new(RIGHT, 414),
		theme = "gray",
		text = "...",
		max = 58,
		onActivated = function()
			Store.buy(product.key)
		end,
	})
	MenuFx.gleam(starterButton.frame, 12, 2.4)
	MenuFx.sway(
		MenuKit.sticker(plate, "ONE TIME ONLY!", { size = Vector2.new(160, 46), at = Vector2.new(20, 106), theme = "red", rotation = -10 }),
		4,
		1.6
	)
	task.spawn(function()
		local price, loaded
		repeat
			task.wait(CHECK_SECONDS)
			price, loaded = Store.getPrice(product.key)
		until loaded
		if price then
			starterButton.set(tostring(price), "green", true, ICONS.robux)
			starterButton.setPulse(true)
		else
			starterButton.set("Coming soon", "gray", false)
		end
	end)
end

-- Precisa vir depois de Store.start.
function OfferPanels.start()
	buildBaihu()
	buildStarter()
	OfferPanels.baihu = baihu.window
	OfferPanels.starter = starter.window
end

function OfferPanels.update(state: Types.PlayerState)
	current = state
	refreshBaihu()
	for _, product in StoreConfig.products do
		if product.key == OfferSpotConfig.starterProduct then
			local money = Formulas.moneyReward(state.incomePerSecond, product.prize.moneySeconds or 0)
			starterMoney.Text = `+${Format.number(money)}`
		end
	end
end

-- A espera do like.
function OfferPanels.tick()
	if likeUntil and baihu.window.isOpen() then
		refreshRow("like")
	end
end

OfferPanels.baihu = nil :: any
OfferPanels.starter = nil :: any

return OfferPanels
