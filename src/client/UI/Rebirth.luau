--!strict
-- Janela do rebirth: preço, o que o jogador ganha, o que perde e o que mantém.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local EconomyConfig = require(Shared.Config.EconomyConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local PlayerConfig = require(Shared.Config.PlayerConfig)
local RebirthConfig = require(Shared.Config.RebirthConfig)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local request = require(script.Parent.request)

local CONFIRM_SECONDS = 4

local Rebirth = {}

Rebirth.title = "Rebirth"

local window: Kit.Window
local headerLabel: TextLabel
local gainLabel: TextLabel
local loseLabel: TextLabel
local keepLabel: TextLabel
local sections: { TextLabel } = {}
local button: TextButton
local current: Types.PlayerState?
local confirmUntil = 0 -- os.clock(); enquanto valer, o próximo toque faz o rebirth
local sending = false

local function section(title: string, color: Color3, text: string): TextLabel
	local heading = Kit.text(window.body, title, Kit.textSize.normal)
	heading.TextColor3 = color
	local body = Kit.text(window.body, text, Kit.textSize.small)
	table.insert(sections, heading)
	table.insert(sections, body)
	return body
end

local function getNext(): RebirthConfig.Rebirth?
	return current and RebirthConfig.rebirths[current.rebirths + 1]
end

local function draw()
	local state = current
	if not state then
		return
	end
	local total = #RebirthConfig.rebirths
	local money, treadmill = Formulas.rebirthMultipliers(state.rebirths)
	local nextRebirth = getNext()
	local canPay = nextRebirth ~= nil and state.money >= nextRebirth.price
	local ready = canPay and state.tutorialStep == "done"
	Hud.setButtonReady(Rebirth.title, ready)

	if not nextRebirth then
		headerLabel.Text = `Você fez todos os {total} rebirths!\n{money}x dinheiro e {treadmill}x esteira, para sempre.`
		for _, label in sections do
			label.Visible = false
		end
		button.Visible = false
		return
	end
	headerLabel.Text = `Rebirth {state.rebirths + 1} de {total}`
	gainLabel.Text = `Dinheiro: {money}x → {nextRebirth.money}x\n`
		.. `Velocidade da esteira: {treadmill}x → {nextRebirth.treadmill}x\nPara sempre.`
	local slotsAfter = EconomyConfig.startSlots + state.extraSlots
	loseLabel.Text = `Todo o dinheiro: ${Format.number(state.money)} → $0\n`
		.. `Velocidade: {Format.number(state.velocidade)} → {PlayerConfig.startVelocidade}\n`
		.. `Slots do templo: {state.slotCount + state.extraSlots} → {slotsAfter}\n`
		.. `Esteira: nível {state.treadmillLevel} → nível 1`

	keepLabel.Text = "Todas as criaturas e ovos, o Índice, as recompensas e as compras com Robux.\n"
		.. `As {slotsAfter} melhores criaturas ficam nos slots, e o resto vai para a mochila.\n`
		.. "Ovos que estão chocando também vão para a mochila e recomeçam a contagem."

	local price = `${Format.number(nextRebirth.price)}`
	if not canPay then
		button.Text = `Faltam ${Format.number(nextRebirth.price - state.money)} de {price}`
		button.BackgroundColor3 = Kit.colors.disabled
	elseif os.clock() < confirmUntil then
		button.Text = "Tem certeza? Toque de novo"
		button.BackgroundColor3 = Kit.colors.danger
	else
		button.Text = `Fazer rebirth por {price}`
		button.BackgroundColor3 = Kit.colors.buy
	end
end

local function press()
	local nextRebirth = getNext()
	if sending or not current or not nextRebirth or current.money < nextRebirth.price then
		return
	end
	if os.clock() >= confirmUntil then
		confirmUntil = os.clock() + CONFIRM_SECONDS
		draw()
		task.delay(CONFIRM_SECONDS, draw)
		return
	end
	confirmUntil = 0
	sending = true
	if request("Rebirth") then
		window.close()
	end
	sending = false
	draw()
end

function Rebirth.start()
	window = Kit.window(Rebirth.title)
	headerLabel = Kit.text(window.body, "", Kit.textSize.large)
	gainLabel = section("Você ganha", Kit.colors.money, "")
	loseLabel = section("Você perde", Kit.colors.lose, "")
	keepLabel = section("Você mantém", Kit.colors.text, "")
	button = Kit.button(window.body, "", UDim2.new(1, 0, 0, 52), Kit.colors.buy, press)
end

function Rebirth.open()
	confirmUntil = 0
	draw()
	window.open()
end

function Rebirth.update(state: Types.PlayerState)
	current = state
	draw()
end

return Rebirth
