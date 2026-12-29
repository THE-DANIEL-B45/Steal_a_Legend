--!strict
-- Floresta dos Yokais: festival de um santuário, com um dragão que se enrola na lua.
-- As quantidades, cores e velocidades ficam em Config/Places/Yokai.
local Life = script.Parent.Parent
local Behaviors = require(Life:WaitForChild("Behaviors"))
local Kit = require(Life:WaitForChild("Kit"))
local Path = require(Life:WaitForChild("Path"))
local Props = require(Life:WaitForChild("Props"))

local piece = Kit.piece
local UPRIGHT = Vector3.new(0, 0, 90) -- cilindro em pé
local NEON = { neon = true }
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new()
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local DOT = "rbxasset://textures/whiteCircle.png"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local FADE = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.2, 0.15),
	NumberSequenceKeypoint.new(0.75, 0.3),
	NumberSequenceKeypoint.new(1, 1),
})

type Pieces = { Kit.Piece }

local Yokai = {}

local function disc(width: number, height: number, x: number, y: number, z: number, color: Color3, extra: Kit.Extra?): Kit.Piece
	local options: Kit.Extra = extra or {}
	options.shape = "Cylinder"
	options.turn = UPRIGHT
	return piece(height, width, width, x, y, z, color, options)
end

local function glow(kit: Kit.Kit, colors: any, parts: { BasePart }, kind: string)
	local lit = {}
	for _, part in parts do
		if part.Material == Enum.Material.Neon then
			table.insert(lit, part)
		end
	end
	kit:nightGlow(lit, colors[kind], colors[kind .. "Night"])
end

---------------------------------------------------------------- Chão

local function buildFloor(kit: Kit.Kit, config: any)
	local colors = config.palette
	local columns, rows = math.round(Kit.half * 2 / 15), math.round(Kit.length / 15)
	local width, length = Kit.half * 2 / columns, Kit.length / rows
	for row = 0, rows - 1 do
		for column = 0, columns - 1 do
			local color = colors.tiles[(row + column) % 2 + 1]:Lerp(WHITE, kit:between(0, 0.1))
			kit:build({ piece(width - 0.2, 0.12, length - 0.2, 0, 0.06, 0, color, { shadow = false }) }, kit:at((column + 0.5) * width - Kit.half, 0, -(row + 0.5) * length))
		end
	end
	for _, flower in config.flowers do
		local pieces: Pieces = { disc(2.4, 0.18, 0, 0.09, 0, colors.gold) }
		for index = 1, 5 do
			local angle = index / 5 * math.pi * 2
			table.insert(pieces, disc(3.6, 0.15, math.sin(angle) * 3.1, 0.075, math.cos(angle) * 3.1, colors.white))
		end
		-- Só a planta baixa cresce: as alturas ficam iguais.
		for _, item in pieces do
			item.size *= Vector3.new(1, flower.scale, flower.scale)
			item.at = item.at.Rotation + item.at.Position * Vector3.new(flower.scale, 1, flower.scale)
		end
		kit:build(pieces, kit:at(flower.x, 0, flower.z))
	end
	for _ = 1, config.petals do
		local size = kit:between(0.6, 1.1)
		kit:build(
			{ piece(size, 0.05, size * 0.7, 0, 0.15, 0, kit:pick(colors.blossom), { shadow = false }) },
			kit:at(kit:between(-66, 54), 0, kit:between(-138, -10), kit:between(0, 360)),
			1,
			true
		)
	end
	for _ = 1, config.tufts do
		local side = if kit:between(0, 1) < 0.5 then -1 else 1
		kit:build(Props.tuft(colors.bamboo, kit:between(0.8, 1.3)), kit:at(side * kit:between(80, 83), 0.1, kit:between(-140, -9), kit:between(0, 360)), 1, true)
	end
end

local function lotus(color: Color3, gold: Color3): Pieces
	local pieces: Pieces = { piece(0.5, 0.5, 0.5, 0, 0.45, 0, gold) }
	for index = 0, 3 do
		local turn = CFrame.Angles(0, index * math.pi / 2, 0)
		local petal = piece(0.8, 0.9, 0.2, 0, 0, 0, color:Lerp(WHITE, index % 2 * 0.2))
		petal.at = turn * CFrame.new(0, 0.42, -0.5) * CFrame.Angles(math.rad(-32), 0, 0)
		table.insert(pieces, petal)
	end
	return pieces
end

local function buildPond(kit: Kit.Kit, colors: any, pond: any, water: Color3, plants: boolean)
	local width, depth = pond.width, pond.depth
	local pieces: Pieces = {
		piece(width, 0.15, depth, 0, 0.075, 0, water, { shadow = false }),
		piece(width * 0.4, 0.05, 0.5, -width * 0.15, 0.155, depth * 0.22, colors.waterLight, { shadow = false }),
		piece(width * 0.25, 0.05, 0.4, width * 0.2, 0.155, -depth * 0.15, colors.waterLight, { shadow = false }),
	}
	-- A borda baixa de pedras, em toda a volta.
	local function rim(length: number, place: (offset: number) -> CFrame)
		local count = math.round(length / 5)
		for index = 1, count do
			local tint = kit:pick({ colors.stone, colors.lightStone })
			local stone = piece(length / count + 0.1, kit:between(0.35, 0.58), kit:between(1, 1.5), 0, 0, 0, tint)
			stone.at = place((index - 0.5) * length / count - length / 2) * CFrame.new(0, stone.size.Y / 2, 0)
			table.insert(pieces, stone)
		end
	end
	for _, side in { -1, 1 } do
		rim(width + 1, function(offset)
			return CFrame.new(offset, 0, side * depth / 2)
		end)
		rim(depth - 1, function(offset)
			return CFrame.new(side * width / 2, 0, offset) * CFrame.Angles(0, math.pi / 2, 0)
		end)
	end
	kit:build(pieces, kit:at(pond.x, 0, pond.z))
	if not plants then
		return
	end
	local inward = -math.sign(pond.x)
	for index, spot in { Vector2.new(0.36, 0.34), Vector2.new(0.3, -0.36), Vector2.new(0.02, 0.38), Vector2.new(-0.1, -0.34) } do
		local at = kit:at(pond.x + inward * spot.X * width, 0.12, pond.z + spot.Y * depth, kit:between(0, 360))
		local size = kit:between(2, 2.9)
		kit:build({ disc(size, 0.14, 0, 0.08, 0, colors.lily:Lerp(WHITE, kit:between(0, 0.15))) }, at)
		if index <= 2 then
			kit:build(lotus(colors.lotus, colors.gold), at * CFrame.new(0, 0.08, 0), 1.25)
		end
	end
end

