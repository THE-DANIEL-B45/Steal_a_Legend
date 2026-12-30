--!strict
-- Os dois círculos perto da linha segura (OfferSpotConfig): a criatura parada no meio, a aura que sai do chão e os
-- textos em onda. São só deste aparelho: cada um some para quem já tem o que ele dá. Quem desenha o aro e abre a
-- janela é ShopRings; o servidor confere tudo de novo.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CreatureConfig = require(Shared:WaitForChild("Config"):WaitForChild("CreatureConfig"))
local Format = require(Shared:WaitForChild("Format"))
local Formulas = require(Shared:WaitForChild("Formulas"))
local Label = require(Shared:WaitForChild("Label"))
local NameTagConfig = require(Shared.Config:WaitForChild("NameTagConfig"))
local OfferSpotConfig = require(Shared.Config:WaitForChild("OfferSpotConfig"))
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared:WaitForChild("Types"))

local MenuFx = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("MenuFx"))
local Translate = require(script.Parent.Parent.UI:WaitForChild("Translate"))
local CreatureAnimator = require(script.Parent:WaitForChild("CreatureAnimator"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

type Shown = { folder: Folder, gui: BillboardGui, model: Model? }

-- Em pixels de um quadro de tamanho fixo, que encolhe inteiro com a distância: as letras em onda usam pixels.
local CANVAS_WIDTH = 1000
local TITLE_HEIGHT, TITLE_LETTER = 150, 118
local LINES = { name = 92, income = 72, quality = 62 }
local TEXT_GAP = 1 -- studs entre a criatura e os textos
local LOAD_SECONDS = 60

local OfferSpots = {}

local shown: { [string]: Shown } = {}

local function getCreature(id: string): CreatureConfig.Creature
	for _, creature in CreatureConfig do
		if creature.id == id then
			return creature
		end
	end
	error(`criatura desconhecida: {id}`)
end

local function addEmitter(parent: Instance, texture: string, spot: OfferSpotConfig.Spot, settings: { [string]: any })
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = `rbxasset://textures/particles/{texture}.dds`
	emitter.Color = ColorSequence.new(spot.aura[1], spot.aura[2])
	emitter.LightEmission = 0.8
	emitter.LightInfluence = 0
	emitter.Rotation = NumberRange.new(0, 360)
	for key, value in settings do
		(emitter :: any)[key] = value
	end
	emitter.Parent = parent
end

-- O que sai do círculo: fumaça baixa e colorida e estrelas que sobem.
local function addAura(spot: OfferSpotConfig.Spot, folder: Folder)
	local source = EffectParts.new(spot.color, Enum.Material.SmoothPlastic, folder)
	source.Name = "Aura"
	source.Transparency = 1
	source.CastShadow = false
	local width = OfferSpotConfig.radius * 1.6
	source.Size = Vector3.new(width, 0.2, width)
	source.CFrame = CFrame.new(spot.position + Vector3.yAxis * 0.5)
	addEmitter(source, "smoke_main", spot, {
		Rate = 14,
		Lifetime = NumberRange.new(2, 3.2),
		Speed = NumberRange.new(1, 2.4),
		RotSpeed = NumberRange.new(-35, 35),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.5),
			NumberSequenceKeypoint.new(1, 5),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 0.68),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	addEmitter(source, "sparkles_main", spot, {
		Color = ColorSequence.new(Color3.new(1, 1, 1), spot.aura[1]),
		Rate = 22,
		Lifetime = NumberRange.new(1.6, 3),
		Speed = NumberRange.new(2, 5),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0.85),
			NumberSequenceKeypoint.new(1, 0),
		}),
	})
end

