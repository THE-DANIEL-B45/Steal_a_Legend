--!strict
-- O dano de cada golpe salta para fora do caixote: "-250". Todos por perto veem.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Format = require(Shared:WaitForChild("Format"))
local TextStyle = require(Shared:WaitForChild("TextStyle"))

local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))

-- [TESTAR]
local SECONDS = 1.1
local HEIGHT = 2 -- studs
local RISE, FALL = 9, 11 -- studs/s e studs/s²: sobe e começa a cair
local AWAY = 2.6 -- studs/s, para o lado
local FADE_FROM = 0.65 -- parte do tempo em que começa a sumir
local OVERSHOOT = 1.35
local COLORS = { Color3.fromRGB(255, 235, 120), Color3.fromRGB(255, 80, 60) }

local side = 1

local DamagePop = {}

function DamagePop.show(center: Vector3, size: number, damage: number, maxDistance: number)
	if damage < 0.01 then -- sobra de contas com frações
		return
	end
	side = -side -- um golpe para cada lado, para os números não se cobrirem
	local direction = side
	local text = `-{Format.number(math.max(damage, 1))}`
	local anchor = EffectParts.new(Color3.new(), Enum.Material.SmoothPlastic, Workspace)
	anchor.Name = "DamagePop"
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.1
	anchor.Position = center

	local gui = Instance.new("BillboardGui")
	gui.Name = "DamagePop"
	gui.Size = UDim2.fromScale(HEIGHT * (#text * 0.62 + 0.4) * OVERSHOOT, HEIGHT * OVERSHOOT)
	gui.LightInfluence = 0
	gui.MaxDistance = maxDistance
	gui.ResetOnSpawn = false
	gui.ClipsDescendants = false
	gui.Adornee = anchor
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(1 / OVERSHOOT, 1 / OVERSHOOT)
	label.TextScaled = true
	label.Text = text
	TextStyle.apply(label, COLORS)
	label.Rotation = direction * 6
	local outline = label:FindFirstChildOfClass("UIStroke") :: UIStroke
	local scale = Instance.new("UIScale")
	scale.Scale = 0
	scale.Parent = label
	label.Parent = gui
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
		-- Dos lados do caixote e à frente dele, sem cobrir a barra de vida.
		gui.StudsOffset = Vector3.new(
			direction * (size * 0.5 + 1.8 + AWAY * age),
			RISE * age - FALL * age ^ 2 / 2,
			size * 1.4
		)
		scale.Scale = if age < 0.1
			then OVERSHOOT * age / 0.1
			else 1 + (OVERSHOOT - 1) * math.max(0, 1 - (age - 0.1) / 0.15)
		local fade = math.clamp((progress - FADE_FROM) / (1 - FADE_FROM), 0, 1)
		label.TextTransparency = fade
		outline.Transparency = fade
	end)
end

return DamagePop
