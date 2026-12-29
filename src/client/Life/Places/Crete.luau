--!strict
-- Labirinto de Creta: o palácio de Cnossos ao sol. As quantidades, cores e velocidades ficam em Config/Places/Crete.
local Arches = require(script.Parent.Parent:WaitForChild("Arches"))
local Behaviors = require(script.Parent.Parent:WaitForChild("Behaviors"))
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Props = require(script.Parent.Parent:WaitForChild("Props"))

local piece = Kit.piece
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local UPRIGHT = Vector3.new(0, 0, 90)
local TURN = math.pi * 2

type Colors = { [string]: any }
type Pieces = { Kit.Piece }

local Crete = {}

local function add(list: Pieces, more: Pieces)
	table.move(more, 1, #more, #list + 1, list)
end

-- Cilindro em pé.
local function drum(height: number, width: number, x: number, y: number, z: number, color: Color3): Kit.Piece
	return piece(height, width, width, x, y, z, color, { shape = "Cylinder", turn = UPRIGHT })
end

-- Junto do pé da parede, virado para o corredor.
local function foot(kit: Kit.Kit, side: number, z: number, x: number, turn: number?): CFrame
	return kit:at(side * x, 0, z, side * 90 + (turn or 0))
end

-- Coluna minoica: mais larga em cima.
local function column(colors: Colors, x: number, y: number, z: number, height: number, width: number): Pieces
	local shaft = height - width * 0.6
	return {
		drum(shaft, width, x, y + shaft / 2, z, colors.red),
		drum(width * 0.3, width * 1.3, x, y + height - width * 0.45, z, colors.black),
		piece(width * 1.6, width * 0.3, width * 1.6, x, y + height - width * 0.15, z, colors.gold),
	}
end

-- Os chifres sagrados do alto dos palácios.
local function horns(color: Color3, x: number, y: number, z: number, size: number): Pieces
	return {
		piece(size * 1.3, size * 0.35, size * 0.45, x, y + size * 0.17, z, color),
		piece(size * 0.36, size, size * 0.42, x - size * 0.56, y + size * 0.62, z, color, { turn = Vector3.new(0, 0, 14) }),
		piece(size * 0.36, size, size * 0.42, x + size * 0.56, y + size * 0.62, z, color, { turn = Vector3.new(0, 0, -14) }),
	}
end

local function buildFloor(kit: Kit.Kit, config: any, colors: Colors)
	-- Topo de cada camada: lajes, desenhos e detalhes.
	local function flat(top: number, x: number, z: number, width: number, length: number, color: Color3, turn: number?): Kit.Piece
		return piece(width, 0.2, length, x, top - 0.1, z, color, { turn = Vector3.new(0, turn or 0, 0) })
	end
	local slabs = {}
	for line = -5, 5 do
		for row = 0, 12 do
			if (line + row) % 2 == 0 and kit.random:NextNumber() > config.slabMissing then
				table.insert(slabs, flat(0.05, line * 11, -6.5 - row * 11, config.slabSize, config.slabSize, kit:pick(colors.slabs)))
			end
		end
	end
	kit:build(slabs, kit:at(0, 0, 0))

	-- Faixa de meandros dos dois lados.
	local border = {}
	for side = -1, 1, 2 do
		local x = side * config.border
		table.insert(border, flat(0.1, x + 2, -Kit.length / 2, 0.6, Kit.length, colors.cobalt))
		table.insert(border, flat(0.1, x - 2, -Kit.length / 2, 0.6, Kit.length, colors.cobalt))
		for index = 0, 13 do
			local z = -5 - index * 10
			table.insert(border, flat(0.1, x - side * 0.6, z + 3.4, 2.4, 0.7, colors.cobalt))
			table.insert(border, flat(0.1, x + side * 0.6, z, 0.7, 7.4, colors.cobalt))
			table.insert(border, flat(0.14, x - side * 0.7, z - 1, 1.3, 1.3, colors.gold, 45))
		end
	end
	kit:build(border, kit:at(0, 0, 0))

	-- Labirinto quadrado: três voltas, cada uma com uma passagem.
	local seal = {}
	for index, half in { 10, 7, 4 } do
		local gap = 3
		local open = if index % 2 == 1 then 1 else -1
		table.insert(seal, flat(0.1, -half, 0, 1, half * 2 + 1, colors.cobalt))
		table.insert(seal, flat(0.1, half, 0, 1, half * 2 + 1, colors.cobalt))
		table.insert(seal, flat(0.1, 0, -open * half, half * 2 - 1, 1, colors.cobalt))
		local length = half - gap / 2 - 0.5
		for side = -1, 1, 2 do
			table.insert(seal, flat(0.1, side * (gap / 2 + length / 2), open * half, length, 1, colors.cobalt))
		end
	end
	add(seal, {
		flat(0.1, 3.2, 8.5, 1, 2, colors.cobalt),
		flat(0.1, -2.6, -5.5, 1, 2, colors.cobalt),
		flat(0.1, 8.5, -2, 2, 1, colors.cobalt),
		flat(0.1, -5.5, 2, 2, 1, colors.cobalt),
		flat(0.14, 0, 0, 3, 3, colors.gold, 45),
		flat(0.18, 0, 0, 1.4, 1.4, colors.red, 45),
	})
	for _, z in config.seals do
		kit:build(seal, kit:at(0, 0, z))
	end

	-- Machado de duas lâminas, em ouro e cobalto.
	local axe = {
		flat(0.1, 0, 0, 15, 15, colors.cobalt, 45),
		flat(0.14, 0, 0, 13, 13, colors.cream, 45),
		flat(0.18, 0, 0, 0.9, 14, colors.goldDark),
		flat(0.16, -2, 2, 3.4, 3.4, colors.gold),
		flat(0.16, 2, 2, 3.4, 3.4, colors.gold),
		flat(0.17, -4, 2, 1.4, 6, colors.gold),
		flat(0.17, 4, 2, 1.4, 6, colors.gold),
	}
	for _, z in config.axes do
		kit:build(axe, kit:at(0, 0, z))
	end

	for _ = 1, config.tufts do
		local side = if kit.random:NextNumber() < 0.5 then -1 else 1
		local spot = kit:at(side * kit:between(54, 63), 0, kit:between(-130, -12), kit:between(0, 360))
		kit:build(Props.tuft(kit:pick(colors.olive), 0.55), spot, 1, true)
	end
end

-- Chama que tremula, apoiada em `at`.
local function buildFlame(kit: Kit.Kit, colors: Colors, at: CFrame, size: number)
	local rig = kit:rig({
		pieces = {
			piece(1, 1.5, 1, 0, 0.6, 0, colors.flame, { neon = true, joint = "outer", turn = Vector3.new(0, 45, 0) }),
			piece(0.6, 1.5, 0.6, 0, 1.2, 0, colors.flameCore, { neon = true, joint = "tip", turn = Vector3.new(0, 20, 0) }),
		},
		joints = { outer = { pivot = Vector3.zero }, tip = { pivot = Vector3.zero, parent = "outer" } },
	}, size)
	local phase = kit:between(0, 10)
	kit:move(rig, function(_, context)
		local time = context.time * 9 + phase
		rig.pose(at, {
			outer = CFrame.new(0, math.sin(time) * 0.12 * size, 0) * CFrame.Angles(math.sin(time * 0.7) * 0.12, time * 0.25, 0),
			tip = CFrame.new(0, math.sin(time * 1.6) * 0.25 * size, 0) * CFrame.Angles(0, 0, math.cos(time * 0.9) * 0.22),
		})
	end)
end

local function buildPortal(kit: Kit.Kit, config: any, colors: Colors, side: number)
	local at = kit:at(side * config.portal.x, 0, config.portal.z, 180)
	local pieces = {
		piece(6, 2, 6, 0, 1, 0, colors.cobalt),
		piece(6.4, 0.5, 6.4, 0, 2.2, 0, colors.gold),
		drum(1, 4.4, 0, 2.9, 0, colors.cream),
		drum(8, 3.2, 0, 7.4, 0, colors.red),
		drum(0.8, 3.7, 0, 11.6, 0, colors.gold),
		drum(8.4, 3.5, 0, 16, 0, colors.red),
		drum(0.8, 4, 0, 20.4, 0, colors.gold),
		drum(8, 3.8, 0, 24.8, 0, colors.red),
		drum(1, 4.4, 0, 29.3, 0, colors.black),
		drum(0.9, 5.2, 0, 30.3, 0, colors.gold),
		piece(6.2, 1.4, 6.2, 0, 31.4, 0, colors.cobalt),
		piece(6.8, 0.6, 6.8, 0, 32.4, 0, colors.gold),
		drum(1, 2.6, 0, 33.2, 0, colors.goldDark),
		piece(1.4, 1.4, 0.3, 0, 1.1, -3.05, colors.gold, { turn = Vector3.new(0, 0, 45) }),
		piece(1.4, 1.4, 0.3, 0, 1.1, 3.05, colors.gold, { turn = Vector3.new(0, 0, 45) }),
		-- Buganvília subindo pela coluna.
		piece(2.2, 2.4, 1.4, -side * 1.2, 3.6, 1.6, colors.hedge, { turn = Vector3.new(0, 15, 10) }),
		piece(2.4, 2, 1.4, -side * 0.9, 5.4, 1.7, colors.bougainvillea[1], { turn = Vector3.new(0, 20, -12) }),
		piece(1.8, 1.8, 1.3, side * 0.4, 7, 1.9, colors.bougainvillea[3], { turn = Vector3.new(0, 0, 20) }),
	}
	add(pieces, horns(colors.white, 0, 32.7, -1.8, 4.4))
	kit:build(pieces, at)
	buildFlame(kit, colors, at * CFrame.new(0, 33.7, 0), 1.7)
	local light = config.portalLight
	kit:light(at * CFrame.new(0, 34, 4), light.color, light.range, light.brightness, true)
	kit:emitter(at * CFrame.new(0, 35.5, 0), Vector3.new(1.5, 0.5, 1.5), {
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
		Color = ColorSequence.new(colors.flameCore, colors.flame),
		LightEmission = 1,
		Size = NumberSequence.new(0.35, 0),
		Lifetime = NumberRange.new(1, 2),
		Speed = NumberRange.new(3, 5),
		SpreadAngle = Vector2.new(20, 20),
		Rate = 5,
	})
end

local function buildTorch(kit: Kit.Kit, config: any, colors: Colors, spot: any)
	local at = foot(kit, spot.side, spot.z, 81)
	kit:build({
		piece(1.8, 0.8, 1.8, 0, 0.4, 0, colors.cobalt),
		drum(6.4, 0.7, 0, 3.8, 0, colors.goldDark),
		drum(0.5, 1.2, 0, 5.2, 0, colors.red),
		drum(0.9, 2.2, 0, 7.3, 0, colors.gold),
	}, at)
	buildFlame(kit, colors, at * CFrame.new(0, 7.8, 0), 1.1)
	if spot.light then
		local light = config.torchLight
		kit:light(at * CFrame.new(0, 8.6, -2), light.color, light.range, light.brightness, true)
	end
end

local function dolphin(colors: Colors, x: number, y: number, z: number, way: number): Pieces
	local dark = colors.cobaltDark
	return {
		piece(1.9, 0.95, 0.3, x + way * 0.8, y, z, dark, { turn = Vector3.new(0, 0, way * -22) }),
		piece(1.9, 0.6, 0.26, x - way * 0.7, y - 0.05, z, dark, { turn = Vector3.new(0, 0, way * 24) }),
		piece(0.5, 0.9, 0.22, x - way * 0.1, y + 0.7, z, dark, { turn = Vector3.new(0, 0, way * 35) }),
		piece(0.5, 1.4, 0.3, x - way * 1.7, y - 0.55, z, dark, { turn = Vector3.new(0, 0, way * 24) }),
		piece(1.5, 0.35, 0.36, x + way * 0.7, y - 0.4, z, colors.white, { turn = Vector3.new(0, 0, way * -22) }),
	}
end

-- Varanda de colunas vermelhas com o afresco dos golfinhos no fundo.
local function buildLoggia(kit: Kit.Kit, colors: Colors, spot: any)
	local pieces = {
		piece(13, 0.6, 3.4, 0, 0.3, 0.7, colors.cream),
		piece(12, 7, 0.8, 0, 4, 2.3, colors.sky),
		piece(12, 1, 0.9, 0, 1.2, 2.2, colors.gold),
		piece(12.8, 1.2, 3.4, 0, 8.1, 0.8, colors.cobalt),
		piece(13.4, 0.6, 3.9, 0, 9, 0.7, colors.cream),
		piece(1, 1, 0.3, 0, 8.1, -1, colors.gold, { turn = Vector3.new(0, 0, 45) }),
	}
	for index = -1, 1 do
		add(pieces, column(colors, index * 5.4, 0.6, -0.3, 6.9, 1.1))
	end
	add(pieces, dolphin(colors, -2.8, 5.2, 1.8, 1))
	add(pieces, dolphin(colors, 2.9, 3.6, 1.8, -1))
	add(pieces, horns(colors.white, 0, 9.3, 0, 1.9))
	kit:build(pieces, foot(kit, spot.side, spot.z, 81.4))
end

local function buildStall(kit: Kit.Kit, colors: Colors, spot: any)
	local pieces = {
		piece(7, 1.1, 1.8, 0, 1.7, -0.4, colors.wood),
		piece(7.4, 0.3, 2.2, 0, 2.4, -0.4, colors.cream),
	}
	for side = -1, 1, 2 do
		table.insert(pieces, piece(0.4, 5.2, 0.4, side * 3.4, 2.6, -1.4, colors.white))
	end
	for index = -3, 3 do -- toldo listrado
		local color = if index % 2 == 0 then colors.white else colors.cobalt
		table.insert(pieces, piece(1.25, 0.25, 4.6, index * 1.25, 6, 0, color, { turn = Vector3.new(24, 0, 0) }))
	end
	for index, color in { colors.clay, colors.gold, colors.sky, colors.bougainvillea[1], colors.clay } do
		table.insert(pieces, piece(0.8, 0.8, 0.8, index * 1.3 - 3.9, 2.95, -0.5, color, { turn = Vector3.new(0, index * 25, 0) }))
	end
	kit:build(pieces, foot(kit, spot.side, spot.z, 80.6))
end

-- Pedaço alto do labirinto, com hera e uma quina quebrada.
local function buildRuin(kit: Kit.Kit, colors: Colors, spot: any)
	kit:build({
		piece(6, 6, 1.4, 0, 3, 1, colors.cream),
		piece(6.4, 0.6, 1.8, 0, 6.2, 1, colors.cobalt),
		piece(1.4, 4.2, 3.4, -2.3, 2.1, -1.2, colors.creamDark),
		piece(1.8, 0.6, 3.6, -2.3, 4.4, -1.2, colors.cobalt),
		piece(1.6, 1.2, 1.4, 1.6, 0.5, -1.4, colors.creamDark, { turn = Vector3.new(8, 30, 12) }),
		piece(1.8, 3.4, 0.4, 1.7, 4.9, 0.2, colors.hedge),
		piece(1.4, 1.6, 0.5, 1.4, 2.8, 0.15, colors.bougainvillea[1]),
		piece(1.8, 1, 0.6, 2, 6.5, 0.4, colors.bougainvillea[3]),
	}, foot(kit, spot.side, spot.z, 81))
end

local function buildOlive(kit: Kit.Kit, colors: Colors, at: CFrame, size: number)
	local pieces = {
		piece(1.1, 3, 1.1, 0, 1.4, 0, colors.wood, { turn = Vector3.new(0, 20, 12) }),
		piece(0.8, 2.4, 0.8, 0.1, 3.4, 0, colors.wood, { turn = Vector3.new(10, 40, -22) }),
	}
	for index, offset in { Vector3.new(0, 5.8, 0), Vector3.new(-1.7, 4.8, 0.4), Vector3.new(1.8, 5, -0.3), Vector3.new(0.3, 4.7, -1.6) } do
		local width = if index == 1 then 3.2 else 2.5
		table.insert(
			pieces,
			piece(width, width * 0.62, width, offset.X, offset.Y, offset.Z, kit:pick(colors.olive), {
				turn = Vector3.new(kit:between(-8, 8), kit:between(0, 90), kit:between(-8, 8)),
			})
		)
	end
	table.insert(pieces, piece(0.5, 0.6, 0.5, 1.5, 4.1, -1.6, colors.oliveFruit))
	kit:build(pieces, at, size)
end

local function buildAmphora(kit: Kit.Kit, colors: Colors, spot: any, index: number)
	local body = if index % 2 == 0 then colors.clay else colors.cobalt
	local band = if index % 2 == 0 then colors.black else colors.gold
	local at = kit:at(spot.x, 0, spot.z, kit:between(0, 360))
	if index % 3 == 0 then
		at *= CFrame.new(0, 0.85, 0) * CFrame.Angles(math.rad(90), 0, 0)
	end
	kit:build({
		drum(2, 1.9, 0, 1, 0, body),
		drum(0.4, 1.98, 0, 1.4, 0, band),
		drum(0.9, 0.8, 0, 2.5, 0, body),
		drum(0.3, 1.3, 0, 3, 0, band),
	}, at, kit:between(0.95, 1.2))
end

local function buildPlanter(kit: Kit.Kit, colors: Colors, spot: any)
	local pieces = { piece(1.6, 0.6, 4.4, 0, 0.3, 0, colors.cobalt) }
	for index = -1, 1 do
		table.insert(
			pieces,
			piece(1.4, 0.8, 1.4, 0, 1, index * 1.4, if index == 0 then colors.hedge else kit:pick(colors.bougainvillea), {
				turn = Vector3.new(0, kit:between(0, 90), 0),
			})
		)
	end
	kit:build(pieces, kit:at(spot.x, 0, spot.z))
end

local function buildHive(kit: Kit.Kit, colors: Colors, spot: any)
	kit:build({
		piece(2.6, 1.4, 2.6, 0, 0.7, 0, colors.cream),
		drum(1.1, 2.6, 0, 1.9, 0, colors.goldDark),
		drum(1.1, 2.1, 0, 2.9, 0, colors.gold),
		drum(0.9, 1.4, 0, 3.8, 0, colors.goldDark),
		piece(0.6, 0.6, 0.3, 0, 2, -1.25, colors.black),
	}, foot(kit, spot.side, spot.z, 79))
end

-- Muretes alternados; o novelo passa pelas pontas abertas. Devolve o caminho dele.
local function buildLowMaze(kit: Kit.Kit, config: any, colors: Colors): { Vector3 }
	local maze = config.lowMaze
	local pieces, path = {}, {}
	local far, near = maze.side * 76.4, maze.side * 70.1
	table.insert(path, kit:at(near, 0, maze.z + maze.gap / 2).Position)
	for index = 0, maze.walls - 1 do
		local z = maze.z - index * maze.gap
		local opensAtWall = index % 2 == 0
		local middle = maze.side * (if opensAtWall then 72.1 else 74.4)
		add(pieces, {
			piece(5.6, 1, 0.9, middle, 0.5, z, colors.cream),
			piece(5.8, 0.25, 1.2, middle, 1.1, z, colors.cobalt),
			piece(1.3, 1.35, 1.3, middle + maze.side * (if opensAtWall then 2.7 else -2.7), 0.67, z, colors.gold),
		})
		if index % 2 == 1 then
			table.insert(pieces, piece(1.8, 0.5, 1.5, middle + maze.side * 1.4, 1.25, z, kit:pick(colors.bougainvillea), { turn = Vector3.new(0, 20, 0) }))
		end
		local gate = if opensAtWall then far else near
		table.insert(path, kit:at(gate, 0, z + maze.gap / 2).Position)
		table.insert(path, kit:at(gate, 0, z - maze.gap / 2).Position)
	end
	kit:build(pieces, kit:at(0, 0, 0))
	return path
end

local function buildFlag(kit: Kit.Kit, at: CFrame, color: Color3, tip: Color3)
	local rig = kit:rig({
		pieces = {
			piece(1.6, 1.4, 0.15, 0.8, 0, 0, color, { joint = "near" }),
			piece(1.4, 1, 0.15, 2.2, 0, 0, tip, { joint = "far" }),
		},
		joints = { near = { pivot = Vector3.zero }, far = { pivot = Vector3.new(1.6, 0, 0), parent = "near" } },
	})
	local swings = {
		{ joint = "near", turn = Vector3.new(0, 14, 0), rate = 0.7 },
		{ joint = "far", turn = Vector3.new(0, 26, 0), rate = 0.7, phase = 0.75 },
	}
	local phase = kit:between(0, 10)
	kit:move(rig, function(_, context)
		rig.pose(at, Behaviors.swing(swings, context.time + phase))
	end)
end

local function buildPalace(kit: Kit.Kit, colors: Colors, spot: any)
	local at = kit:ledge(spot.side, 1, spot.z, 3.6, 16)
	local pieces = {
		piece(16.4, 4, 7, 0, -1.5, 0.2, colors.creamDark),
		piece(16.8, 0.5, 7.2, 0, 0.6, 0.1, colors.cobalt),
		piece(15.6, 5.4, 3.6, 0, 3.5, 1.8, colors.cream),
		piece(15.7, 1.4, 3.7, 0, 1.6, 1.75, colors.red),
		piece(16.8, 1, 6.8, 0, 6.8, 0.1, colors.cobalt),
		piece(17.2, 0.4, 7.2, 0, 7.5, 0.1, colors.gold),
		piece(10, 4.8, 3.6, 0, 10, 1.7, colors.cream),
		piece(10.1, 1.1, 3.7, 0, 8.3, 1.65, colors.sky),
		piece(11.4, 0.9, 5.4, 0, 12.8, 0.8, colors.red),
		piece(11.8, 0.4, 5.8, 0, 13.4, 0.8, colors.gold),
		piece(2.6, 4, 0.3, 0, 2.9, -0.1, colors.black),
		piece(2, 3, 0.3, 0, 9.3, -0.2, colors.black),
		piece(4, 0.5, 1.2, 0, 1, -2.6, colors.white),
		drum(3.4, 0.25, -7.6, 9.4, -2.6, colors.goldDark),
		drum(3.4, 0.25, 7.6, 9.4, -2.6, colors.goldDark),
	}
	for _, x in { -6.6, -2.6, 2.6, 6.6 } do
		add(pieces, column(colors, x, 0.8, -2.2, 5.5, 1))
	end
	for side = -1, 1, 2 do
		add(pieces, column(colors, side * 4.2, 7.7, -1.2, 4.7, 0.85))
	end
	add(pieces, horns(colors.white, -3.4, 13.6, 0.4, 1.9))
	add(pieces, horns(colors.white, 3.4, 13.6, 0.4, 1.9))
	kit:build(pieces, at)
	local windows = {}
	for _, x in { -4.6, 4.6 } do
		table.insert(windows, piece(1.5, 1.9, 0.3, x, 4, -0.1, colors.windowDay, { neon = true }))
	end
	kit:nightGlow(kit:build(windows, at), colors.windowDay, colors.windowNight)
	for side = -1, 1, 2 do
		buildFlag(kit, at * CFrame.new(side * 7.6, 10.4, -2.6), colors.cobalt, colors.gold)
	end
end

-- Busto do touro de ouro, no alto do penhasco.
local function buildBull(kit: Kit.Kit, config: any, colors: Colors, spot: any)
	local gold, dark = colors.gold, colors.goldDark
	local light = gold:Lerp(WHITE, 0.25)
	local pieces = {
		piece(9, 5, 7.4, 0, -1.8, 0, colors.cobalt),
		piece(9.6, 0.7, 8, 0, 1, 0, colors.cream),
		piece(6, 7, 5.4, 0, 4.4, 1, dark, { turn = Vector3.new(-14, 0, 0) }),
		piece(5.4, 5.2, 5.2, 0, 9.2, -1.2, gold),
		piece(5.8, 1, 2, 0, 11.3, -3.2, light),
		piece(3.8, 3.4, 3.4, 0, 7.8, -4.9, light),
		piece(0.9, 0.7, 0.3, -1, 8.2, -6.6, colors.black),
		piece(0.9, 0.7, 0.3, 1, 8.2, -6.6, colors.black),
		piece(3.9, 0.4, 2.6, 0, 6.8, -5.4, dark),
		piece(0.3, 1.9, 0.3, -0.6, 6.6, -6.8, colors.cobalt),
		piece(0.3, 1.9, 0.3, 0.6, 6.6, -6.8, colors.cobalt),
		piece(1.5, 0.3, 0.3, 0, 5.6, -6.8, colors.cobalt),
		piece(1.7, 1.7, 0.3, 0, 10.3, -3.85, colors.cobalt, { turn = Vector3.new(0, 0, 45) }),
		piece(0.8, 0.8, 0.3, 0, 10.3, -4, colors.white, { turn = Vector3.new(0, 0, 45) }),
	}
	for side = -1, 1, 2 do
		add(pieces, {
			piece(2.4, 1.1, 1.4, side * 3.6, 9.4, -0.6, dark, { turn = Vector3.new(0, 0, side * -18) }),
			piece(2.6, 1.6, 1.6, side * 3.5, 12, -1.4, colors.white, { turn = Vector3.new(0, 0, side * 12) }),
			piece(1.4, 3, 1.4, side * 5.1, 13.4, -1.7, colors.white, { turn = Vector3.new(0, 0, side * -14) }),
			piece(0.9, 2.4, 0.9, side * 5, 15.6, -2.1, colors.white, { turn = Vector3.new(-10, 0, side * 16) }),
			-- Guirlanda de buganvílias no pescoço.
			piece(1.7, 1.5, 1.7, side * 2.9, 3.6, -2.3, colors.bougainvillea[1], { turn = Vector3.new(0, 30, side * 20) }),
			piece(1.8, 1.5, 1.6, side * 1.5, 2.5, -2.9, colors.bougainvillea[3], { turn = Vector3.new(20, 0, side * 10) }),
		})
	end
	local at = kit:ledge(spot.side, 3, spot.z, 6.8, 10) * CFrame.new(0, 1, 0) * CFrame.Angles(0, math.rad(spot.side * 22), 0)
	kit:build(pieces, at, config.bullScale)
	local eyes = {}
	for side = -1, 1, 2 do
		table.insert(eyes, piece(1.1, 0.8, 0.3, side * 1.8, 9.6, -3.85, colors.windowDay, { neon = true }))
	end
	kit:nightGlow(kit:build(eyes, at, config.bullScale), colors.windowDay, colors.windowNight)
end

local function buildPergola(kit: Kit.Kit, colors: Colors, spot: any)
	local pieces = { piece(7.6, 3.4, 5, 0, -1.2, 0.2, colors.cream) }
	for side = -1, 1, 2 do
		table.insert(pieces, piece(0.7, 5.4, 0.7, side * 3.2, 3.1, -1.7, colors.white))
		table.insert(pieces, piece(0.5, 0.5, 6, side * 2, 6.3, 0.1, colors.cobalt))
	end
	table.insert(pieces, piece(8, 0.5, 0.5, 0, 5.9, -1.7, colors.cobalt))
	for index, x in { -2.6, 0.2, 2.8 } do
		table.insert(
			pieces,
			piece(2.9, 1.1, 3.2, x, 6.8, -0.6, colors.bougainvillea[index], { turn = Vector3.new(kit:between(-8, 8), kit:between(0, 60), 0) })
		)
	end
	table.insert(pieces, piece(1.6, 2.6, 1, 2.9, 5, -2, colors.bougainvillea[1]))
	table.insert(pieces, piece(1.4, 1.8, 0.9, -2.7, 5.3, -2, colors.bougainvillea[2]))
	kit:build(pieces, kit:ledge(spot.side, 2, spot.z, 3.2, 7))
end

-- Estandarte pendurado na parede do segundo degrau.
local function buildBanner(kit: Kit.Kit, colors: Colors, spot: any)
	local top = kit:ground(spot.side * 92, spot.z)
	kit:build({
		piece(5.6, 0.5, 0.5, 0, 0, 0, colors.gold),
		piece(4.4, 8, 0.25, 0, -4.2, 0, colors.cobalt),
		piece(3.1, 3.1, 0.22, 0, -8.2, 0, colors.cobalt, { turn = Vector3.new(0, 0, 45) }),
		piece(4.5, 0.6, 0.35, 0, -1.4, 0, colors.gold),
		piece(0.5, 4, 0.4, 0, -4.8, -0.1, colors.gold),
		piece(2.4, 1.1, 0.36, 0, -4, -0.1, colors.gold),
		piece(0.6, 2.4, 0.36, -1.3, -4, -0.1, colors.gold),
		piece(0.6, 2.4, 0.36, 1.3, -4, -0.1, colors.gold),
	}, kit:at(spot.side * 89, top - 2, spot.z, spot.side * 90))
end

local function buildCypress(kit: Kit.Kit, colors: Colors, spot: any)
	local color = kit:pick(colors.cypress)
	kit:build({
		piece(0.8, 2.4, 0.8, 0, 0.4, 0, colors.wood),
		piece(2.6, 3.6, 2.6, 0, 3, 0, color, { turn = Vector3.new(0, 10, 0) }),
		piece(2.1, 4, 2.1, 0, 6.2, 0, color:Lerp(WHITE, 0.08), { turn = Vector3.new(0, 35, 0) }),
		piece(1.3, 3.4, 1.3, 0, 9.4, 0, color, { turn = Vector3.new(0, 15, 0) }),
	}, kit:ledge(spot.side, spot.tier, spot.z, 2.6), kit:between(0.9, 1.15))
end

local function buildVine(kit: Kit.Kit, colors: Colors, spot: any)
	local edge = if spot.tier == 1 then 83.3 else 89.3
	local top = kit:ground(spot.side * (edge + 2.6), spot.z)
	local first = kit.random:NextInteger(1, 3)
	local function tint(index: number): Color3
		return colors.bougainvillea[(first + index) % 3 + 1]
	end
	kit:build({
		piece(5.4, 1.3, 2.6, 0, 0.3, 0.6, tint(0), { turn = Vector3.new(6, 4, 2) }),
		piece(4, 2.2, 1.1, -0.4, -1.2, 0, tint(1), { turn = Vector3.new(0, 0, 4) }),
		piece(1.5, 3.6, 0.9, -1.3, -3.6, 0, tint(2)),
		piece(1.5, 1.8, 0.8, 1.2, -2.6, -0.1, tint(0)),
		piece(1.1, 1.7, 0.6, 2.4, -1.4, 0.1, colors.hedge),
	}, kit:at(spot.side * edge, top, spot.z, spot.side * 90), kit:between(0.9, 1.2))
end

local function addOwl(kit: Kit.Kit, config: any, colors: Colors, spot: any)
	local base = foot(kit, spot.side, spot.z, 78)
	local pieces = column(colors, 0, 0, 0, 8.4, 1.5)
	table.insert(pieces, piece(2, 0.4, 2, 0, 8.6, 0, colors.cobalt))
	kit:build(pieces, base)

	local feathers, pale = Color3.fromRGB(170, 122, 78), Color3.fromRGB(250, 236, 206)
	local rig = kit:rig({
		pieces = {
			piece(1.5, 1.6, 1.2, 0, 0.9, 0, feathers),
			piece(1.1, 1.2, 0.3, 0, 0.8, -0.6, pale),
			piece(1.7, 1.1, 1.3, 0, 2.1, 0, feathers, { joint = "head" }),
			piece(1.45, 0.8, 0.2, 0, 2.1, -0.65, pale, { joint = "head" }),
			piece(0.5, 0.5, 0.15, -0.36, 2.15, -0.76, Color3.fromRGB(255, 176, 0), { joint = "head", neon = true }),
			piece(0.5, 0.5, 0.15, 0.36, 2.15, -0.76, Color3.fromRGB(255, 176, 0), { joint = "head", neon = true }),
			piece(0.25, 0.4, 0.3, 0, 1.9, -0.85, colors.goldDark, { joint = "head" }),
			piece(0.4, 0.6, 0.35, -0.65, 2.75, -0.2, feathers:Lerp(BLACK, 0.3), { joint = "head", turn = Vector3.new(0, 0, 18) }),
			piece(0.4, 0.6, 0.35, 0.65, 2.75, -0.2, feathers:Lerp(BLACK, 0.3), { joint = "head", turn = Vector3.new(0, 0, -18) }),
			piece(0.3, 1.4, 1, -0.85, 0.85, 0.1, feathers:Lerp(BLACK, 0.25), { joint = "left" }),
			piece(0.3, 1.4, 1, 0.85, 0.85, 0.1, feathers:Lerp(BLACK, 0.25), { joint = "right" }),
		},
		joints = {
			head = { pivot = Vector3.new(0, 1.6, 0) },
			left = { pivot = Vector3.new(-0.75, 1.5, 0) },
			right = { pivot = Vector3.new(0.75, 1.5, 0) },
		},
	}, config.owls.scale)
	Behaviors.perch(kit, rig, {
		at = base * CFrame.new(0, 8.8, 0),
		head = "head",
		turn = config.owls.turn,
		every = config.owls.every,
		notice = config.owls.notice,
		swings = {
			{ joint = "left", turn = Vector3.new(0, 0, -7), rest = Vector3.new(0, 0, -7), rate = 0.35 },
			{ joint = "right", turn = Vector3.new(0, 0, 7), rest = Vector3.new(0, 0, 7), rate = 0.35 },
		},
	})
end

local function addSwallows(kit: Kit.Kit, config: any, colors: Colors)
	local settings = config.swallows
	local points = {}
	for index = 0, 11 do -- um oito visto de cima
		local angle = index / 12 * TURN
		local lift = 0.5 + 0.5 * math.sin(angle * 2 + 1)
		local y = settings.low + (settings.high - settings.low) * lift
		table.insert(points, kit:at(68 * math.sin(angle * 2), y, -72 + 55 * math.cos(angle)).Position)
	end
	local blue = colors.cobaltDark
	for index = 1, settings.count do
		local rig = kit:rig({
			pieces = {
				piece(0.6, 0.55, 1.5, 0, 0, 0, blue),
				piece(0.5, 0.3, 1.1, 0, -0.2, -0.25, colors.white),
				piece(0.5, 0.12, 1, 0, 0.05, 1.1, blue, { shape = "Wedge" }),
				piece(1.5, 0.1, 0.6, -0.95, 0.1, 0, colors.cobalt, { joint = "left", turn = Vector3.new(0, 22, 0) }),
				piece(1.5, 0.1, 0.6, 0.95, 0.1, 0, colors.cobalt, { joint = "right", turn = Vector3.new(0, -22, 0) }),
			},
			joints = { left = { pivot = Vector3.new(-0.25, 0.1, 0) }, right = { pivot = Vector3.new(0.25, 0.1, 0) } },
		}, settings.scale * kit:between(0.9, 1.1))
		Behaviors.circuit(kit, rig, {
			points = points,
			speed = settings.speed,
			start = index * settings.spacing,
			glide = 0.3,
			bank = 35,
			bob = 0.8,
			swings = {
				{ joint = "left", turn = Vector3.new(0, 0, 48), rate = 5 },
				{ joint = "right", turn = Vector3.new(0, 0, -48), rate = 5 },
			},
		})
	end
end

-- Cabra que salta de degrau em degrau.
local function addGoat(kit: Kit.Kit, config: any, home: any)
	local settings = config.goats
	local coat, dark, horn = Color3.fromRGB(196, 126, 66), Color3.fromRGB(92, 56, 36), Color3.fromRGB(62, 54, 56)
	local rig = kit:rig({
		pieces = {
			piece(1.3, 1.3, 2.4, 0, 1.8, 0.1, coat),
			piece(0.7, 0.3, 2.45, 0, 2.5, 0.1, dark),
			piece(0.7, 1.3, 0.7, 0, 2.6, -1.1, coat, { joint = "head", turn = Vector3.new(-25, 0, 0) }),
			piece(0.75, 0.75, 1.1, 0, 3.3, -1.6, coat:Lerp(WHITE, 0.15), { joint = "head" }),
			piece(0.3, 0.6, 0.3, 0, 2.75, -1.95, dark, { joint = "head" }),
			piece(0.28, 1.5, 0.35, -0.3, 4.2, -1.1, horn, { joint = "head", turn = Vector3.new(30, 0, 8) }),
			piece(0.28, 1.5, 0.35, 0.3, 4.2, -1.1, horn, { joint = "head", turn = Vector3.new(30, 0, -8) }),
			piece(0.35, 1.2, 0.35, -0.42, 0.6, -0.8, dark, { joint = "front" }),
			piece(0.35, 1.2, 0.35, 0.42, 0.6, -0.8, dark, { joint = "back" }),
			piece(0.35, 1.2, 0.35, -0.42, 0.6, 1, dark, { joint = "back2" }),
			piece(0.35, 1.2, 0.35, 0.42, 0.6, 1, dark, { joint = "front2" }),
			piece(0.35, 0.5, 0.3, 0, 2.4, 1.4, Color3.fromRGB(250, 236, 206), { joint = "tail" }),
		},
		joints = {
			head = { pivot = Vector3.new(0, 2.1, -0.9) },
			front = { pivot = Vector3.new(0, 1.2, -0.8) },
			back = { pivot = Vector3.new(0, 1.2, -0.8) },
			front2 = { pivot = Vector3.new(0, 1.2, 1) },
			back2 = { pivot = Vector3.new(0, 1.2, 1) },
			tail = { pivot = Vector3.new(0, 2.2, 1.3) },
		},
	}, settings.scale)
	local chew = {
		{ joint = "head", turn = Vector3.new(14, 0, 0), rest = Vector3.new(-14, 0, 0), rate = 0.22 },
		{ joint = "tail", turn = Vector3.new(0, 30, 0), rate = 2.4 },
	}
	local function spot(tier: number): Vector3
		return kit:ledge(home.side, tier, home.z + kit:between(-1, 1) * settings.range, 1.7).Position
	end
	local tier = kit.random:NextInteger(1, 2)
	local from = spot(tier)
	local to = from
	local startedAt, jumpsAt = -10, 0
	local yaw = math.rad(home.side * 90)
	kit:move(rig, function(_, context)
		local progress = (context.time - startedAt) / settings.jumpSeconds
		if progress >= 1 then
			from = to
			local offset = (context.player - to) * Vector3.new(1, 0, 1)
			local scared = tier < 3 and offset.Magnitude < settings.scare and progress > 1.6
			if jumpsAt == 0 then
				jumpsAt = context.time + kit:between(1, settings.every[2])
			elseif scared or context.time > jumpsAt then
				tier = if scared then tier + 1 elseif tier == 1 then 2 elseif tier == 3 then 2 else kit:pick({ 1, 3 })
				to = spot(tier)
				startedAt, progress = context.time, 0
				jumpsAt = context.time + kit:between(settings.every[1], settings.every[2])
				local way = to - from
				yaw = math.atan2(-way.X, -way.Z)
			end
		end
		if progress >= 1 then
			-- Depois do pouso, vira-se para o corredor.
			local turn = CFrame.Angles(0, yaw, 0):Lerp(CFrame.Angles(0, math.rad(home.side * 60), 0), math.clamp(progress - 1, 0, 1))
			rig.pose(turn + to, Behaviors.swing(chew, context.time + home.z))
			return
		end
		local lift = 4 * 5.5 * progress * (1 - progress)
		local stretch = math.sin(progress * math.pi)
		local front, back = CFrame.Angles(stretch * 0.9, 0, 0), CFrame.Angles(-stretch * 0.9, 0, 0)
		rig.pose(
			CFrame.new(from:Lerp(to, progress) + Vector3.yAxis * lift) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0.5 * (1 - 2 * progress), 0, 0),
			{ front = front, back = front, front2 = back, back2 = back }
		)
	end)
