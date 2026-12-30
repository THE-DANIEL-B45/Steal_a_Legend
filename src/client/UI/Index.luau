--!strict
-- Índice: cartões das criaturas por região (silhueta para as não descobertas), os detalhes da
-- escolhida, os prêmios de cada uma e de cada região completa, e o total do jogo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local Label = require(Shared.Label)
local OfferSpotConfig = require(Shared.Config:WaitForChild("OfferSpotConfig"))
local RegionArtConfig = require(Shared.Config.RegionArtConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local RewardConfig = require(Shared.Config.RewardConfig)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))
local request = require(script.Parent.request)

local EXCLUSIVE = 0 -- seção das criaturas da loja, depois das regiões
local SIZE = Vector2.new(940, 620)
local ICONS = MenuKit.icons
local COLUMNS = 3
local CARD = Vector2.new(188, 172)
local GAP = 12
local GRID_WIDTH = CARD.X * COLUMNS + GAP * (COLUMNS - 1)
local HEADING_HEIGHT = 94 -- a proporção das imagens de RegionArtConfig
local DETAIL = Vector2.new(300, 446)
local NORMAL = "Normal"
local UNKNOWN = Color3.new() -- pinta a foto toda de preto

type Card = {
	creature: CreatureConfig.Creature,
	photo: ViewportFrame,
	name: TextLabel,
	badge: Frame,
	selection: UIStroke,
}
type Section = { setProgress: (number, string) -> (), prize: MenuKit.Button? }

local Index = {}

-- O mesmo texto está no botão que o Main cria no HUD.
Index.title = "Index"

local window: Kit.Window
local state: Types.PlayerState?
local cards: { Card } = {}
local sections: { [number]: Section } = {}
local claimAll: MenuKit.Button
local setTotal: (number, string) -> ()
local selected = CreatureConfig[1]
local claiming = false

local detail: Frame
local detailPhoto: ViewportFrame
local detailName: TextLabel
local detailRarity: TextLabel
local detailIncome: TextLabel
local detailDamage: TextLabel
local detailPlace: TextLabel
local detailReward: TextLabel
local detailButton: MenuKit.Button

local function getSection(creature: CreatureConfig.Creature): number
	return if creature.exclusiveQuality then EXCLUSIVE else creature.regionId
end

local function getScene(section: number): string
	return if section == EXCLUSIVE then RegionArtConfig.exclusive else RegionArtConfig.regions[section]
end

local function claim(name: string, ...: any)
	if not claiming then
		claiming = true
		request(name, ...)
		claiming = false
	end
end

local function countClaimable(current: Types.PlayerState): number
	local count = 0
	if current.tutorialStep == "done" then
		for _, creature in CreatureConfig do
			count += if Formulas.canClaimDiscovery(current, creature.id) then 1 else 0
		end
		for regionId in RegionConfig do
			count += if Formulas.canClaimRegion(current, regionId) then 1 else 0
		end
	end
	return count
end

local function drawDetail(current: Types.PlayerState)
	local creature = selected
	local discovered = current.discovered[creature.id] == true
	local rarity = ItemText.rarity(creature.id, creature.rarity)
	detailPhoto.ImageColor3 = if discovered then Color3.new(1, 1, 1) else UNKNOWN
	detailName.Text = if discovered then creature.name else "???"
	detailRarity.Text = Label.of(rarity)
	local income =
		Formulas.incomePerSecond(creature.regionId, creature.rarity, "Nenhum", creature.exclusiveQuality or NORMAL)
	detailIncome.Text = `${Format.number(income)}/s`
	detailDamage.Text = Format.number(Formulas.crateDamage(income))
	detailPlace.Text = if creature.id == OfferSpotConfig.spots.baihu.creatureId
		then "Free at spawn"
		elseif creature.exclusiveQuality then "Shop"
		else RegionConfig[creature.regionId].name
	local reward = Formulas.moneyReward(current.incomePerSecond, RewardConfig.discoverySeconds)
	detailReward.Text = `+${Format.number(reward)}`

	local canClaim = Formulas.canClaimDiscovery(current, creature.id)
	local inTutorial = current.tutorialStep ~= "done"
	if not discovered then
		detailButton.set("Undiscovered", "gray", false, ICONS.lock)
	elseif not canClaim then
		detailButton.set("Claimed", "gray", false, ICONS.check)
	elseif inTutorial then
		detailButton.set("After the tutorial", "gray", false)
	else
		detailButton.set("CLAIM!", "green", true)
	end
	detailButton.setPulse(canClaim and not inTutorial)
end

