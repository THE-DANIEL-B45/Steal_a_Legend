--!strict
-- Compra de slots do templo e níveis da esteira.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local SpeedConfig = require(Shared.Config.SpeedConfig)
local Types = require(Shared.Types)

local Kit = require(script.Parent.Kit)
local request = require(script.Parent.request)

local Upgrades = {}

local window: Kit.Window
local state: Types.PlayerState?
local drawn = ""

local function addRow(title: string, details: string, price: number?, money: number, remote: string)
	Kit.row(
		window.body,
		title,
		details,
		if price
			then {
				text = `${Format.number(price)}`,
				color = if money >= price then Kit.colors.button else Kit.colors.disabled,
				onActivated = function()
					request(remote)
				end,
			}
			else nil
	)
end

local function draw(force: boolean)
	local current = state
	if not current or not window.isOpen() then
		return
	end
	local level = current.treadmillLevel
	local slots = Formulas.nextSlotUpgrade(current.slotCount)
	local treadmill = SpeedConfig.treadmillLevels[level + 1]
	local canSlots = slots ~= nil and current.money >= slots.price
	local canTreadmill = treadmill ~= nil and current.money >= treadmill.price
	local description = `{current.slotCount}|{level}|{canSlots}|{canTreadmill}`
	if description == drawn and not force then
		return
	end
	drawn = description

	Kit.clear(window.body)
	addRow(
		"Slots do templo",
		if slots then `{current.slotCount} → {slots.slots} slots` else `{current.slotCount} slots (máximo)`,
		slots and slots.price,
		current.money,
		"BuySlots"
	)
	local gain = SpeedConfig.treadmillLevels[level].gainPerSecond
	addRow(
		`Esteira nível {level}`,
		if treadmill
			then `+{gain} → +{treadmill.gainPerSecond} de Velocidade por segundo`
			else `+{gain} de Velocidade por segundo (máximo)`,
		treadmill and treadmill.price,
		current.money,
		"BuyTreadmill"
	)
end

function Upgrades.start()
	window = Kit.window("Upgrades")
end

function Upgrades.open()
	window.open()
	draw(true)
end

function Upgrades.update(newState: Types.PlayerState)
	state = newState
	draw(false)
end

return Upgrades
