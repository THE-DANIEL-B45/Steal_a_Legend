--!strict
-- Placas de upgrade na base do jogador: slots do templo e nível da esteira.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local SpeedConfig = require(Shared.Config.SpeedConfig)
local Types = require(Shared.Types)
local WorldConfig = require(Shared.Config.WorldConfig)

local Kit = require(script.Parent.Kit)
local Translate = require(script.Parent:WaitForChild("Translate"))
local findBase = require(script.Parent.findBase)
local request = require(script.Parent.request)

local PIXELS_PER_STUD = 66 / WorldConfig.templeScale -- a placa cresce com o templo, e o texto junto
local MAX_DISTANCE = 45

type Sign = { gui: SurfaceGui, title: TextLabel, details: TextLabel, button: TextButton }

local UpgradeSigns = {}

local signs: { [string]: Sign } = {}

-- Fica no PlayerGui, presa à placa por Adornee: é assim que botões no mundo recebem cliques.
local function createSign(partName: string, remote: string)
	local gui = Instance.new("SurfaceGui")
	gui.Name = partName
	gui.ResetOnSpawn = false
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS_PER_STUD
	gui.MaxDistance = MAX_DISTANCE
	gui.LightInfluence = 0
	gui.Enabled = false

	local content = Instance.new("Frame")
	content.BackgroundTransparency = 1
	content.Size = UDim2.fromScale(1, 1)
	Kit.pad(content, Kit.gap)
	Kit.stack(content, Kit.gap)
	content.Parent = gui

	local title = Kit.text(content, "", 34)
	local details = Kit.text(content, "", 30)
	local button = Kit.button(content, "", UDim2.new(1, 0, 0, 72), Kit.colors.buy, function()
		request(remote)
	end)
	button.TextSize = 42
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	signs[partName] = { gui = gui, title = title, details = details, button = button }
end

local function setSign(partName: string, title: string, details: string, price: number?, money: number)
	local sign = signs[partName]
	sign.title.Text = title
	Translate.set(sign.details, details)
	sign.button.Text = if price then `${Format.number(price)}` else "Máximo"
	sign.button.Active = price ~= nil
	sign.button.BackgroundColor3 = if price and money >= price then Kit.colors.buy else Kit.colors.disabled
end

function UpgradeSigns.start()
	createSign("TempleSign", "BuySlots")
	createSign("TreadmillSign", "BuyTreadmill")
end

function UpgradeSigns.update(state: Types.PlayerState)
	local slots = Formulas.nextSlotUpgrade(state.slotCount)
	setSign(
		"TempleSign",
		"Templo",
		(if slots then `{state.slotCount} → {slots.slots} slots` else `{state.slotCount} slots`)
			.. (if state.extraSlots > 0 then ` (+{state.extraSlots})` else ""),
		slots and slots.price,
		state.money
	)
	local level = state.treadmillLevel
	local _, multiplier = Formulas.rebirthMultipliers(state.rebirths)
	local gain = SpeedConfig.treadmillLevels[level].gainPerSecond * multiplier
	local nextLevel = SpeedConfig.treadmillLevels[level + 1]
	setSign(
		"TreadmillSign",
		`Esteira nível {level}`,
		(if nextLevel then `+{gain} → +{nextLevel.gainPerSecond * multiplier} /s` else `+{gain} /s`)
			.. (if state.passes.vip then "\nVIP: +20%" else ""),
		nextLevel and nextLevel.price,
		state.money
	)
	UpgradeSigns.tick()
end

-- A placa pode sumir e voltar com o streaming.
function UpgradeSigns.tick()
	local base = findBase()
	for partName, sign in signs do
		local part = base and base:FindFirstChild(partName)
		if part and part:IsA("BasePart") then
			part.Transparency = 0
			sign.gui.Adornee = part
			sign.gui.Enabled = sign.title.Text ~= ""
		else
			sign.gui.Adornee = nil
			sign.gui.Enabled = false
		end
	end
end

return UpgradeSigns