end

-- Enxame em volta da colmeia; de tempos em tempos desenha um oito no ar.
local function addBees(kit: Kit.Kit, config: any, colors: Colors, hive: any)
	local settings = config.bees
	local center = foot(kit, hive.side, hive.z, 79) * CFrame.new(0, 4.2, 0)
	local bees = {}
	for index = 1, settings.perHive do
		bees[index] = kit:rig({
			pieces = {
				piece(0.55, 0.55, 0.9, 0, 0, 0, colors.gold),
				piece(0.6, 0.6, 0.25, 0, 0, 0.1, colors.black),
				piece(1.3, 0.06, 0.45, 0, 0.35, 0, colors.white, { alpha = 0.35, joint = "wings" }),
			},
			joints = { wings = { pivot = Vector3.new(0, 0.3, 0) } },
		}, settings.scale)
	end
	local angle, push = 0, 0
	kit:move(bees[1], function(dt, context)
		local radius = settings.radius * (1 - 0.85 * context.night)
		angle += settings.speed / settings.radius * dt
		local near = (context.player - center.Position).Magnitude < settings.flee + settings.radius
		push += ((if near then 4 else 0) - push) * math.min(dt * 4, 1)
		local eight = context.time % 15 < 4
		local function place(turn: number): Vector3
			if eight then
				return Vector3.new(math.sin(turn) * 4.2, 1.6 + math.sin(turn * 2) * 1.8 + push, -1.5)
			end
			return Vector3.new(math.cos(turn) * radius, math.sin(turn * 1.7) * 1.1 + push, math.sin(turn) * radius)
		end
		for index, bee in bees do
			local turn = angle + index / #bees * (if eight then 3 else TURN)
			local here, ahead = center * place(turn), center * place(turn + 0.1)
			bee.pose(CFrame.lookAt(here, ahead), { wings = CFrame.Angles(0, 0, math.sin(context.time * 60 + index) * 0.6) })
		end
	end)