local function addLine(canvas: Frame, text: string, colors: { Color3 }, top: number, height: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Position = UDim2.fromOffset(0, top)
	label.Size = UDim2.fromOffset(CANVAS_WIDTH, height)
	label.TextScaled = true
	label.Text = text
	TextStyle.apply(label, colors)
	label.Parent = canvas
	return label
end

local function addTexts(spot: OfferSpotConfig.Spot, adornee: BasePart): BillboardGui
	local creature = getCreature(spot.creatureId)
	local quality = creature.exclusiveQuality :: string
	local income = Formulas.incomePerSecond(creature.regionId, creature.rarity, "Nenhum", quality)
	local height = #spot.titles * TITLE_HEIGHT + LINES.name + LINES.income + LINES.quality

	local gui = Instance.new("BillboardGui")
	gui.Name = `OfferSpot{spot.id}`
	gui.Size = UDim2.fromScale(OfferSpotConfig.textWidth, OfferSpotConfig.textWidth * height / CANVAS_WIDTH)
	gui.MaxDistance = OfferSpotConfig.textDistance
	gui.LightInfluence = 0
	gui.ClipsDescendants = false
	gui.ResetOnSpawn = false
	gui.Adornee = adornee
	local canvas = Instance.new("Frame")
	canvas.BackgroundTransparency = 1
	canvas.AnchorPoint = Vector2.new(0.5, 0.5)
	canvas.Position = UDim2.fromScale(0.5, 0.5)
	canvas.Size = UDim2.fromOffset(CANVAS_WIDTH, height)
	local scale = Instance.new("UIScale")
	scale.Parent = canvas
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		scale.Scale = gui.AbsoluteSize.X / CANVAS_WIDTH
	end)
	canvas.Parent = gui

	local top = 0
	for _, title in spot.titles do
		MenuFx.wave(canvas, title, {
			size = Vector2.new(CANVAS_WIDTH, TITLE_HEIGHT),
			at = Vector2.new(0, top),
			max = TITLE_LETTER,
			colors = spot.flow,
		})
		top += TITLE_HEIGHT
	end
	addLine(canvas, creature.name, NameTagConfig.rarities["Exclusiva"], top, LINES.name)
	addLine(canvas, `${Format.number(income)}/s`, NameTagConfig.income, top + LINES.name, LINES.income)
	local last = addLine(canvas, "", NameTagConfig.qualities[quality], top + LINES.name + LINES.income, LINES.quality)
	Translate.set(last, `{Label.of(quality)} · Exclusive`)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

local function addCreature(spot: OfferSpotConfig.Spot, entry: Shown)
	local source = ReplicatedStorage:WaitForChild("CreatureModels", LOAD_SECONDS)
	local template = source and source:WaitForChild(spot.creatureId, LOAD_SECONDS)
	if not template or not template:IsA("Model") or not entry.folder.Parent then
		return
	end
	local model = template:Clone()
	model:ScaleTo(spot.scale)
	-- De frente para a praça, um pouco virada para o meio dela.
	model:PivotTo(CFrame.lookAt(spot.position + Vector3.yAxis * 0.2, Vector3.new(spot.position.X * 0.45, 0.2, 70)))
	model.Parent = entry.folder
	entry.model = model
	entry.gui.StudsOffsetWorldSpace = Vector3.yAxis
		* (model:GetExtentsSize().Y + TEXT_GAP + entry.gui.Size.Y.Scale / 2)
	CreatureAnimator.add(model)
end

local function show(spot: OfferSpotConfig.Spot)
	local folder = Instance.new("Folder")
	folder.Name = `OfferSpot{spot.id}`
	local width = OfferSpotConfig.radius * 2
	local mark = EffectParts.new(spot.color, Enum.Material.SmoothPlastic, folder)
	mark.Name = "Mark"
	mark.Transparency = 1
	mark.CastShadow = false
	mark.Size = Vector3.new(width, 0.2, width)
	mark.Position = spot.position
	mark:SetAttribute("Shop", spot.id)
	mark:SetAttribute("Radius", OfferSpotConfig.radius)
	addAura(spot, folder)
	folder.Parent = Workspace
	local entry: Shown = { folder = folder, gui = addTexts(spot, mark), model = nil }
	entry.gui.StudsOffsetWorldSpace = Vector3.yAxis * 10
	shown[spot.id] = entry
	CollectionService:AddTag(mark, "ShopRing")
	task.spawn(addCreature, spot, entry)
end

local function hide(spot: OfferSpotConfig.Spot)
	local entry = shown[spot.id]
	if entry then
		shown[spot.id] = nil
		if entry.model then
			CreatureAnimator.remove(entry.model)
		end
		entry.gui:Destroy()
		entry.folder:Destroy()
	end
end

-- No tutorial ainda não dá para usar nenhum dos dois, e eles tirariam a atenção do caminho.
function OfferSpots.update(state: Types.PlayerState)
	local done = state.tutorialStep == "done"
	local spots = OfferSpotConfig.spots
	for spot, visible in {
		[spots.baihu] = done and not state.baihu.claimed,
		[spots.starter] = done and not state.starterPack,
	} do
		if visible and not shown[spot.id] then
			show(spot)
		elseif not visible then
			hide(spot)
		end
	end
end

return OfferSpots
