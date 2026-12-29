--!strict
-- Forja Vulcânica: a oficina de Hefesto dentro do vulcão. As quantidades, cores e velocidades ficam em Config/Places/Forge.
local Arches = require(script.Parent.Parent:WaitForChild("Arches"))
local Behaviors = require(script.Parent.Parent:WaitForChild("Behaviors"))
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Props = require(script.Parent.Parent:WaitForChild("Props"))

local piece = Kit.piece
local rgb = Color3.fromRGB
local LENGTH = Kit.length
local SEGMENT = 4.5 -- comprimento de cada trecho dos rios
local CIRCLE = "rbxasset://textures/whiteCircle.png"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"

type Flow = { part: BasePart, along: number } -- `along`: studs correnteza abaixo

local Forge = {}

local random = Random.new() -- só do movimento

local function between(range: { number }): number
	return random:NextNumber(range[1], range[2])
end

local function turnX(degrees: number): CFrame
	return CFrame.Angles(math.rad(degrees), 0, 0)
end

local function turnZ(degrees: number): CFrame
	return CFrame.Angles(0, 0, math.rad(degrees))
end

local function smooth(value: number): number
	local x = math.clamp(value, 0, 1)
	return x * x * (3 - 2 * x)
end

local function fade(peak: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, peak),
		NumberSequenceKeypoint.new(0.7, peak),
		NumberSequenceKeypoint.new(1, 1),
	})
end

-- Encostado na parede da esquerda (-1) ou da direita (1), virado para o corredor.
local function atWall(kit: Kit.Kit, side: number, x: number, z: number): CFrame
	return kit:at(side * x, 0, z, side * 90)
end

local function sparks(kit: Kit.Kit, cframe: CFrame, size: number, speed: number): ParticleEmitter
	return kit:emitter(cframe, Vector3.one * 0.4, {
		Texture = CIRCLE,
		Color = ColorSequence.new(rgb(255, 200, 70), rgb(255, 90, 10)),
		LightEmission = 0.2,
		Size = NumberSequence.new(size, 0),
		Lifetime = NumberRange.new(0.35, 0.7),
		Speed = NumberRange.new(speed * 0.5, speed),
		SpreadAngle = Vector2.new(55, 55),
		Acceleration = Vector3.new(0, -30, 0),
	})
end

-- Solta partículas de uma vez em outro ponto.
local function burst(emitter: ParticleEmitter, position: Vector3, count: number)
	(emitter.Parent :: BasePart).CFrame = CFrame.new(position)
	emitter:Emit(count)
end

---------------------------------------------------------------- chão

local function buildSlabs(kit: Kit.Kit, colors: any)
	local rows = 10
	local length = LENGTH / rows
	for row = 1, rows do
		for column = -4, 4 do
			kit:build(
				{ piece(13.4, 0.12, length - 0.7, 0, 0, 0, kit:pick(colors.slabs)) },
				kit:at(column * 14, if (row + column) % 2 == 0 then 0 else -0.02, -(row - 0.5) * length)
			)
		end
	end
end

local function buildFloorDetails(kit: Kit.Kit, config: any)
	local colors = config.colors
	for _, spot in config.pebbles do
		kit:build(Props.pebbles(kit:pick({ colors.basalt, colors.basaltLight })), kit:at(spot[1], 0, spot[2], kit:between(0, 360)), 1, true)
	end
	local function crack(x: number, z: number)
		kit:build({
			piece(2.6, 0.18, 0.3, 0, 0, 0, colors.lava, { neon = true }),
			piece(2, 0.18, 0.26, 1.9, 0, -0.62, colors.lava, { neon = true, turn = Vector3.new(0, 40, 0) }),
		}, kit:at(x, 0, z, kit:between(0, 360)), kit:between(0.8, 1.4), true)
	end
	for _, spot in config.cracks do
		crack(spot[1], spot[2])
	end
end

