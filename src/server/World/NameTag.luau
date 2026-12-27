--!strict
-- Textos em cima das criaturas e dos ovos.
-- Criatura no templo: nome, renda e chance. A que segue o jogador: só o nome.
-- Ovo: o modificador, se houver, e o nome; no templo, também o tempo que falta.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local NameTagConfig = require(Shared.Config.NameTagConfig)
local Types = require(Shared.Types)

type Line = { name: string, text: string, colors: { Color3 }, height: number } -- altura em studs

local NameTag = {}

local function gradient(colors: { Color3 }): ColorSequence
	local keys = {}
	for index, color in colors do
		table.insert(keys, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color))
	end
	return ColorSequence.new(keys)
end

-- `top` e `total` em studs: onde a linha começa e a altura de todas juntas.
local function addLine(gui: BillboardGui, line: Line, top: number, total: number)
	local label = Instance.new("TextLabel")
	label.Name = line.name
	label.Position = UDim2.fromScale(0, top / total)
	label.Size = UDim2.fromScale(1, line.height / total)
	label.BackgroundTransparency = 1
	label.Font = NameTagConfig.font
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1) -- o degradê multiplica esta cor
	label.Text = line.text

	local fill = Instance.new("UIGradient")
	fill.Color = gradient(line.colors)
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

local function add(model: Model, lines: { Line }, scale: number): BillboardGui
	local primary = model.PrimaryPart :: BasePart
	local boxCFrame, boxSize = model:GetBoundingBox()
	local modelTop = boxCFrame.Y + boxSize.Y / 2
	local total = 0
	for _, line in lines do
		total += line.height
	end

	local gui = Instance.new("BillboardGui")
	gui.Name = "NameTag"
	gui.Size = UDim2.fromScale(NameTagConfig.width * scale, total * scale)
	gui.StudsOffsetWorldSpace =
		Vector3.new(0, modelTop - primary.Position.Y + NameTagConfig.gap + total * scale / 2, 0)
	gui.MaxDistance = NameTagConfig.maxDistance
	gui.LightInfluence = 0 -- as cores não escurecem à noite

	local top = 0
	for _, line in lines do
		addLine(gui, line, top, total)
		top += line.height
	end
	gui.Parent = primary
	return gui
end

local function nameLine(text: string, rarity: string): Line
	return {
		name = "ItemName",
		text = text,
		colors = NameTagConfig.rarities[rarity],
		height = NameTagConfig.nameHeight,
	}
end

local function creatureName(creature: Types.Creature): Line
	return nameLine(ItemText.title(creature), ItemText.rarity(creature.creatureId, creature.rarity))
end

local function eggLines(rarity: string, modifier: string): { Line }
	local lines = {}
	local look = NameTagConfig.modifiers[modifier]
	if look then
		table.insert(lines, {
			name = "Modifier",
			text = look.text,
			colors = look.colors,
			height = NameTagConfig.modifierHeight,
		})
	end
	table.insert(lines, nameLine(`Ovo {rarity}`, rarity))
	return lines
end

-- Em todas as funções, o modelo já precisa estar no tamanho final.
function NameTag.addToSlot(model: Model, creature: Types.Creature)
	local income = Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
	add(model, {
		creatureName(creature),
		{
			name = "Income",
			text = `${Format.number(income)}/s`,
			colors = NameTagConfig.income,
			height = NameTagConfig.incomeHeight,
		},
		{
			name = "Odds",
			text = ItemText.odds(creature),
			colors = NameTagConfig.qualities[creature.quality],
			height = NameTagConfig.oddsHeight,
		},
	}, 1)
end

function NameTag.addToFollower(model: Model, creature: Types.Creature)
	add(model, { creatureName(creature) }, NameTagConfig.followerScale)
end

-- No ninho ou no chão. Devolve a altura do topo do texto, em studs acima do centro da peça principal.
function NameTag.addToEgg(model: Model, rarity: string, modifier: string): number
	local gui = add(model, eggLines(rarity, modifier), 1)
	return gui.StudsOffsetWorldSpace.Y + gui.Size.Y.Scale / 2
end

-- No templo. Devolve a linha do tempo, para quem chamou preencher.
function NameTag.addToHatchingEgg(model: Model, rarity: string, modifier: string): TextLabel
	local lines = eggLines(rarity, modifier)
	table.insert(lines, {
		name = "HatchTimer",
		text = "",
		colors = NameTagConfig.timer,
		height = NameTagConfig.timerHeight,
	})
	return (add(model, lines, 1) :: any).HatchTimer
end

return NameTag