-- Arco ao longo de Z.
local function buildBridge(kit: Kit.Kit, colors: any, bridge: any)
	local pieces: Pieces = {}
	local span = bridge.length / 6
	local function height(index: number): number
		return 1.5 * (1 - (index / 3) ^ 2)
	end
	for index = -3, 2 do
		local from, to = height(index), height(index + 1)
		local tilt = math.deg(math.atan2(to - from, span))
		local z, y = -(index + 0.5) * span, (from + to) / 2
		local turn = { turn = Vector3.new(tilt, 0, 0) }
		table.insert(pieces, piece(3.6, 0.4, span + 0.25, 0, y + 0.2, z, if index % 2 == 0 then colors.wood else colors.darkRed, turn))
	end
	for _, side in { -1, 1 } do
		for index = -1, 1 do
			local z = index * bridge.length / 3
			local rise = if index == 0 then 0 else -index * 14
			local y = if index == 0 then 2.75 else 2.05
			table.insert(pieces, piece(0.35, 0.4, bridge.length / 3 + 0.2, side * 1.8, y, z, colors.red, { turn = Vector3.new(-rise, 0, 0) }))
		end
		for _, share in { -0.5, -0.17, 0.17, 0.5 } do
			local tall = math.abs(share) < 0.3
			table.insert(pieces, piece(0.6, 2, 0.6, side * 1.8, if tall then 2 else 1, share * bridge.length, colors.red))
			table.insert(pieces, piece(0.8, 0.4, 0.8, side * 1.8, if tall then 3.1 else 2.1, share * bridge.length, colors.gold))
		end
	end
	kit:build(pieces, kit:at(bridge.x, 0, bridge.z))
end

---------------------------------------------------------------- Construções

-- Torii gigante na entrada da região.
local function buildGate(kit: Kit.Kit, colors: any)
	local pieces: Pieces = {
		piece(175, 2.6, 3, 0, 32.8, 0, colors.red),
		piece(182, 1.4, 4.2, 0, 34.8, 0, colors.roof),
		piece(5, 5, 0.6, 0, 33.6, 2, colors.gold, { turn = Vector3.new(0, 0, 45) }),
		piece(3.4, 3.4, 0.6, 0, 33.6, 2.3, colors.red, { turn = Vector3.new(0, 0, 45) }),
	}
	for _, side in { -1, 1 } do
		local x = side * 80
		for _, item in {
			piece(4.8, 2.2, 4.8, x, 1.1, 0, colors.black),
			piece(3.4, 30, 3.4, x, 16.5, 0, colors.red),
			piece(4, 0.9, 4, x, 30.9, 0, colors.gold),
			piece(4, 0.7, 4, x, 2.6, 0, colors.gold),
			piece(4.2, 1.1, 4.2, x, 17, 0, colors.cream), -- corda sagrada
			piece(0.9, 2.6, 0.15, x - 0.9, 15.4, 2.1, colors.white),
			piece(0.9, 2.6, 0.15, x + 0.9, 15.4, 2.1, colors.white),
			piece(8, 1.5, 4.4, side * 93, 35.6, 0, colors.roof, { turn = Vector3.new(0, 0, side * 14) }),
			piece(1.8, 2.4, 1.8, x, 11.6, 3.2, colors.lantern, NEON),
			piece(2.2, 0.4, 2.2, x, 13, 3.2, colors.black),
			piece(0.4, 0.4, 2, x, 13.6, 2.4, colors.black),
		} do
			table.insert(pieces, item)
		end
	end
	glow(kit, colors, kit:build(pieces, kit:at(0, 0, -5)), "lantern")
end

-- Um andar de templo com a frente em Z negativo: paredes, janelas acesas e telhado de pontas douradas.
local function storey(colors: any, y: number, width: number, depth: number, height: number, columns: number): Pieces
	local pieces: Pieces = {
		piece(width, height, depth, 0, y + height / 2, 0, colors.red),
		piece(width - 1, height * 0.55, 0.3, 0, y + height * 0.52, -depth / 2 - 0.1, colors.window, NEON),
		piece(width + 3, 0.7, depth + 3, 0, y + height + 0.35, 0, colors.roof),
		piece(width + 0.8, 0.8, depth + 0.8, 0, y + height + 1.1, 0, colors.roofLight),
	}
	for index = 1, columns do
		local x = (index - 0.5) / columns * (width - 1) - (width - 1) / 2
		table.insert(pieces, piece(0.4, height * 0.6, 0.4, x, y + height * 0.52, -depth / 2 - 0.2, colors.darkRed))
	end
	for _, side in { -1, 1 } do
		table.insert(pieces, piece(1.1, 1, 1.1, side * (width / 2 + 1.4), y + height + 0.7, -depth / 2 - 1.4, colors.gold))
	end
	return pieces
end

