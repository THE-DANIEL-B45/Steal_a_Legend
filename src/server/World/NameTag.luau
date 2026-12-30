--!strict
-- Textos em cima das criaturas e dos ovos.
-- Criatura no templo: o modificador, se houver, nome, renda e chance. A que segue o jogador: só o nome.
-- Ovo: o modificador, se houver, e o nome; no templo, também o tempo que falta.
-- Guardião: o nome, nas cores dele.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local Label = require(Shared.Label)
local NameTagConfig = require(Shared.Config.NameTagConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local TextStyle = require(Shared.TextStyle)
local Types = require(Shared.Types)

type Line = { name: string, text: string, colors: { Color3 }, height: number } -- altura em studs

local NameTag = {}

-- `top` e `total` em studs: onde a linha começa e a altura de todas juntas.
local function addLine(gui: BillboardGui, line: Line, top: number, total: number)
	local label = Instance.new("TextLabel")
	label.Name = line.name
	label.Position = UDim2.fromScale(0, top / total)
	label.Size = UDim2.fromScale(1, line.height / total)
	label.TextScaled = true
	label.Text = line.text
	TextStyle.apply(label, line.colors)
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
	-- Apesar do nome, a distância segue os eixos da peça, e a principal pode estar deitada (os cilindros).
	local height = modelTop - primary.Position.Y + NameTagConfig.gap + total * scale / 2
	gui.StudsOffsetWorldSpace = primary.CFrame:VectorToObjectSpace(Vector3.yAxis * height)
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

-- Primeira linha, vazia para quem não tem modificador.
local function modifierLines(modifier: string): { Line }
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
	return lines
end

local function eggLines(rarity: string, modifier: string): { Line }
	local lines = modifierLines(modifier)
	table.insert(lines, nameLine(Label.egg(rarity), rarity))
	return lines
end

-- Em todas as funções, o modelo já precisa estar no tamanho final.
-- `title`: linha a mais, acima de todas.
function NameTag.addToSlot(model: Model, creature: Types.Creature, title: string?)
	local income = Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
	local lines = modifierLines(creature.modifier)
	if title then
		table.insert(lines, 1, {
			name = "Title",
			text = title,
			colors = NameTagConfig.title,
			height = NameTagConfig.titleHeight,
		})
	end
	for _, line in {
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
	} do
		table.insert(lines, line)
	end
	add(model, lines, 1)
end

function NameTag.addToFollower(model: Model, creature: Types.Creature)
	add(model, { creatureName(creature) }, NameTagConfig.followerScale)
end

function NameTag.addToGuardian(model: Model, regionId: number)
	local gui = add(model, {
		{
			name = "GuardianName",
			text = RegionConfig[regionId].guardian,
			colors = NameTagConfig.guardians[regionId],
			height = NameTagConfig.guardianHeight,
		},
	}, 1)
	gui.Size = UDim2.fromScale(NameTagConfig.guardianWidth, NameTagConfig.guardianHeight)
	gui.MaxDistance = NameTagConfig.guardianMaxDistance
end

-- No ninho ou no chão. Devolve a altura do topo do texto, em studs acima do centro da peça principal.
function NameTag.addToEgg(model: Model, rarity: string, modifier: string): number
	local gui = add(model, eggLines(rarity, modifier), 1)
	return gui.StudsOffsetWorldSpace.Magnitude + gui.Size.Y.Scale / 2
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

-- Troca o texto do ovo no templo quando ele já pode ser chocado. O cliente faz o "Pronto!" pulsar (World/ReadyEggs).
function NameTag.setReady(model: Model, rarity: string, modifier: string)
	local primary = model.PrimaryPart :: BasePart
	local old = primary:FindFirstChild("NameTag")
	if old then
		old:Destroy()
	end
	local lines = eggLines(rarity, modifier)
	table.insert(lines, {
		name = "Ready",
		text = "Ready!",
		colors = NameTagConfig.ready,
		height = NameTagConfig.readyHeight,
	})
	CollectionService:AddTag((add(model, lines, 1) :: any).Ready, "EggReady")
end

return NameTag
