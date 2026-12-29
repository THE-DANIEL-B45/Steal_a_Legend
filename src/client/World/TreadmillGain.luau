--!strict
-- Ganho da própria esteira: a placa em cima dela e os números que saltam do corpo de quem corre. Só o dono vê.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AmuletConfig = require(Shared.Config:WaitForChild("AmuletConfig"))
local Format = require(Shared:WaitForChild("Format"))
local Formulas = require(Shared.Formulas)
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local TreadmillGainConfig = require(Shared.Config:WaitForChild("TreadmillGainConfig"))
local Types = require(Shared.Types)

local UI = script.Parent.Parent:WaitForChild("UI")
local HudKit = require(UI:WaitForChild("HudKit"))
local Icons = require(UI:WaitForChild("Icons"))
local MenuKit = require(UI:WaitForChild("MenuKit"))
local findBase = require(UI:WaitForChild("findBase"))
local TreadmillRun = require(script.Parent:WaitForChild("TreadmillRun"))

local AREA = 12 -- studs do quadro invisível em que os números saltam
local POP_WIDTH = 6 -- em alturas da letra
local BOARD_WIDTH = 12
local BOARD_POSITION = Vector3.new(0, 9.6, 0) -- a partir da lona, logo acima de quem corre
local OVERSHOOT = 1.35

type Pop = {
	frame: Frame,
	scale: UIScale,
	icon: ImageLabel,
	label: TextLabel,
	outline: UIStroke,
	bornAt: number,
	start: Vector2,
	side: number,
}

local TreadmillGain = {}

local player = Players.LocalPlayer
local rng = Random.new()
local gainPerSecond = 0
local boostEndsAt: number?
local party: Types.Party?

local popGui: BillboardGui
local pops: { Pop } = {}
local earned = 0 -- ganho ainda não mostrado
local nextPopAt = 0
local side = 1

local boardGui: BillboardGui
local boardGain: TextLabel
local boardBonus: TextLabel
local boardRing: ImageLabel -- o anel de esteira em uso, com o multiplicador dele
local boardAmulet: TextLabel
local amulet: AmuletConfig.Amulet?
local boardTier: TreadmillGainConfig.Tier?
local pulse: UIScale

local function getMultiplier(): number
	local now = Workspace:GetServerTimeNow()
	-- Somam, como no servidor (SpeedService).
	local multiplier = Formulas.boostMultiplier(boostEndsAt, party, now)
	local bonus = player:GetAttribute("TreadmillBonus") -- jogo de ritmo
	return multiplier + (if type(bonus) == "number" then bonus - 1 else 0)
end

local function newGui(name: string, studs: Vector2): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Name = name
	gui.Size = UDim2.fromScale(studs.X, studs.Y)
	gui.LightInfluence = 0
	gui.ClipsDescendants = false
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")
	return gui
end

local function shine(label: TextLabel)
	local fill = label:FindFirstChildOfClass("UIGradient")
	if fill then
		-- Vai e volta, para não aparecer a emenda do degradê.
		local at = os.clock() / TreadmillGainConfig.shineSeconds % 1
		fill.Rotation = 20
		fill.Offset = Vector2.new(math.sin(at * math.pi * 2) * 0.35, 0)
	end
end

local function addPop(amount: number, tier: TreadmillGainConfig.Tier)
	local height = TreadmillGainConfig.popHeight * tier.scale / AREA
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Size = UDim2.fromScale(height * POP_WIDTH, height)
	local scale = Instance.new("UIScale")
	scale.Scale = 0
	scale.Parent = frame

	local icon = HudKit.icon(frame, Icons.velocidade, 0)
	icon.SizeConstraint = Enum.SizeConstraint.RelativeYY
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.Position = UDim2.fromScale(0.18, 0.5)
	icon.Size = UDim2.fromScale(1.15, 1.15)

	local label = Instance.new("TextLabel")
	label.Position = UDim2.fromScale(0.4, 0)
	label.Size = UDim2.fromScale(0.6, 1)
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = `+{Format.number(amount)}`
	TextStyle.apply(label, tier.colors)
	label.Parent = frame

	side = -side -- um para cada lado
	local spread = TreadmillGainConfig.popSpread
	table.insert(pops, {
		frame = frame,
		scale = scale,
		icon = icon,
		label = label,
		outline = label:FindFirstChildOfClass("UIStroke") :: UIStroke,
		bornAt = os.clock(),
		start = Vector2.new(side * rng:NextNumber(0.2, 0.8), rng:NextNumber(-0.6, 0.8)),
		side = side * rng:NextNumber(spread[1], spread[2]),
	})
	frame.Parent = popGui
end

-- Salta crescendo, sobe freando e some.
local function drawPops()
	local now = os.clock()
	for index = #pops, 1, -1 do
		local pop = pops[index]
		local progress = (now - pop.bornAt) / TreadmillGainConfig.popSeconds
		if progress >= 1 then
			pop.frame:Destroy()
			table.remove(pops, index)
			continue
		end
		local eased = 1 - (1 - progress) ^ 3
		local x = pop.start.X + pop.side * eased
		local y = pop.start.Y + TreadmillGainConfig.popRise * eased
		pop.frame.Position = UDim2.fromScale(0.5 + x / AREA, 0.5 - y / AREA)
		pop.scale.Scale = if progress < 0.12
			then OVERSHOOT * progress / 0.12
			else 1 + (OVERSHOOT - 1) * math.max(0, 1 - (progress - 0.12) / 0.15)
		local fade = math.clamp((progress - 0.65) / 0.35, 0, 1)
		pop.label.TextTransparency = fade
		pop.outline.Transparency = fade
		pop.icon.ImageTransparency = fade
	end
