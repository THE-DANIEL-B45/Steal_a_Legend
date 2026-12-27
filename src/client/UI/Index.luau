--!strict
-- Índice: criaturas por região, com foto das descobertas, silhueta das demais e o prêmio de cada uma.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local RegionConfig = require(Shared.Config.RegionConfig)
local RewardConfig = require(Shared.Config.RewardConfig)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local createPhoto = require(script.Parent:WaitForChild("createPhoto"))
local request = require(script.Parent.request)

local EXCLUSIVE = 0 -- seção das criaturas da loja, depois das regiões
local COLUMNS = 3
local PHOTO_HEIGHT = 96
local BUTTON_HEIGHT = 48
local CARD_HEIGHT = 200

type Card = { creature: CreatureConfig.Creature, photo: ViewportFrame, name: TextLabel, button: TextButton }

local Index = {}

-- O mesmo texto está no botão que o Main cria no HUD.
Index.title = "Índice"

local window: Kit.Window
local state: Types.PlayerState?
local cards: { Card } = {}
local sectionLabels: { [number]: TextLabel } = {}
local claiming = false

local function getSection(creature: CreatureConfig.Creature): number
	return if creature.exclusiveQuality then EXCLUSIVE else creature.regionId
end

local function claim(creatureId: string)
	if claiming then
		return
	end
	claiming = true
	request("ClaimDiscovery", creatureId)
	claiming = false
end

local function addCard(grid: Frame, creature: CreatureConfig.Creature)
	local card = Kit.panel(grid, UDim2.new())
	card.Name = creature.id
	card.BackgroundColor3 = Kit.colors.row
	Kit.pad(card, 6)
	Kit.stack(card, 4)
	local photo = createPhoto(card, creature.id, PHOTO_HEIGHT)
	local name = Kit.text(card, "", Kit.textSize.small)
	Kit.text(card, ItemText.rarity(creature.id, creature.rarity), Kit.textSize.small)
	local button = Kit.button(card, "", UDim2.new(1, 0, 0, BUTTON_HEIGHT), Kit.colors.disabled, function()
		claim(creature.id)
	end)
	button.Name = "Claim"
	button.TextSize = Kit.textSize.small
	table.insert(cards, { creature = creature, photo = photo, name = name, button = button })
end

local function draw(current: Types.PlayerState)
	local discoveredBySection: { [number]: number } = {}
	local totalBySection: { [number]: number } = {}
	local inTutorial = current.tutorialStep ~= "done"
	local reward = Format.number(Formulas.moneyReward(current.incomePerSecond, RewardConfig.discoverySeconds))

	for _, card in cards do
		local creature = card.creature
		local discovered = current.discovered[creature.id] == true
		local canClaim = Formulas.canClaimDiscovery(current, creature.id)
		local section = getSection(creature)
		totalBySection[section] = (totalBySection[section] or 0) + 1
		if discovered then
			discoveredBySection[section] = (discoveredBySection[section] or 0) + 1
		end

		card.photo.ImageColor3 = if discovered then Color3.new(1, 1, 1) else Color3.new()
		card.name.Text = if discovered then creature.name else "???"
		card.button.Active = canClaim and not inTutorial
		card.button.AutoButtonColor = card.button.Active
		card.button.BackgroundColor3 = if card.button.Active then Kit.colors.buy else Kit.colors.disabled
		card.button.Text = if not discovered
			then (if creature.exclusiveQuality then "Na Loja" else "Não descoberta")
			elseif not canClaim then "Resgatado"
			elseif inTutorial then "Termine o tutorial"
			else `Resgatar ${reward}`
	end
	for section, label in sectionLabels do
		local name = if section == EXCLUSIVE then "Exclusivas" else RegionConfig[section].name
		label.Text = `{name}: {discoveredBySection[section] or 0} de {totalBySection[section]}`
	end
end

local function countClaimable(current: Types.PlayerState): number
	local count = 0
	if current.tutorialStep == "done" then
		for _, creature in CreatureConfig do
			if Formulas.canClaimDiscovery(current, creature.id) then
				count += 1
			end
		end
	end
	return count
end

function Index.start()
	window = Kit.window(Index.title)
	local sections = {}
	for regionId in RegionConfig do
		table.insert(sections, regionId)
	end
	table.insert(sections, EXCLUSIVE)
	for _, section in sections do
		sectionLabels[section] = Kit.text(window.body, "", Kit.textSize.normal)
		local grid = Kit.grid(window.body, COLUMNS, CARD_HEIGHT)
		for _, creature in CreatureConfig do
			if getSection(creature) == section then
				addCard(grid, creature)
			end
		end
	end
end

function Index.open()
	window.open()
	if state then
		draw(state)
	end
end

function Index.update(newState: Types.PlayerState)
	state = newState
	Hud.setButtonCount(Index.title, countClaimable(newState))
	if window.isOpen() then
		draw(newState)
	end
end

return Index