end

-- Ouriço: passeia, e perto do jogador vira bola e rola para a parede.
local function addHedgehog(kit: Kit.Kit, config: any, home: any)
	local settings = config.hedgehogs
	local spines, tips, face = Color3.fromRGB(92, 60, 44), Color3.fromRGB(150, 104, 70), Color3.fromRGB(248, 214, 164)
	local middle = 0.95
	local rig = kit:rig({
		pieces = {
			piece(1.3, 1.3, 1.3, 0, middle, 0.1, spines, { turn = Vector3.new(45, 0, 45) }),
			piece(1.3, 1.3, 1.3, 0, middle, 0.1, tips, { turn = Vector3.new(0, 45, 20) }),
			piece(0.9, 0.7, 0.8, 0, 0.75, -0.95, face, { joint = "head" }),
			piece(0.28, 0.28, 0.28, 0, 0.8, -1.42, BLACK, { joint = "head" }),
			piece(0.16, 0.24, 0.12, -0.28, 0.98, -1.35, BLACK, { joint = "head" }),
			piece(0.16, 0.24, 0.12, 0.28, 0.98, -1.35, BLACK, { joint = "head" }),
			piece(0.9, 0.35, 0.4, 0, 0.17, -0.45, face, { joint = "front" }),
			piece(0.9, 0.35, 0.4, 0, 0.17, 0.65, face, { joint = "back" }),
		},
		joints = {
			head = { pivot = Vector3.new(0, middle, -0.5) },
			front = { pivot = Vector3.new(0, 0.5, -0.4) },
			back = { pivot = Vector3.new(0, 0.5, 0.6) },
		},
	}, settings.scale)
	local walk = {
		{ joint = "front", turn = Vector3.new(24, 0, 0), rate = 2.5 },
		{ joint = "back", turn = Vector3.new(24, 0, 0), rate = 2.5, phase = 0.5 },
		{ joint = "head", turn = Vector3.new(5, 7, 0), rate = 1.2 },
	}
	local wallSide = if home.x < 0 then -1 else 1
	local function choose(): Vector3
		return kit:at(home.x + kit:between(-0.5, 0.5) * home.width, 0, home.z + kit:between(-0.5, 0.5) * home.length).Position
	end
	local position, target = choose(), choose()
	local wallX = math.abs(home.x) + home.width / 2 + 1
	local yaw, waitUntil = 0, 0
	local curledAt: number? = nil
	local rollFrom, rollTo = position, position
	kit:move(rig, function(dt, context)
		local time = context.time
		local near = ((position - context.player) * Vector3.new(1, 0, 1)).Magnitude < settings.scare
		if not curledAt and near then
			curledAt = time
			rollFrom = position
			rollTo = Vector3.new(wallSide * wallX, position.Y, position.Z)
			yaw = math.rad(-wallSide * 90)
		end
		if curledAt then
			local since = time - curledAt
			local closed = math.clamp(math.min(since / 0.25, (settings.curlSeconds + 1.5 - since) / 0.4), 0, 1)
			local roll = math.clamp((since - 0.25) / 1.1, 0, 1)
			roll = 1 - (1 - roll) * (1 - roll)
			position = rollFrom:Lerp(rollTo, roll)
			local center = middle * settings.scale
			rig.pose(
				CFrame.new(position)
					* CFrame.Angles(0, yaw, 0)
					* CFrame.new(0, center, 0)
					* CFrame.Angles(-roll * TURN * (if rollFrom == rollTo then 0 else 1), 0, 0)
					* CFrame.new(0, -center, 0),
				{
					head = CFrame.new(0, 0, closed * 1.1 * settings.scale),
					front = CFrame.new(0, closed * 0.6 * settings.scale, 0),
					back = CFrame.new(0, closed * 0.6 * settings.scale, 0),
				}
			)
			if since > settings.curlSeconds + 1.5 then
				if near then
					curledAt = time - 1.5 -- continua fechado, sem rolar de novo
				else
					curledAt = nil
					target = choose()
				end
			end
			return
		end
		local offset = target - position
		local moving = time > waitUntil
		if moving and offset.Magnitude < 0.2 then
			target = choose()
			waitUntil = time + kit:between(1, 4)
			moving = false
		elseif moving then
			local wanted = math.atan2(-offset.X, -offset.Z)
			yaw += ((wanted - yaw + math.pi) % TURN - math.pi) * math.min(dt * 5, 1)
			position += offset.Unit * math.min(settings.speed * (1 + context.night * 0.5) * dt, offset.Magnitude)
		end
		rig.pose(CFrame.new(position) * CFrame.Angles(0, yaw, 0), Behaviors.swing(walk, time, if moving then 1 else 0.15))
	end)
