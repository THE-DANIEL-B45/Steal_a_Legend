--!strict
-- Balão com ícone e texto, que salta de um ponto do mapa, sobe balançando e some.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local TextStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TextStyle"))

local HudKit = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("HudKit"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

-- [TESTAR]
local SECONDS = 2.8
local RISE = 6 -- studs
local HEIGHT = 1.75
local FADE_FROM = 0.68 -- parte do tempo em que começa a sumir
local OVERSHOOT = 1.3

export type Kind = { text: string, icon: string, fill: { Color3 }, letters: { Color3 } }

local Balloon = {}

-- Sai de `position`, de dentro de algo com `size` studs. `side`: -1 ou 1, para que lado ele sobe.
function Balloon.launch(position: Vector3, size: number, kind: Kind, side: number)
	local anchor = EffectParts.new(Color3.new(), Enum.Material.SmoothPlastic, Workspace)
	anchor.Name = "Balloon"
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.1
	anchor.Position = position + Vector3.yAxis * size / 2

	local width = HEIGHT * (1.5 + #kind.text * 0.52)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Balloon"
	gui.Size = UDim2.fromScale(width * OVERSHOOT, HEIGHT * 1.5)
	gui.LightInfluence = 0
	gui.ResetOnSpawn = false
	gui.ClipsDescendants = false
	gui.Adornee = anchor

	local balloon = Instance.new("Frame")
	balloon.AnchorPoint = Vector2.new(0.5, 0.5)
	balloon.Position = UDim2.fromScale(0.5, 0.5)
	balloon.Size = UDim2.fromScale(1 / OVERSHOOT, 1 / 1.5)
	balloon.BackgroundColor3 = Color3.new(1, 1, 1)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = balloon
	local fill = Instance.new("UIGradient")
	fill.Color = ColorSequence.new(kind.fill[1], kind.fill[2])
	fill.Rotation = 90
	fill.Parent = balloon
	local outline = Instance.new("UIStroke")
	outline.Color = Color3.new(1, 1, 1)
	outline.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	outline.Thickness = 0.06
	outline.Parent = balloon
	local scale = Instance.new("UIScale")
	scale.Scale = 0
	scale.Parent = balloon

	local icon = HudKit.icon(balloon, kind.icon, 0)
	icon.SizeConstraint = Enum.SizeConstraint.RelativeYY
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(HEIGHT * 0.5 / width, 0.5)
	icon.Size = UDim2.fromScale(1.4, 1.4) -- sai pelas bordas
	icon.Rotation = -8
	icon.ZIndex = 3
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.Position = UDim2.fromScale(HEIGHT * 1.15 / width, 0.5)
	label.Size = UDim2.fromScale(1 - HEIGHT * 1.4 / width, 0.8)
	label.TextScaled = true
	label.ZIndex = 2
	label.Text = kind.text
	TextStyle.apply(label, kind.letters)
	label.Parent = balloon
	local letterOutline = label:FindFirstChildOfClass("UIStroke") :: UIStroke
	balloon.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local startedAt = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		local age = os.clock() - startedAt
		local progress = age / SECONDS
		if progress >= 1 then
			connection:Disconnect()
			gui:Destroy()
			anchor:Destroy()
			return
		end
		-- Salta para fora e continua subindo devagar, balançando.
		local eased = 1 - (1 - progress) ^ 3
		gui.StudsOffset = Vector3.new(side * 1.2 * eased + math.sin(age * 3 + side) * 0.3, RISE * eased, size * 0.9)
		scale.Scale = if age < 0.18
			then OVERSHOOT * age / 0.18
			else 1 + (OVERSHOOT - 1) * math.max(0, 1 - (age - 0.18) / 0.2)
		balloon.Rotation = math.sin(age * 3.4) * 3
		local fade = math.clamp((progress - FADE_FROM) / (1 - FADE_FROM), 0, 1)
		balloon.BackgroundTransparency = fade
		outline.Transparency = fade
		icon.ImageTransparency = fade
		label.TextTransparency = fade
		letterOutline.Transparency = fade
	end)
end

return Balloon
