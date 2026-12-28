--!strict
-- Penhascos em degraus no lugar de paredes lisas. Sempre iguais: o sorteio parte de CliffConfig.seed.
--
-- `frame` fica no pé da parede, no meio dela: X ao longo da parede, Z positivo para dentro da rocha.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CliffConfig = require(ReplicatedStorage.Shared.Config.CliffConfig)
local Flora = require(script.Parent.Flora)

local BARRIER_THICKNESS = 4
local SINK = 2 -- quanto cada degrau entra no de baixo
local WATER = Color3.fromRGB(70, 196, 250)
local WATER_LIGHT = Color3.fromRGB(176, 234, 255)
local FOAM = Color3.fromRGB(240, 252, 255)

-- Ponta do trecho que faz uma quina para fora: os degraus de cima começam mais longe dela.
-- `side` é -1 ou 1 (ponta do X negativo ou positivo) e `gap`, um recuo a mais.
export type Corner = { side: number, gap: number }
-- Sem plantas no pé da parede e, com `ledges`, também nos degraus.
export type Clear = { position: Vector3, radius: number, ledges: boolean? }

local Cliffs = {}

local random = Random.new(CliffConfig.seed)
local tops: { { number } } = {} -- x, z, giro, largura, fundo e altura de cada degrau

local function between(range: { number }): number
	return random:NextNumber(range[1], range[2])
end