local function riverX(river: { number }, z: number): number
	local place = math.clamp(-z / 9, 0, #river - 1.001)
	local index = math.floor(place)
	return river[index + 1] + (river[index + 2] - river[index + 1]) * (place - index)
end

local function buildRivers(kit: Kit.Kit, config: any, flows: { Flow })
	local colors, rivers = config.colors, config.rivers
	local plate: Kit.Design = { pieces = { piece(1.7, 0.1, 1.1, 0, 0.14, 0, colors.plate, { neon = true }) } }
	for index = 1, 2 do
		local river = rivers[index]
		for step = 1, LENGTH / SEGMENT do
			local z = -(step - 0.5) * SEGMENT
			-- As beiras desiguais dão o desenho em degraus.
			local width = rivers.width + kit:between(-0.8, 0.8)
			local parts = kit:build({
				piece(width, 0.22, SEGMENT, 0, 0, 0, colors.crust, { neon = true }),
				piece(rivers.core + kit:between(-0.5, 0.5), 0.3, SEGMENT, kit:between(-0.4, 0.4), 0, 0, colors.lava, { neon = true }),
			}, kit:at(math.round(riverX(river, z)), 0, z))
			table.insert(flows, { part = parts[2], along = LENGTH + z })
		end
		for number = 1, rivers.plates do
			local rig = kit:rig(plate, kit:between(0.8, 1.25))
			local start, offset = (number - kit:between(0.1, 0.6)) / rivers.plates * LENGTH, kit:between(-0.9, 0.9)
			kit:move(rig, function(_, context)
				local along = (start + context.time * rivers.speed) % LENGTH
				-- Afunda nas duas pontas do rio, para não sumir de repente.
				local sink = 0.3 * (1 - math.clamp(math.min(along, LENGTH - along) / 2, 0, 1))
				rig.pose(kit:at(riverX(river, along - LENGTH) + offset, -sink, along - LENGTH))
			end)
		end
	end
end

-- Um clarão que corre pela lava, na direção da correnteza.
local function runLava(kit: Kit.Kit, config: any, flows: { Flow })
	local cold, hot = config.colors.lava, config.colors.lavaHot
	local waited = 0
	kit:move(nil, function(dt, context)
		waited += dt
		if waited < 0.1 then
			return
		end
		waited = 0
		for _, flow in flows do
			local wave = math.sin((context.time * config.pulse.rate - flow.along / config.pulse.wave) * math.pi * 2)
			flow.part.Color = cold:Lerp(hot, 0.5 + 0.5 * wave)
		end
	end)
end

local function buildSeal(kit: Kit.Kit, colors: any)
	local pieces = {
		piece(1.3, 0.28, 7, 0, 0, 0.6, colors.bronze),
		piece(5, 0.32, 2.4, 0, 0, -2.6, colors.bronze),
		piece(3.4, 0.36, 1, 0, 0, -2.6, colors.gold),
	}
	for index = 1, 8 do
		local spot = CFrame.Angles(0, math.rad(index * 45), 0) * CFrame.new(0, 0, -6.6)
		table.insert(pieces, {
			size = Vector3.new(4.9, if index % 2 == 0 then 0.22 else 0.28, 1.8),
			at = spot,
			color = if index % 2 == 0 then colors.iron else colors.basaltLight,
			extra = {},
		})
	end
	kit:build(pieces, kit:at(0, 0, -30, 25))
end

-- Lava em faixas escalonadas, com uma beira de pedras.
local function buildPool(kit: Kit.Kit, config: any, flows: { Flow })
	local colors = config.colors
	local center = kit:at(config.pool.x, 0, config.pool.z)
	for index, width in { 6, 10, 12, 10, 6 } do
		local parts = kit:build({
			piece(width + 1.6, 0.24, if index == 1 or index == 5 then 3.4 else 2.6, 0, 0, 0, colors.crust, { neon = true }),
			piece(width - 0.4, 0.32, 2.6, 0, 0, 0, colors.lava, { neon = true }),
		}, center * CFrame.new(0, 0, (index - 3) * 2.6))
		table.insert(flows, { part = parts[2], along = index * 5 })
	end
	for index = 1, 9 do
		local angle = index / 9 * math.pi * 2
		local size = kit:between(1, 1.7)
		kit:build(
			{ piece(1.3, 0.8, 1, 0, 0.2, 0, kit:pick({ colors.basalt, colors.basaltLight })) },
			center * CFrame.new(math.cos(angle) * 7.3, 0, math.sin(angle) * 7.6) * CFrame.Angles(0.1, angle * 3, 0.1),
			size,
			true
		)
	end
end

---------------------------------------------------------------- enfeites

local function buildPortal(kit: Kit.Kit, colors: any, side: number)
	local base = kit:at(side * 80.3, 0, -5)
	local pieces = {
		piece(6.4, 3, 6.4, 0, 1.5, 0, colors.basaltLight),
		piece(4.4, 10, 4.4, 0, 7, 0, colors.basalt, { turn = Vector3.new(0, 6, 0) }),
		piece(4.2, 10, 4.2, 0, 16, 0, colors.basaltLight, { turn = Vector3.new(0, -7, 0) }),
		piece(4.4, 10, 4.4, 0, 26, 0, colors.basalt, { turn = Vector3.new(0, 5, 0) }),
		piece(5.4, 1, 5.4, 0, 3.6, 0, colors.bronze),
		piece(5.2, 1, 5.2, 0, 11.6, 0, colors.bronze),
		piece(5.2, 1, 5.2, 0, 20.6, 0, colors.bronze),
		piece(6.4, 1.4, 6.4, 0, 31.4, 0, colors.bronze),
		piece(5, 1.6, 5, 0, 32.8, 0, colors.iron),
		piece(4, 0.3, 4, 0, 33.7, 0, colors.lavaHot, { neon = true }),
		piece(0.6, 5.6, 0.3, -0.7, 7.6, 2.4, colors.lava, { neon = true }),
		piece(0.6, 3, 0.3, 0.1, 6, 2.4, colors.lava, { neon = true }),
		piece(0.6, 5.4, 0.3, 0.5, 16, 2.4, colors.lava, { neon = true }),
		piece(0.3, 5, 0.6, -side * 2.4, 16, -0.4, colors.lava, { neon = true }),
		piece(0.3, 5, 0.6, -side * 2.4, 7.6, 0.5, colors.lava, { neon = true }),
	}
	kit:build(pieces, base)
	-- Chama do braseiro.
	local flame = kit:rig({
		pieces = {
			piece(2.6, 2.6, 2.6, 0, 1, 0, colors.lava, { neon = true, joint = "low" }),
			piece(1.6, 2.4, 1.6, 0, 2.7, 0, colors.plate, { neon = true, joint = "high" }),
		},
		joints = {
			low = { pivot = Vector3.zero },
			high = { pivot = Vector3.new(0, 1.8, 0), parent = "low" },
		},
	})
	Behaviors.float(kit, flame, {
		at = base * CFrame.new(0, 33.4, 0),
		bob = 0.25,
		rate = 1.6,
		spin = 70,
		swings = {
			{ joint = "low", turn = Vector3.new(9, 0, 7), rate = 1.3 },
			{ joint = "high", turn = Vector3.new(14, 0, 18), rate = 1.9, phase = 0.3 },
		},
	})
end

local function buildLamps(kit: Kit.Kit, config: any)
	local colors = config.colors
	local glass = {}
	for index, spot in config.lamps do
		local cframe = atWall(kit, spot[1], 81, spot[2])
		local parts = kit:build(Props.lamp(colors.iron, colors.gold, colors.glass), cframe)
		table.insert(glass, parts[#parts])
		if index == 2 or index == 7 then
			kit:light(cframe * CFrame.new(0, 6.2, -2.5), rgb(255, 150, 60), 20, 1.6, true)
		end
	end
	kit:nightGlow(glass, colors.glass, colors.glassNight)
end

local function buildDoors(kit: Kit.Kit, config: any)
	local colors = config.colors
	for _, spot in config.doors do
		local pieces = Props.door(colors.brick, colors.lavaHot, true)
		table.insert(pieces, piece(2.8, 0.5, 0.2, 0, 1, 0.05, colors.lava, { neon = true }))
		table.insert(pieces, piece(1.6, 1, 2.9, 0, 7.4, 0.62, colors.brickDark))
		kit:build(pieces, atWall(kit, spot[1], 83.2, spot[2]), 1.1)
	end
end

local function buildAnvil(kit: Kit.Kit, colors: any, cframe: CFrame)
	kit:build({
		piece(2.8, 1.4, 2.4, 0, 0.7, 0, colors.wood),
		piece(2.6, 0.5, 1.8, 0, 1.65, 0, colors.iron),
		piece(1.3, 0.9, 1.1, 0, 2.3, 0, colors.iron),
		piece(3.6, 0.9, 1.7, 0.2, 3.1, 0, colors.ironLight),
		piece(1.7, 0.8, 1.6, -2.3, 3.15, 0, colors.ironLight, { shape = "Wedge", turn = Vector3.new(180, 90, 0) }),
		piece(1.4, 0.12, 1, 0.6, 3.6, 0, colors.lavaHot, { neon = true }),
		piece(0.35, 3.4, 0.35, 2.5, 1.7, -0.5, colors.bronze, { turn = Vector3.new(0, 0, 18) }),
		piece(1.9, 1.1, 1.1, 1.95, 3.5, -0.5, colors.iron, { turn = Vector3.new(0, 0, 18) }),
	}, cframe, 1.25)
end

local function buildWeapons(kit: Kit.Kit, colors: any, cframe: CFrame)
	local pieces = {}
	for index, tilt in { -16, 5, 20 } do
		local base = CFrame.new((index - 2) * 1.5, 0, (index % 2) * 0.6) * turnZ(-tilt)
		local function add(size: Vector3, y: number, color: Color3)
			table.insert(pieces, { size = size, at = base * CFrame.new(0, y, 0), color = color, extra = {} })
		end
		add(Vector3.new(0.8, 4, 0.25), 1.6, colors.ironLight)
		add(Vector3.new(2, 0.4, 0.5), 3.7, colors.gold)
		add(Vector3.new(0.4, 1.3, 0.4), 4.4, colors.brickDark)
	end
	-- Escudo encostado.
	table.insert(pieces, piece(0.35, 3.4, 3.4, 2.6, 1.6, -1.1, colors.bronze, { shape = "Cylinder", turn = Vector3.new(0, 70, 20) }))
	table.insert(pieces, piece(0.55, 1.4, 1.4, 2.6, 1.6, -1.1, colors.gold, { shape = "Cylinder", turn = Vector3.new(0, 70, 20) }))
	kit:build(pieces, cframe, 1.1)
end

local function buildCrystal(kit: Kit.Kit, colors: any, cframe: CFrame, height: number, dark: boolean?)
	local spin = CFrame.Angles(0, kit:between(-0.6, 0.6), 0)
	if dark then
		kit:build(Props.crystal(colors.obsidian, colors.obsidianCore, height), cframe * spin)
	else
		kit:build(Props.crystal(colors.crystal, colors.crystalCore, height, true), cframe * spin)
	end
end

-- Tronco queimado com a copa em brasa.
local function buildTree(kit: Kit.Kit, colors: any, cframe: CFrame, scale: number)
	local function leaf(sx: number, sy: number, sz: number, x: number, y: number, z: number): Kit.Piece
		return piece(sx, sy, sz, x, y, z, kit:pick(colors.canopy), { turn = Vector3.new(0, kit:between(-20, 20), kit:between(-5, 5)) })
	end
	kit:build({
		piece(1.5, 6, 1.5, 0, 2, 0, colors.wood, { turn = Vector3.new(0, 20, 5) }),
		piece(0.8, 4, 0.8, -1.4, 5, 0, colors.wood, { turn = Vector3.new(0, 0, 40) }),
		piece(0.8, 4, 0.8, 1.3, 5.2, 0.2, colors.wood, { turn = Vector3.new(0, 0, -38) }),
		leaf(6.4, 1.6, 5, -0.4, 7, 0),
		leaf(3.8, 1.5, 3.6, -3, 6.2, 0.2),
		leaf(3.8, 1.5, 3.4, 3, 6.4, -0.3),
		leaf(4.6, 1.5, 3.8, 0.4, 8.4, 0.1),
		leaf(2.4, 1.2, 2.2, 0.2, 9.6, 0),
		piece(0.8, 1.1, 0.8, -3.9, 7.2, -0.8, colors.canopyTip, { turn = Vector3.new(10, 30, 15) }),
		piece(0.8, 1.1, 0.8, 1.8, 9.3, -1, colors.canopyTip, { turn = Vector3.new(-10, 10, -15) }),
		piece(0.8, 1.1, 0.8, 4, 7.4, -0.6, colors.canopyTip, { turn = Vector3.new(0, 45, -12) }),
	}, cframe, scale)
end

local function buildNeedle(kit: Kit.Kit, colors: any, cframe: CFrame)
	kit:build({
		piece(2.4, 6, 2.2, 0, 2, 0, colors.basalt, { turn = Vector3.new(0, 20, 6) }),
		piece(1.7, 5.4, 1.6, -0.7, 6, 0.1, colors.basaltLight, { turn = Vector3.new(4, 40, 10) }),
		piece(1, 3, 1, -1.4, 9.4, 0.3, colors.crust, { turn = Vector3.new(6, 60, 14) }),
	}, cframe, kit:between(0.75, 1.05))
end

local function buildBasalt(kit: Kit.Kit, colors: any, cframe: CFrame)
	kit:build({
		piece(2, 4, 2, 0, 1.8, 0.6, colors.basalt, { turn = Vector3.new(0, 15, 0) }),
		piece(1.8, 2.6, 1.8, 1.6, 1.1, -0.2, colors.basaltLight, { turn = Vector3.new(0, 40, 0) }),
		piece(1.6, 1.4, 1.6, -1.5, 0.6, -0.5, colors.basaltLight, { turn = Vector3.new(0, -20, 0) }),
	}, cframe * CFrame.Angles(0, kit:between(-0.5, 0.5), 0), kit:between(0.85, 1.2))
end

local function buildChain(kit: Kit.Kit, colors: any, cframe: CFrame)
	kit:build({
		piece(1, 1.7, 0.3, 0, -0.6, 0, colors.ironLight),
		piece(0.3, 1.7, 1, 0, -2, 0, colors.iron),
		piece(1, 1.7, 0.3, 0, -3.4, 0, colors.ironLight),
		piece(1.7, 0.5, 0.5, 0.3, -4.4, 0, colors.gold),
	}, cframe, kit:between(0.9, 1.2), true)
end

-- Caldeirão de metal derretido pendurado na beira do segundo degrau.
local function buildCauldron(kit: Kit.Kit, colors: any, cframe: CFrame)
	kit:build({
		piece(0.4, 4, 0.9, 0, -1.6, 0, colors.ironLight),
		piece(4.8, 0.5, 0.5, 0, -3.6, 0, colors.bronze),
		piece(0.4, 2.2, 0.6, -2.2, -4.6, 0, colors.bronze),
		piece(0.4, 2.2, 0.6, 2.2, -4.6, 0, colors.bronze),
		piece(4.6, 1, 4.2, 0, -5.8, 0, colors.gold),
		piece(3.8, 0.4, 3.4, 0, -5.35, 0, colors.lavaHot, { neon = true }),
		piece(4, 2.6, 3.6, 0, -7.2, 0, colors.iron),
		piece(0.9, 2.6, 0.4, 0.8, -6.6, -2.1, colors.lava, { neon = true }),
	}, cframe)
end

-- Fio de lava que desce do segundo degrau ao primeiro.
local function buildTrickle(kit: Kit.Kit, colors: any, side: number, z: number, flows: { Flow })
	local top, bottom = kit:ledge(side, 2, z, 1.5).Position.Y, kit:ledge(side, 1, z, 3).Position.Y
	local height = top - bottom + 0.4
	local base = kit:at(side * 90.4, bottom, z, side * 90)
	local parts = kit:build({
		piece(2.6, height, 2.4, 0, height / 2, 0, colors.lava, { neon = true }),
		piece(1, height * 0.8, 2.6, -1.5, height * 0.6, 0, colors.crust, { neon = true }),
		piece(1, height * 0.55, 2.6, 1.5, height * 0.725, 0, colors.crust, { neon = true }),
		piece(5, 0.4, 3.6, 0, 0.1, -2, colors.crust, { neon = true }),
		piece(3.4, 0.6, 2.6, 0, 0.1, -1.8, colors.lava, { neon = true }),
	}, base)
	table.insert(flows, { part = parts[1], along = 0 })
	table.insert(flows, { part = parts[5], along = 6 })
end

---------------------------------------------------------------- marcos

-- Devolve o ponto de onde saem as bolinhas de fogo.
local function buildVolcano(kit: Kit.Kit, config: any, side: number, flows: { Flow }): Vector3
	local colors, volcano = config.colors, config.volcano
	local base = kit:ledge(side, 1, volcano.z, 6, 14)
	local layers = 7
	local thick = volcano.height / layers
	local pieces = { piece(volcano.width + 1, 4, volcano.width - 3, 0, -1.6, 1.6, colors.basalt) }
	for index = 1, layers do
		local width = volcano.width * (1 - (index - 1) / layers * 0.72)
		table.insert(
			pieces,
			piece(width, thick + 0.1, width * 0.92, 0, (index - 0.5) * thick, 0, if index % 2 == 0 then colors.basalt else colors.basaltLight, {
				turn = Vector3.new(0, (index % 3 - 1) * 2.5, 0),
			})
		)
	end
	local top = volcano.height
	for _, spot in { { 0, -2.6 }, { 0, 2.6 }, { -2.6, 0 }, { 2.6, 0 } } do
		table.insert(pieces, piece(if spot[1] == 0 then 6.6 else 1.6, 1.5, if spot[1] == 0 then 1.6 else 3.8, spot[1], top + 0.3, spot[2], colors.basalt))
	end
	kit:build(pieces, base)
	local lava = { piece(3.8, 0.6, 3.8, 0, top + 0.5, 0, colors.lavaHot, { neon = true }) }
	for index = 1, layers do
		local half = volcano.width * (1 - (index - 1) / layers * 0.72) / 2
		local y = (index - 0.5) * thick
		-- Veios na frente e nos dois lados que se veem andando pelo corredor.
		table.insert(lava, piece(2.4 - index * 0.12, thick + 0.12, 1, (index % 2) * 0.7 - 0.3, y, -half * 0.92, colors.lava, { neon = true }))
		for _, hand in { -1, 1 } do
			table.insert(
				lava,
				piece(1, thick + 0.12, 1.7, hand * half, y, -half * 0.35 + (index % 2) * 0.6, colors.lava, { neon = true })
			)
		end
	end
	local parts = kit:build(lava, base)
	for index, part in parts do
		table.insert(flows, { part = part, along = if index == 1 then 0 else (layers - part.Position.Y / thick) * 4 })
	end
	local mouth = base * CFrame.new(0, top + 1, 0)
	kit:emitter(mouth, Vector3.new(3, 0.4, 3), {
		Texture = SMOKE,
		Color = ColorSequence.new(rgb(120, 74, 66), rgb(66, 54, 64)),
		Size = NumberSequence.new(3, 8),
		Transparency = fade(0.6),
		Lifetime = NumberRange.new(3.5, 5),
		Speed = NumberRange.new(4, 6),
		SpreadAngle = Vector2.new(12, 12),
		RotSpeed = NumberRange.new(-25, 25),
		Rate = 4,
	})
	return mouth.Position
end

-- Bolinhas de fogo com um rastro de cubos: sobem da boca do vulcão e caem junto da parede.
local function runFireballs(kit: Kit.Kit, config: any, side: number, mouth: Vector3)
	local settings = config.fireballs
	local light = kit:light(CFrame.new(mouth + Vector3.yAxis * 2), rgb(255, 110, 30), 30, 1.6)
	local impact = sparks(kit, CFrame.new(mouth), 0.7, 14)
	local puff = sparks(kit, CFrame.new(mouth), 0.9, 22)
	local flash = 0
	for number = 1, settings.perVolcano do
		local cubes = {}
		for index, color in settings.colors do
			local size = 1.7 - index * 0.32
			cubes[index] = kit:rig({ pieces = { piece(size, size, size, 0, 0, 0, color, { neon = true }) } })
		end
		local startsAt: number? = nil
		local target, height, launched, landed = mouth, 0, false, false
		local function hide()
			for _, cube in cubes do
				cube.hide()
			end
		end
		kit:onSleep(function()
			hide()
			startsAt = nil
		end)
		kit:move(nil, function(_, context)
			if not startsAt then
				startsAt = context.time + number * between(settings.every)
				target = kit:at(side * between(settings.x), 0.3, config.volcano.z + random:NextNumber(-1, 1) * settings.spread).Position
				height, launched, landed = between(settings.height), false, false
			end
			local progress = (context.time - startsAt :: number) / settings.seconds
			if progress < 0 then
				return
			elseif not launched then
				launched = true
				flash = 1
				burst(puff, mouth, 8)
			end
			-- A altura parte da boca; a queda acelera até o chão.
			local function spot(share: number): Vector3
				local drop = mouth.Y - target.Y
				local up = 2 * height + 2 * math.sqrt(height * (height + drop))
				local flat = mouth:Lerp(target, share)
				return Vector3.new(flat.X, mouth.Y + up * share - (up + drop) * share * share, flat.Z)
			end
			for index, cube in cubes do
				local share = progress - (index - 1) * 0.045
				if share <= 0 or share >= 1 then
					cube.hide()
				else
					cube.pose(CFrame.new(spot(share)) * CFrame.Angles(context.time * 5 + index, context.time * 4, index))
				end
			end
			if progress >= 1 and not landed then
				landed = true
				burst(impact, target, 12)
			elseif progress >= 1.3 then
				startsAt = nil
			end
		end)
	end
	kit:move(nil, function(dt)
		flash = math.max(flash - dt * 3, 0)
		light.Brightness = 1.6 + flash * 2.5
	end)
end

-- A lava do vulcão desce a parede e cai numa poça.
local function buildLavafall(kit: Kit.Kit, config: any, side: number, flows: { Flow })
	local colors, z = config.colors, config.volcano.z
	local base = atWall(kit, side, 83.4, z)
	local parts = kit:build({
		piece(5, 14.6, 1.6, 0, 7.2, 0.1, colors.lava, { neon = true }),
		piece(1.4, 14.2, 1.8, -2.9, 7, 0.2, colors.crust, { neon = true }),
		piece(1.4, 12.8, 1.8, 2.9, 7.7, 0.2, colors.crust, { neon = true }),
		piece(9.4, 0.24, 6, 0, 0, -2.4, colors.crust, { neon = true }),
		piece(7, 0.32, 4.4, 0, 0, -2.2, colors.lava, { neon = true }),
		piece(1.8, 1.1, 1.5, -4.8, 0.3, -2.6, colors.basaltLight, { turn = Vector3.new(8, 30, 5) }),
		piece(1.5, 0.9, 1.7, 4.8, 0.3, -1.6, colors.basalt, { turn = Vector3.new(-6, 50, 5) }),
		piece(1.9, 0.8, 1.2, 2.4, 0.2, -5.4, colors.basaltLight, { turn = Vector3.new(5, 15, -8) }),
	}, base)
	table.insert(flows, { part = parts[1], along = 0 })
	table.insert(flows, { part = parts[5], along = 6 })
	for index = 1, 2 do
		local stripe = kit:rig({
			pieces = { piece(if index == 2 then 1.1 else 0.8, 2.6 + index * 0.5, 0.3, 0, 0, 0, colors.plate, { neon = true }) },
		})
		kit:move(stripe, function(_, context)
			local fallen = (context.time * config.fallSpeed * (0.85 + index * 0.12) + index * 5) % 17
			stripe.pose(base * CFrame.new((index - 1.5) * 2.2, 15 - fallen, -0.78))
		end)
	end
	kit:emitter(base * CFrame.new(0, 0.5, -1.4), Vector3.new(5, 0.3, 1.5), {
		Texture = CIRCLE,
		Color = ColorSequence.new(rgb(255, 170, 50)),
		LightEmission = 0.2,
		Size = NumberSequence.new(0.35, 0),
		Lifetime = NumberRange.new(0.6, 1.1),
		Speed = NumberRange.new(5, 9),
		SpreadAngle = Vector2.new(35, 35),
		Acceleration = Vector3.new(0, -12, 0),
		Rate = 9,
	})
	kit:light(base * CFrame.new(0, 4, -3), rgb(255, 100, 20), 24, 1.6)
end

local function buildFurnace(kit: Kit.Kit, config: any, side: number, flows: { Flow })
	local colors = config.colors
	local base = kit:ledge(side, 3, config.furnaceZ, 6, 12)
	kit:build({
		piece(13, 5, 10.4, 0, -1.6, 0, colors.basalt),
		piece(11.6, 10, 9, 0, 5.4, 0, colors.brick),
		piece(13, 1.3, 10.4, 0, 10.8, 0, colors.bronze),
		piece(9.6, 1.6, 8, 0, 12.2, 0, colors.brickDark),
		piece(6.4, 1.4, 6, 0, 13.6, 0, colors.bronze),
		piece(1.1, 6, 1.2, -5, 4, -4.7, colors.iron),
		piece(1.1, 6, 1.2, 0.4, 4, -4.7, colors.iron),
		piece(6.8, 1.3, 1.4, -2.3, 7.4, -4.7, colors.iron),
		piece(0.4, 4.6, 0.4, -3.4, 3.6, -4.9, colors.basalt),
		piece(0.4, 4.6, 0.4, -1.2, 3.6, -4.9, colors.basalt),
		piece(2.6, 11, 2.6, -3.4, 15, 1.4, colors.brickDark),
		piece(3.4, 1.2, 3.4, -3.4, 20.6, 1.4, colors.bronze),
		piece(2.6, 8, 2.6, 3.4, 14, 1.4, colors.brickDark),
		piece(3.4, 1.2, 3.4, 3.4, 18.2, 1.4, colors.bronze),
	}, base)
	local fire = kit:build({
		piece(4.6, 5.6, 0.5, -2.3, 3.8, -4.5, colors.lava, { neon = true }),
		piece(1.8, 0.3, 1.8, -3.4, 21.2, 1.4, colors.lavaHot, { neon = true }),
	}, base)
	table.insert(flows, { part = fire[1], along = 0 })
	local gearPieces = {
		piece(0.8, 4, 4, 0, 0, 0, colors.bronze, { shape = "Cylinder", turn = Vector3.new(0, 90, 0) }),
	}
	for index = 1, 4 do
		table.insert(gearPieces, piece(5.3, 0.9, 0.7, 0, 0, 0, colors.gold, { turn = Vector3.new(0, 0, index * 45) }))
	end
	local gear = kit:rig({ pieces = gearPieces })
	kit:move(gear, function(_, context)
		gear.pose(base * CFrame.new(3.7, 5.6, -5) * turnZ(context.time * config.gearSpeed * side))
	end)
	return base
end

---------------------------------------------------------------- bichos

local CRAB_JOINTS = {
	clawL = { pivot = Vector3.new(-1, 1.1, -0.7) },
	clawR = { pivot = Vector3.new(1, 1.1, -0.7) },
	legsL = { pivot = Vector3.new(-1, 0.9, 0) },
	legsR = { pivot = Vector3.new(1, 0.9, 0) },
}

local function addCrab(kit: Kit.Kit, config: any, area: { number })
	local crab, colors = config.crabs, config.colors
	local pieces = {
		piece(2.6, 0.9, 1.9, 0, 1.1, 0, crab.shell),
		piece(1.8, 0.5, 1.3, 0, 1.75, 0.1, crab.shell:Lerp(Color3.new(1, 1, 1), 0.12)),
		piece(1.3, 0.3, 0.4, 0, 1.95, 0.1, colors.lavaHot, { neon = true, turn = Vector3.new(0, 25, 0) }),
	}
	for _, hand in { -1, 1 } do
		local suffix = if hand < 0 then "L" else "R"
		table.insert(pieces, piece(0.32, 0.8, 0.32, hand * 0.45, 1.9, -0.8, rgb(255, 224, 110)))
		table.insert(pieces, piece(0.5, 0.45, 1.1, hand * 1.3, 1.1, -1.1, crab.claw, { joint = "claw" .. suffix, turn = Vector3.new(0, hand * -20, 0) }))
		table.insert(pieces, piece(0.95, 0.85, 1, hand * 1.35, 1.25, -1.9, crab.claw, { joint = "claw" .. suffix }))
		for _, z in { -0.4, 0.5 } do
			table.insert(pieces, piece(1.2, 0.28, 0.32, hand * 1.7, 0.55, z, crab.claw, { joint = "legs" .. suffix, turn = Vector3.new(0, 0, hand * -40) }))
		end
	end
	local rig = kit:rig({ pieces = pieces, joints = CRAB_JOINTS }, crab.scale * kit:between(0.88, 1.12))
	-- De propósito, anda de lado: a frente do desenho fica a 90 graus do rumo.
	local turned = CFrame.Angles(0, math.rad(90 * kit:pick({ -1, 1 })), 0)
	local sideways: Kit.Rig
	sideways = {
		cframe = rig.cframe,
		parts = rig.parts,
		pose = function(cframe, joints)
			rig.pose(cframe * turned, joints)
			sideways.cframe = rig.cframe
		end,
		hide = rig.hide,
	}
	Behaviors.roam(kit, sideways, {
		center = kit:at(area[1], 0.05, area[2]).Position,
		size = Vector2.new(area[3], area[4]),
		speed = crab.speed,
		pause = crab.pause,
		flee = crab.flee,
		walk = {
			{ joint = "legsL", turn = Vector3.new(14, 0, 22), rate = 3 },
			{ joint = "legsR", turn = Vector3.new(14, 0, 22), rate = 3, phase = 0.5 },
			{ joint = "clawL", turn = Vector3.new(5, 0, 0), rate = 3, rest = Vector3.new(12, 0, 0) },
			{ joint = "clawR", turn = Vector3.new(5, 0, 0), rate = 3, rest = Vector3.new(12, 0, 0), phase = 0.5 },
		},
		idle = {
			{ joint = "clawL", turn = Vector3.new(18, 12, 0), rate = 1.1, rest = Vector3.new(30, 0, 0) },
			{ joint = "clawR", turn = Vector3.new(18, 12, 0), rate = 1.1, rest = Vector3.new(30, 0, 0), phase = 0.5 },
		},
	})
end

local function addFish(kit: Kit.Kit, config: any)
	local fish, colors = config.fish, config.colors
	local design: Kit.Design = {
		pieces = {
			piece(0.9, 1.4, 1.9, 0, 0, 0, rgb(150, 44, 40)),
			piece(0.96, 0.6, 1.7, 0, -0.5, -0.05, colors.lavaHot, { neon = true }),
			piece(0.7, 1, 0.7, 0, 0, -1.2, rgb(176, 58, 40)),
			piece(0.8, 0.3, 0.3, 0, 0.25, -1.25, rgb(255, 236, 170)),
			piece(0.3, 0.7, 1.2, 0, 0.95, 0.1, rgb(255, 170, 50), { turn = Vector3.new(-12, 0, 0) }),
			piece(0.3, 1.8, 0.8, 0, 0.05, 1.5, rgb(255, 170, 50), { joint = "tail" }),
			piece(1.9, 0.15, 0.7, 0, -0.1, -0.2, rgb(255, 170, 50), { turn = Vector3.new(20, 0, 0) }),
		},
		joints = { tail = { pivot = Vector3.new(0, 0, 0.9) } },
	}
	local center = kit:at(config.pool.x, 0.15, config.pool.z)
	local splash = sparks(kit, center, 0.8, 16)
	for index = 1, fish.count do
		local across = CFrame.Angles(0, index / fish.count * math.pi + 0.4, 0)
		Behaviors.leap(kit, kit:rig(design, fish.scale * kit:between(0.88, 1.12)), {
			from = (center * across * CFrame.new(0, 0, 3.6)).Position,
			to = (center * across * CFrame.new(0, 0, -3.6)).Position,
			height = fish.height * kit:between(0.8, 1.15),
			seconds = fish.seconds,
			every = fish.every,
			depth = 3.5,
			swings = { { joint = "tail", turn = Vector3.new(0, 35, 0), rate = 4 } },
			splash = function(position)
				burst(splash, position, 14)
			end,
		})
	end
end

local function addMoth(kit: Kit.Kit, config: any, spot: { number }, index: number)
	local glows = index == 1
	local wing = if glows then config.colors.lavaHot else rgb(214, 104, 66)
	local design: Kit.Design = {
		pieces = {
			piece(0.28, 0.28, 1, 0, 0, 0, rgb(92, 74, 82)),
			piece(1, 0.08, 1, -0.6, 0.05, -0.05, wing, { joint = "wingL", neon = glows, turn = Vector3.new(0, 18, 0) }),
			piece(1, 0.08, 1, 0.6, 0.05, -0.05, wing, { joint = "wingR", neon = glows, turn = Vector3.new(0, -18, 0) }),
		},
		joints = { wingL = { pivot = Vector3.new(-0.1, 0, 0) }, wingR = { pivot = Vector3.new(0.1, 0, 0) } },
	}
	Behaviors.flutter(kit, kit:rig(design, config.moths.scale * kit:between(0.85, 1.15)), {
		center = kit:at(spot[1], spot[2], spot[3]).Position,
		size = Vector3.new(6, 4, 8),
		speed = config.moths.speed,
		jitter = 0.4,
		flee = 5,
		swings = {
			{ joint = "wingL", turn = Vector3.new(0, 0, -50), rate = 5 },
			{ joint = "wingR", turn = Vector3.new(0, 0, 50), rate = 5 },
		},
	})
end

local function birdDesign(colors: any): Kit.Design
	local feather = rgb(156, 92, 44)
	local pieces = {
		piece(0.8, 1, 0.3, 0, 0.5, 0, colors.iron),
		piece(1.2, 1.3, 2.3, 0, 1.6, 0, colors.bronze, { turn = Vector3.new(16, 0, 0) }),
		piece(1.3, 0.25, 1.7, 0, 1.3, 1.7, feather, { turn = Vector3.new(-10, 0, 0) }),
		piece(0.55, 1.5, 0.55, 0, 2.7, -1, colors.gold, { joint = "head", turn = Vector3.new(-10, 0, 0) }),
		piece(0.85, 0.75, 1, 0, 3.4, -1.25, colors.bronze, { joint = "head" }),
		piece(0.95, 0.22, 0.3, 0, 3.55, -1.4, rgb(255, 150, 10), { joint = "head", neon = true }),
		piece(0.32, 0.32, 1.6, 0, 3.25, -2.5, colors.ironLight, { joint = "head" }),
	}
	local joints: { [string]: Kit.Joint } = { head = { pivot = Vector3.new(0, 2, -0.9) } }
	for _, hand in { -1, 1 } do
		local suffix = if hand < 0 then "L" else "R"
		joints["wing" .. suffix] = { pivot = Vector3.new(hand * 0.6, 2.1, 0) }
		joints["tip" .. suffix] = { pivot = Vector3.new(hand * 2.3, 2.1, 0), parent = "wing" .. suffix }
		table.insert(pieces, piece(1.7, 0.2, 1.7, hand * 1.4, 2.1, 0.1, colors.bronze, { joint = "wing" .. suffix }))
		table.insert(pieces, piece(1.8, 0.16, 1.3, hand * 3.25, 2.1, 0.3, feather, { joint = "tip" .. suffix }))
	end
	return { pieces = pieces, joints = joints }
end

-- Aves de Estínfalo: viram a cabeça aos estalos, como máquinas, e trocam de poleiro por cima do corredor.
local function addBirds(kit: Kit.Kit, config: any)
	local birds = config.birds
	local perches, taken = {}, {}
	for index, perch in birds.perches do
		perches[index] = kit:ledge(perch[1], 1, perch[2], 1.6)
	end
	local half = #perches / 2 -- a primeira metade fica na esquerda
	local design = birdDesign(config.colors)
	for number = 1, math.min(birds.count, half) do -- sempre sobra poleiro livre
		local rig = kit:rig(design, birds.scale * kit:between(0.9, 1.1))
		local here = number * 2 - 1
		local goal: number? = nil
		taken[here] = true
		local leavesAt: number? = nil
		local progress = 0
		kit:move(rig, function(dt, context)
			local leaves = leavesAt or context.time + between(birds.rest) * number / birds.count
			leavesAt = leaves
			if not goal then
				if context.time < leaves then
					local look = math.floor(context.time * 0.8 + number * 0.4)
					rig.pose(perches[here], {
						head = CFrame.Angles(0, math.rad((look * 7 % 5 - 2) * 30), 0),
						wingL = turnZ(82),
						tipL = turnZ(-160),
						wingR = turnZ(-82),
						tipR = turnZ(160),
					})
					return
				end
				local free = {}
				for index = 1, #perches do
					if not taken[index] and (index > half) ~= (here > half) then
						table.insert(free, index)
					end
				end
				if #free == 0 then
					leavesAt = context.time + 2
					return
				end
				local chosen = free[random:NextInteger(1, #free)]
				goal, progress = chosen, 0
				taken[chosen] = true
			end
			local from, to = perches[here], perches[goal :: number]
			progress += dt * birds.speed / (to.Position - from.Position).Magnitude
			if progress >= 1 then
				taken[here] = nil
				here, goal = goal :: number, nil
				leavesAt = context.time + between(birds.rest)
				return
			end
			local function spot(share: number): Vector3
				return from.Position:Lerp(to.Position, share) + Vector3.yAxis * birds.arc * 4 * share * (1 - share)
			end
			local flight = CFrame.lookAt(spot(progress), spot(progress + 0.02))
			local edge = math.min(progress, 1 - progress)
			local open = smooth(edge * 9)
			local pose = (if progress < 0.5 then from else to).Rotation:Lerp(flight.Rotation, open) + flight.Position
			local flap = math.sin(context.time * math.pi * 2 * 2.4) * 42
			rig.pose(pose, {
				head = turnX(-35 * open),
				wingL = turnZ(82 * (1 - open) - flap * open),
				tipL = turnZ(-160 * (1 - open) - flap * 0.5 * open),
				wingR = turnZ(-82 * (1 - open) + flap * open),
				tipR = turnZ(160 * (1 - open) + flap * 0.5 * open),
			})
		end)
	end
end

-- Tatu de obsidiana: passeia ao longo da parede; assustado, vira bola e rola.
local function addArmadillo(kit: Kit.Kit, config: any, track: { number })
	local settings, colors = config.armadillos, config.colors
	local violet = rgb(150, 50, 255)
	local plate, light = rgb(78, 58, 100), rgb(104, 78, 130)
	local scale = settings.scale
	local open = kit:rig({
		pieces = {
			piece(1.5, 1.2, 0.8, 0, 0.95, -0.75, light),
			piece(1.7, 1.45, 0.8, 0, 1.05, 0, plate),
			piece(1.5, 1.2, 0.8, 0, 0.95, 0.75, light),
			piece(1.76, 0.25, 0.16, 0, 1.3, -0.4, violet, { neon = true }),
			piece(1.76, 0.25, 0.16, 0, 1.3, 0.4, violet, { neon = true }),
			piece(0.8, 0.7, 1.1, 0, 0.75, -1.6, rgb(196, 146, 140), { joint = "head" }),
			piece(0.9, 0.7, 0.25, 0, 1.25, -1.35, plate, { joint = "head" }),
			piece(0.4, 0.4, 1.2, 0, 0.6, 1.6, light, { joint = "tail" }),
			piece(1.2, 0.5, 0.45, 0, 0.25, -0.6, colors.basalt, { joint = "front" }),
			piece(1.2, 0.5, 0.45, 0, 0.25, 0.6, colors.basalt, { joint = "back" }),
		},
		joints = {
			head = { pivot = Vector3.new(0, 0.9, -1.1) },
			tail = { pivot = Vector3.new(0, 0.8, 1.1) },
			front = { pivot = Vector3.new(0, 0.7, -0.6) },
			back = { pivot = Vector3.new(0, 0.7, 0.6) },
		},
	}, scale)
	local radius = 0.95 * scale
	local ball = kit:rig({
		pieces = {
			piece(1.9, 1.9, 1.9, 0, 0, 0, plate, { shape = "Ball" }),
			piece(0.3, 2, 2, 0, 0, 0, violet, { shape = "Cylinder", neon = true }),
		},
	}, scale)
	local near, far = math.max(track[2], track[3]), math.min(track[2], track[3])
	local z, direction, rolling = (near + far) / 2, 1, false
	local rollsAt: number? = nil
	local target = z
	kit:move(nil, function(dt, context)
		local start = rollsAt or context.time + between(settings.every)
		rollsAt = start
		local place = kit:at(track[1], 0, z)
		local away = place.Position - context.player
		if not rolling and ((away * Vector3.new(1, 0, 1)).Magnitude < settings.distance or context.time > start) then
			rolling = true
			-- Rola para a ponta mais longe do jogador.
			local playerZ = kit.origin:PointToObjectSpace(context.player).Z
			target = if math.abs(near - playerZ) > math.abs(far - playerZ) then near else far
			if math.abs(target - z) < 4 then
				target = if target == near then far else near
			end
			direction = math.sign(target - z)
		end
		if rolling then
			z += direction * settings.roll * dt
			if (target - z) * direction <= 0 then
				z, rolling, rollsAt = target, false, nil
				direction = -direction
			end
			open.hide()
			local hop = math.abs(math.sin(z * 0.45)) * 0.7
			ball.pose(kit:at(track[1], radius + hop, z) * turnX(math.deg(z / radius)))
			return
		end
		z += direction * settings.walk * dt
		if z > near or z < far then
			z, direction = math.clamp(z, far, near), -direction
		end
		ball.hide()
		open.pose(
			kit:at(track[1], 0.1, z, if direction < 0 then 0 else 180),
			Behaviors.swing({
				{ joint = "head", turn = Vector3.new(12, 14, 0), rate = 0.7 },
				{ joint = "tail", turn = Vector3.new(0, 25, 0), rate = 1.2 },
				{ joint = "front", turn = Vector3.new(28, 0, 0), rate = 1.8 },
				{ joint = "back", turn = Vector3.new(28, 0, 0), rate = 1.8, phase = 0.5 },
			}, context.time)
		)
	end)
end

-- Toupeira ferreira: sai do buraco no degrau, bate três marteladas na bigorna e some.
local function addMole(kit: Kit.Kit, config: any, side: number, z: number, strike: ParticleEmitter)
	local settings, colors = config.moles, config.colors
	local scale = settings.scale
	local base = kit:ledge(side, 1, z, 3.4)
	-- Entre dois blocos de alturas diferentes, vale o mais alto.
	for _, offset in { -3, 3 } do
		local other = kit:ledge(side, 1, z + offset, 3.4)
		base += Vector3.yAxis * math.max(other.Y - base.Y, 0)
	end
	kit:build({
		piece(4.6, 2.6, 4.6, 0.1, -1.4, -0.1, colors.basaltLight),
		piece(2.8, 0.3, 2.4, 0, 0, 0, rgb(30, 22, 30)),
		piece(1, 0.9, 2.2, -1.7, 0.2, 0, colors.brickDark, { turn = Vector3.new(0, 10, 12) }),
		piece(1, 0.8, 2.2, 1.7, 0.2, 0.1, colors.brickDark, { turn = Vector3.new(0, -8, -12) }),
		piece(1.1, 0.8, 0.9, 0.6, 0.4, -1.55, colors.wood),
		piece(1.7, 0.45, 0.9, 0.6, 1, -1.55, colors.ironLight),
	}, base, scale)
	local rig = kit:rig({
		pieces = {
			piece(1.6, 2.2, 1.4, 0, 0.9, 0, rgb(132, 92, 78)),
			piece(0.6, 0.45, 0.6, 0, 1.3, -0.9, rgb(255, 140, 150)),
			piece(1.4, 0.45, 0.3, 0, 1.68, -0.68, rgb(60, 214, 255)),
			piece(1.8, 0.55, 1.6, 0, 2.15, 0, rgb(255, 196, 40)),
			piece(0.45, 0.45, 0.35, 0, 2.3, -0.9, rgb(255, 214, 90), { neon = true }),
			piece(0.5, 0.5, 0.6, -0.95, 0.9, -0.4, rgb(255, 140, 150)),
			piece(0.5, 0.5, 0.6, 0.85, 1, -0.4, rgb(255, 140, 150), { joint = "arm" }),
			piece(0.22, 1.6, 0.22, 0.85, 1.7, -0.55, colors.wood, { joint = "arm" }),
			piece(0.6, 0.65, 1.1, 0.85, 2.5, -0.55, colors.ironLight, { joint = "arm" }),
		},
		joints = { arm = { pivot = Vector3.new(0.85, 1, -0.2) } },
	}, scale)
	local depth = 3.4 * scale
	local hit = (base * CFrame.new(0.7 * scale, 1.3 * scale, -1.55 * scale)).Position
	local startsAt: number? = nil
	local strikes = 0
	kit:move(nil, function(_, context)
		local start = startsAt or context.time + between(settings.every)
		startsAt = start
		local time = context.time - start
		if time < 0 then
			rig.hide()
			return
		elseif time > 5 then
			startsAt, strikes = nil, 0
			return
		elseif time < 3.6 and time > 0.5 and (context.player - base.Position).Magnitude < settings.notice then
			start = context.time - 3.6 -- viu o jogador: acena e desce
			startsAt = start
			time = 3.6
		end
		local up = smooth(time / 0.4) * (1 - smooth((time - 4.6) / 0.35))
		local arm, turn = 25, 0
		if time > 0.6 and time < 3.4 then
			local beat = (time - 0.6) / 0.93 % 1
			arm = if beat < 0.6 then 25 * smooth(beat / 0.6) else 25 - 85 * smooth((beat - 0.6) / 0.12)
			if beat >= 0.72 then
				arm = -60 * (1 - smooth((beat - 0.8) / 0.2))
				local count = math.floor((time - 0.6) / 0.93) + 1
				if strikes < count then
					strikes = count
					burst(strike, hit, 9)
				end
			end
		elseif time >= 3.4 then
			arm = 10 + math.sin(time * 14) * 22
			turn = math.sin(time * 4) * 22
		end
		rig.pose(base * CFrame.new(0, -depth * (1 - up), 0) * CFrame.Angles(0, math.rad(turn), 0), { arm = turnX(arm) })
	end)
end

-- O momento uau: o morro atrás do penhasco é uma tartaruga, e o casco dela é um vulcão.
local function addTurtle(kit: Kit.Kit, config: any)
	local settings, colors = config.turtle, config.colors
	local skin, skinDark = rgb(150, 112, 92), rgb(112, 80, 76)
	local pieces = {
		piece(19, 4, 19, 0, 4.4, 0, colors.basaltLight),
		piece(16, 3.6, 16, 0, 8, 0, colors.basalt),
		piece(12, 3.8, 12, 0, 11.4, 0, colors.basaltLight),
		piece(8, 3.4, 8, 0, 14.8, 0, colors.basalt),
		piece(4.6, 0.8, 4.6, 0, 16.6, 0, colors.lavaHot, { neon = true }),
		piece(8.4, 1.6, 1.8, 0, 16.8, -3.2, colors.basaltLight),
		piece(8.4, 1.6, 1.8, 0, 16.8, 3.2, colors.basaltLight),
		piece(1.8, 1.6, 4.8, -3.3, 16.8, 0, colors.basaltLight),
		piece(1.8, 1.6, 4.8, 3.3, 16.8, 0, colors.basaltLight),
		piece(1.8, 3.5, 0.8, 1, 14.8, -4, colors.lava, { neon = true }),
		piece(2, 3.9, 0.8, 1.6, 11.4, -6, colors.lava, { neon = true }),
		piece(2.2, 3.7, 0.8, 0.8, 8, -8, colors.lava, { neon = true }),
		piece(0.8, 3.9, 2, -6, 11.4, -1.6, colors.lava, { neon = true }),
		piece(0.8, 3.9, 2, 6, 11.4, -1.6, colors.lava, { neon = true }),
		piece(5, 4.4, 8, 0, 4.4, -11, skinDark, { joint = "head", turn = Vector3.new(12, 0, 0) }),
		piece(7, 4.6, 6.6, 0, 7, -16, skin, { joint = "head" }),
		piece(6.2, 1.3, 6, 0, 4, -16, skinDark, { joint = "jaw" }),
		piece(3.4, 2.4, 1.6, 0, 6.2, -19.6, skinDark, { joint = "head" }),
		piece(1, 1.7, 1.7, -3.4, 7.8, -17.4, rgb(255, 176, 20), { joint = "head", neon = true }),
		piece(1, 1.7, 1.7, 3.4, 7.8, -17.4, rgb(255, 176, 20), { joint = "head", neon = true }),
		piece(1.8, 0.9, 3.4, -3, 9.3, -17.2, colors.basalt, { joint = "head", turn = Vector3.new(-12, 0, 0) }),
		piece(1.8, 0.9, 3.4, 3, 9.3, -17.2, colors.basalt, { joint = "head", turn = Vector3.new(-12, 0, 0) }),
		-- Compridos para baixo: quando ela se levanta, ainda saem da rocha.
		piece(4.6, 16, 5, -8.4, -3, -8.4, skin),
		piece(4.6, 16, 5, 8.4, -3, -8.4, skin),
		piece(15, 14, 14, 0, -4, 0, skinDark),
		-- Jato de lava, guardado dentro do casco até a erupção.
		piece(3, 9, 3, 0, 11.6, 0, colors.lava, { neon = true, joint = "jet" }),
		piece(1.7, 12, 1.7, 0, 10.4, 0, colors.plate, { neon = true, joint = "spout" }),
	}
	local rig = kit:rig({
		pieces = pieces,
		joints = {
			head = { pivot = Vector3.new(0, 4.6, -8) },
			jaw = { pivot = Vector3.new(0, 4.4, -13.4), parent = "head" },
			jet = { pivot = Vector3.zero },
			spout = { pivot = Vector3.zero },
		},
	}, settings.scale)
	local base = kit:at(settings.x, settings.y, settings.z, 90)
	local crater = base * CFrame.new(0, 17.4 * settings.scale + settings.rise, 0)
	local fountain = kit:emitter(crater, Vector3.new(3, 0.4, 3), {
		Texture = CIRCLE,
		Color = ColorSequence.new(rgb(255, 196, 50), rgb(255, 70, 0)),
		LightEmission = 0.2,
		Size = NumberSequence.new(2.2, 0.3),
		Lifetime = NumberRange.new(1.4, 2.2),
		Speed = NumberRange.new(24, 38),
		SpreadAngle = Vector2.new(16, 16),
		Acceleration = Vector3.new(0, -26, 0),
	})
	local smoke = kit:emitter(crater, Vector3.new(4, 0.4, 4), {
		Texture = SMOKE,
		Color = ColorSequence.new(rgb(160, 84, 60), rgb(70, 56, 66)),
		Size = NumberSequence.new(4, 13),
		Transparency = fade(0.45),
		Lifetime = NumberRange.new(2.5, 4),
		Speed = NumberRange.new(9, 14),
		SpreadAngle = Vector2.new(35, 35),
		RotSpeed = NumberRange.new(-30, 30),
	})
	local startsAt: number? = nil
	local function setErupting(on: boolean)
		fountain.Rate = if on then 70 else 0
		smoke.Rate = if on then 9 else 0
	end
	kit:onSleep(function()
		startsAt = nil
		setErupting(false)
	end)
	local first = settings.first
	kit:move(rig, function(_, context)
		local start = startsAt or context.time + first
		startsAt = start
		local time = context.time - start
		local ends = 3.4 + settings.seconds
		if time > ends + 3 then
			startsAt, time = context.time + between(settings.every), -1
		end
		local up = smooth(time / 2.6) * (1 - smooth((time - ends - 0.4) / 2.6))
		local roar = smooth((time - 2.8) / 0.5) * (1 - smooth((time - ends) / 0.5))
		setErupting(roar > 0.6)
		local breath = math.sin(context.time * 1.3)
		local shake = math.sin(context.time * 45) * 0.12 * roar
		rig.pose(base * CFrame.new(shake, settings.rise * up + breath * 0.25, 0), {
			head = turnX(breath * 2.5 + 16 * roar)
				* CFrame.Angles(0, math.rad(math.sin(context.time * 0.5) * 14 * (1 - roar)), 0),
			jaw = turnX(-26 * roar),
			jet = CFrame.new(0, roar * (8 + math.sin(context.time * 11) * 1.4), 0) * CFrame.Angles(0, context.time * 5 * roar, 0),
			spout = CFrame.new(0, roar * (14.5 + math.sin(context.time * 13 + 1) * 2.2), 0) * CFrame.Angles(0, -context.time * 6 * roar, 0),
		})
	end, true)
end

---------------------------------------------------------------- montagem

function Forge.build(kit: Kit.Kit, config: any)
	local colors = config.colors
	local flows: { Flow } = {}

	buildSlabs(kit, colors)
	buildRivers(kit, config, flows)
	buildSeal(kit, colors)
	Arches.forge(kit, colors, -5)
	for _, side in { -1, 1 } do
		buildPortal(kit, colors, side)
	end
	local strike = sparks(kit, kit:at(0, -20, -LENGTH / 2), 0.5, 12)
	kit:stretches(config, function(part, spots)
		buildFloorDetails(part, spots)
		if spots.pool then
			buildPool(part, spots, flows)
			part:animals(addFish, spots)
		end
		for _, side in { -1, 1 } do
			runFireballs(part, spots, side, buildVolcano(part, spots, side, flows))
			buildLavafall(part, spots, side, flows)
			local furnace = buildFurnace(part, spots, side, flows)
			if side < 0 then
				part:emitter(furnace * CFrame.new(-3.4, 21.4, 1.4), Vector3.new(1.6, 0.3, 1.6), {
					Texture = FIRE,
					LightEmission = 0.8,
					Size = NumberSequence.new(3, 0.5),
					Transparency = fade(0.3),
					Lifetime = NumberRange.new(0.8, 1.4),
					Speed = NumberRange.new(4, 6),
					Rate = 6,
				})
			end
		end

		buildLamps(part, spots)
		buildDoors(part, spots)
		for _, spot in spots.anvils do
			buildAnvil(part, colors, atWall(part, spot[1], 79.8, spot[2]) * CFrame.Angles(0, 0.3, 0))
		end
		for _, spot in spots.weapons do
			buildWeapons(part, colors, atWall(part, spot[1], 80, spot[2]))
		end
		for _, spot in spots.crystals do
			buildCrystal(part, colors, atWall(part, spot[1], spot[2], spot[3]), spot[4], spot[5])
		end
		for _, spot in spots.ledgeCrystals do
			buildCrystal(part, colors, part:ledge(spot[1], spot[2], spot[3], 2.6, 4), spot[4], spot[5])
		end
		for _, spot in spots.trees do
			buildTree(part, colors, part:ledge(spot[1], spot[2], spot[3], 3.4, 3), spot[4])
		end
		for _, spot in spots.needles do
			buildNeedle(part, colors, part:ledge(spot[1], spot[2], spot[3], 3, 3))
		end
		for _, spot in spots.basalt do
			buildBasalt(part, colors, atWall(part, spot[1], spot[2], spot[3]))
		end
		for _, spot in spots.chains do
			buildChain(part, colors, atWall(part, spot[1], 83, spot[2]) + Vector3.yAxis * 12.6)
		end

		for _, spot in spots.cauldrons do
			local ledge = part:ledge(spot[1], 2, spot[2], 1.5)
			buildCauldron(part, colors, ledge * CFrame.new(0, 0, -3.9))
		end
		for _, spot in spots.trickles do
			buildTrickle(part, colors, spot[1], spot[2], flows)
		end

		for _, area in spots.crabs.areas do
			part:animals(addCrab, spots, area)
		end
		for _, spot in spots.moths.spots do
			for index = 1, spots.moths.perGroup do
				part:animals(addMoth, spots, spot, index)
			end
		end
		part:animals(addBirds, spots)
		for _, track in spots.armadillos.tracks do
			part:animals(addArmadillo, spots, track)
		end
		for _, spot in spots.moles.spots do
			part:animals(addMole, spots, spot[1], spot[2], strike)
		end
	end)
	runLava(kit, config, flows)

	kit:emitter(kit:at(0, 0.5, -LENGTH / 2), Vector3.new(162, 1, 140), {
		Texture = CIRCLE,
		Color = ColorSequence.new(rgb(255, 170, 50), rgb(255, 80, 10)),
		LightEmission = 0.4,
		Size = NumberSequence.new(0.3, 0.1),
		Transparency = fade(0.1),
		Lifetime = NumberRange.new(3, 5),
		Speed = NumberRange.new(3, 6),
		SpreadAngle = Vector2.new(25, 25),
		Rate = config.embers,
	})

	kit:animals(addTurtle, config)
end

return Forge
