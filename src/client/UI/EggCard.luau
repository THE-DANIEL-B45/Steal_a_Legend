--!strict
-- Quadro de um ovo, acima da barra de itens: o que pode sair dele, com que chance, e em quanto tempo abre.
-- Baixo e largo de propósito: no celular não pode chegar ao meio da tela.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EggConfig = require(Shared.Config.EggConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local Label = require(Shared.Label)
local NameTagConfig = require(Shared.Config.NameTagConfig)
local Types = require(Shared.Types)

local MenuKit = require(script.Parent:WaitForChild("MenuKit"))

local CHIP = Vector2.new(92, 60)
local GAP = 6
local PADDING = 12
local HEADER = 38

-- A largura do ovo com mais raridades possíveis: mais que isso encosta no botão de pular dos celulares pequenos.
local most = 0
for _, eggs in EggConfig.contents do
	for _, percents in eggs do
		local count = 0
		for _, percent in percents do
			count += if percent > 0 then 1 else 0
		end
		most = math.max(most, count)
	end
end
local SIZE = Vector2.new(PADDING * 2 + most * (CHIP.X + GAP) - GAP, PADDING * 2 + HEADER + CHIP.Y)

type Chip = { plate: Frame, percent: TextLabel }
export type Card = { frame: Frame, show: (egg: Types.Egg, seconds: number) -> () }

local EggCard = {}

function EggCard.create(parent: Instance): Card
	local frame = MenuKit.plate(parent, { name = "EggCard", size = SIZE, theme = "night" })
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.ZIndex = 20
	frame.Visible = false
	local half = SIZE.X / 2 - PADDING
	local title = MenuKit.text(frame, "", {
		name = "Title",
		size = Vector2.new(half, HEADER - 6),
		at = Vector2.new(PADDING, 8),
		max = 28,
		align = Enum.TextXAlignment.Left,
	})
	local time = MenuKit.text(frame, "", {
		name = "Time",
		size = Vector2.new(half, HEADER - 6),
		at = Vector2.new(SIZE.X / 2, 8),
		max = 24,
		align = Enum.TextXAlignment.Right,
	})

	local chips: { [string]: Chip } = {}
	for _, rarity in EggConfig.rarities do
		local plate = MenuKit.plate(frame, {
			name = rarity.id,
			size = CHIP,
			theme = MenuKit.rarityThemes[rarity.id],
			studs = false,
			corner = 9,
			outline = 3,
		})
		MenuKit.text(plate, Label.of(rarity.id), { size = Vector2.new(CHIP.X - 8, 24), at = Vector2.new(4, 4), max = 21 })
		local percent = MenuKit.text(plate, "", { name = "Percent", size = Vector2.new(CHIP.X - 8, 32), at = Vector2.new(4, 27), max = 28 })
		chips[rarity.id] = { plate = plate, percent = percent }
	end

	local function show(egg: Types.Egg, seconds: number)
		title.Text = Label.egg(egg.rarity)
		title.TextColor3 = NameTagConfig.rarities[egg.rarity][1]
		time.Text = `Opens in {Format.duration(seconds)}`
		local odds = Formulas.eggOdds(egg)
		for _, chip in chips do
			chip.plate.Visible = false
		end
		-- As que não podem sair não aparecem; as outras ficam no centro.
		local width = #odds * (CHIP.X + GAP) - GAP
		for index, option in odds do
			local chip = chips[option.id]
			chip.percent.Text = Format.percent(option.chance)
			chip.plate.Position = UDim2.fromOffset((SIZE.X - width) / 2 + (index - 1) * (CHIP.X + GAP), PADDING + HEADER)
			chip.plate.Visible = true
		end
	end
	return { frame = frame, show = show }
end

return EggCard