local function pick<T>(list: { T }): T
	return list[random:NextInteger(1, #list)]
end

-- `cframe` é o centro do bloco.
local function part(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, solid: boolean): Part
	local item = Instance.new("Part")
	item.Name = name
	item.Anchored = true
	item.CanTouch = false
	item.CanCollide = solid -- as rochas seguram a câmera
	item.CanQuery = solid
	item.CastShadow = solid
	item.Size = size
	item.CFrame = cframe
	item.Color = color
	item.Material = Enum.Material.SmoothPlastic
	item.Parent = parent
	return item
end

local function round(value: number): number
	return math.round(value * 100) / 100
end

local function isClear(position: Vector3, clear: { Clear }?, onLedge: boolean): boolean
	local flat = position * Vector3.new(1, 0, 1)
	for _, zone in clear or {} do
		if (zone.ledges or not onLedge) and (zone.position - flat).Magnitude < zone.radius then
			return false
		end
	end
	return true
end

local function buildColumn(folder: Instance, frame: CFrame, theme: CliffConfig.Theme, tier: number, x: number, width: number, clear: { Clear }?)
	local tiers = CliffConfig.tiers
	local step, above = tiers[tier], tiers[tier + 1]
	local bottom = if tier == 1 then -1 else tiers[tier - 1].top - CliffConfig.topJitter - SINK
	local top = step.top + random:NextNumber(-1, 1) * CliffConfig.topJitter
	local depth = (if above then above.setback + 4 else CliffConfig.depth) - step.setback
	local turn = math.rad(random:NextNumber(-1, 1) * CliffConfig.turnDegrees)
	-- O canto da frente nunca passa do pé da parede.
	local front = step.setback + random:NextNumber(0, CliffConfig.frontJitter) + math.sin(math.abs(turn)) * width / 2
	local column = frame * CFrame.new(x, 0, front) * CFrame.Angles(0, turn, 0)
	local color = pick(theme.rock)
	part(
		folder,
		"Rock",
		Vector3.new(width + 1, top - bottom, depth),
		column * CFrame.new(0, (top + bottom) / 2, depth / 2),
		color,
		true
	)

	-- Manchas de terra e pedras encravadas.
	for _ = 1, CliffConfig.stones do
		if random:NextNumber() > CliffConfig.stoneChance then
			continue
		end
		local size = Vector3.new(random:NextNumber(2, 5), random:NextNumber(1.5, 3.5), 1.6)
		local limit = math.max(0, (width - size.X) / 2)
		local low = if tier == 1 then 2 else tiers[tier - 1].top + 3
		local spot = column * CFrame.new(random:NextNumber(-limit, limit), random:NextNumber(low, top - 4), 0.5)
		local stoneColor = if random:NextNumber() < 0.3 then theme.stone else pick(theme.rock)
		part(folder, "Stone", size, spot, stoneColor, false)
	end

	local capHeight, overhang = between(CliffConfig.capHeight), CliffConfig.capOverhang
	local capColor = pick(theme.cap)
	part(
		folder,
		"Cap",
		Vector3.new(width + 1.4, capHeight, depth + overhang),
		column * CFrame.new(0, top + capHeight / 2 - 0.4, (depth - overhang) / 2),
		capColor,
		false
	)
	local middle = column * CFrame.new(0, 0, (depth - overhang) / 2)
	local _, yaw = middle:ToOrientation()
	table.insert(tops, {
		round(middle.X),
		round(middle.Z),
		round(yaw),
		round(width + 1.4),
		round(depth + overhang),
		round(top + capHeight - 0.4),
	})
	for _ = 1, random:NextInteger(1, CliffConfig.drips) do
		local size = Vector3.new(random:NextNumber(1, 2.8), between(CliffConfig.dripLength), overhang + 0.3)
		local limit = (width - size.X) / 2
		local spot = CFrame.new(random:NextNumber(-limit, limit), top - 0.3 - size.Y / 2, 0.2 - size.Z / 2)
		part(folder, "Drip", size, column * spot, capColor, false)
	end

	local ground = column * CFrame.new(0, top + capHeight - 0.5, 0)
	if above then
		if random:NextNumber() < CliffConfig.ledgeChance then
			local spot = ground * CFrame.new(random:NextNumber(-0.3, 0.3) * width, 0, 2.4)
			local kind, size = pick(theme.bushes), random:NextNumber(4, 6.5)
			if isClear(spot.Position, clear, true) then
				Flora.build(kind, folder, spot, size, theme, random)
			end
		end
	elseif random:NextNumber() < CliffConfig.treeChance then
		local spot = ground * CFrame.new(random:NextNumber(-0.2, 0.2) * width, 0, random:NextNumber(3.5, 7))
		local kind, size = pick(theme.trees), random:NextNumber(11, 17)
		if isClear(spot.Position, clear, true) then
			Flora.build(kind, folder, spot, size, theme, random)
		end
	end
end

function Cliffs.build(parent: Instance, name: string, frame: CFrame, length: number, theme: CliffConfig.Theme, clear: { Clear }?, corner: Corner?)
	local folder = Instance.new("Folder")
	folder.Name = name
	local barrier = part(
		folder,
		"Barrier",
		Vector3.new(length, CliffConfig.barrierHeight, BARRIER_THICKNESS),
		frame * CFrame.new(0, CliffConfig.barrierHeight / 2, BARRIER_THICKNESS / 2),
		theme.core,
		true
	)
	barrier.Transparency = 1
	barrier.CastShadow = false
	barrier.CanQuery = false

	for tier, step in CliffConfig.tiers do
		local front = step.setback + CliffConfig.frontJitter + 1.5
		local height = step.top - CliffConfig.topJitter - 0.5
		local first, last = -length / 2, length / 2
		if corner then
			local inset = step.setback + corner.gap
			first += if corner.side < 0 then inset else 0
			last -= if corner.side > 0 then inset else 0
		end
		-- Na quina, o fundo fica atrás do relevo.
		local coreFirst = first + (if corner and corner.side < 0 then 2 else 0)
		local coreLast = last - (if corner and corner.side > 0 then 2 else 0)
		local core = part(
			folder,
			"Core",
			Vector3.new(coreLast - coreFirst, height, CliffConfig.depth - front),
			frame * CFrame.new((coreFirst + coreLast) / 2, height / 2, (CliffConfig.depth + front) / 2),
			theme.core,
			true
		)
		core.CastShadow = false

		local x = first
		while x < last - 0.01 do
			local width = between(CliffConfig.columnWidth)
			local left = last - x
			if left - width < CliffConfig.columnWidth[1] then
				width = if left > CliffConfig.columnWidth[2] then left / 2 else left
			end
			buildColumn(folder, frame, theme, tier, x + width / 2, width, clear)
			if tier == 1 and random:NextNumber() < (theme.footChance or CliffConfig.footChance) then
				local spot = frame * CFrame.new(x + width / 2, 0, -0.6)
				if isClear(spot.Position, clear, false) then
					Flora.build(pick(theme.bushes), folder, spot, random:NextNumber(3.5, 5), theme, random)
				end
			end
			x += width
		end
	end
	folder.Parent = parent
end

-- Um bloco de água por degrau, com um laguinho raso no pé. `frame` fica no pé da parede, no meio da queda.
function Cliffs.buildWaterfall(parent: Instance, frame: CFrame, theme: CliffConfig.Theme)
	local folder = Instance.new("Folder")
	folder.Name = "Waterfall"
	local tiers, width = CliffConfig.tiers, CliffConfig.waterfallWidth
	for tier, step in tiers do
		local above = tiers[tier + 1]
		local bottom = if tier == 1 then 0 else tiers[tier - 1].top
		local top = step.top + CliffConfig.topJitter + CliffConfig.capHeight[2]
		local front = step.setback - 1.3
		local back = if above then above.setback else CliffConfig.depth
		local center = frame * CFrame.new(0, (top + bottom) / 2, (front + back) / 2)
		part(folder, "Water", Vector3.new(width, top - bottom, back - front), center, WATER, false)
		for stripe = -1, 1 do
			local size = Vector3.new(random:NextNumber(0.8, 1.6), top - bottom + 0.1, 0.4)
			local spot = CFrame.new(stripe * width * 0.3, (top + bottom) / 2, front)
			part(folder, "WaterStripe", size, frame * spot, WATER_LIGHT, false)
		end
		for index = -2, 2 do
			local size = Vector3.one * random:NextNumber(1.8, 3)
			local lift = if tier == 1 then 0.3 else CliffConfig.topJitter + CliffConfig.capHeight[2] + 0.3
			local spot = CFrame.new(index * width / 5, bottom + lift, front - 0.4) * CFrame.Angles(index, index * 2, 0)
			part(folder, "Foam", size, frame * spot, FOAM, false)
		end
	end

	local pond = Vector3.new(width + 8, 0.3, 9)
	part(folder, "Pond", pond, frame * CFrame.new(0, 0, -pond.Z / 2), WATER, false)
	local rim = 14
	for index = 0, rim do
		local angle = math.pi * index / rim
		local spot = CFrame.new(math.cos(angle) * pond.X * 0.54, 0, -math.sin(angle) * pond.Z * 1.05)
		Flora.build("rock", folder, frame * spot, random:NextNumber(3, 4.6), theme, random)
	end

	local mist = Instance.new("ParticleEmitter")
	mist.Color = ColorSequence.new(FOAM)
	mist.Size = NumberSequence.new(1, 3.5)
	mist.Transparency = NumberSequence.new(0.5, 1)
	mist.Lifetime = NumberRange.new(1, 1.8)
	mist.Rate = 10
	mist.Speed = NumberRange.new(2, 4)
	mist.SpreadAngle = Vector2.new(40, 40)
	local source = part(folder, "Mist", Vector3.new(width, 0.5, 1), frame * CFrame.new(0, 0.5, -1.8), WATER, false)
	source.Transparency = 1
	mist.Parent = source
	folder.Parent = parent
end

-- A altura de cada degrau já montado.
function Cliffs.encodeTops(): string
	return HttpService:JSONEncode(tops)
end

-- Para client/Life apoiar os enfeites nos degraus. Depois de todos os penhascos.
function Cliffs.publishTops()
	local value = Instance.new("StringValue")
	value.Name = "CliffTops"
	value.Value = Cliffs.encodeTops()
	value.Parent = ReplicatedStorage
end

return Cliffs
