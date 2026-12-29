--!strict
-- Selo com o multiplicador total de dinheiro. As cores estão em MultiplierLookConfig.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local MultiplierLookConfig = require(Shared.Config:WaitForChild("MultiplierLookConfig"))
local TextStyle = require(Shared:WaitForChild("TextStyle"))

local HudKit = require(script.Parent:WaitForChild("HudKit"))
local MenuFx = require(script.Parent:WaitForChild("MenuFx"))

local HEIGHT = 54
local TEXT_SIZE = 42
local TOLERANCE = 1e-6 -- a conta do máximo pode diferir na última casa
local POP = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

export type Badge = { set: (multiplier: number) -> () } -- 1 esconde

local MultiplierBadge = {}

local function getLevel(multiplier: number): MultiplierLookConfig.Level
	local found = MultiplierLookConfig.levels[1]
	for _, level in MultiplierLookConfig.levels do
		if multiplier >= level.from then
			found = level
		end
	end
	return found
end

function MultiplierBadge.create(parent: Instance): Badge
	local frame = HudKit.group(parent, "Multiplier", Enum.FillDirection.Horizontal, 4)
	frame.AutomaticSize = Enum.AutomaticSize.X
	frame.Size = UDim2.fromOffset(0, HEIGHT)
	frame.BackgroundColor3 = Color3.fromRGB(20, 16, 34)
	frame.BackgroundTransparency = 0.35
	frame.Visible = false
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 8)
	padding.PaddingRight = UDim.new(0, 16)
	padding.Parent = frame
	local border = Instance.new("UIStroke")
	border.Thickness = 3
	border.Parent = frame
	local scale = Instance.new("UIScale")
	scale.Parent = frame

	local icon = HudKit.icon(frame, "", HEIGHT - 8)
	local label = HudKit.text(frame, "", TEXT_SIZE, HudKit.colors.white)
	-- Outro texto, porque as cores que correm não param.
	local rainbow = HudKit.text(frame, "", TEXT_SIZE, HudKit.colors.white)
	MenuFx.flowText(rainbow, MultiplierLookConfig.rainbow)
	label.AutoLocalize, rainbow.AutoLocalize = false, false

	local maximum = Formulas.maxMoneyMultiplier()
	local shown = 1
	return {
		set = function(multiplier: number)
			if multiplier == shown then
				return
			end
			shown = multiplier
			frame.Visible = multiplier > 1
			local level = getLevel(multiplier)
			local isMaximum = multiplier >= maximum - TOLERANCE
			local text = `x{Format.gain(multiplier)}`
			label.Text, rainbow.Text = text, text
			label.Visible, rainbow.Visible = not isMaximum, isMaximum
			TextStyle.setColors(label, level.colors)
			border.Color = if isMaximum then Color3.new(1, 1, 1) else level.colors[#level.colors]
			icon.Image = if isMaximum then MultiplierLookConfig.rainbowIcon else level.icon
			scale.Scale = 1.3
			TweenService:Create(scale, POP, { Scale = 1 }):Play()
		end,
	}
end

return MultiplierBadge
