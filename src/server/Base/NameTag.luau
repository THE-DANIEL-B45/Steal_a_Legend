--!strict
-- Textos em cima de uma criatura do templo ou da que segue o jogador: nome, renda e chance.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local NameTagConfig = require(Shared.Config.NameTagConfig)
local Types = require(Shared.Types)

local HEIGHT = NameTagConfig.nameHeight + NameTagConfig.incomeHeight + NameTagConfig.oddsHeight

local NameTag = {}

local function gradient(colors: { Color3 }): ColorSequence
	local keys = {}
	for index, color in colors do
		table.insert(keys, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color))
	end
	return ColorSequence.new(keys)
end

-- `top` e `height` em studs, dentro do BillboardGui.
local function addLine(gui: BillboardGui, name: string, text: string, colors: { Color3 }, top: number, height: number)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = UDim2.fromScale(0, top / HEIGHT)
	label.Size = UDim2.fromScale(1, height / HEIGHT)
	label.BackgroundTransparency = 1
	label.Font = NameTagConfig.font
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1) -- o degradê multiplica esta cor
	label.Text = text

	local fill = Instance.new("UIGradient")
	fill.Color = gradient(colors)
	fill.Rotation = 90
	fill.Parent = label

	local outline = Instance.new("UIStroke")
	outline.Color = NameTagConfig.outline
	-- Proporcional à letra: em pixels, ficaria grosso demais de longe.
	outline.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	outline.Thickness = NameTagConfig.outlineThickness
	outline.Parent = label

	label.Parent = gui
end

-- O modelo já precisa estar no tamanho final. `scale` muda o tamanho do texto.
function NameTag.add(model: Model, creature: Types.Creature, scale: number)
	local primary = model.PrimaryPart :: BasePart
	local boxCFrame, boxSize = model:GetBoundingBox()
	local top = boxCFrame.Y + boxSize.Y / 2

	local gui = Instance.new("BillboardGui")
	gui.Name = "NameTag"
	gui.Size = UDim2.fromScale(NameTagConfig.width * scale, HEIGHT * scale)
	gui.StudsOffsetWorldSpace = Vector3.new(0, top - primary.Position.Y + NameTagConfig.gap + HEIGHT * scale / 2, 0)
	gui.MaxDistance = NameTagConfig.maxDistance
	gui.LightInfluence = 0 -- as cores não escurecem à noite

	local rarity = ItemText.rarity(creature.creatureId, creature.rarity)
	local income = Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
	local nameHeight, incomeHeight = NameTagConfig.nameHeight, NameTagConfig.incomeHeight
	addLine(gui, "CreatureName", ItemText.title(creature), NameTagConfig.rarities[rarity], 0, nameHeight)
	addLine(gui, "Income", `${Format.number(income)}/s`, NameTagConfig.income, nameHeight, incomeHeight)
	addLine(
		gui,
		"Odds",
		ItemText.odds(creature),
		NameTagConfig.qualities[creature.quality],
		nameHeight + incomeHeight,
		NameTagConfig.oddsHeight
	)
	gui.Parent = primary
end

return NameTag