end

-- O novelo de Ariadne rola sozinho pelos muretes, deixando o fio para trás.
local function addYarn(kit: Kit.Kit, config: any, colors: Colors, path: { Vector3 })
	local settings = config.yarn
	local radius = 0.9
	local function ring(turn: Vector3): Kit.Piece
		return piece(0.3, 1.88, 1.88, 0, radius, 0, colors.white, { shape = "Cylinder", turn = turn, joint = "ball" })
	end
	local rig = kit:rig({
		pieces = {
			piece(1.8, 1.8, 1.8, 0, radius, 0, settings.color, { shape = "Ball", joint = "ball" }),
			ring(Vector3.new(0, 20, 0)),
			ring(Vector3.new(0, 80, 35)),
			ring(Vector3.new(0, -40, 60)),
			piece(0.2, 0.12, 0.9, 0.2, 0.25, 1, colors.white, { turn = Vector3.new(0, 12, 0) }),
			piece(0.2, 0.12, 0.9, 0.2, 0.25, 1.8, settings.color, { turn = Vector3.new(0, -14, 0) }),
		},
		joints = { ball = { pivot = Vector3.new(0, radius, 0) } },
	})
	local tail = rig.parts[#rig.parts]
	local left, right = Instance.new("Attachment"), Instance.new("Attachment")
	left.Position, right.Position = Vector3.new(-0.2, 0, 0), Vector3.new(0.2, 0, 0)
	left.Parent, right.Parent = tail, tail
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = left, right
	trail.Color = ColorSequence.new(settings.color)
	trail.Transparency = NumberSequence.new(0.1, 1)
	trail.Lifetime = 5
	trail.MinLength = 0.3
	trail.Enabled = false
	trail.Parent = tail
	kit:onSleep(function()
		trail.Enabled = false
		trail:Clear()
	end)

	local position = path[1]
	local index, way = 2, 1
	local yaw, rolled, hop = 0, 0, 0
	kit:move(rig, function(dt, context)
		local near = (position - context.player).Magnitude < settings.scare
		local step = (if near then settings.fleeSpeed else settings.speed) * dt
		rolled += step
		while step > 0 do
			local offset = path[index] - position
			local advance = math.min(step, offset.Magnitude)
			if offset.Magnitude > 0.01 then
				position += offset.Unit * advance
				yaw += ((math.atan2(-offset.X, -offset.Z) - yaw + math.pi) % TURN - math.pi) * math.min(dt * 10, 1)
			end
			step -= math.max(advance, 0.01)
			if (path[index] - position).Magnitude < 0.01 then
				if index + way < 1 or index + way > #path then
					way = -way
				end
				index += way
			end
		end
		hop += ((if near then 1 else 0) - hop) * math.min(dt * 5, 1)
		local lift = math.abs(math.sin(context.time * 8)) * 0.9 * hop
		rig.pose(
			CFrame.new(position + Vector3.yAxis * lift) * CFrame.Angles(0, yaw, 0),
			{ ball = CFrame.Angles(-rolled / radius, 0, 0) }
		)
		trail.Enabled = true
	end)
end

local function addButterflies(kit: Kit.Kit, config: any)
	local settings = config.butterflies
	for index, home in settings.homes do
		local color = settings.wings[(index - 1) % #settings.wings + 1]
		local rig = kit:rig({
			pieces = {
				piece(0.2, 0.22, 1, 0, 0, 0, BLACK),
				piece(1.1, 0.07, 1.3, -0.62, 0, 0, color, { joint = "left", turn = Vector3.new(0, 12, 0) }),
				piece(1.1, 0.07, 1.3, 0.62, 0, 0, color, { joint = "right", turn = Vector3.new(0, -12, 0) }),
			},
			joints = { left = { pivot = Vector3.zero }, right = { pivot = Vector3.zero } },
		}, settings.scale)
		Behaviors.flutter(kit, rig, {
			center = kit:at(home.x, home.y, home.z).Position,
			size = Vector3.new(7, 4, 11),
			speed = settings.speed,
			flee = 6,
			swings = {
				{ joint = "left", turn = Vector3.new(0, 0, 50), rest = Vector3.new(0, 0, -20), rate = 4 },
				{ joint = "right", turn = Vector3.new(0, 0, -50), rest = Vector3.new(0, 0, 20), rate = 4 },
			},
		})
	end
end

-- Homem deitado no ar, com asas de madeira, cera e penas.
local function createFlyer(kit: Kit.Kit, colors: Colors, tunic: Color3, hair: Color3): Kit.Rig
	local skin = Color3.fromRGB(232, 170, 120)
	local pieces = {
		piece(1.3, 0.9, 2, 0, 0, 0, tunic),
		piece(1.4, 1, 0.35, 0, 0, 0.5, colors.gold),
		piece(1.6, 0.7, 1.1, 0, -0.05, 1.4, tunic),
		piece(1, 1, 1, 0, 0.3, -1.5, skin),
		piece(1.1, 0.5, 1.1, 0, 0.75, -1.4, hair),
		piece(0.45, 0.45, 1.8, -0.4, -0.1, 2.6, skin, { joint = "legLeft" }),
		piece(0.45, 0.45, 1.8, 0.4, -0.1, 2.6, skin, { joint = "legRight" }),
	}
	for side = -1, 1, 2 do
		local joint = if side < 0 then "left" else "right"
		local tip = joint .. "Tip"
		add(pieces, {
			piece(3.8, 0.35, 0.4, side * 2.3, 0.3, -0.7, colors.goldDark, { joint = joint }),
			piece(3, 0.15, 2, side * 2, 0.25, 0.4, colors.white, { joint = joint }),
			piece(2.4, 0.15, 1.8, side * 4.6, 0.25, 0.2, colors.cream, { joint = tip, turn = Vector3.new(0, side * -14, 0) }),
			piece(1.6, 0.14, 1.1, side * 6.1, 0.24, 0.5, if tunic == colors.white then colors.gold else colors.sky, { joint = tip, turn = Vector3.new(0, side * -26, 0) }),
		})
	end
	return kit:rig({
		pieces = pieces,
		joints = {
			left = { pivot = Vector3.new(-0.5, 0.3, 0) },
			right = { pivot = Vector3.new(0.5, 0.3, 0) },
			leftTip = { pivot = Vector3.new(-3.6, 0.3, 0), parent = "left" },
			rightTip = { pivot = Vector3.new(3.6, 0.3, 0), parent = "right" },
			legLeft = { pivot = Vector3.new(-0.4, 0, 1.8) },
			legRight = { pivot = Vector3.new(0.4, 0, 1.8) },
		},
	}, 1.35)
end

-- O momento uau: Dédalo e Ícaro cruzam o vale; o filho faz uma volta completa e perde penas.
local function addIcarus(kit: Kit.Kit, config: any, colors: Colors)
	local settings = config.icarus
	local father = createFlyer(kit, colors, colors.white, Color3.fromRGB(196, 190, 184))
	local son = createFlyer(kit, colors, colors.cobalt, Color3.fromRGB(116, 62, 34))
	local swings = {
		{ joint = "left", turn = Vector3.new(0, 0, 24), rate = 1.1 },
		{ joint = "right", turn = Vector3.new(0, 0, -24), rate = 1.1 },
		{ joint = "leftTip", turn = Vector3.new(0, 0, 22), rate = 1.1, phase = -0.15 },
		{ joint = "rightTip", turn = Vector3.new(0, 0, -22), rate = 1.1, phase = -0.15 },
		{ joint = "legLeft", turn = Vector3.new(12, 0, 0), rate = 1.6 },
		{ joint = "legRight", turn = Vector3.new(-12, 0, 0), rate = 1.6 },
	}
	-- Mergulha no meio do vale e sobe para passar pelos penhascos.
	local function route(progress: number): Vector3
		local across = progress * 2 - 1
		local y = settings.low + (settings.high - settings.low) * across * across
		return kit:at(114 * across, y, -5 - 134 * progress).Position
	end
	local function heading(progress: number): CFrame
		return CFrame.lookAt(route(progress), route(progress + 0.01))
	end
	local loopFrom, loopTo = 0.4, 0.6
	local feathers = kit:emitter(CFrame.new(route(0.5)) + Vector3.yAxis * settings.loop, Vector3.one * 5, {
		Texture = "rbxasset://textures/whiteCircle.png",
		Color = ColorSequence.new(colors.white),
		Size = NumberSequence.new(0.7, 0.4),
		Squash = NumberSequence.new(1.2),
		Transparency = NumberSequence.new(0, 1),
		Lifetime = NumberRange.new(3, 4),
		Speed = NumberRange.new(1, 3),
		SpreadAngle = Vector2.new(180, 180),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-120, 120),
		Acceleration = Vector3.new(1, -1.6, 0),
	})
	local startsAt: number? = nil
	local dropped = false
	local function rest(time: number?)
		father.hide()
		son.hide()
		dropped = false
		startsAt = if time then time + kit:between(settings.every[1], settings.every[2]) else nil
	end
	kit:onSleep(function()
		rest()
	end)
	kit:move(nil, function(_, context)
		local start = startsAt or context.time + settings.delay
		startsAt = start
		local progress = (context.time - start) / settings.seconds
		if progress < 0 then
			return
		elseif progress > 1.06 then
			rest(context.time)
			return
		elseif progress < 0.02 and context.night > 0.35 then
			startsAt = context.time + 5
			return
		end
		if progress <= 1 then
			father.pose(heading(progress), Behaviors.swing(swings, context.time))
		else
			father.hide()
		end
		local behind = progress - 0.06
		if behind < 0 then
			return
		end
		local at = heading(behind) * CFrame.new(5, 2, 0)
		local loop = math.clamp((behind - loopFrom) / (loopTo - loopFrom), 0, 1)
		if loop > 0 and loop < 1 then
			local angle = loop * TURN
			at = at * CFrame.new(0, (1 - math.cos(angle)) * settings.loop, -math.sin(angle) * settings.loop) * CFrame.Angles(angle, 0, 0)
			if loop > 0.45 and not dropped then
				dropped = true
				feathers:Emit(8)
			end
		end
		son.pose(at, Behaviors.swing(swings, context.time + 0.4, if loop > 0 and loop < 1 then 0.3 else 1))
	end)
end

local function addParticles(kit: Kit.Kit, config: any, colors: Colors)
	local fading = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.15),
		NumberSequenceKeypoint.new(0.8, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	kit:emitter(kit:at(0, 6, -Kit.length / 2), Vector3.new(162, 8, 140), {
		Texture = "rbxasset://textures/whiteCircle.png",
		Color = ColorSequence.new(Color3.fromRGB(255, 214, 96)),
		LightEmission = 1,
		Size = NumberSequence.new(0.2),
		Transparency = fading,
		Lifetime = NumberRange.new(5, 7),
		Speed = NumberRange.new(0.3, 1),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0.4, 0.05, 0),
		Rate = config.pollenRate,
	})
	for side = -1, 1, 2 do
		kit:emitter(kit:at(side * 82, 25, -Kit.length / 2), Vector3.new(12, 1, 136), {
			Texture = "rbxasset://textures/whiteCircle.png",
			Color = ColorSequence.new(colors.bougainvillea[1], colors.bougainvillea[3]),
			Size = NumberSequence.new(0.42),
			Squash = NumberSequence.new(0.8),
			Transparency = fading,
			Lifetime = NumberRange.new(6, 8),
			EmissionDirection = Enum.NormalId.Bottom,
			Speed = NumberRange.new(2.5, 4),
			SpreadAngle = Vector2.new(25, 25),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-120, 120),
			Acceleration = Vector3.new(-side * 0.5, 0, 0),
			Rate = config.petalRate,
		})
	end