local function append(target: Pieces, source: Pieces)
	table.move(source, 1, #source, #target + 1, target)
end

local function pagoda(colors: any): Pieces
	local pieces: Pieces = {
		piece(11, 5, 8, 0, -1.6, 0, colors.stone),
		disc(0.7, 4, 0, 22.4, 0, colors.gold),
		piece(1.5, 1.5, 1.5, 0, 21.4, 0, colors.gold, { turn = Vector3.new(0, 45, 0) }),
	}
	append(pieces, storey(colors, 0.9, 9, 6.6, 4.6, 3))
	append(pieces, storey(colors, 7.4, 7, 5.2, 4.2, 2))
	append(pieces, storey(colors, 13.5, 5, 4, 4, 1))
	return pieces
end

local function teahouse(colors: any): Pieces
	local pieces: Pieces = {
		piece(10.5, 5, 7, 0, -1.6, 0, colors.stone),
		piece(6, 0.9, 4, 0, 8.4, 0, colors.roof),
		piece(1, 1.8, 1, 0, 9.6, 0, colors.gold),
	}
	append(pieces, storey(colors, 0.9, 8.5, 5.5, 5, 3))
	return pieces
end

-- O grande salão no fim do corredor, com a lua nascendo atrás.
local function buildShrine(kit: Kit.Kit, config: any)
	local colors = config.palette
	local pieces: Pieces = {
		piece(44, 1, 8, 0, 0.6, 0, colors.stone),
		piece(16, 0.5, 2.4, 0, 0.25, -5, colors.lightStone),
		piece(9, 8.5, 0.5, 0, 5.3, -3.3, colors.black),
		piece(0.5, 8.5, 0.7, 0, 5.3, -3.4, colors.gold),
		piece(5, 2.6, 0.6, 0, 14, -5.6, colors.gold),
		piece(4, 1.7, 0.6, 0, 14, -5.8, colors.black),
		piece(20, 1.2, 3, 0, 27, 1, colors.roof),
	}
	for _, side in { -1, 1 } do
		append(pieces, {
			piece(2, 10.5, 2, side * 20, 6, -3.2, colors.red),
			piece(2, 10.5, 2, side * 6.2, 6, -3.2, colors.red),
			piece(5, 1.3, 7, side * 24.4, 13.1, -0.5, colors.roof, { turn = Vector3.new(0, 0, side * 24) }),
			piece(4, 1.2, 6, side * 17.4, 24.7, 0.5, colors.roof, { turn = Vector3.new(0, 0, side * 24) }),
			piece(1.4, 3.2, 1.4, side * 9.6, 28.4, 1, colors.gold, { turn = Vector3.new(0, 0, -side * 20) }),
		})
	end
	append(pieces, storey(colors, 1, 42, 6, 10.5, 6))
	append(pieces, storey(colors, 14, 28, 5, 9, 5))
	local lanterns: Pieces = {}
	for _, side in { -1, 1 } do
		append(lanterns, {
			piece(2.6, 3.4, 2.6, side * 13, 8.4, -5.4, colors.lantern, NEON),
			piece(3, 0.5, 3, side * 13, 10.3, -5.4, colors.black),
			piece(3, 0.5, 3, side * 13, 6.5, -5.4, colors.black),
		})
	end
	local at = kit:at(0, 0, config.shrineZ, 180)
	glow(kit, colors, kit:build(pieces, at), "window")
	glow(kit, colors, kit:build(lanterns, at), "lantern")

	local moon = config.moon
	local size, color = moon.size, colors.moon
	local face = Vector3.new(0, 90, 0)
	kit:build({
		piece(0.8, size, size, 0, 0, 0, color, { shape = "Cylinder", turn = face, neon = true }),
		piece(0.6, size + 3, size + 3, 0, 0, -0.5, color:Lerp(Color3.fromRGB(240, 90, 60), 0.55), { shape = "Cylinder", turn = face }),
		piece(0.4, size + 6, size + 6, 0, 0, -1, color:Lerp(Color3.fromRGB(190, 60, 130), 0.8), { shape = "Cylinder", turn = face }),
		piece(0.3, size * 0.2, size * 0.2, size * 0.2, -size * 0.17, 0.4, color:Lerp(BLACK, 0.1), { shape = "Cylinder", turn = face }),
		piece(0.3, size * 0.13, size * 0.13, size * 0.31, size * 0.02, 0.4, color:Lerp(BLACK, 0.1), { shape = "Cylinder", turn = face }),
		piece(0.3, size * 0.1, size * 0.1, size * 0.05, -size * 0.31, 0.4, color:Lerp(BLACK, 0.1), { shape = "Cylinder", turn = face }),
	}, kit:at(0, moon.y, moon.z))
end

local function smallTorii(colors: any): Pieces
	local pieces: Pieces = {
		piece(9.6, 0.8, 1, 0, 9, 0, colors.red),
		piece(8.6, 0.6, 0.7, 0, 7.4, 0, colors.red),
		piece(11.4, 0.6, 1.5, 0, 9.7, 0, colors.roof),
		piece(1, 1.2, 1.1, 0, 8.2, 0, colors.gold),
	}
	for _, side in { -1, 1 } do
		append(pieces, {
			piece(0.9, 9, 0.9, side * 3.6, 4.5, 0, colors.red),
			piece(1.5, 1.2, 1.5, side * 3.6, 0.6, 0, colors.black),
		})
	end
	return pieces
end

local function stoneLantern(colors: any): Pieces
	return {
		piece(1.9, 0.6, 1.9, 0, 0.3, 0, colors.stone),
		piece(0.8, 1.6, 0.8, 0, 1.4, 0, colors.lightStone),
		piece(1.8, 0.4, 1.8, 0, 2.4, 0, colors.stone),
		piece(1.1, 1, 1.1, 0, 3.1, 0, colors.window, NEON),
		piece(2.4, 0.5, 2.4, 0, 3.85, 0, colors.roof),
		piece(1.1, 0.6, 1.1, 0, 4.4, 0, colors.roofLight),
	}
end

-- Pano vermelho com a flor, pendurado na parede.
local function wallBanner(colors: any): Pieces
	return {
		piece(0.6, 9.4, 0.6, -2.9, 9, 0, colors.black),
		piece(7, 0.5, 0.6, 0, 13, -0.2, colors.gold),
		piece(4.6, 6.4, 0.25, 0.1, 9.5, -0.2, colors.red),
		piece(3.2, 3.2, 0.24, 0.1, 6.4, -0.2, colors.red, { turn = Vector3.new(0, 0, 45) }),
		piece(2.6, 0.95, 0.2, 0.1, 9.6, -0.42, colors.white),
		piece(0.95, 2.6, 0.2, 0.1, 9.6, -0.44, colors.white),
		piece(0.95, 0.95, 0.2, 0.1, 9.6, -0.55, colors.gold, { turn = Vector3.new(0, 0, 45) }),
	}
end

---------------------------------------------------------------- Plantas

local function cherry(kit: Kit.Kit, colors: any): Pieces
	local pink = kit:pick(colors.blossom)
	return {
		piece(1.1, 3.4, 1.1, 0, 1.6, 0, colors.bark, { turn = Vector3.new(0, 0, 8) }),
		piece(0.7, 2.6, 0.7, -0.9, 3.7, 0, colors.bark, { turn = Vector3.new(0, 0, 35) }),
		piece(4.4, 2, 4, 0, 5, 0, pink),
		piece(3, 1.6, 3.2, 0.3, 6.5, 0.1, pink:Lerp(WHITE, 0.18)),
		piece(2.6, 1.7, 2.6, -2.2, 4.8, -0.8, pink:Lerp(WHITE, 0.1), { turn = Vector3.new(0, 25, 0) }),
		piece(2.4, 1.5, 2.6, 2.2, 4.4, -0.5, pink:Lerp(BLACK, 0.08), { turn = Vector3.new(0, -20, 0) }),
	}
end

local function buildGreatCherry(kit: Kit.Kit, colors: any, at: CFrame)
	local pink, light, deep = colors.blossom[1], colors.blossom[3], colors.blossom[2]
	local pieces: Pieces = {
		piece(3.4, 11, 3.4, 0, 2, 0, colors.bark),
		piece(2.4, 7, 2.4, -2.2, 9.2, 0, colors.bark, { turn = Vector3.new(0, 0, 32) }),
		piece(2.2, 7, 2.2, 2.4, 9, 0, colors.bark, { turn = Vector3.new(0, 0, -36) }),
		piece(1.8, 6, 1.8, 0.4, 9, -2.4, colors.bark, { turn = Vector3.new(-38, 0, 0) }),
		piece(11, 4, 9, 0, 13.6, 0, pink),
		piece(8, 3.4, 7, 0.6, 16.8, 0.4, light),
		piece(5, 2.4, 4.4, 0.2, 19.4, 0, light:Lerp(WHITE, 0.25)),
		piece(6.4, 3.4, 6, -6.4, 12.2, -0.8, deep, { turn = Vector3.new(0, 20, 0) }),
		piece(4.4, 2.2, 4.2, -6, 14.8, -0.6, pink, { turn = Vector3.new(0, 10, 0) }),
		piece(6.2, 3.4, 6, 6.4, 12, -0.6, pink, { turn = Vector3.new(0, -18, 0) }),
		piece(4.2, 2.2, 4, 6, 14.6, -0.4, light, { turn = Vector3.new(0, -8, 0) }),
		piece(6, 3, 4.6, 0, 11.4, -5, deep, { turn = Vector3.new(0, 8, 0) }),
	}
	for index, spot in { Vector3.new(-6.6, 8, -2), Vector3.new(6.2, 7.6, -2), Vector3.new(-1.8, 7, -6) } do
		append(pieces, {
			piece(0.15, 2.4, 0.15, spot.X, spot.Y + 2.2, spot.Z, colors.black),
			piece(1.7, 2.1 + index * 0.1, 1.7, spot.X, spot.Y, spot.Z, colors.lantern, NEON),
		})
	end
	glow(kit, colors, kit:build(pieces, at), "lantern")
end

local function bamboo(kit: Kit.Kit, colors: any): Pieces
	local pieces: Pieces = {}
	for index = 1, 3 do
		local height, x, z = kit:between(7, 11), (index - 2) * 1.3, kit:between(-0.6, 0.6)
		local lean = Vector3.new(0, 0, kit:between(-5, 5))
		append(pieces, {
			piece(0.65, height, 0.65, x, height / 2 - 0.3, z, if index == 2 then colors.bambooDark else colors.bamboo, { turn = lean }),
			piece(2.4, 0.25, 0.8, x + 0.8, height * 0.72, z - 0.3, colors.bamboo, { turn = Vector3.new(0, index * 70, 24) }),
		})
	end
	table.insert(pieces, piece(2.2, 0.25, 0.8, -1.9, 5, -0.4, colors.bambooDark, { turn = Vector3.new(0, 30, -26) }))
	return pieces
end

local function wisteria(kit: Kit.Kit, colors: any): Pieces
	local color = kit:pick(colors.wisteria)
	return {
		piece(2.8, 0.8, 1.2, 0, 0, 0, colors.bambooDark),
		piece(2.4, 1.5, 1, 0, -1, 0, color),
		piece(1.9, 1.5, 0.9, 0.2, -2.3, -0.1, color:Lerp(WHITE, 0.2)),
		piece(1.4, 1.5, 0.8, -0.15, -3.6, 0, color:Lerp(WHITE, 0.08)),
		piece(0.8, 1.4, 0.6, 0.1, -4.8, -0.1, color:Lerp(WHITE, 0.32)),
	}
end

---------------------------------------------------------------- Montagem dos lados

local function buildFoot(kit: Kit.Kit, config: any)
	local colors = config.palette
	for _, side in { -1, 1 } do
		local turn = side * 90
		for _, z in config.lamps do
			glow(kit, colors, kit:build(Props.lamp(colors.wood, colors.black, colors.window), kit:at(side * 81.4, 0, z, turn)), "window")
		end
		for _, z in config.doors do
			kit:build(Props.door(colors.lightStone, colors.red), kit:at(side * 83, 0, z, turn))
		end
		for _, z in config.smallTorii do
			kit:build(smallTorii(colors), kit:at(side * 79.6, 0, z, turn))
		end
		for _, z in config.banners do
			kit:build(wallBanner(colors), kit:at(side * 83, 0, z, turn))
		end
		for _, z in config.wisterias do
			local y = kit:ground(side * 86.5, z)
			kit:build(wisteria(kit, colors), kit:at(side * 83.5, y - 0.2, z + kit:between(-1, 1), turn), kit:between(0.9, 1.2))
		end
	end
	for _, spot in config.stoneLanterns do
		glow(kit, colors, kit:build(stoneLantern(colors), kit:at(spot.x, 0, spot.z)), "window")
	end
	for _, spot in config.cherries do
		kit:build(cherry(kit, colors), kit:at(spot.x, 0, spot.z, kit:between(0, 360)), kit:between(1.25, 1.5))
	end
	for _, spot in config.bamboos do
		kit:build(bamboo(kit, colors), kit:at(spot.x, 0, spot.z, 90))
	end
end

-- Panos na parede do fundo do corredor, dos dois lados do salão.
local function buildEndBanners(kit: Kit.Kit, config: any)
	for _, x in config.endBanners do
		kit:build(wallBanner(config.palette), kit:at(x, -3, config.shrineZ - 1.2, 180), 1.35)
	end
end

-- Cordão de lanternas entre dois postes, na beira do primeiro degrau.
local function buildLanternString(kit: Kit.Kit, config: any, side: number)
	local colors, from, to = config.palette, config.lanternString.from, config.lanternString.to
	local x, middle, length = side * 84.8, (from + to) / 2, from - to
	local y = kit:ground(side * 86.5, middle)
	local pieces: Pieces = {}
	for _, tip in { -1, 1 } do
		append(pieces, {
			piece(0.5, 7.5, 0.5, tip * length / 2, 3, 0, colors.red),
			piece(length / 2, 0.15, 0.15, tip * length / 4, 6, 0, colors.black, { turn = Vector3.new(0, 0, tip * 5) }),
		})
	end
	for index = -2, 2 do
		local hang = 4.6 + math.abs(index) * 0.35
		append(pieces, {
			piece(1.3, 1.6, 1.3, index * length / 6, hang, 0, if index % 2 == 0 then colors.lantern else colors.window, NEON),
			piece(1.5, 0.3, 1.5, index * length / 6, hang + 0.9, 0, colors.black),
		})
	end
	kit:build(pieces, kit:at(x, y, middle, side * 90))
end

local function buildLedges(kit: Kit.Kit, config: any)
	local colors = config.palette
	for _, side in { -1, 1 } do
		glow(kit, colors, kit:build(pagoda(colors), kit:ledge(side, 1, config.pagoda, 5, 9), 1.1), "window")
		glow(kit, colors, kit:build(teahouse(colors), kit:ledge(side, 2, config.teahouse, 3.8, 9)), "window")
		buildGreatCherry(kit, colors, kit:ledge(side, 3, config.greatCherry, 6, 6))
		buildLanternString(kit, config, side)
		kit:light(kit:at(side * 82, 20, config.pagoda), config.light.warm, 26, 1.8, true)
		kit:light(kit:at(side * 95, 48, config.greatCherry), config.light.warm, 30, 1.8, true)
	end
	for _, spot in config.ledgeBamboos do
		kit:build(bamboo(kit, colors), kit:ledge(spot.side, spot.tier, spot.z, 2.5, 3), kit:between(1, 1.25))
	end
	for _, spot in config.ledgeLanterns do
		glow(kit, colors, kit:build(stoneLantern(colors), kit:ledge(spot.side, spot.tier, spot.z, 2.4), 1.2), "window")
	end
end

---------------------------------------------------------------- Ryūjin

local function dragonHead(dragon: any, colors: any): Kit.Design
	local red, orange = dragon.body[1], dragon.body[2]
	local pieces: Pieces = {
		piece(4.2, 3.2, 4.4, 0, 0, 0, red),
		piece(3.1, 1.7, 3.8, 0, 0, -3.8, red:Lerp(orange, 0.35)),
		piece(3.4, 0.9, 1.2, 0, 0.9, -5.2, colors.gold),
		piece(2.7, 0.4, 3.2, 0, -0.95, -3.8, colors.white), -- dentes
		piece(2.9, 0.8, 3.8, 0, -2.3, -3.1, red, { joint = "jaw" }),
		piece(2.1, 0.4, 3, 0, -1.8, -3.1, dragon.belly, { joint = "jaw", neon = true }),
		piece(1.3, 1.8, 0.8, 0, -3.3, -3.8, colors.gold, { joint = "jaw", turn = Vector3.new(-20, 0, 0) }),
		piece(1.8, 3.8, 0.7, 0, 2.4, 2, dragon.mane, { neon = true, turn = Vector3.new(38, 0, 0) }),
	}
	for _, side in { -1, 1 } do
		append(pieces, {
			piece(0.4, 1.2, 1.5, side * 2, 0.55, -1.4, colors.white, NEON),
			piece(0.6, 1.3, 0.6, side * 1.2, -1.2, -5.2, colors.white, { turn = Vector3.new(0, 45, 0) }), -- presas
			piece(0.3, 0.9, 0.6, side * 2.15, 0.5, -1.7, colors.black),
			piece(1, 0.6, 2.4, side * 1.8, 1.6, -1.4, dragon.mane, { neon = true, turn = Vector3.new(-14, 0, side * 14) }),
			piece(0.7, 3, 0.7, side * 1.2, 2.8, 0.9, colors.gold, { turn = Vector3.new(42, 0, -side * 14) }),
			piece(0.5, 2.6, 0.5, side * 1.8, 4.5, 2.7, colors.gold, { turn = Vector3.new(68, 0, -side * 20) }),
			piece(0.7, 3.2, 1.8, side * 2.6, 0.6, 2, dragon.mane, { neon = true, turn = Vector3.new(34, 0, -side * 48) }),
			piece(0.7, 2.4, 1.6, side * 2.4, -1.4, 1.8, orange, { turn = Vector3.new(-30, 0, side * 48) }),
			piece(0.3, 0.3, 6, side * 2.4, 0.1, -2.6, colors.gold, { joint = if side < 0 then "left" else "right", turn = Vector3.new(0, side * 24, 0) }),
		})
	end
	return {
		pieces = pieces,
		joints = {
			jaw = { pivot = Vector3.new(0, -1.4, -1.2) },
			left = { pivot = Vector3.new(-1.4, 0.1, -5) },
			right = { pivot = Vector3.new(1.4, 0.1, -5) },
		},
	}
end

local function dragonSegment(dragon: any, colors: any, index: number): Kit.Design
	local share = (index - 1) / (dragon.segments - 1)
	local width = dragon.width[1] + (dragon.width[2] - dragon.width[1]) * share ^ 1.4
	local color = (dragon.body[1] :: Color3):Lerp(dragon.body[2], share)
	local length = dragon.spacing + 0.7
	local pieces: Pieces = {
		piece(width, width * 0.92, length, 0, 0, 0, if index % 2 == 0 then color else color:Lerp(BLACK, 0.1)),
		piece(width * 0.7, width * 0.2, length, 0, -width * 0.48, 0, dragon.belly, NEON),
	}
	if index % 2 == 1 then
		table.insert(pieces, piece(width * 0.22, width * 0.75, length * 0.7, 0, width * 0.6, 0.3, dragon.mane, { neon = true, turn = Vector3.new(24, 0, 0) }))
	end
	if index == 4 or index == 13 then
		for _, side in { -1, 1 } do
			append(pieces, {
				piece(1, 2.4, 1.1, side * width * 0.55, -width * 0.5, 0.6, color, { turn = Vector3.new(40, 0, side * 26) }),
				piece(1.5, 0.5, 1.7, side * width * 0.8, -width * 0.86, -0.2, colors.gold),
			})
		end
	elseif index == dragon.segments then
		append(pieces, {
			piece(0.4, 3.4, 3, 0, 0.8, 2.6, dragon.mane, { neon = true, turn = Vector3.new(-50, 0, 0) }),
			piece(3.6, 0.4, 2.6, 0, 0, 2.6, dragon.belly, { neon = true, turn = Vector3.new(0, 45, 0) }),
		})
	end
	return { pieces = pieces }
end

local function buildDragon(kit: Kit.Kit, config: any)
	local dragon, colors = config.dragon, config.palette
	local points: { Vector3 } = {}
	for _, spot in dragon.path do
		table.insert(points, kit:at(spot.X, spot.Y, spot.Z).Position)
	end
	local path = Path.new(points, true)
	local head = kit:rig(dragonHead(dragon, colors), dragon.headScale)
	local body: { Kit.Rig } = {}
	for index = 1, dragon.segments do
		body[index] = kit:rig(dragonSegment(dragon, colors, index))
	end
	local pearl = kit:rig({
		pieces = {
			piece(2.2, 2.2, 2.2, 0, 0, 0, dragon.pearl, { shape = "Ball", neon = true }),
			piece(0.3, 3.4, 3.4, 0, 0, 0, colors.gold, { shape = "Cylinder", turn = Vector3.new(0, 35, 30) }),
		},
	})

	-- Brasas que ficam no caminho do corpo.
	for _, index in { 3, 12 } do
		local embers = kit:emitter(kit:at(0, 0, -Kit.length / 2), Vector3.one, {
			Texture = DOT,
			Color = ColorSequence.new(Color3.fromRGB(255, 190, 60), Color3.fromRGB(255, 60, 10)),
			LightEmission = 1,
			Size = NumberSequence.new(0.55, 0.1),
			Transparency = FADE,
			Lifetime = NumberRange.new(1, 2),
			Rate = 16,
			Speed = NumberRange.new(0.5, 2),
			SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(0, 1.5, 0),
		})
		embers.Parent = body[index].parts[1]
	end
	local moon = config.moon
	local burst = kit:emitter(kit:at(0, moon.y, moon.z + 2), Vector3.new(moon.size, moon.size, 1), {
		Texture = SPARKLE,
		Color = ColorSequence.new(Color3.fromRGB(255, 220, 110), Color3.fromRGB(255, 90, 60)),
		LightEmission = 1,
		Size = NumberSequence.new(2.4, 0.4),
		Transparency = FADE,
		Lifetime = NumberRange.new(2, 3.5),
		Speed = NumberRange.new(6, 16),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 1.5,
		Acceleration = Vector3.new(0, -2, 0),
	})

	local moonSpot = points[dragon.moonAt]
	local travelled = 0
	local near = false
	local function spot(distance: number): Vector3
		local wave = distance / dragon.waveLength * math.pi * 2
		return path.at(distance) * Vector3.new(math.sin(wave * 0.7) * dragon.sway, math.sin(wave) * dragon.wave, 0)
	end
	kit:move(head, function(dt, context)
		travelled = (travelled + dragon.speed * dt) % path.length
		-- Pescoço e corpo começam atrás do crânio.
		for index, segment in body do
			local distance = travelled - 2.6 - (index - 1) * dragon.spacing
			segment.pose(CFrame.lookAt(spot(distance), spot(distance + 1)))
		end
		local time = context.time
		local here = spot(travelled)
		head.pose(CFrame.lookAt(here, spot(travelled + 2)), {
			jaw = CFrame.Angles(math.rad(-12 - 9 * math.sin(time * 1.6)), 0, 0),
			left = CFrame.Angles(math.rad(14 * math.sin(time * 2.4)), math.rad(-8 * math.sin(time * 1.7)), 0),
			right = CFrame.Angles(math.rad(14 * math.sin(time * 2.4 + 1)), math.rad(8 * math.sin(time * 1.7)), 0),
		})
		pearl.pose(CFrame.new(spot(travelled + dragon.pearlAhead + math.sin(time * 0.9) * 2)) * CFrame.Angles(0, time * 2, 0))
		local close = (here - moonSpot).Magnitude < 8
		if close and not near then
			burst:Emit(dragon.sparks)
		end
		near = close
	end, true)
end

---------------------------------------------------------------- Bichos

local function koi(spots: Color3, colors: any): Kit.Design
	return {
		pieces = {
			piece(1, 0.9, 2.4, 0, 0, 0, colors.white),
			piece(1.04, 0.5, 0.8, 0, 0.24, -0.95, spots),
			piece(1.04, 0.5, 0.8, 0, 0.24, 0.6, spots),
			piece(1, 0.16, 1.5, 0, 0.3, 1.7, spots:Lerp(WHITE, 0.35), { joint = "tail" }),
			piece(2.2, 0.14, 0.7, 0, 0.12, -0.3, colors.white),
		},
		joints = { tail = { pivot = Vector3.new(0, 0, 1.1) } },
	}
end

local function buildKoi(kit: Kit.Kit, config: any)
	local fish, colors = config.koi, config.palette
	local swings = { { joint = "tail", turn = Vector3.new(0, 32, 0), rate = 1.6 } }
	for index, pond in config.ponds.koi do
		for number = 1, fish.perPond[index] do
			local points = {}
			for step = 0, 7 do
				local angle = step / 8 * math.pi * 2
				local reach = 0.27 + 0.07 * ((step + number) % 2)
				table.insert(points, kit:at(pond.x + math.cos(angle) * pond.width * reach, 0.16, pond.z + math.sin(angle) * pond.depth * reach).Position)
			end
			Behaviors.circuit(kit, kit:rig(koi(fish.spots[(number - 1) % #fish.spots + 1], colors), 1.35), {
				points = points,
				speed = fish.speed, -- igual para todas, senão uma atravessa a outra
				start = number / fish.perPond[index],
				swings = swings,
				bank = 0,
			})
		end
	end
	local pond, leap = config.ponds.koi[1], fish.leap
	local splash = kit:emitter(kit:at(pond.x, 0.4, pond.z), Vector3.new(1, 0.2, 1), {
		Texture = DOT,
		Color = ColorSequence.new(Color3.fromRGB(190, 240, 255)),
		Size = NumberSequence.new(0.5, 0.15),
		Transparency = NumberSequence.new(0.1, 1),
		Lifetime = NumberRange.new(0.5, 0.8),
		Speed = NumberRange.new(6, 11),
		SpreadAngle = Vector2.new(35, 35),
		Acceleration = Vector3.new(0, -30, 0),
	})
	Behaviors.leap(kit, kit:rig(koi(fish.spots[1], colors), 1.4), {
		from = kit:at(pond.x - 6, 0.2, pond.z - 4).Position,
		to = kit:at(pond.x + 3, 0.2, pond.z + 4).Position,
		height = leap.height,
		seconds = leap.seconds,
		every = leap.every,
		swings = { { joint = "tail", turn = Vector3.new(0, 30, 0), rate = 4 } },
		splash = function(position)
			(splash.Parent :: BasePart).Position = position
			splash:Emit(14)
		end,
	})
end

-- Asas abertas no desenho; de pé, ficam dobradas para trás.
local function crane(colors: any): Kit.Design
	local pieces: Pieces = {
		piece(1.3, 1.2, 2.8, 0, 3.3, 0, colors.white),
		piece(1.1, 0.6, 1.3, 0, 3.4, 1.8, colors.black, { turn = Vector3.new(-18, 0, 0) }),
		piece(0.45, 2.4, 0.45, 0, 4.7, -1.5, colors.black, { joint = "neck", turn = Vector3.new(-12, 0, 0) }),
		piece(0.75, 0.7, 1, 0, 6, -1.9, colors.white, { joint = "neck" }),
		piece(0.6, 0.25, 0.7, 0, 6.42, -1.9, colors.red, { joint = "neck" }),
		piece(0.22, 0.22, 1.3, 0, 5.95, -3, colors.gold, { joint = "neck" }),
	}
	for _, side in { -1, 1 } do
		local wing = if side < 0 then "left" else "right"
		append(pieces, {
			piece(0.2, 2.9, 0.2, side * 0.35, 1.4, 0.2, colors.black, { joint = "legs" }),
			piece(2.6, 0.22, 2, side * 1.9, 3.8, 0, colors.white, { joint = wing }),
			piece(1.5, 0.2, 1.6, side * 3.9, 3.8, 0.25, colors.black, { joint = wing }),
		})
	end
	return {
		pieces = pieces,
		joints = {
			neck = { pivot = Vector3.new(0, 3.6, -1.2) },
			legs = { pivot = Vector3.new(0, 2.8, 0.2) },
			left = { pivot = Vector3.new(-0.6, 3.8, 0) },
			right = { pivot = Vector3.new(0.6, 3.8, 0) },
		},
	}
end

local function buildStandingCranes(kit: Kit.Kit, config: any)
	local cranes, colors = config.cranes, config.palette
	for index, spot in cranes.standing do
		local rig = kit:rig(crane(colors))
		local at = kit:at(spot.x, 0.1, spot.z, spot.turn)
		local startsAt, dance = 0, 0
		kit:move(rig, function(dt, context)
			local time = context.time
			if startsAt == 0 then
				startsAt = time + index * 2
			elseif time > startsAt + cranes.danceSeconds then
				startsAt = time + kit:between(cranes.danceEvery[1], cranes.danceEvery[2])
			elseif time < startsAt and (context.player - at.Position).Magnitude < cranes.notice then
				startsAt = time
			end
			dance += ((if time >= startsAt then 1 else 0) - dance) * math.min(dt * 5, 1)
			local beat = time * 5 + index * math.pi
			local lift = math.max(0, math.sin(beat)) * 1.6 * dance
			local fold, flap = math.rad(82 * (1 - dance)), math.rad(dance * (18 + 28 * math.sin(beat * 2)))
			local bow = -10 * math.sin(time * 0.7 + index) - dance * 32 * math.cos(beat)
			rig.pose(at * CFrame.new(0, lift, 0) * CFrame.Angles(0, dance * math.sin(beat / 2) * 0.6, 0), {
				neck = CFrame.Angles(math.rad(bow), math.rad(24 * math.sin(time * 0.45 + index * 2)), 0),
				left = CFrame.Angles(0, fold, 0) * CFrame.Angles(0, 0, -flap),
				right = CFrame.Angles(0, -fold, 0) * CFrame.Angles(0, 0, flap),
			})
		end)
	end
end

local function buildFlyingCrane(kit: Kit.Kit, config: any)
	local cranes, colors = config.cranes, config.palette
	local points = {}
	for _, spot in { Vector3.new(54, 17, -16), Vector3.new(74, 23, -62), Vector3.new(66, 28, -112), Vector3.new(6, 24, -118), Vector3.new(-66, 27, -108), Vector3.new(-74, 20, -54), Vector3.new(-42, 16, -16) } do
		table.insert(points, kit:at(spot.X, spot.Y, spot.Z).Position)
	end
	Behaviors.circuit(kit, kit:rig(crane(colors), 1.15), {
		points = points,
		speed = cranes.flySpeed,
		glide = 0.3,
		bank = 30,
		bob = 0.5,
		swings = {
			{ joint = "left", turn = Vector3.new(0, 0, -34), rate = 0.9 },
			{ joint = "right", turn = Vector3.new(0, 0, 34), rate = 0.9 },
			{ joint = "neck", turn = Vector3.new(3, 0, 0), rate = 0.9, rest = Vector3.new(-58, 0, 0) },
			{ joint = "legs", turn = Vector3.new(4, 0, 0), rate = 0.9, rest = Vector3.new(-82, 0, 0) },
		},
	})
end

-- Espíritos verdes que balançam a cabeça aos estalos e se escondem de quem chega perto.
local function buildKodamas(kit: Kit.Kit, config: any)
	local kodamas, colors = config.kodamas, config.palette
	local design: Kit.Design = {
		pieces = {
			piece(0.9, 1, 0.8, 0, 0.5, 0, kodamas.color),
			piece(1.5, 1.2, 1.2, 0, 1.6, 0, kodamas.color:Lerp(WHITE, 0.2), { joint = "head" }),
			piece(0.32, 0.42, 0.1, -0.36, 1.7, -0.62, colors.black, { joint = "head" }),
			piece(0.32, 0.42, 0.1, 0.36, 1.6, -0.62, colors.black, { joint = "head" }),
			piece(0.9, 0.15, 0.6, 0.3, 2.4, 0, colors.bamboo, { joint = "head", turn = Vector3.new(0, 30, 24) }),
		},
		joints = { head = { pivot = Vector3.new(0, 1.1, 0) } },
	}
	for index, spot in kodamas.spots do
		local rig = kit:rig(design, kodamas.scale)
		local at = kit:ledge(spot.side, spot.tier, spot.z, 2.2, 2)
		local changesAt, wanted, turn, sunk = 0, 0, 0, 0
		kit:move(rig, function(dt, context)
			if context.time > changesAt then
				changesAt = context.time + kit:between(kodamas.headEvery[1], kodamas.headEvery[2])
				wanted = kit:between(-42, 42)
			end
			turn += (wanted - turn) * math.min(dt * 18, 1)
			local offset = (at.Position - context.player) * Vector3.new(1, 0, 1)
			local hidden = offset.Magnitude < kodamas.hideDistance
			sunk += ((if hidden then 1 else 0) - sunk) * math.min(dt * (if hidden then 9 else 1.5), 1)
			local sway = math.sin(context.time * 1.6 + index) * 3
			rig.pose(at * CFrame.new(0, -sunk * 6, 0) * CFrame.Angles(0, 0, math.rad(sway)), {
				head = CFrame.Angles(0, math.rad(turn * 0.5), math.rad(turn)),
			})
		end)
	end
end

local function buildOrigami(kit: Kit.Kit, config: any)
	local origami = config.origami
	local points = {}
	for _, spot in { Vector3.new(-66, 24, -56), Vector3.new(-34, 17, -84), Vector3.new(0, 15, -62), Vector3.new(36, 18, -88), Vector3.new(68, 25, -58), Vector3.new(40, 30, -32), Vector3.new(0, 27, -52), Vector3.new(-36, 30, -36) } do
		table.insert(points, kit:at(spot.X, spot.Y, spot.Z).Position)
	end
	for index = 1, origami.count do
		local color: Color3 = origami.colors[(index - 1) % #origami.colors + 1]
		local shade = color:Lerp(BLACK, 0.14)
		local rig = kit:rig({
			pieces = {
				piece(0.55, 0.8, 1.5, 0, 0, 0, shade, { shape = "Wedge", turn = Vector3.new(0, 180, 0) }),
				piece(0.2, 1.5, 0.35, 0, 0.6, -0.9, color, { turn = Vector3.new(-32, 0, 0) }),
				piece(0.2, 1.6, 0.35, 0, 0.6, 1.1, color, { turn = Vector3.new(42, 0, 0) }),
				piece(0.14, 2.2, 1.7, -1.2, 0.3, 0.1, color, { shape = "Wedge", joint = "left", turn = Vector3.new(0, 0, 90) }),
				piece(0.14, 2.2, 1.7, 1.2, 0.3, 0.1, color, { shape = "Wedge", joint = "right", turn = Vector3.new(0, 0, -90) }),
			},
			joints = { left = { pivot = Vector3.new(-0.15, 0.3, 0) }, right = { pivot = Vector3.new(0.15, 0.3, 0) } },
		}, origami.scale)
		Behaviors.circuit(kit, rig, {
			points = points,
			speed = origami.speed,
			start = index * 0.03,
			bob = 0.8,
			swings = {
				{ joint = "left", turn = Vector3.new(0, 0, -32), rate = 1.5, rest = Vector3.new(0, 0, -12) },
				{ joint = "right", turn = Vector3.new(0, 0, 32), rate = 1.5, rest = Vector3.new(0, 0, 12) },
			},
		})
	end
end

local function buildSkyLanterns(kit: Kit.Kit, config: any)
	local lanterns, colors = config.skyLanterns, config.palette
	for index, spot in lanterns.spots do
		local rig = kit:rig({
			pieces = {
				piece(2.2, 2.7, 2.2, 0, 0, 0, if index % 3 == 0 then colors.window else colors.lantern, NEON),
				piece(1.6, 0.4, 1.6, 0, 1.5, 0, colors.darkRed),
				piece(0.35, 1.5, 0.35, 0, -2, 0, colors.darkRed),
			},
		}, kit:between(0.95, 1.25))
		Behaviors.float(kit, rig, {
			at = kit:at(spot.X, spot.Y, spot.Z),
			bob = lanterns.bob,
			sway = lanterns.sway,
			rate = 0.09,
			spin = 12,
		})
	end
end

-- Com água até o peito e uma toalha dobrada na cabeça.
local function buildMonkeys(kit: Kit.Kit, config: any)
	local colors = config.palette
	local fur, face = Color3.fromRGB(178, 148, 128), Color3.fromRGB(240, 110, 100)
	local design: Kit.Design = {
		pieces = {
			piece(1.7, 1.6, 1.3, 0, 0.6, 0, fur),
			piece(1.9, 1.5, 1.3, 0, 2, 0, fur:Lerp(WHITE, 0.15), { joint = "head" }),
			piece(1.2, 1, 0.3, 0, 1.95, -0.68, face, { joint = "head" }),
			piece(0.3, 0.14, 0.1, -0.3, 2.1, -0.86, colors.black, { joint = "head" }),
			piece(0.3, 0.14, 0.1, 0.3, 2.1, -0.86, colors.black, { joint = "head" }),
			piece(1.3, 0.4, 0.9, 0, 2.95, 0, colors.white, { joint = "head" }),
			piece(2.5, 0.5, 0.4, 0, 2, 0.1, face, { joint = "head" }), -- orelhas
			piece(0.55, 0.55, 1.6, -1, 0.7, -0.8, fur, { joint = "left" }),
			piece(0.55, 0.55, 1.6, 1, 0.7, -0.8, fur, { joint = "right" }),
		},
		joints = {
			head = { pivot = Vector3.new(0, 1.3, 0) },
			left = { pivot = Vector3.new(-1, 0.7, 0) },
			right = { pivot = Vector3.new(1, 0.7, 0) },
		},
	}
	for index, spot in config.monkeys do
		Behaviors.perch(kit, kit:rig(design, 1.2), {
			at = kit:at(spot.x, 0, spot.z, spot.turn),
			head = "head",
			turn = 50,
			every = { 2, 6 },
			notice = 16,
			swings = {
				{ joint = "head", turn = Vector3.new(6, 0, 4), rate = 0.25 },
				{ joint = "left", turn = Vector3.new(26, 0, 0), rate = 0.5 + index * 0.1, rest = Vector3.new(10, 0, 0) },
				{ joint = "right", turn = Vector3.new(26, 0, 0), rate = 0.5 + index * 0.1, phase = 0.5, rest = Vector3.new(10, 0, 0) },
			},
		})
	end
end

---------------------------------------------------------------- Luz e ar

-- O vapor da fonte termal.
local function buildSteam(kit: Kit.Kit, spring: any)
	kit:emitter(kit:at(spring.x, 0.5, spring.z), Vector3.new(spring.width - 3, 0.3, spring.depth - 3), {
		Texture = SMOKE,
		Color = ColorSequence.new(WHITE),
		Size = NumberSequence.new(1.5, 4),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.78),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(2, 3.5),
		Rate = 7,
		Speed = NumberRange.new(1, 2),
		SpreadAngle = Vector2.new(12, 12),
	})
end

local function buildAir(kit: Kit.Kit, config: any)
	local light, moon = config.light, config.moon
	kit:light(kit:at(0, moon.y - 8, moon.z + 9), light.moon, 50, 1.6, true)
	kit:light(kit:at(0, 9, config.shrineZ + 9.4), light.warm, 26, 1.4, true)
	for _, side in { -1, 1 } do -- fagulhas mornas do festival
		kit:emitter(kit:at(side * 80, 10, -Kit.length / 2), Vector3.new(12, 14, 138), {
			Texture = DOT,
			Color = ColorSequence.new(Color3.fromRGB(255, 170, 60)),
			LightEmission = 1,
			Size = NumberSequence.new(0.32),
			Transparency = FADE,
			Lifetime = NumberRange.new(3, 5),
			Rate = 4,
			Speed = NumberRange.new(0.4, 1),
			Acceleration = Vector3.new(0, 0.3, 0),
			SpreadAngle = Vector2.new(40, 40),
		})
	end
	local pond = config.ponds.koi[1]
	kit:emitter(kit:at(pond.x, 0.6, pond.z), Vector3.new(pond.width - 2, 0.3, pond.depth - 2), {
		Texture = SPARKLE,
		Color = ColorSequence.new(Color3.fromRGB(255, 200, 230)),
		LightEmission = 1,
		Size = NumberSequence.new(0.5),
		Transparency = FADE,
		Lifetime = NumberRange.new(1, 1.8),
		Rate = 6,
		Speed = NumberRange.new(0.2, 0.6),
	})
end

function Yokai.build(kit: Kit.Kit, config: any)
	local colors = config.palette
	buildFloor(kit, config)
	for _, pond in config.ponds.koi do
		buildPond(kit, colors, pond, colors.water, true)
	end
	for _, bridge in config.bridges do
		buildBridge(kit, colors, bridge)
	end
	buildGate(kit, colors)
	buildShrine(kit, config)
	buildEndBanners(kit, config)
	kit:stretches(config, function(part, spots)
		buildFoot(part, spots)
		buildLedges(part, spots)
		if spots.ponds.spring then
			buildPond(part, colors, spots.ponds.spring, colors.spring, false)
			buildSteam(part, spots.ponds.spring)
		end
		part:animals(buildStandingCranes, spots)
		part:animals(buildKodamas, spots)
		part:animals(buildSkyLanterns, spots)
		part:animals(buildMonkeys, spots)
	end)

	kit:animals(buildDragon, config)
	kit:animals(buildKoi, config)
	kit:animals(buildFlyingCrane, config)
	kit:animals(buildOrigami, config)
	buildAir(kit, config)
end

return Yokai