end

local function updatePops(running: boolean, gain: number, bonus: boolean, tier: TreadmillGainConfig.Tier, deltaTime: number)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	popGui.Adornee = if root and root:IsA("BasePart") then root else nil
	popGui.Enabled = popGui.Adornee ~= nil and #pops > 0
	if not running then
		earned = 0
		return
	end
	earned += gain * deltaTime
	local now = os.clock()
	if now >= nextPopAt and earned >= 1 then
		-- Só valores inteiros; a sobra vai para o próximo.
		local amount = math.floor(earned)
		earned -= amount
		nextPopAt = now
			+ 1 / (if bonus then TreadmillGainConfig.bonusPopsPerSecond else TreadmillGainConfig.popsPerSecond)
		addPop(amount, tier)
		popGui.Enabled = popGui.Adornee ~= nil
	end
end

local function updateBoard(running: boolean, gain: number, multiplier: number, tier: TreadmillGainConfig.Tier)
	local base = findBase()
	local belt = base and base:FindFirstChild("Treadmill")
	boardGui.Adornee = if belt and belt:IsA("BasePart") then belt else nil
	boardGui.Enabled = boardGui.Adornee ~= nil and gain > 0
	if not boardGui.Enabled then
		return
	end
	boardGain.Text = `+{Format.gain(gain)}/s`
	boardBonus.Text = `({multiplier}x)`
	boardBonus.Visible = multiplier > 1
	boardRing.Visible = amulet ~= nil
	boardAmulet.Visible = amulet ~= nil
	if amulet then
		boardRing.Image = MenuKit.amuletImage(amulet)
		boardAmulet.Text = `{amulet.multiplier}x`
	end
	if boardTier ~= tier then
		boardTier = tier
		TextStyle.setColors(boardGain, tier.colors)
		local fill = boardGain:FindFirstChildOfClass("UIGradient") :: UIGradient
		fill.Rotation, fill.Offset = 90, Vector2.zero
	end
	if tier.shine then
		shine(boardGain)
	end
	pulse.Scale = tier.scale / 1.3 * (if running then 1 + 0.04 * math.sin(os.clock() * 9) else 1)
end

function TreadmillGain.start()
	popGui = newGui("TreadmillPops", Vector2.new(AREA, AREA))
	popGui.StudsOffset = Vector3.new(0, 1, 2.5) -- na frente do corpo, para a câmera

	local height = TreadmillGainConfig.boardHeight * 1.3 -- o maior nível cabe sem cortar
	boardGui = newGui("TreadmillBoard", Vector2.new(height * BOARD_WIDTH, height))
	boardGui.StudsOffsetWorldSpace = BOARD_POSITION
	boardGui.MaxDistance = TreadmillGainConfig.boardDistance
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.AnchorPoint = Vector2.new(0.5, 0.5)
	row.Position = UDim2.fromScale(0.5, 0.5)
	row.Size = UDim2.fromScale(1, 1)
	pulse = Instance.new("UIScale")
	pulse.Parent = row
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0.015, 0)
	layout.Parent = row

	local icon = HudKit.icon(row, Icons.velocidade, 0)
	icon.SizeConstraint = Enum.SizeConstraint.RelativeYY
	icon.Size = UDim2.fromScale(1.1, 1.1)
	-- O texto é escalado pela altura; a largura acompanha as letras.
	local function addText(order: number, size: number, colors: { Color3 }): TextLabel
		local label = Instance.new("TextLabel")
		label.LayoutOrder = order
		label.AutomaticSize = Enum.AutomaticSize.X
		label.Size = UDim2.fromScale(0, 1)
		label.TextWrapped = false
		TextStyle.apply(label, colors)
		boardGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			label.TextSize = math.clamp(math.round(boardGui.AbsoluteSize.Y * size), 1, 100)
		end)
		label.Parent = row
		return label
	end
	boardGain = addText(1, 0.95, HudKit.colors.white)
	boardBonus = addText(2, 0.65, HudKit.colors.bonus)
	boardRing = HudKit.icon(row, "", 3)
	boardRing.LayoutOrder = 3
	boardRing.SizeConstraint = Enum.SizeConstraint.RelativeYY
	boardRing.Size = UDim2.fromScale(1.35, 1.35)
	boardAmulet = addText(4, 0.65, HudKit.colors.diamond)
	row.Parent = boardGui

	RunService.Heartbeat:Connect(function(deltaTime)
		local running = TreadmillRun.isInUse()
		local multiplier = getMultiplier()
		local gain = gainPerSecond * multiplier
		local tier = TreadmillGainConfig.tierFor(gain)
		updateBoard(running, gain, multiplier, tier)
		updatePops(running, gain, multiplier > 1, tier, deltaTime)
		drawPops()
	end)
end

function TreadmillGain.update(state: Types.PlayerState)
	gainPerSecond = state.velocidadePerSecond
	boostEndsAt = state.boostEndsAt
	party = state.party
	amulet = Formulas.equippedAmulet(state.equippedAmulets, "treadmill")
end

return TreadmillGain
