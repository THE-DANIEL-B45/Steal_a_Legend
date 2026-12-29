--!strict
-- Dono do nível de qualidade (QualityConfig). O jogador escolhe um nas configurações ou deixa no automático, que segue os
-- quadros por segundo do aparelho. Só este cliente muda, e nada que afete o jogo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local QualityConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("QualityConfig"))

local Life = require(script.Parent.Parent:WaitForChild("Life"):WaitForChild("Life"))
local Entrance = require(script.Parent:WaitForChild("Entrance"))
local EventScene = require(script.Parent:WaitForChild("EventScene"))
local Sky = require(script.Parent:WaitForChild("Sky"))
local Weather = require(script.Parent:WaitForChild("Weather"))

export type Device = "computer" | "mobile"

local Quality = {}

Quality.device = (if UserInputService.PreferredInput == Enum.PreferredInput.Touch then "mobile" else "computer") :: Device

local limits = QualityConfig.devices[Quality.device]
local level = limits.start
local automatic = true
local focused = true -- sem foco, o Roblox desenha menos quadros de propósito
local listeners: { () -> () } = {}

-- Medição do automático
local frames, seconds = 0, 0
local settledAt = math.huge -- só depois da cena de entrada
local good, bad = 0, 0 -- janelas seguidas
local retryAt = 0
local retrySeconds = QualityConfig.retrySeconds

local function restart()
	frames, seconds = 0, 0
	good, bad = 0, 0
	settledAt = os.clock() + QualityConfig.settleSeconds
end

local function apply(number: number)
	level = number
	local look = QualityConfig.levels[number]
	Life.setQuality(look.animals, look.particles, look.details)
	Weather.setAmount(look.particles)
	Sky.setQuality(look.shadows, look.glow)
	for _, callback in listeners do
		callback()
	end
end

local function change(number: number)
	apply(number)
	restart()
end

local function judge(fps: number)
	good = if fps >= QualityConfig.raiseFps then good + 1 else 0
	bad = if fps < QualityConfig.lowerFps then bad + 1 else 0
	if bad >= QualityConfig.lowerWindows and level > 1 then
		retryAt = os.clock() + retrySeconds
		retrySeconds *= 2
		change(level - 1)
	elseif good >= QualityConfig.raiseWindows and level < limits.highest and os.clock() >= retryAt then
		change(level + 1)
	end
end

local function watch(dt: number)
	if not automatic or not focused then
		return
	elseif Entrance.isPlaying() or EventScene.isPlaying() then
		restart() -- as cenas pesam mais que o jogo
		return
	elseif os.clock() < settledAt then
		return
	end
	frames += 1
	seconds += dt
	if seconds >= QualityConfig.windowSeconds then
		local fps = frames / seconds
		frames, seconds = 0, 0
		judge(fps)
	end
end

function Quality.getLevel(): number
	return level
end

function Quality.isAutomatic(): boolean
	return automatic
end

-- `choice`: número do nível, ou 0 para o automático, que recomeça do nível inicial do aparelho.
function Quality.set(choice: number)
	automatic = choice == 0
	change(if automatic then limits.start else choice)
end

-- `callback` roda a cada troca de nível, inclusive as do automático.
function Quality.onChanged(callback: () -> ())
	table.insert(listeners, callback)
end

function Quality.start()
	apply(level)
	UserInputService.WindowFocusReleased:Connect(function()
		focused = false
	end)
	UserInputService.WindowFocused:Connect(function()
		focused = true
		restart()
	end)
	Entrance.whenDone(restart)
	RunService.Heartbeat:Connect(watch)
end

return Quality