end

function Crete.build(kit: Kit.Kit, config: any)
	local colors: Colors = config.colors
	buildFloor(kit, config, colors)
	for side = -1, 1, 2 do
		buildPortal(kit, config, colors, side)
	end
	Arches.crete(kit, colors, config.portal.z)
	kit:stretches(config, function(part, spots)
		for _, spot in spots.torches do
			buildTorch(part, spots, colors, spot)
		end
		for _, spot in spots.loggias do
			buildLoggia(part, colors, spot)
		end
		for _, spot in spots.stalls do
			buildStall(part, colors, spot)
		end
		for _, spot in spots.doors do
			part:build(Props.door(colors.cobalt, colors.gold), foot(part, spot.side, spot.z, 82.6))
		end
		for _, spot in spots.ruins do
			buildRuin(part, colors, spot)
		end
		for _, spot in spots.olives do
			buildOlive(part, colors, foot(part, spot.side, spot.z, 80.6, part:between(-40, 40)), part:between(1, 1.2))
		end
		for index, spot in spots.amphoras do
			buildAmphora(part, colors, spot, index)
		end
		for _, spot in spots.planters do
			buildPlanter(part, colors, spot)
		end
		for _, spot in spots.palaces do
			buildPalace(part, colors, spot)
		end
		for _, spot in spots.bulls do
			buildBull(part, spots, colors, spot)
		end
		for _, spot in spots.pergolas do
			buildPergola(part, colors, spot)
		end
		for _, spot in spots.banners do
			buildBanner(part, colors, spot)
		end
		for _, spot in spots.cypresses do
			buildCypress(part, colors, spot)
		end
		for _, spot in spots.vines do
			buildVine(part, colors, spot)
		end

		for _, spot in spots.owlColumns do
			part:animals(addOwl, spots, colors, spot)
		end
		for _, home in spots.goats.homes do
			part:animals(addGoat, spots, home)
		end
		for _, hive in spots.hives do
			buildHive(part, colors, hive)
			part:animals(addBees, spots, colors, hive)
		end
		for _, home in spots.hedgehogs.homes do
			part:animals(addHedgehog, spots, home)
		end
		if spots.lowMaze then
			part:animals(addYarn, spots, colors, buildLowMaze(part, spots, colors))
		end
		part:animals(addButterflies, spots)
	end)
	kit:animals(addSwallows, config, colors)
	kit:animals(addIcarus, config, colors)
	addParticles(kit, config, colors)
end

return Crete
