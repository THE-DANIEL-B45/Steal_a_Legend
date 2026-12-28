--!strict
-- O paraíso dos deuses atrás do rasgo da cena de entrada (EntranceRift), com profundidade: pérgula com uvas na
-- frente, escadaria e templo no meio, ilhas e montanhas ao longe. O lado da frente fica na sombra do sol do jogo,
-- então a luz e a distância são pintadas nas cores.
-- X para a direita de quem olha, Y para cima, Z negativo para o fundo. O espaço de X 0 a 90 e Z -90 a 20 é da mão de Zeus.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EntranceConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EntranceConfig"))

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local LOOK = EntranceConfig.paradise
local MATTE, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local BLOCK, BALL, CYLINDER = Enum.PartType.Block, Enum.PartType.Ball, Enum.PartType.Cylinder
local UPRIGHT = CFrame.Angles(0, 0, math.pi / 2) -- cilindro em pé
local SEA = LOOK.sea

export type Item = {
	part: BasePart,
	spot: Vector3,
	half: Vector3, -- metade do espaço que ocupa, nos eixos do rasgo
	size: number?, -- só nas nuvens: elas encolhem para caber no rasgo
	storm: boolean?, -- nuvem de onde sai o braço
	shown: number?, -- último tamanho aplicado
}

local EntranceParadise = {}

