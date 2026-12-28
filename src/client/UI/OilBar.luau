--!strict
-- Óleo da lanterna durante o Eclipse: uma barra acima da barra de itens e, quando acaba, um aviso no alto da tela.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local EventScene = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("EventScene"))
local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local Hotbar = require(script.Parent:WaitForChild("Hotbar"))
local Hud = require(script.Parent.Hud)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))

local rgb = Color3.fromRGB
local SIZE = Vector2.new(430, 42)
local ICON = "rbxassetid://132160586991855" -- fogo
local LOW = 0.35
local FULL_THEME = { rgb(255, 220, 90), rgb(240, 135, 30) }
local LOW_THEME = { rgb(255, 120, 110), rgb(210, 40, 55) }
local EMPTY_TEXT = "SUA LANTERNA ESTÁ SEM ÓLEO!\nVolte para a base agora ou reabasteça"

local OilBar = {}

local player = Players.LocalPlayer
local frame: Frame
local plate: Frame
local setBar: (number, string) -> ()
local alert: HudKit.Alert
local shown = 1
local visible = false
local empty = false
local low = false
local ranLow = false -- desde a última vez cheia

local function setVisible(value: boolean)
	if visible == value then
		return
	end
	visible = value
	shown = 1
	Hotbar.setAbove(if value then frame else nil)
	if not value then
		frame.Parent = nil
	end
end

local function setEmpty(value: boolean)
	if empty == value then
		return
	end
	empty = value
	alert.set(if value then EMPTY_TEXT else nil)
	if value then
		GameSounds.play("oilOut")
	end
end

local function update(dt: number)
	local oil = player:GetAttribute("Oil")
	if type(oil) ~= "number" then
		setVisible(false)
		setEmpty(false)
		return
	end
	if not visible then
		if EventScene.isPlaying() then
			return
		end
		setVisible(true)
	end
	if oil >= 1 and ranLow then
		ranLow = false
		GameSounds.play("oilFull")
	end
	-- O valor chega aos degraus: a barra desliza entre eles.
	shown += (oil - shown) * (1 - math.exp(-14 * dt))
	if oil <= 0 and shown < 0.01 then
		shown = 0
	end
	local isLow = oil < LOW
	ranLow = ranLow or isLow
	if isLow ~= low then
		low = isLow
		MenuKit.setTheme(plate:FindFirstChild("Bar") :: GuiObject, if low then LOW_THEME else FULL_THEME)
	end
	setBar(shown, if oil <= 0 then "SEM ÓLEO!" else "ÓLEO DA LANTERNA")
	-- Treme quando está acabando.
	plate.Rotation = if low then math.sin(os.clock() * 26) * 1.2 else 0
	setEmpty(oil <= 0)
end

function OilBar.start()
	frame = Instance.new("Frame")
	frame.Name = "Oil"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	setBar = MenuKit.progress(frame, { name = "Plate", size = SIZE, theme = FULL_THEME, icon = ICON })
	plate = frame:FindFirstChild("Plate") :: Frame
	alert = HudKit.alert("OilOut", ICON, ColorSequence.new(rgb(255, 90, 80), rgb(190, 20, 45)), rgb(80, 0, 15))
	Hud.addToTop(alert.frame)
	RunService.RenderStepped:Connect(update)
end

return OilBar