local function draw(current: Types.PlayerState)
	local found: { [number]: number } = {}
	local totals: { [number]: number } = {}
	local allFound = 0
	local inTutorial = current.tutorialStep ~= "done"
	for _, card in cards do
		local creature = card.creature
		local discovered = current.discovered[creature.id] == true
		local section = getSection(creature)
		totals[section] = (totals[section] or 0) + 1
		if discovered then
			found[section] = (found[section] or 0) + 1
			allFound += 1
		end
		card.photo.ImageColor3 = if discovered then Color3.new(1, 1, 1) else UNKNOWN
		card.name.Text = if discovered then creature.name else "???"
		card.badge.Visible = Formulas.canClaimDiscovery(current, creature.id) and not inTutorial
		card.selection.Enabled = creature == selected
	end
	for id, section in sections do
		local count = found[id] or 0
		section.setProgress(count / totals[id], `{count} / {totals[id]}`)
		local prize = section.prize
		if prize then
			local canClaim = Formulas.canClaimRegion(current, id) and not inTutorial
			local claimed = current.indexClaimed[Formulas.regionPrizeKey(id)] == true
			local text = `+{RewardConfig.regionDiamonds[id]}`
			prize.set(
				if claimed then "Done" else text,
				if canClaim then "green" elseif claimed then "gray" else "slate",
				canClaim,
				if claimed then ICONS.check else ICONS.diamond
			)
			prize.setPulse(canClaim)
		end
	end
	setTotal(allFound / #CreatureConfig, `{allFound} / {#CreatureConfig} creatures`)

	local claimable = countClaimable(current)
	claimAll.set(
		if claimable > 0 then `CLAIM ALL ({claimable})` else "CLAIM ALL",
		if claimable > 0 then "green" else "gray",
		claimable > 0
	)
	claimAll.setPulse(claimable > 0)
	drawDetail(current)
end

local function select(creature: CreatureConfig.Creature)
	selected = creature
	detailPhoto:ClearAllChildren()
	fillPhoto(detailPhoto, creature.id, nil, 1.25)
	MenuKit.setTheme(detail, MenuKit.rarityThemes[ItemText.rarity(creature.id, creature.rarity)])
	if state then
		draw(state)
	end
end

local function addPhoto(parent: Instance, size: Vector2, at: Vector2): ViewportFrame
	local photo = Instance.new("ViewportFrame")
	photo.BackgroundTransparency = 1
	photo.Size = UDim2.fromOffset(size.X, size.Y)
	photo.Position = UDim2.fromOffset(at.X, at.Y)
	photo.ZIndex = 4
	photo.Parent = parent
	return photo
end

local function addCard(parent: Instance, creature: CreatureConfig.Creature, at: Vector2)
	local plate = MenuKit.plate(parent, {
		name = creature.id,
		size = CARD,
		at = at,
		theme = MenuKit.rarityThemes[ItemText.rarity(creature.id, creature.rarity)],
		rays = true,
	})
	local photo = addPhoto(plate, Vector2.new(CARD.X - 16, CARD.Y - 46), Vector2.new(8, 6))
	MenuKit.whenVisible(plate, function()
		fillPhoto(photo, creature.id, nil, 1.2)
	end)
	local name = MenuKit.text(plate, "", {
		size = Vector2.new(CARD.X - 16, 36),
		at = Vector2.new(8, CARD.Y - 42),
		max = 28,
	})
	local border = Instance.new("Frame")
	border.Name = "Selection"
	border.BackgroundTransparency = 1
	border.Position = UDim2.fromOffset(3, 3)
	border.Size = UDim2.new(1, -6, 1, -6)
	border.ZIndex = 7
	MenuKit.corner(border, 9)
	local selection = MenuKit.stroke(border, MenuKit.colors.gold, 5)
	border.Parent = plate
	local touch = Instance.new("TextButton")
	touch.Name = "Select"
	touch.BackgroundTransparency = 1
	touch.Text = ""
	touch.Size = UDim2.fromScale(1, 1)
	touch.ZIndex = 10
	touch.Activated:Connect(function()
		select(creature)
	end)
	touch.Parent = plate
	table.insert(cards, {
		creature = creature,
		photo = photo,
		name = name,
		badge = MenuKit.badge(plate, Vector2.new(CARD.X - 40, 5)),
		selection = selection,
	})
end

-- Faixa da região: nome, quantas faltam e o prêmio por completar.
local function addHeading(parent: Instance, id: number, y: number)
	local exclusive = id == EXCLUSIVE
	local plate = MenuKit.plate(parent, {
		name = `Section{id}`,
		size = Vector2.new(GRID_WIDTH, HEADING_HEIGHT),
		at = Vector2.new(4, y),
		theme = if exclusive then "exclusive" else "blue",
	})
	MenuKit.scene(plate, getScene(id), 0.18)
	MenuKit.text(plate, if exclusive then "Exclusives" else RegionConfig[id].name, {
		size = Vector2.new(276, 60),
		at = Vector2.new(16, 16),
		max = 34,
		outline = 4,
		align = Enum.TextXAlignment.Left,
	})
	local setProgress = MenuKit.progress(plate, {
		size = Vector2.new(138, 40),
		at = Vector2.new(if exclusive then GRID_WIDTH - 152 else 298, 27),
		theme = "gold",
	})
	local prize: MenuKit.Button? = nil
	if not exclusive then
		prize = MenuKit.button(plate, {
			name = "ClaimRegion",
			size = Vector2.new(136, 48),
			at = Vector2.new(GRID_WIDTH - 146, 23),
			theme = "slate",
			text = "",
			max = 28,
			onActivated = function()
				claim("ClaimRegion", id)
			end,
		})
	end
	sections[id] = { setProgress = setProgress, prize = prize }
end

local function addGrid(body: Instance)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Grid"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Position = UDim2.fromOffset(12, 6)
	scroll.Size = UDim2.fromOffset(GRID_WIDTH + 24, DETAIL.Y + 10)
	scroll.ScrollBarThickness = 10
	scroll.ScrollBarImageColor3 = Color3.fromRGB(130, 138, 170)
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.ZIndex = 2

	local ids = {}
	for regionId in RegionConfig do
		table.insert(ids, regionId)
	end
	table.insert(ids, EXCLUSIVE)
	local y = 5
	for _, id in ids do
		addHeading(scroll, id, y)
		y += HEADING_HEIGHT + GAP
		local count = 0
		for _, creature in CreatureConfig do
			if getSection(creature) == id then
				local column, line = count % COLUMNS, count // COLUMNS
				addCard(scroll, creature, Vector2.new(4 + column * (CARD.X + GAP), y + line * (CARD.Y + GAP)))
				count += 1
			end
		end
		y += math.ceil(count / COLUMNS) * (CARD.Y + GAP) + GAP
	end
	scroll.CanvasSize = UDim2.fromOffset(0, y)
	scroll.Parent = body
end

local function addDetail(body: Instance)
	detail = MenuKit.plate(body, {
		name = "Detail",
		size = DETAIL,
		at = Vector2.new(SIZE.X - DETAIL.X - 16, 10),
		theme = "gray",
		rays = true,
	})
	detailPhoto = addPhoto(detail, Vector2.new(DETAIL.X - 40, 150), Vector2.new(20, 6))
	detailName = MenuKit.text(detail, "", {
		size = Vector2.new(DETAIL.X - 24, 46),
		at = Vector2.new(12, 154),
		max = 38,
	})
	local half = Vector2.new((DETAIL.X - 36) / 2, 40)
	local wide = Vector2.new(DETAIL.X - 24, 36)
	detailRarity = MenuKit.chip(detail, "", { size = wide, at = Vector2.new(12, 202), theme = "night", max = 24 })
	detailIncome = MenuKit.chip(detail, "", {
		size = half,
		at = Vector2.new(12, 244),
		theme = "night",
		icon = ICONS.money,
		max = 24,
	})
	detailDamage = MenuKit.chip(detail, "", {
		size = half,
		at = Vector2.new(24 + half.X, 244),
		theme = "night",
		icon = ICONS.damage,
		max = 24,
	})
	detailPlace = MenuKit.chip(detail, "", {
		size = wide,
		at = Vector2.new(12, 290),
		theme = "night",
		icon = ICONS.egg,
		max = 22,
	})
	detailReward = MenuKit.chip(detail, "", {
		size = Vector2.new(DETAIL.X - 24, 40),
		at = Vector2.new(12, 332),
		theme = "green",
		icon = ICONS.gift,
		max = 28,
	})
	detailButton = MenuKit.button(detail, {
		name = "Claim",
		size = Vector2.new(DETAIL.X - 24, 56),
		at = Vector2.new(12, DETAIL.Y - 66),
		theme = "gray",
		text = "",
		max = 32,
		onActivated = function()
			claim("ClaimDiscovery", selected.id)
		end,
	})
end

function Index.start()
	window = Kit.window(Index.title, { maxSize = SIZE, icon = Icons.index, theme = "blue", drawn = true })
	claimAll = MenuKit.button(window.header, {
		name = "ClaimAll",
		size = Vector2.new(330, 58),
		at = Vector2.new(SIZE.X - 424, 12),
		theme = "gray",
		text = "",
		max = 30,
		onActivated = function()
			claim("ClaimAllDiscoveries")
		end,
	})
	addGrid(window.body)
	addDetail(window.body)
	setTotal = MenuKit.progress(window.body, {
		name = "Total",
		size = Vector2.new(SIZE.X - 32, 50),
		at = Vector2.new(16, DETAIL.Y + 22),
		theme = "purple",
		icon = Icons.index,
	})
end

function Index.open()
	window.open()
	select(selected)
end

function Index.update(newState: Types.PlayerState)
	state = newState
	Hud.setButtonCount(Index.title, countClaimable(newState))
	if window.isOpen() then
		draw(newState)
	end
end

return Index