function EntranceParadise.build(frame: CFrame, parent: Instance): { Item }
	local random = Random.new(7) -- sempre o mesmo paraíso
	local items: { Item } = {}

	-- Quanto mais longe, mais perto da cor do ar.
	local function haze(color: Color3, z: number): Color3
		return color:Lerp(LOOK.air, math.clamp(-z / LOOK.farAway, 0, 1) ^ 0.9 * 0.8)
	end
	local function add(shape: Enum.PartType, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material?): Part
		local part = EffectParts.new(haze(color, cframe.Z), material or MATTE, parent)
		part.Shape = shape
		part.CastShadow = false
		part.Size = size
		part.CFrame = frame * cframe
		local right, up, back = cframe.RightVector:Abs(), cframe.UpVector:Abs(), cframe.LookVector:Abs()
		table.insert(items, {
			part = part,
			spot = cframe.Position,
			half = (right * size.X + up * size.Y + back * size.Z) / 2,
		})
		return part
	end
	local function block(size: Vector3, position: Vector3, color: Color3)
		return add(BLOCK, size, CFrame.new(position), color)
	end
	local function puff(size: number, position: Vector3, color: Color3): Item
		add(BALL, Vector3.one * size, CFrame.new(position), color)
		local item = items[#items]
		item.size = size
		return item
	end
	local function egg(size: Vector3, position: Vector3, color: Color3)
		local part = block(size, position, color)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	-- Nuvem: base na sombra, corpo claro e topo com luz do lado esquerdo.
	local function cloud(center: Vector3, width: number, lumps: number)
		for index = 1, lumps do
			local along = (index - 0.5) / lumps * 2 - 1
			local size = width * 0.42 * (1 - math.abs(along) * 0.55) * random:NextNumber(0.85, 1.15)
			local spot = center + Vector3.new(along * width * 0.42, size * 0.12, random:NextNumber(-0.1, 0.1) * width)
			puff(size, spot - Vector3.new(0, size * 0.22, size * 0.04), LOOK.cloudShade)
			puff(size * 0.94, spot + Vector3.new(0, size * 0.04, 0), LOOK.cloud)
			puff(size * 0.62, spot + Vector3.new(-size * 0.14, size * 0.24, size * 0.1), LOOK.cloudLight)
		end
	end
	-- Coluna com caneluras: luz à esquerda, sombra à direita. `flutes` = 0 para as distantes.
	local function column(base: Vector3, height: number, radius: number, flutes: number)
		local middle = base + Vector3.yAxis * height / 2
		add(CYLINDER, Vector3.new(height, radius * 2, radius * 2), CFrame.new(middle) * UPRIGHT, LOOK.marble)
		for index = -flutes, flutes do
			local side = index / math.max(flutes, 1)
			local angle = side * math.rad(72)
			local color = if side < 0 then LOOK.marble:Lerp(LOOK.marbleLight, -side) else LOOK.marble:Lerp(LOOK.marbleShade, side)
			add(
				CYLINDER,
				Vector3.new(height, radius * 0.5, radius * 0.5),
				CFrame.new(middle + Vector3.new(math.sin(angle), 0, math.cos(angle)) * radius * 0.93) * UPRIGHT,
				color
			)
		end
		block(Vector3.new(3.1, 0.55, 3.1) * radius, base + Vector3.yAxis * radius * 0.27, LOOK.marbleLight)
		block(Vector3.new(2.6, 0.45, 2.6) * radius, base + Vector3.yAxis * radius * 0.75, LOOK.marbleShade)
		local top = base + Vector3.yAxis * height
		block(Vector3.new(2.5, 0.35, 2.5) * radius, top - Vector3.yAxis * radius * 0.9, LOOK.gold)
		block(Vector3.new(2.6, 0.5, 2.6) * radius, top - Vector3.yAxis * radius * 0.5, LOOK.marbleShade)
		block(Vector3.new(3.2, 0.5, 3.2) * radius, top, LOOK.marbleLight)
		if flutes > 0 then
			for side = -1, 1, 2 do
				add(
					CYLINDER,
					Vector3.new(radius * 2.6, radius * 1.1, radius * 1.1),
					CFrame.new(top + Vector3.new(side * radius * 1.25, -radius * 0.5, 0)) * CFrame.Angles(0, math.pi / 2, 0),
					if side < 0 then LOOK.marbleLight else LOOK.marble
				)
			end
		end
	end
	local function grapes(top: Vector3, size: number)
		for row, count in { 3, 4, 3, 2, 1 } do
			for index = 1, count do
				local x = (index - (count + 1) / 2) * size * 0.82
				local spot = top + Vector3.new(x, -row * size * 0.72, random:NextNumber(-0.35, 0.35) * size)
				-- As da esquerda pegam mais luz.
				local shade = math.clamp(2 - math.floor(x / size + 0.5) + random:NextInteger(-1, 0), 1, 3)
				add(BALL, Vector3.one * size, CFrame.new(spot), LOOK.grape[shade])
			end
		end
		for side = -1, 1, 2 do
			add(
				BLOCK,
				Vector3.new(size * 1.7, size * 0.25, size * 1.3),
				CFrame.new(top + Vector3.new(side * size * 0.8, 0, size * 0.5)) * CFrame.Angles(0.8, side * 0.4, side * -0.5),
				if side < 0 then LOOK.leaf else LOOK.leafShade
			)
		end
	end
	local function leaves(from: Vector3, to: Vector3, count: number, size: number)
		for index = 0, count do
			local jitter = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-0.6, 0.6), random:NextNumber(-1, 1)) * size * 0.5
			add(
				BLOCK,
				Vector3.new(1, 0.7, 1) * size * random:NextNumber(0.8, 1.3),
				CFrame.new(from:Lerp(to, index / count) + jitter)
					* CFrame.Angles(random:NextNumber(0, 3), random:NextNumber(0, 3), random:NextNumber(0, 3)),
				if index % 3 == 0 then LOOK.leafShade else LOOK.leaf
			)
		end
	end
	local function cypress(base: Vector3, height: number)
		add(CYLINDER, Vector3.new(height * 0.2, 1, 1), CFrame.new(base + Vector3.yAxis * height * 0.1) * UPRIGHT, LOOK.wood)
		egg(Vector3.new(0.3, 0.9, 0.3) * height, base + Vector3.yAxis * height * 0.6, LOOK.leafShade)
		egg(Vector3.new(0.2, 0.78, 0.2) * height, base + Vector3.new(-0.05, 0.62, 0.06) * height, LOOK.leaf)
	end
	-- Templo completo: degraus, colunas em volta, frontão e telhado de ouro.
	local function temple(base: Vector3, width: number, depth: number, height: number, columns: number, detail: boolean)
		for step = 0, 2 do
			block(
				Vector3.new(width * (1.14 - step * 0.05), height * 0.05, depth * (1.14 - step * 0.05)),
				base + Vector3.yAxis * height * 0.05 * (step + 0.5),
				if step % 2 == 0 then LOOK.marble else LOOK.marbleLight
			)
		end
		local floor = base + Vector3.yAxis * height * 0.15
		local tall = height * 0.5
		-- Interior escuro, com brilho de ouro na porta: é o que dá fundo às colunas.
		block(Vector3.new(width * 0.74, tall, depth * 0.7), floor + Vector3.yAxis * tall / 2, LOOK.inside)
		block(Vector3.new(width * 0.17, tall * 0.72, 0.4), floor + Vector3.new(0, tall * 0.36, depth * 0.35), LOOK.gold)
		local radius = width / columns * 0.17
		for index = 1, columns do
			local x = ((index - 0.5) / columns - 0.5) * width * 1.02
			column(floor + Vector3.new(x, 0, depth * 0.46), tall, radius, if detail then 2 else 0)
		end
		for side = -1, 1, 2 do
			for index = 1, 3 do
				column(floor + Vector3.new(side * width * 0.425, 0, depth * (0.46 - index * 0.24)), tall, radius, 0)
			end
		end
		local top = floor + Vector3.yAxis * tall
		block(Vector3.new(width * 1.04, height * 0.07, depth), top + Vector3.yAxis * height * 0.035, LOOK.marbleLight)
		block(Vector3.new(width * 1.06, height * 0.02, depth * 1.02), top + Vector3.yAxis * height * 0.08, LOOK.gold)
		-- Frontão: fileiras cada vez mais curtas, com as duas águas do telhado por cima.
		local roof = top + Vector3.yAxis * height * 0.09
		local peak = height * 0.24
		for row = 0, 5 do
			block(
				Vector3.new(width * (1 - row / 6) * 0.96, peak / 6, depth * 0.9),
				roof + Vector3.yAxis * peak * (row + 0.5) / 6,
				LOOK.marbleShade:Lerp(LOOK.marble, row / 5)
			)
		end
		local slope = math.atan2(peak, width / 2)
		local length = math.sqrt(peak ^ 2 + (width / 2) ^ 2) * 1.08
		for side = -1, 1, 2 do
			add(
				BLOCK,
				Vector3.new(length, height * 0.045, depth * 1.04),
				CFrame.new(roof + Vector3.new(side * width * 0.265, peak * 0.52, 0)) * CFrame.Angles(0, 0, -side * slope),
				if side < 0 then LOOK.goldLight else LOOK.gold
			)
			add(BALL, Vector3.one * height * 0.07, CFrame.new(roof + Vector3.new(side * width * 0.52, height * 0.03, depth * 0.5)), LOOK.goldLight)
		end
		add(BALL, Vector3.one * height * 0.1, CFrame.new(roof + Vector3.new(0, peak * 1.12, depth * 0.5)), LOOK.goldLight)
		if detail then
			-- Um sol de ouro no frontão.
			add(CYLINDER, Vector3.new(0.5, peak * 0.42, peak * 0.42), CFrame.new(roof + Vector3.new(0, peak * 0.38, depth * 0.46)) * CFrame.Angles(0, math.pi / 2, 0), LOOK.goldLight)
		end
	end
	-- Ilha que flutua, com rocha embaixo, um templo e uma cascata.
	local function island(center: Vector3, width: number)
		egg(Vector3.new(width, width * 0.2, width * 0.7), center, LOOK.leaf)
		for layer = 1, 4 do
			egg(
				Vector3.new(1 - layer * 0.17, 0.26, 0.7 - layer * 0.12) * width,
				center - Vector3.new(layer * width * 0.015, layer * width * 0.12, 0),
				if layer % 2 == 0 then LOOK.rockShade else LOOK.rock
			)
		end
		temple(center + Vector3.new(width * 0.08, width * 0.07, 0), width * 0.42, width * 0.3, width * 0.36, 4, false)
		cypress(center + Vector3.new(-width * 0.27, width * 0.06, width * 0.12), width * 0.3)
		cypress(center + Vector3.new(-width * 0.38, width * 0.03, width * 0.05), width * 0.22)
		local fall = Vector3.new(-width * 0.14, -width * 0.42, width * 0.36)
		block(Vector3.new(width * 0.09, width * 0.8, 0.5), center + fall, LOOK.water)
		block(Vector3.new(width * 0.035, width * 0.76, 0.6), center + fall + Vector3.new(-width * 0.015, 0, 0.2), LOOK.cloudLight)
		cloud(center + Vector3.new(-width * 0.1, -width * 0.85, width * 0.3), width * 0.55, 4)
	end
	-- Montanha facetada: uma face clara, uma na sombra e o pico com neve.
	local function mountain(base: Vector3, width: number, height: number)
		for row = 0, 8 do
			local low = row / 9
			for side = -1, 1, 2 do
				local color = if row >= 6 then LOOK.cloudLight else LOOK.mountain
				if side > 0 then
					color = color:Lerp(LOOK.mountainShade, 0.5)
				end
				local half = width / 2 * (1 - low)
				local wedge = Instance.new("WedgePart")
				wedge.Anchored, wedge.CanCollide, wedge.CanQuery, wedge.CanTouch = true, false, false, false
				wedge.CastShadow = false
				wedge.Material = MATTE
				wedge.Color = haze(color, base.Z)
				-- Só a ponta de cada fileira é inclinada; o meio é um bloco.
				local tip = width / 2 / 9
				wedge.Size = Vector3.new(6, height / 9, tip)
				local spot = base + Vector3.new(side * (half - tip / 2), (low + 0.5 / 9) * height, 0)
				wedge.CFrame = frame * CFrame.new(spot) * CFrame.Angles(0, -side * math.pi / 2, 0)
				wedge.Parent = parent
				table.insert(items, { part = wedge, spot = spot, half = Vector3.new(tip, height / 9, 6) / 2 })
				if half > tip then
					local wide = half - tip
					add(BLOCK, Vector3.new(wide, height / 9, 6), CFrame.new(base + Vector3.new(side * wide / 2, (low + 0.5 / 9) * height, 0)), color)
				end
			end
		end
	end

	-- Ao longe: o sol e as montanhas do Olimpo.
	add(BALL, Vector3.one * 62, CFrame.new(-46, 70, -290), LOOK.sun, NEON)
	mountain(Vector3.new(-118, SEA - 6, -280), 130, 78)
	mountain(Vector3.new(112, SEA - 6, -284), 150, 96)
	mountain(Vector3.new(36, SEA - 6, -276), 110, 58)
	mountain(Vector3.new(-48, SEA - 6, -270), 90, 46)

	-- Ilhas.
	island(Vector3.new(84, 34, -175), 46)
	island(Vector3.new(-112, 38, -190), 50)
	island(Vector3.new(38, 48, -235), 34)

	-- Templo principal, no alto de uma escadaria com corrimão de ouro.
	temple(Vector3.new(-4, -4, -138), 54, 40, 48, 6, true)
	for step = 0, 11 do
		local z, y = -62 - step * 4.4, SEA + 0.6 + step * 0.95
		block(Vector3.new(20 - step * 0.2, 2.4, 4.6), Vector3.new(-4, y - 0.9, z), if step % 2 == 0 then LOOK.marbleLight else LOOK.marble)
		block(Vector3.new(20 - step * 0.2, 0.35, 0.5), Vector3.new(-4, y + 0.35, z + 2.2), LOOK.marbleShade)
		for side = -1, 1, 2 do
			block(Vector3.new(1.6, 3.6, 4.7), Vector3.new(-4 + side * (10.6 - step * 0.1), y + 0.2, z), if side < 0 then LOOK.marble else LOOK.marbleShade)
			if step % 3 == 0 then
				add(BALL, Vector3.one * 2.3, CFrame.new(-4 + side * (10.6 - step * 0.1), y + 3, z), LOOK.goldLight)
			end
		end
	end
	for index, z in { -74, -92, -110 } do
		cypress(Vector3.new(-21 - index, SEA + index * 2, z), 19)
		cypress(Vector3.new(15 + index * 2, SEA + index * 2, z - 14), 19)
	end

	-- Pérgula com parreira, em perspectiva: três pares de colunas que vão para o fundo.
	local top = 13
	for row, z in { -24, -42, -60 } do
		column(Vector3.new(-43, SEA, z), top - SEA, 1.7, 3)
		column(Vector3.new(-27, SEA, z), top - SEA, 1.7, 3)
		block(Vector3.new(23, 1.6, 2), Vector3.new(-35, top + 2.6, z), LOOK.marbleLight)
		block(Vector3.new(23.4, 0.5, 2.3), Vector3.new(-35, top + 3.6, z), LOOK.gold)
		leaves(Vector3.new(-46, top + 4, z + 1), Vector3.new(-24, top + 3.6, z + 1), 16, 1.9)
		grapes(Vector3.new(-38.5, top + 1.6, z + 1.5), 1.5)
		grapes(Vector3.new(-32, top + 1.8, z + 1.5), 1.75)
		if row < 3 then
			grapes(Vector3.new(-35, top + 1.4, z - 9), 1.5)
		end
	end
	for _, x in { -43, -27 } do
		block(Vector3.new(1.6, 1.6, 40), Vector3.new(x, top + 1.2, -42), LOOK.marble)
		leaves(Vector3.new(x, top + 2.6, -24), Vector3.new(x, top + 2.6, -60), 18, 1.9)
	end
	-- Parreira que sobe na coluna da frente.
	for index = 0, 20 do
		local angle = index * 0.8
		local spot = Vector3.new(-27 + math.sin(angle) * 2, SEA + 2 + index * 1.35, -24 + math.cos(angle) * 2)
		leaves(spot, spot, 1, 1.3)
	end
	block(Vector3.new(26, 1.6, 46), Vector3.new(-35, SEA + 0.2, -42), LOOK.marble)

	-- Taça de ouro transbordando de uvas, bem na frente.
	local bowl = Vector3.new(25, SEA - 2, -4)
	add(CYLINDER, Vector3.new(1, 6, 6), CFrame.new(bowl) * UPRIGHT, LOOK.gold)
	add(CYLINDER, Vector3.new(3, 1.8, 1.8), CFrame.new(bowl + Vector3.yAxis * 1.8) * UPRIGHT, LOOK.goldLight)
	egg(Vector3.new(10, 5, 10), bowl + Vector3.yAxis * 4.4, LOOK.gold)
	add(CYLINDER, Vector3.new(0.8, 10.4, 10.4), CFrame.new(bowl + Vector3.yAxis * 5.4) * UPRIGHT, LOOK.goldLight)
	for index = 0, 15 do
		local angle, out = index * 2.4, math.sqrt(index / 15) * 3.8
		local spot = bowl + Vector3.new(math.sin(angle) * out, 7.2 - out * 0.35, math.cos(angle) * out)
		add(BALL, Vector3.one * 2.1, CFrame.new(spot), LOOK.grape[index % 3 + 1])
	end

	-- Mar de nuvens, em fileiras até o horizonte.
	for row, z in { -10, -22, -36, -52, -72, -96, -126, -164, -212 } do
		local half = 62 + -z * 0.72
		local count = 9 + math.floor(row / 2)
		for index = 1, count do
			local x = ((index - 0.5) / count * 2 - 1) * half + random:NextNumber(-3, 3)
			local size = half * 2 / count * random:NextNumber(0.95, 1.3)
			local spot = Vector3.new(x, SEA - size * 0.36 + random:NextNumber(-0.5, 0.8), z)
			puff(size, spot, LOOK.cloudShade)
			puff(size * 0.8, spot + Vector3.new(size * 0.1, size * 0.17, size * 0.08), LOOK.cloud)
			puff(size * 0.5, spot + Vector3.new(-size * 0.16, size * 0.34, size * 0.1), LOOK.cloudLight)
		end
	end
	-- Nuvens soltas, em várias distâncias.
	cloud(Vector3.new(4, 27, -70), 20, 5)
	cloud(Vector3.new(-62, 40, -150), 34, 5)
	cloud(Vector3.new(34, 62, -200), 44, 6)
	cloud(Vector3.new(-14, 74, -230), 36, 5)
	cloud(Vector3.new(96, 12, -140), 34, 5)

	-- Luz quente na frente das colunas e das nuvens.
	for _, spot in LOOK.lamps do
		local lamp = Instance.new("Attachment")
		local holder = EffectParts.new(LOOK.sun, MATTE, parent)
		holder.Transparency = 1
		holder.Size = Vector3.one
		holder.CFrame = frame * CFrame.new(spot)
		lamp.Parent = holder
		local light = Instance.new("PointLight")
		light.Color = LOOK.lampColor
		light.Range = 60
		light.Brightness = LOOK.lampBrightness
		light.Parent = lamp
	end

	-- Nuvem escura de onde sai o braço de Zeus: cresce na hora.
	for index = 1, 26 do
		local angle = index * 2.4
		local out = math.sqrt(index / 26)
		local spot = LOOK.stormCenter + Vector3.new(math.cos(angle) * out * 25, math.sin(angle) * out * 17, random:NextNumber(-9, 7) - out * 5)
		local size = 19 * (1.15 - out * 0.45)
		for layer, color in { LOOK.stormShade, LOOK.storm } do
			local item = puff(size * (1.1 - layer * 0.12), spot + Vector3.new(-1.2, 1.8, 0.9) * (layer - 1) * 1.6, color)
			item.storm = true
		end
	end
	return items
end

return EntranceParadise
