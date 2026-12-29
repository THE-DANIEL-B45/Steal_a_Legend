--!strict
-- Reinos Nórdicos: vale de gelo, castelos, drácares e a aurora. As quantidades, cores e velocidades ficam em Config/Places/Nordic.
local Life = script.Parent.Parent
local Arches = require(Life:WaitForChild("Arches"))
local Behaviors = require(Life:WaitForChild("Behaviors"))
local Kit = require(Life:WaitForChild("Kit"))
local Path = require(Life:WaitForChild("Path"))
local Props = require(Life:WaitForChild("Props"))

type Pieces = { Kit.Piece }

local piece = Kit.piece
local rgb = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new()
local DARK = rgb(24, 26, 40)
local UPRIGHT = Vector3.new(0, 0, 90) -- cilindro em pé
local FACING = Vector3.new(0, 90, 0) -- cilindro deitado, com a face para a frente
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"

local random = Random.new()

local function vec(x: number, y: number, z: number): Vector3
	return Vector3.new(x, y, z)
end

local function turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local function join(target: Pieces, other: Pieces)
	for _, item in other do
		table.insert(target, item)
	end
end

-- Transparência que nasce, fica em `alpha` e some.
local function fading(alpha: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, alpha),
		NumberSequenceKeypoint.new(0.7, alpha),
		NumberSequenceKeypoint.new(1, 1),
	})
end

local function smooth(value: number): number
	local share = math.clamp(value, 0, 1)
	return share * share * (3 - 2 * share)
end

-- ===== Peças que se repetem =====

-- Telhado de quatro águas, com a base em y.
local function pyramid(width: number, height: number, x: number, y: number, z: number, color: Color3): Pieces
	local pieces = {}
	for index = 0, 3 do
		local offset = turn(0, index * 90, 0) * vec(-width / 4, 0, width / 4)
		table.insert(
			pieces,
			piece(width / 2, height, width / 2, x + offset.X, y + height / 2, z + offset.Z, if index % 2 == 0 then color else color:Lerp(WHITE, 0.14), {
				shape = "Corner",
				turn = vec(0, index * 90, 0),
			})
		)
	end
	return pieces
end

-- Escudo redondo, virado para a frente.
local function shield(x: number, y: number, z: number, size: number, main: Color3, ring: Color3, boss: Color3): Pieces
	return {
		piece(0.3, size, size, x, y, z, ring, { shape = "Cylinder", turn = FACING }),
		piece(0.34, size * 0.76, size * 0.76, x, y, z - 0.05, main, { shape = "Cylinder", turn = FACING }),
		piece(0.6, size * 0.28, size * 0.28, x, y, z - 0.1, boss, { shape = "Cylinder", turn = FACING }),
	}
end

-- Três runas em coluna, de dois traços cada. São sempre as últimas peças de quem as usa.
local function runes(x: number, top: number, z: number, step: number, size: number, color: Color3): Pieces
	local pieces = {}
	for index = 0, 2 do
		local y = top - index * step
		local slant = if index == 1 then -38 else 38
		table.insert(pieces, piece(0.24 * size, 1.1 * size, 0.2, x - 0.18 * size, y, z, color, { neon = true }))
		table.insert(pieces, piece(0.22 * size, 0.75 * size, 0.2, x + 0.14 * size, y + 0.12 * size, z, color, { neon = true, turn = vec(0, 0, slant) }))
	end
	return pieces
end

local function lastParts(parts: { BasePart }, count: number): { BasePart }
	return table.move(parts, #parts - count + 1, #parts, 1, {})
end

-- ===== Chão =====

local function buildFloor(kit: Kit.Kit, config: any)
	local colors = config.colors
	local columns, rows = math.round(Kit.half * 2 / 15), math.round(Kit.length / 15)
	local width, length = Kit.half * 2 / columns, Kit.length / rows
	for column = 0, columns - 1 do
		for row = 0, rows - 1 do
			local color = colors.slabs[(column + row) % 2 + 1]:Lerp(WHITE, kit:between(0, 0.12))
			local x, z = (column + 0.5) * width - Kit.half, -(row + 0.5) * length
			kit:build({ piece(width - 0.5, 0.12, length - 0.5, 0, 0.06, 0, color, { shadow = false }) }, kit:at(x, 0, z))
		end
	end
	-- O rio congelado, em quatro trechos: placas em degraus com riscos de luz.
	for index = 0, 14 do
		if index % 4 == 3 then
			continue
		end
		local x, z = -34 + index * 5.2, -6 - index * 8.8
		kit:build({
			piece(8, 0.15, 7, 0, 0.075, 0, colors.river, { shadow = false }),
			piece(6, 0.15, 3.4, 4.6, 0.074, -5, colors.river, { shadow = false }),
			piece(2.4, 0.18, 0.5, 0.6, 0.09, 1.2, colors.riverLine, { shadow = false }),
			piece(1.4, 0.18, 0.5, 2.4, 0.09, -1.6, colors.riverLine, { shadow = false }),
		}, kit:at(x, 0, z), 1, true)
	end
	for _, spot in config.pebbles do
		kit:build(Props.pebbles(rgb(128, 148, 196)), kit:at(spot[1], 0.1, spot[2], kit:between(0, 360)), kit:between(0.9, 1.3), true)
	end
end

-- Água funda com blocos de gelo em volta.
local function buildPool(kit: Kit.Kit, config: any, x: number, z: number, radius: number)
	local colors = config.colors
	kit:build({
		piece(0.2, radius * 2, radius * 2, 0, 0.1, 0, colors.water, { shape = "Cylinder", turn = UPRIGHT, shadow = false }),
		piece(0.05, radius * 1.2, radius * 1.2, 0.5, 0.21, 0.5, colors.water:Lerp(colors.river, 0.35), { shape = "Cylinder", turn = UPRIGHT, shadow = false }),
	}, kit:at(x, 0, z))
	local count = math.floor(radius * 1.7)
	for index = 1, count do
		local angle = index / count * math.pi * 2
		local height = kit:between(0.35, 0.6)
		kit:build(
			{ piece(radius * 0.72, height, 1.5, 0, height / 2, 0, kit:pick({ colors.iceLight, colors.snow, colors.ice }), { shadow = false }) },
			kit:at(x + math.cos(angle) * radius, 0, z + math.sin(angle) * radius, 90 - math.deg(angle) + kit:between(-14, 14)),
			1,
			true
		)
	end
end

-- ===== Rodapé =====

-- Coluna esculpida com cabeça de dragão, que segura as vigas de Life/Arches. Devolve as runas.
local function buildPortal(kit: Kit.Kit, config: any, side: number): { BasePart }
	local colors = config.colors
	local gold, wood, dark = colors.gold, colors.wood, colors.woodDark
	local pieces: Pieces = {
		piece(6, 2.4, 6, 0, 1.2, 0, colors.stone),
		piece(5.4, 0.8, 5.4, 0, 2.7, 0, colors.snow),
		piece(4.2, 9, 4.2, 0, 7, 0, wood),
		piece(3.8, 9, 3.8, 0, 15.6, 0, dark),
		piece(4.2, 9, 4.2, 0, 24.4, 0, wood),
		piece(4.8, 1, 4.8, 0, 11.4, 0, gold),
		piece(4.8, 1, 4.8, 0, 20, 0, gold),
		piece(5, 1.2, 5, 0, 29.2, 0, gold),
		-- cabeça
		piece(3.4, 3.4, 4, 0, 31.4, -0.6, colors.red),
		piece(2.6, 1.5, 3.4, 0, 31.6, -3.8, colors.red),
		piece(2.2, 0.7, 2.8, 0, 30, -3.2, dark, { turn = vec(-14, 0, 0) }),
		piece(0.7, 0.8, 0.7, -0.8, 30.7, -5, colors.snow),
		piece(0.7, 0.8, 0.7, 0.8, 30.7, -5, colors.snow),
		piece(3.6, 0.6, 0.8, 0, 32.2, -2.5, colors.rune, { neon = true }),
		piece(0.8, 3, 0.8, -1.5, 34, 0.4, gold, { turn = vec(32, 0, 12) }),
		piece(0.8, 3, 0.8, 1.5, 34, 0.4, gold, { turn = vec(32, 0, -12) }),
		piece(1, 2.6, 2.4, 0, 33.4, 1, gold, { shape = "Wedge" }),
	}
	join(pieces, shield(0, 15.7, -2.2, 4, if side < 0 then colors.red else colors.blue, colors.snow, gold))
	join(pieces, runes(0, 9.2, -2.15, 2.3, 1.7, colors.rune))
	return lastParts(kit:build(pieces, kit:at(side * config.portal.x, 0, config.portal.z, 180)), 6)
end

local function buildBrazier(kit: Kit.Kit, config: any, side: number)
	local colors = config.colors
	local at = kit:at(side * 79.5, 0, -10.5, side * 90)
	kit:build({
		piece(1.8, 0.5, 1.8, 0, 0.25, 0, colors.stone),
		piece(0.7, 2.8, 0.7, 0, 1.8, 0, colors.woodDark),
		piece(2.4, 0.9, 2.4, 0, 3.4, 0, colors.gold),
		piece(1.7, 0.6, 1.7, 0, 3.8, 0, colors.torch, { neon = true, turn = vec(0, 45, 0) }),
	}, at)
	kit:emitter(at * CFrame.new(0, 4.2, 0), vec(1, 0.2, 1), {
		Texture = FIRE,
		Color = ColorSequence.new(rgb(255, 190, 80), rgb(255, 80, 20)),
		LightEmission = 0.8,
		Rate = 14,
		Lifetime = NumberRange.new(0.5, 0.9),
		Speed = NumberRange.new(3, 5),
		SpreadAngle = Vector2.new(10, 10),
		Size = NumberSequence.new(1.7, 0.2),
		Transparency = fading(0.15),
		RotSpeed = NumberRange.new(-60, 60),
	})
	kit:light(at * CFrame.new(0, 5.5, -1), rgb(255, 160, 70), 20, 1.6, true)
end

local function buildLamp(kit: Kit.Kit, config: any, side: number, z: number)
	local colors = config.colors
	local pieces = Props.lamp(colors.wood, colors.gold, colors.torchDay)
	table.insert(pieces, 1, piece(1.9, 0.35, 1.9, 0, 7.35, -2.5, colors.snow))
	table.insert(pieces, 1, piece(0.9, 0.3, 1.8, 0, 8.3, -0.2, colors.snow))
	local parts = kit:build(pieces, kit:at(side * 81, 0, z, side * 90))
	kit:nightGlow({ parts[#parts] }, colors.torchDay, colors.torch)
end

local function buildDoor(kit: Kit.Kit, config: any, side: number, z: number)
	local colors = config.colors
	local pieces = Props.door(colors.ice, colors.rune, true)
	join(pieces, {
		piece(7, 0.6, 3, 0, 8, 0.6, colors.snow),
		piece(1.4, 2, 0.6, -1.9, 0.8, -0.8, colors.iceLight, { turn = vec(0, 20, 12) }),
		piece(1.3, 0.7, 0.3, 0.7, 5.6, 0, colors.torchDay, { neon = true }), -- lampião lá dentro
	})
	kit:build(pieces, kit:at(side * 83, 0, z, side * 90))
end

local function buildPine(kit: Kit.Kit, config: any, at: CFrame, height: number, color: Color3)
	local colors = config.colors
	local pieces: Pieces = { piece(0.13, 0.24, 0.13, 0, 0.1, 0, colors.woodDark) }
	for layer = 0, 3 do
		local width = 0.66 - layer * 0.15
		local y = 0.3 + layer * 0.2
		table.insert(pieces, piece(width, 0.17, width, 0, y, 0, color:Lerp(WHITE, layer * 0.05), { turn = vec(0, layer * 22, 0) }))
		table.insert(pieces, piece(width * 0.8, 0.06, width * 0.8, 0, y + 0.1, 0, colors.snow, { turn = vec(0, layer * 22, 0) }))
	end
	kit:build(pieces, at, height)
end

local function buildRunestone(kit: Kit.Kit, config: any, side: number, z: number): { BasePart }
	local colors = config.colors
	local pieces: Pieces = {
		piece(3.6, 0.8, 2.2, 0, 0.3, 0, colors.snow, { turn = vec(0, 8, 0) }),
		piece(2.8, 5, 1.1, 0, 2.6, 0, colors.stone),
		piece(1.1, 1.4, 2.8, 0, 5.8, 0, colors.stone, { shape = "Wedge", turn = vec(0, 90, 0) }),
		piece(3.1, 0.35, 1.3, 0, 5.95, 0, colors.snow, { turn = vec(0, 0, 26.6) }),
	}
	join(pieces, runes(0, 4.4, -0.55, 1.5, 1.05, colors.rune))
	local at = kit:at(side * 80, 0, z, side * (90 + kit:between(8, 26))) * turn(0, 0, kit:between(-7, 7))
	return lastParts(kit:build(pieces, at), 6)
end

local function buildRack(kit: Kit.Kit, config: any, side: number, z: number)
	local colors = config.colors
	local pieces: Pieces = {
		piece(0.5, 4, 0.5, -2.4, 2, 0.4, colors.woodDark),
		piece(0.5, 4, 0.5, 2.4, 2, 0.4, colors.woodDark),
		piece(6, 0.45, 0.45, 0, 3.3, 0.4, colors.wood),
		piece(6.2, 0.25, 0.8, 0, 3.65, 0.4, colors.snow),
	}
	join(pieces, shield(-1.4, 2, -0.1, 2.6, colors.red, colors.snow, colors.gold))
	join(pieces, shield(1.4, 2, -0.1, 2.6, colors.blue, colors.gold, colors.snow))
	for _, x in { -3.1, 3.1 } do
		table.insert(pieces, piece(0.25, 6, 0.25, x, 3, 0.5, colors.wood, { turn = vec(0, 0, -x * 2) }))
		table.insert(pieces, piece(0.55, 1.3, 0.25, x * 1.1, 6.4, 0.5, colors.iceLight, { turn = vec(0, 0, 45) }))
	end
	kit:build(pieces, kit:at(side * 81, 0, z, side * 90))
end

-- Estandarte comprido pendurado na parede, acima do chão (tier 0) ou de um degrau.
local function buildWallBanner(kit: Kit.Kit, config: any, side: number, tier: number, z: number, color: Color3)
	local colors = config.colors
	local at = if tier == 0 then kit:at(side * 82.9, 0, z, side * 90) else kit:ledge(side, tier, z, 5) + Vector3.yAxis * 2
	kit:build({
		piece(4.4, 0.4, 0.4, 0, 10.6, 0, colors.gold),
		piece(3.4, 6.4, 0.25, 0, 7.4, 0, color),
		piece(0.25, 1.6, 1.7, -0.85, 3.4, 0, color, { shape = "Wedge", turn = vec(180, 90, 0) }),
		piece(0.25, 1.6, 1.7, 0.85, 3.4, 0, color, { shape = "Wedge", turn = vec(180, -90, 0) }),
		piece(1.5, 1.5, 0.3, 0, 7.8, -0.08, colors.gold, { turn = vec(0, 0, 45) }),
	}, at)
end

local function buildSnowman(kit: Kit.Kit, config: any)
	local colors = config.colors
	kit:build({
		piece(2.8, 2.8, 2.8, 0, 1.1, 0, colors.snow, { shape = "Ball" }),
		piece(2, 2, 2, 0, 2.9, 0, colors.snow, { shape = "Ball" }),
		piece(1.5, 1.5, 1.5, 0, 4.2, 0, colors.snow, { shape = "Ball" }),
		piece(0.45, 1.6, 1.6, 0, 3.6, 0, colors.red, { shape = "Cylinder", turn = UPRIGHT }),
		piece(0.3, 0.3, 1, 0, 4.2, -1, rgb(255, 122, 30)),
		piece(0.75, 0.22, 0.2, 0, 4.5, -0.66, DARK),
		piece(0.6, 1.65, 1.65, 0, 4.9, 0, colors.gold, { shape = "Cylinder", turn = UPRIGHT }),
		piece(0.35, 1.1, 0.35, -0.95, 5.4, 0, colors.snow, { turn = vec(0, 0, 24) }),
		piece(0.35, 1.1, 0.35, 0.95, 5.4, 0, colors.snow, { turn = vec(0, 0, -24) }),
	}, kit:at(config.snowman.x, 0, config.snowman.z, -120))
end

local function buildFrostFlowers(kit: Kit.Kit, config: any)
	local colors = config.colors
	for _ = 1, config.frostFlowers do
		local x = kit:pick({ -1, 1 }) * kit:between(62, 69)
		kit:build(Props.tuft(colors.ice, 0.6), kit:at(x, 0.1, kit:between(-140, -4), kit:between(0, 360)), 1, true)
	end
end

local function buildSmallThings(kit: Kit.Kit, config: any)
	local colors = config.colors
	for _, spot in config.mounds do
		local size = kit:between(0.85, 1.15)
		kit:build({
			piece(3.4, 0.8, 2.6, 0, 0.3, 0, colors.snowShade, { turn = vec(0, 10, 0) }),
			piece(1.9, 1.2, 1.7, -0.5, 0.55, 0.1, colors.snow, { turn = vec(0, 30, 4) }),
			piece(1.1, 0.8, 1.1, 1.4, 0.4, -0.7, colors.snow, { turn = vec(0, 55, 8) }),
		}, kit:at(spot[1], 0.1, spot[2], kit:between(0, 360)), size, true)
	end
	for _, spot in config.icicles do
		local side, tier, z = spot[1], spot[2], spot[3]
		local top = kit:ledge(side, tier, z, 1).Y
		local x = side * (if tier == 1 then 83 else 89)
		local pieces = {}
		for index = -1, 1 do
			local length = kit:between(2, 5)
			table.insert(pieces, piece(0.7, length, 0.6, index * 1.1, -length / 2, 0, if index == 0 then colors.iceLight else colors.ice, { turn = vec(0, 45, 0) }))
		end
		kit:build(pieces, kit:at(x, top - 1.2, z, side * 90), 1, true)
	end
	for _, spot in config.fences do
		kit:build({
			piece(0.7, 2.6, 0.7, -3.2, 0.9, 0, colors.woodDark),
			piece(0.7, 2.6, 0.7, 3.2, 0.9, 0, colors.woodDark),
			piece(6.6, 0.45, 0.35, 0, 1.6, 0, colors.wood),
			piece(6.6, 0.45, 0.35, 0, 0.7, 0, colors.wood),
			piece(7.4, 0.3, 0.9, 0, 2.25, 0, colors.snow),
		}, kit:ledge(spot[1], 1, spot[2], 1, 6))
	end
end

-- ===== Marcos nos degraus =====

local function buildCastle(kit: Kit.Kit, config: any, side: number)
	local colors = config.colors
	local pieces: Pieces = {
		piece(14, 4.4, 7, 0, -1.7, 0.4, colors.snow),
		piece(9.4, 7.5, 4, 0, 4.2, 0, colors.ice),
		piece(10, 0.7, 4.6, 0, 8.1, 0, colors.snow),
		piece(2.6, 4.2, 0.4, 0, 2.6, -2.1, DARK),
		piece(3.4, 0.7, 0.8, 0, 4.9, -2.2, colors.gold),
		piece(0.5, 4.2, 0.7, -1.5, 2.6, -2.2, colors.iceDeep),
		piece(0.5, 4.2, 0.7, 1.5, 2.6, -2.2, colors.iceDeep),
		piece(0.4, 2.8, 0.4, 0, 22.8, 1.4, colors.gold),
		piece(0.25, 1.4, 2.4, 1.3, 23.3, 1.4, colors.red, { shape = "Wedge", turn = vec(0, -90, 0) }),
	}
	for _, x in { -3, -1, 1, 3 } do
		table.insert(pieces, piece(1, 0.9, 0.8, x, 8.8, -1.8, colors.iceLight))
	end
	-- x, z, largura e altura de cada torre
	for index, tower in { { 0, 1.4, 4, 16 }, { -5, -1.2, 3.2, 9.5 }, { 5, -1.2, 3.2, 10.5 }, { -3.4, 2, 2.8, 13 }, { 3.6, 2, 2.8, 12 } } do
		local x, z, width, height = tower[1], tower[2], tower[3], tower[4]
		table.insert(pieces, piece(width, height, width, x, height / 2, z, if index % 2 == 0 then colors.iceLight else colors.ice))
		table.insert(pieces, piece(width + 0.7, 0.6, width + 0.7, x, height, z, colors.snow))
		join(pieces, pyramid(width + 0.3, width * 1.35, x, height + 0.3, z, colors.iceDeep))
		if index <= 3 then
			table.insert(pieces, piece(0.7, 1.8, 0.3, x, height - 2.4, z - width / 2 - 0.02, colors.rune, { neon = true }))
		end
	end
	local at = kit:ledge(side, 1, config.castles.z, 4, 12)
	kit:build(pieces, at)
	kit:light(at * CFrame.new(0, 9, -7), rgb(70, 170, 255), 28, 1.6, true)
	kit:emitter(at * CFrame.new(0, 11, -2), vec(14, 14, 6), {
		Texture = SPARKLE,
		Color = ColorSequence.new(rgb(190, 235, 255)),
		LightEmission = 1,
		Rate = 6,
		Lifetime = NumberRange.new(1, 1.8),
		Speed = NumberRange.new(0),
		Size = NumberSequence.new(0.7),
		Transparency = fading(0.1),
	})
end

local function buildHall(kit: Kit.Kit, config: any, side: number)
	local colors = config.colors
	local pieces: Pieces = {
		piece(12, 4, 6.4, 0, -1.6, 0.4, colors.snow),
		piece(8.4, 4, 5, 0, 2.2, 0.4, colors.wood),
		piece(5, 4.2, 4.2, -2.1, 6.2, 0.4, colors.wood:Lerp(BLACK, 0.12), { shape = "Wedge", turn = vec(0, 90, 0) }),
		piece(5, 4.2, 4.2, 2.1, 6.2, 0.4, colors.wood:Lerp(BLACK, 0.12), { shape = "Wedge", turn = vec(0, -90, 0) }),
		piece(2, 3, 0.4, 0, 1.8, -2.2, DARK),
		piece(2.8, 0.5, 0.6, 0, 3.5, -2.3, colors.gold),
		piece(1, 1.2, 0.3, -2.8, 2.6, -2.2, colors.torchDay, { neon = true }),
		piece(1, 1.2, 0.3, 2.8, 2.6, -2.2, colors.torchDay, { neon = true }),
	}
	for _, x in { -1, 1 } do
		table.insert(pieces, piece(7.4, 0.5, 6.6, x * 2.6, 6, 0.2, colors.woodDark, { turn = vec(0, 0, -x * 45) }))
		table.insert(pieces, piece(6.6, 0.5, 6, x * 2.75, 6.55, 0.4, colors.snow, { turn = vec(0, 0, -x * 45) }))
		table.insert(pieces, piece(0.5, 9.4, 0.5, x * 2, 6.9, -3.2, colors.gold, { turn = vec(0, 0, x * 45) }))
	end
	join(pieces, shield(0, 5.6, -2.3, 2, colors.blue, colors.snow, colors.gold))
	kit:build(pieces, kit:ledge(side, 2, config.halls.z, 3.6, 10))
end

local function buildShip(kit: Kit.Kit, config: any, side: number)
	local colors = config.colors
	local wood, dark, gold = colors.wood, colors.woodDark, colors.gold
	local pieces: Pieces = {
		piece(9, 5, 16, 0, -1.4, 0, colors.snow),
		piece(1, 0.9, 15, 0, 1.8, 0, dark),
		piece(4.6, 2.8, 9, 0, 3.4, 0, wood),
		piece(3.8, 2.6, 4.8, 0, 4, -6.2, wood, { turn = vec(18, 0, 0) }),
		piece(3.8, 2.6, 4.8, 0, 4, 6.2, wood, { turn = vec(-18, 0, 0) }),
		piece(2.4, 2.4, 4, 0, 5.6, -9.2, wood, { turn = vec(42, 0, 0) }),
		piece(2.4, 2.4, 4, 0, 5.6, 9.2, wood, { turn = vec(-42, 0, 0) }),
		piece(5, 0.5, 9.4, 0, 4.9, 0, dark),
		piece(1.5, 5, 1.6, 0, 9, -10.8, wood, { turn = vec(-8, 0, 0) }),
		piece(1.7, 1.8, 2.2, 0, 12, -11, colors.red),
		piece(1.4, 0.9, 2, 0, 12.1, -12.8, colors.red),
		piece(1.2, 0.4, 1.8, 0, 11.1, -12.4, gold, { turn = vec(-14, 0, 0) }),
		piece(1.85, 0.4, 0.5, 0, 12.4, -11.9, colors.rune, { neon = true }),
		piece(0.4, 1.8, 0.4, -0.6, 13.4, -10.4, gold, { turn = vec(30, 0, 10) }),
		piece(0.4, 1.8, 0.4, 0.6, 13.4, -10.4, gold, { turn = vec(30, 0, -10) }),
		piece(1.2, 4.6, 1.3, 0, 8.6, 10.8, wood, { turn = vec(10, 0, 0) }),
		piece(1.3, 1.3, 2.2, 0, 11, 10.8, gold),
		piece(0.8, 13, 0.8, 0, 11, 0, dark),
		piece(1.1, 1.1, 1.1, 0, 17.8, 0, gold, { turn = vec(0, 45, 0) }),
	}
	-- Só o bordo do corredor tem escudos.
	for index = 0, 3 do
		local z = -3.6 + index * 2.4
		table.insert(pieces, piece(0.3, 2.2, 2.2, side * 2.5, 4.6, z, if index % 2 == 0 then colors.red else colors.gold, { shape = "Cylinder" }))
		table.insert(pieces, piece(0.5, 0.8, 0.8, side * 2.6, 4.6, z, colors.snow, { shape = "Cylinder" }))
	end
	local x = kit:at(0, 0, 0):PointToObjectSpace(kit:ledge(side, 3, config.ships.z, 5.5, 18).Position)
	local at = kit:at(x.X, x.Y, config.ships.z, 180)
	kit:build(pieces, at)

	-- A vela gira um pouco para o corredor, para ser vista de frente.
	local sail: Pieces = { piece(11, 0.6, 0.6, 0, 0.2, 0, dark) }
	local joints: { [string]: Kit.Joint } = {}
	local swings: { Behaviors.Swing } = {}
	for index = 1, 5 do
		local name, offset = `cloth{index}`, (index - 3) * 2
		joints[name] = { pivot = vec(offset, 0, 0) }
		table.insert(sail, piece(2.02, 8, 0.3, offset, -4, 0, if index % 2 == 1 then colors.red else colors.snow, { joint = name }))
		table.insert(swings, { joint = name, turn = vec(config.ships.sail, 0, 0), rest = vec(8, 0, 0), rate = config.ships.sailRate, phase = index * 0.12 })
	end
	local rig = kit:rig({ pieces = sail, joints = joints })
	local mast = at * CFrame.new(0, 16, -0.6) * turn(0, side * -38, 0)
	kit:move(rig, function(_, context)
		rig.pose(mast, Behaviors.swing(swings, context.time))
	end)
end

-- Cachoeira congelada: um lençol de gelo por degrau, com pontas soltas embaixo.
local function buildFrozenFall(kit: Kit.Kit, config: any, side: number, z: number)
	local colors = config.colors
	local bottom = 0
	for tier = 1, 3 do
		local top = kit:ledge(side, tier, z, 2).Y
		local height = top - bottom + 0.6
		kit:build({
			piece(11, 0.9, 5, 0, height, 1.6, colors.iceLight),
			piece(5.6, height, 1.6, -0.8, height / 2, 0, colors.ice),
			piece(3, height * 0.7, 1.5, 3.6, height * 0.65, 0.1, colors.iceLight),
			piece(2, height * 0.5, 1.4, -4.4, height * 0.75, 0.1, colors.river),
			piece(1.8, height * 0.78, 1, -1.2, height * 0.6, -0.8, colors.snow),
			piece(9, 1.2, 3, 0.4, 0.3, -0.6, colors.snow, { turn = vec(0, 5, 0) }),
		}, kit:at(side * ({ 83.4, 89.2, 96.2 })[tier], bottom, z, side * 90))
		bottom = top
	end
end

-- Neve lisa em cima de um degrau, onde os bichos andam. Devolve o meio dela.
local function buildTerrace(kit: Kit.Kit, config: any, side: number, tier: number, z: number, length: number, depth: number, inset: number): Vector3
	local top = 0
	local spot = kit:ledge(side, tier, z, inset)
	local x = kit:at(0, 0, 0):PointToObjectSpace(spot.Position).X
	for step = 0, 10 do
		top = math.max(top, kit:ground(x, z + (step / 10 - 0.5) * length))
	end
	local snow = config.colors.snow
	local pieces: Pieces = { piece(length, 2.6, depth, 0, -1.15, 0, snow) }
	for index = -2, 2 do -- neve escorrida, como na beira dos penhascos
		local drip = kit:between(1, 3)
		table.insert(pieces, piece(kit:between(1.4, 2.6), drip, 0.8, index * length * 0.2, -2.4 - drip / 2, 0.45 - depth / 2, snow))
	end
	kit:build(pieces, kit:at(x, top, z, side * 90))
	return kit:at(x, top + 0.15, z).Position
end

-- ===== Luz e céu =====

-- Runas acendem em sequência e o miolo dos cristais pulsa.
local function animateGlow(kit: Kit.Kit, config: any, groups: { { BasePart } }, cores: { BasePart })
	local on, off = config.colors.rune, config.colors.runeOff
	local waited = 0
	kit:move(nil, function(dt, context)
		waited += dt
		if waited < 0.1 then
			return
		end
		waited = 0
		local beat = (context.time % config.runes.every) / config.runes.step
		for _, group in groups do
			for index, part in group do
				local place = (index - 1) // 2
				local share = math.clamp(1 - math.abs(beat - place - 1) / 1.6, 0, 1)
				part.Color = off:Lerp(on, 0.3 + share * 0.7)
			end
		end
		for index, part in cores do
			local wave = 0.5 + 0.5 * math.sin((context.time / config.crystalPulse + index * 0.17) * math.pi * 2)
			part.Color = off:Lerp(on, 0.35 + wave * 0.65)
		end
	end)
end

-- Cortina de lâminas de luz sobre o vale. `getShine` diz por onde o cavalo passa: ali ela acende.
local function buildAurora(kit: Kit.Kit, config: any, getShine: () -> number?)
	local settings = config.aurora
	local colors = config.colors.aurora
	local pieces: Pieces, joints: { [string]: Kit.Joint } = {}, {}
	local spots: { Vector3 } = {}
	for index = 1, settings.blades do
		local share = (index - 1) / (settings.blades - 1)
		local x = (share - 0.5) * 204
		local spot = vec(x, math.sin(share * math.pi * 3) * 3, -88 + math.sin(x / 24) * 20)
		local color = if share < 0.5 then colors[1]:Lerp(colors[2], share * 2) else colors[2]:Lerp(colors[3], share * 2 - 1)
		local name = `blade{index}`
		spots[index] = spot
		joints[name] = { pivot = spot }
		local tall = settings.size.Y * kit:between(0.8, 1.2)
		local facing = math.deg(-math.atan(math.cos(x / 24) * 20 / 24))
		table.insert(pieces, piece(settings.size.X, tall, settings.size.Z, spot.X, spot.Y, spot.Z, color, { neon = true, alpha = settings.alpha, joint = name, turn = vec(0, facing, 0), shadow = false }))
	end
	local rig = kit:rig({ pieces = pieces, joints = joints })
	local at = kit:at(0, settings.height, 0)
	kit:move(rig, function(_, context)
		local turns = {}
		local shine = getShine()
		for index, spot in spots do
			local wave = context.time * settings.rate * math.pi * 2 + index * 0.55
			turns[`blade{index}`] = CFrame.new(0, math.sin(wave) * settings.wave, math.cos(wave * 0.8) * settings.wave) * turn(0, math.sin(wave * 0.6) * 10, 0)
			local near = if shine then math.clamp(1 - math.abs(spot.X - shine) / 45, 0, 1) else 0
			rig.parts[index].Transparency = settings.alpha + 0.1 * math.sin(wave * 1.3) - near * 0.2
		end
		rig.pose(at, turns)
	end)
end

local function buildAir(kit: Kit.Kit)
	kit:emitter(kit:at(0, 10, -Kit.length / 2), vec(162, 1, 140), {
		Texture = SPARKLE,
		Color = ColorSequence.new(rgb(170, 225, 255)),
		LightEmission = 1,
		Rate = 12,
		Lifetime = NumberRange.new(2, 3),
		Speed = NumberRange.new(0.3, 0.9),
		SpreadAngle = Vector2.new(180, 180),
		Size = NumberSequence.new(0.5),
		Transparency = fading(0.1),
	})
	kit:emitter(kit:at(-100, 45, -Kit.length / 2), vec(6, 2, 134), {
		Texture = SMOKE,
		Color = ColorSequence.new(WHITE),
		EmissionDirection = Enum.NormalId.Right,
		Rate = 8,
		Lifetime = NumberRange.new(2, 3.2),
		Speed = NumberRange.new(5, 8),
		Size = NumberSequence.new(3, 6),
		Transparency = fading(0.82),
	})
end

-- Respingo de água, pronto para Emit.
local function createSplash(kit: Kit.Kit, x: number, z: number): ParticleEmitter
	return kit:emitter(kit:at(x, 0.4, z), vec(3, 0.2, 3), {
		Texture = "rbxasset://textures/whiteCircle.png",
		Color = ColorSequence.new(rgb(190, 235, 255)),
		Lifetime = NumberRange.new(0.4, 0.8),
		Speed = NumberRange.new(7, 12),
		SpreadAngle = Vector2.new(28, 28),
		Acceleration = vec(0, -34, 0),
		Size = NumberSequence.new(0.4, 0.1),
	})
end

-- ===== Bichos =====

local function ravenDesign(config: any): Kit.Design
	local blue, light = rgb(42, 50, 100), rgb(66, 80, 146)
	local pieces: Pieces = {
		piece(1, 1.05, 1.9, 0, 1.15, 0, blue, { turn = vec(22, 0, 0) }),
		piece(1.1, 0.35, 0.95, 0, 1.75, -0.65, rgb(206, 218, 236), { turn = vec(22, 0, 0) }),
		piece(0.85, 0.8, 0.9, 0, 2.25, -0.95, blue, { joint = "head" }),
		piece(0.32, 0.36, 0.95, 0, 2.15, -1.75, config.colors.gold, { joint = "head" }),
		piece(0.92, 0.2, 0.22, 0, 2.4, -1.15, config.colors.rune, { joint = "head", neon = true }),
		piece(0.8, 0.15, 1.3, 0, 0.75, 1.4, light, { joint = "tail" }),
		piece(0.5, 0.5, 0.3, 0, 0.35, -0.1, config.colors.gold),
	}
	for _, side in { -1, 1 } do
		local name = if side < 0 then "Left" else "Right"
		table.insert(pieces, piece(1.4, 0.16, 1.3, side * 1.1, 1.5, 0, blue, { joint = "wing" .. name }))
		table.insert(pieces, piece(1.4, 0.12, 1, side * 2.4, 1.5, 0.15, light, { joint = "tip" .. name }))
	end
	return {
		pieces = pieces,
		joints = {
			head = { pivot = vec(0, 1.9, -0.7) },
			tail = { pivot = vec(0, 0.9, 0.8) },
			wingLeft = { pivot = vec(-0.45, 1.5, 0) },
			wingRight = { pivot = vec(0.45, 1.5, 0) },
			tipLeft = { pivot = vec(-1.75, 1.5, 0), parent = "wingLeft" },
			tipRight = { pivot = vec(1.75, 1.5, 0), parent = "wingRight" },
		},
	}
end

-- Hugin e Munin: cada um no seu totem; de tempos em tempos trocam de lugar, rodando um em volta do outro.
local function addRavens(kit: Kit.Kit, config: any)
	local settings = config.ravens
	local colors = config.colors
	local perches: { CFrame } = {}
	for index, side in { -1, 1 } do
		local at = kit:at(side * settings.x, 0, settings.z[index], side * 90)
		kit:build({
			piece(2.2, 0.6, 2.2, 0, 0.3, 0, colors.stone),
			piece(1.2, 9, 1.2, 0, 4.8, 0, colors.wood),
			piece(1.7, 1.5, 1.7, 0, 7, -0.1, colors.red),
			piece(1.75, 0.35, 0.3, 0, 7.2, -0.95, colors.gold),
			piece(1.5, 0.4, 1.5, 0, 4.6, 0, colors.gold),
			piece(3, 0.5, 0.7, 0, settings.top - 0.55, 0, colors.woodDark),
			piece(1.4, 0.3, 1.4, 0, settings.top - 0.2, 0, colors.snow),
		}, at)
		perches[index] = at * CFrame.new(0, settings.top - 0.1, 0)
	end
	local rigs = { kit:rig(ravenDesign(config)), kit:rig(ravenDesign(config)) }
	local swapped = false
	local startsAt: number? = nil
	local function flight(from: Vector3, to: Vector3, share: number, phase: number): Vector3
		local rise = smooth(math.min(share, 1 - share) / 0.16)
		local swirl = 3 * math.sin(share * math.pi) ^ 2
		local angle = share * math.pi * 4 + phase
		return from:Lerp(to, share)
			+ vec(0, rise * (settings.height - settings.top) + math.sin(angle) * swirl * 0.6, math.cos(angle) * swirl)
	end
	kit:move(nil, function(_, context)
		if not startsAt then
			startsAt = context.time + settings.delay
		end
		local share = (context.time - startsAt :: number) / settings.seconds
		if share >= 1 then
			swapped = not swapped
			startsAt = context.time + random:NextNumber(settings.every[1], settings.every[2])
			share = -1
		end
		for index, rig in rigs do
			local first = (index == 1) ~= swapped
			local from, to = perches[if first then 1 else 2], perches[if first then 2 else 1]
			local time = context.time + index * 0.4
			local open = if share > 0 then smooth(math.min(share, 1 - share) * 12) else 0
			local at = from
			if share > 0 then
				local phase = index * math.pi
				local here = flight(from.Position, to.Position, share, phase)
				local ahead = flight(from.Position, to.Position, share + 0.02, phase)
				at = (if share < 0.5 then from else to).Rotation:Lerp(CFrame.lookAt(here, ahead).Rotation, open) + here
			end
			local spot = at:PointToObjectSpace(context.player)
			local look = math.sin(time * 0.6) * 45
			if share <= 0 and spot.Magnitude < settings.notice then
				look = math.clamp(math.deg(math.atan2(-spot.X, -spot.Z)), -80, 80)
			end
			local flap = math.sin(time * math.pi * 6)
			local joints = { head = turn(0, look * (1 - open), 0), tail = turn(math.sin(time * 2) * 8, 0, 0) }
			for side, name in { [-1] = "Left", [1] = "Right" } do
				-- Fechada, a asa deita para trás e encosta no corpo.
				local folded = turn(0, 0, -side * 62) * turn(0, -side * 82, 0)
				joints["wing" .. name] = folded:Lerp(turn(0, 0, side * (8 + flap * 38)), open)
				joints["tip" .. name] = turn(0, 0, side * (flap * 24 - 6) * open)
			end
			rig.pose(at, joints)
		end
	end)
end

local function puffinDesign(): Kit.Design
	local dark, white, orange = rgb(36, 44, 74), rgb(248, 250, 255), rgb(255, 112, 28)
	return {
		pieces = {
			piece(1.15, 1.35, 1, 0, 1, 0, dark),
			piece(0.9, 1.15, 0.3, 0, 0.95, -0.42, white),
			piece(0.95, 0.85, 0.9, 0, 2, 0, dark, { joint = "head" }),
			piece(1.02, 0.55, 0.6, 0, 1.95, -0.2, white, { joint = "head" }),
			piece(0.4, 0.6, 0.35, 0, 1.92, -0.6, rgb(255, 206, 50), { joint = "head" }),
			piece(0.36, 0.45, 0.45, 0, 1.88, -0.9, orange, { joint = "head" }),
			piece(1.06, 0.18, 0.18, 0, 2.08, -0.3, DARK, { joint = "head" }),
			piece(0.18, 1.05, 0.6, -0.65, 1.05, 0.05, dark, { joint = "wingLeft" }),
			piece(0.18, 1.05, 0.6, 0.65, 1.05, 0.05, dark, { joint = "wingRight" }),
			piece(0.42, 0.18, 0.7, -0.3, 0.09, -0.2, orange, { joint = "footLeft" }),
			piece(0.42, 0.18, 0.7, 0.3, 0.09, -0.2, orange, { joint = "footRight" }),
		},
		joints = {
			head = { pivot = vec(0, 1.6, 0) },
			wingLeft = { pivot = vec(-0.6, 1.5, 0) },
			wingRight = { pivot = vec(0.6, 1.5, 0) },
			footLeft = { pivot = vec(-0.3, 0.3, 0) },
			footRight = { pivot = vec(0.3, 0.3, 0) },
		},
	}
end

-- Em fila atrás do primeiro. Com o jogador perto, correm batendo as asas e deslizam de barriga.
local function addMarch(kit: Kit.Kit, config: any)
	local settings = config.puffins
	local points = {}
	for _, spot in settings.path do
		table.insert(points, kit:at(spot[1], 0.12, spot[2]).Position)
	end
	local path = Path.new(points, true)
	local rigs = {}
	for index = 1, settings.march do
		rigs[index] = kit:rig(puffinDesign(), kit:between(0.95, 1.1) + (if index == 1 then 0.12 else 0))
	end
	local travelled, direction, fledAt = 0, 1, -100
	kit:move(rigs[1], function(dt, context)
		local flee = settings.flee
		local since = (context.time - fledAt) / flee.seconds
		if since > 1.6 and (rigs[2].cframe.Position - context.player).Magnitude < flee.distance then
			fledAt, since = context.time, 0
			-- Escolhe o lado da trilha mais longe do jogador.
			local ahead = (path.at(travelled + 10).Position - context.player).Magnitude
			local behind = (path.at(travelled - 10).Position - context.player).Magnitude
			direction = if ahead >= behind then 1 else -1
		end
		local running = since < 1
		travelled += direction * dt * (if running then flee.speed * (1 - since * 0.6) else settings.speed)
		local slide = if running then smooth((since - 0.45) * 6) * (1 - smooth((since - 0.88) * 9)) else 0
		for index, rig in rigs do
			local here = path.at(travelled - direction * (index - 1) * settings.spacing)
			local base = if direction > 0 then here else here * turn(0, 180, 0)
			local time = context.time + index * 0.21
			local step = math.sin(time * math.pi * (if running then 9 else 3.4))
			local wing = if running then 60 + step * 45 else 12 + step * 6
			rig.pose(base * CFrame.new(0, 0.12 * math.abs(step) + slide * 0.5, 0) * turn(-82 * slide, 0, step * 11 * (1 - slide)), {
				head = turn(70 * slide, math.sin(time * 0.9) * 28 * (1 - slide), 0),
				wingLeft = turn(0, 0, -wing),
				wingRight = turn(0, 0, wing),
				footLeft = turn(step * 28, 0, 0),
				footRight = turn(-step * 28, 0, 0),
			})
		end
	end)
end

local function addPuffins(kit: Kit.Kit, config: any)
	addMarch(kit, config)
	local center = buildTerrace(kit, config, 1, 1, config.puffins.ledgeZ, 14, 5, 2.6)
	for _ = 1, config.puffins.ledge do
		Behaviors.roam(kit, kit:rig(puffinDesign(), kit:between(1.1, 1.25)), {
			center = center,
			size = Vector2.new(2, 11),
			speed = 1.8,
			pause = { 2, 5 },
			walk = {
				{ joint = "footLeft", turn = vec(30, 0, 0), rate = 1.8 },
				{ joint = "footRight", turn = vec(-30, 0, 0), rate = 1.8 },
				{ joint = "head", turn = vec(0, 0, 10), rate = 1.8 },
			},
			idle = {
				{ joint = "head", turn = vec(0, 50, 0), rate = 0.25 },
				{ joint = "wingLeft", turn = vec(0, 0, 30), rest = vec(0, 0, -34), rate = 3 },
				{ joint = "wingRight", turn = vec(0, 0, -30), rest = vec(0, 0, 34), rate = 3 },
			},
		})
	end
end

local function sealDesign(): Kit.Design
	local gray, light = rgb(120, 142, 178), rgb(206, 218, 236)
	return {
		pieces = {
			piece(1.8, 1.4, 2.2, 0, 0.75, 0, gray),
			piece(1.25, 1, 1.5, 0, 0.55, 1.6, gray:Lerp(WHITE, 0.12)),
			piece(1.5, 1.6, 1.1, 0, 1.15, -1.1, light, { turn = vec(20, 0, 0) }),
			piece(1.3, 1.15, 1.2, 0, 2.05, -1.55, gray, { joint = "head" }),
			piece(0.95, 0.6, 0.5, 0, 1.8, -2.3, light, { joint = "head" }),
			piece(0.35, 0.25, 0.2, 0, 2.05, -2.55, DARK, { joint = "head" }),
			piece(0.3, 0.36, 0.2, -0.42, 2.28, -2.12, DARK, { joint = "head" }),
			piece(0.3, 0.36, 0.2, 0.42, 2.28, -2.12, DARK, { joint = "head" }),
			piece(1.1, 0.2, 0.7, -1.2, 0.5, -0.7, gray:Lerp(BLACK, 0.2), { joint = "finLeft" }),
			piece(1.1, 0.2, 0.7, 1.2, 0.5, -0.7, gray:Lerp(BLACK, 0.2), { joint = "finRight" }),
			piece(1.7, 0.18, 0.8, 0, 0.5, 2.6, gray:Lerp(BLACK, 0.2), { joint = "tail" }),
		},
		joints = {
			head = { pivot = vec(0, 1.5, -1.2) },
			finLeft = { pivot = vec(-0.8, 0.6, -0.7) },
			finRight = { pivot = vec(0.8, 0.6, -0.7) },
			tail = { pivot = vec(0, 0.5, 2.2) },
		},
	}
end

-- Uma espia do buraco no gelo e a outra bate palmas na beira. Com o jogador perto, as duas mergulham.
local function addSeals(kit: Kit.Kit, config: any)
	local settings = config.seals
	local hole = settings.hole
	buildPool(kit, config, hole.x, hole.z, hole.radius)
	local splash = createSplash(kit, hole.x, hole.z)
	local center = kit:at(hole.x, 0, hole.z)

	local swimmer = kit:rig(sealDesign(), 0.95)
	local share, goal, changesAt, facing = 0, 0, 0, 90
	kit:move(swimmer, function(dt, context)
		if (context.player - center.Position).Magnitude < settings.notice then
			goal, changesAt = 0, context.time + 3
		elseif context.time > changesAt then
			if goal == 0 then
				goal, facing = 1, random:NextNumber(50, 150)
				changesAt = context.time + settings.up
			else
				goal = 0
				changesAt = context.time + random:NextNumber(settings.every[1], settings.every[2])
			end
		end
		local before = share
		share += math.clamp(goal - share, -dt * 2, dt * 2)
		if (before < 0.4) ~= (share < 0.4) then
			splash:Emit(10)
		end
		local lift = -6 + 5 * smooth(share) + math.sin(context.time * 2) * 0.12
		swimmer.pose(center * CFrame.new(1, lift, 0) * turn(0, facing, 0) * turn(58, 0, 0), {
			head = turn(-52 + math.sin(context.time * 1.7) * 6, math.sin(context.time * 1.1) * 45, 0),
		})
	end)

	local sunny = kit:rig(sealDesign(), 1.1)
	local rest = kit:at(settings.rest.x, 0.12, settings.rest.z, settings.rest.turn)
	local away = 0 -- 0 na beira, 1 no fundo
	local backAt = 0
	kit:move(sunny, function(dt, context)
		if (context.player - rest.Position).Magnitude < settings.notice then
			backAt = context.time + 5
		end
		local before = away
		away = math.clamp(away + (if context.time < backAt then dt * 1.7 else -dt * 0.6), 0, 1)
		if (before < 0.75) ~= (away < 0.75) then
			splash:Emit(14)
		end
		local time = context.time
		if away <= 0 then
			local clapping = (time * 0.11) % 1 < 0.4
			local clap = if clapping then math.sin(time * math.pi * 6) * 34 else 0
			sunny.pose(rest * turn(if clapping then 9 else 0, 0, 0), {
				head = turn(if clapping then 16 else 0, math.sin(time * 0.8) * 34, 0),
				finLeft = turn(0, if clapping then -48 + clap else 0, 14),
				finRight = turn(0, if clapping then 48 - clap else 0, -14),
				tail = turn(math.sin(time * 3) * 16, 0, 0),
			})
			return
		end
		local spot = rest.Position:Lerp(center.Position, smooth(away)) - Vector3.yAxis * smooth((away - 0.55) * 2.2) * 5
		local target = vec(center.X, spot.Y - smooth((away - 0.4) * 2) * 4, center.Z)
		local heading = CFrame.lookAt(spot, target + center.LookVector * 0.1).Rotation
		sunny.pose(rest.Rotation:Lerp(heading, smooth(away * 5)) + spot, { tail = turn(math.sin(time * 12) * 24, 0, 0) })
	end)
end

local function bearDesign(config: any): Kit.Design
	local fur, shade = rgb(252, 236, 204), rgb(222, 206, 184)
	local pieces: Pieces = {
		piece(2.7, 2.3, 3.4, 0, 2.8, -0.3, fur),
		piece(2.5, 2.2, 1.9, 0, 2.65, 1.8, fur:Lerp(shade, 0.35)),
		piece(1.7, 1.6, 1.4, 0, 3.4, -2.2, fur),
		piece(2.1, 0.7, 1.8, 0, 3.3, -2.2, config.colors.blue, { turn = vec(20, 0, 0) }),
		piece(0.7, 1.6, 0.3, 0.6, 2.4, -2.9, config.colors.blue),
		piece(1.8, 1.6, 1.5, 0, 4, -3.2, fur, { joint = "head" }),
		piece(1, 0.8, 0.9, 0, 3.65, -4.25, shade, { joint = "head" }),
		piece(0.55, 0.4, 0.3, 0, 3.95, -4.7, DARK, { joint = "head" }),
		piece(0.55, 0.55, 0.35, -0.65, 4.95, -3, shade, { joint = "head" }),
		piece(0.55, 0.55, 0.35, 0.65, 4.95, -3, shade, { joint = "head" }),
		piece(0.25, 0.3, 0.2, -0.45, 4.25, -3.95, DARK, { joint = "head" }),
		piece(0.25, 0.3, 0.2, 0.45, 4.25, -3.95, DARK, { joint = "head" }),
	}
	local joints: { [string]: Kit.Joint } = { head = { pivot = vec(0, 3.5, -2.5) } }
	for index, spot in { { -0.8, -1.4 }, { 0.8, -1.4 }, { -0.75, 1.9 }, { 0.75, 1.9 } } do
		local name = `leg{index}`
		table.insert(pieces, piece(0.95, 1.9, 1.05, spot[1], 0.95, spot[2], shade, { joint = name }))
		joints[name] = { pivot = vec(spot[1], 1.8, spot[2]) }
	end
	return { pieces = pieces, joints = joints }
end

local function cubDesign(config: any): Kit.Design
	local fur, shade = rgb(255, 242, 214), rgb(222, 206, 184)
	local pieces: Pieces = {
		piece(1.4, 1.2, 2, 0, 1.3, 0.1, fur),
		piece(1.5, 0.4, 0.5, 0, 1.6, -0.9, config.colors.red),
		piece(1.3, 1.15, 1.1, 0, 2.15, -1.2, fur, { joint = "head" }),
		piece(0.6, 0.45, 0.4, 0, 1.9, -1.9, DARK, { joint = "head" }),
		piece(1.5, 0.4, 0.3, 0, 2.8, -1, shade, { joint = "head" }),
		piece(0.8, 0.2, 0.15, 0, 2.35, -1.74, DARK, { joint = "head" }),
	}
	local joints: { [string]: Kit.Joint } = { head = { pivot = vec(0, 1.8, -0.8) } }
	for index, spot in { { -0.42, -0.6 }, { 0.42, -0.6 }, { -0.42, 0.8 }, { 0.42, 0.8 } } do
		local name = `leg{index}`
		table.insert(pieces, piece(0.55, 0.9, 0.55, spot[1], 0.45, spot[2], shade, { joint = name }))
		joints[name] = { pivot = vec(spot[1], 0.85, spot[2]) }
	end
	return { pieces = pieces, joints = joints }
end

-- Patas em diagonal: 1 e 4 juntas, 2 e 3 juntas.
local function walkSwings(degrees: number, rate: number): { Behaviors.Swing }
	local swings: { Behaviors.Swing } = {}
	for index = 1, 4 do
		swings[index] = { joint = `leg{index}`, turn = vec(degrees, 0, 0), rate = rate, phase = if index == 1 or index == 4 then 0 else 0.5 }
	end
	table.insert(swings, { joint = "head", turn = vec(5, 0, 0), rate = rate })
	return swings
end

local function addBears(kit: Kit.Kit, config: any)
	local settings = config.bears
	local center = buildTerrace(kit, config, 1, 2, settings.z, 26, 6, 3)
	Behaviors.roam(kit, kit:rig(bearDesign(config)), {
		center = center,
		size = Vector2.new(1.6, 19),
		speed = settings.speed,
		pause = { 4, 8 },
		turnSpeed = 2.5,
		walk = walkSwings(22, 0.8),
		idle = { { joint = "head", turn = vec(16, 0, 0), rate = 0.5 } },
	})
	Behaviors.roam(kit, kit:rig(cubDesign(config), 1.15), {
		center = center,
		size = Vector2.new(3.4, 21),
		speed = settings.cubSpeed,
		pause = { 0.5, 2.5 },
		hop = { height = 0.6, length = 2.4 },
		walk = walkSwings(38, 2),
		idle = { { joint = "head", turn = vec(0, 40, 0), rate = 0.6 } },
	})
end

local function stoatDesign(): Kit.Design
	local brown, cream = rgb(186, 112, 58), rgb(255, 246, 226)
	return {
		pieces = {
			piece(0.75, 0.65, 1.2, 0, 0.62, 0.55, brown),
			piece(0.7, 0.65, 1.2, 0, 0.62, -0.45, brown, { joint = "front" }),
			piece(0.6, 0.25, 1.1, 0, 0.28, -0.45, cream, { joint = "front" }),
			piece(0.72, 0.62, 0.8, 0, 0.95, -1.25, brown, { joint = "head" }),
			piece(0.5, 0.35, 0.4, 0, 0.82, -1.7, cream, { joint = "head" }),
			piece(0.95, 0.35, 0.25, 0, 1.3, -1.1, cream, { joint = "head" }),
			piece(0.76, 0.2, 0.2, 0, 1.05, -1.5, DARK, { joint = "head" }),
			piece(0.3, 0.3, 1.1, 0, 0.7, 1.6, brown, { joint = "tail" }),
			piece(0.4, 0.4, 0.55, 0, 0.7, 2.35, DARK, { joint = "tail" }),
		},
		joints = {
			front = { pivot = vec(0, 0.45, 0.2) },
			head = { pivot = vec(0, 0.8, -0.95), parent = "front" },
			tail = { pivot = vec(0, 0.7, 1.1) },
		},
	}
end

-- Arminho: fica em pé para espiar e dispara para o outro esconderijo.
local function addStoat(kit: Kit.Kit, config: any, ends: { { number } })
	local settings = config.stoats
	local rig = kit:rig(stoatDesign(), 1.15)
	local spots = { kit:at(ends[1][1], 0.12, ends[1][2]).Position, kit:at(ends[2][1], 0.12, ends[2][2]).Position }
	local place, share = 1, 1
	local peeksAt, leavesAt = 0, 0
	local length = (spots[1] - spots[2]).Magnitude
	kit:move(rig, function(dt, context)
		local time = context.time
		local from, to = spots[3 - place], spots[place]
		if share < 1 then
			share = math.min(share + dt * settings.speed / length, 1)
			if share == 1 then
				peeksAt = time + random:NextNumber(settings.wait[1], settings.wait[2])
				leavesAt = peeksAt + settings.peek
			end
		elseif leavesAt == 0 then
			peeksAt = time + random:NextNumber(settings.wait[1], settings.wait[2])
			leavesAt = peeksAt + settings.peek
		elseif time > leavesAt or (to - context.player).Magnitude < settings.notice then
			place, share = 3 - place, 0
			from, to = to, from
		end
		local running = share < 1
		local bound = if running then math.sin(share * length / 3 * math.pi * 2) else 0
		local stand = if running then 0 else smooth((time - peeksAt) * 5)
		local spot = from:Lerp(to, share)
		-- Parado, olha para o meio do corredor.
		local face = if running then CFrame.lookAt(spot, to) else CFrame.lookAt(spot, vec(0, spot.Y, spot.Z))
		rig.pose(face * CFrame.new(0, math.max(bound, 0) * 0.6, 0) * turn(bound * 12, 0, 0), {
			front = turn(stand * 68 - bound * 22, 0, 0),
			head = turn(-stand * 62, math.sin(time * 5) * 40 * stand, 0),
			tail = turn(30 + math.sin(time * 6) * 15, 0, 0),
		})
	end)
end

-- Vagalumes gelados: flocos de luz que rodam.
local function addFlakes(kit: Kit.Kit, config: any)
	local settings = config.flakes
	for index = 1, settings.count do
		local color = settings.colors[(index - 1) % #settings.colors + 1]
		local pieces: Pieces = {}
		for arm = 0, 2 do
			table.insert(pieces, piece(1.3, 0.17, 0.17, 0, 0, 0, color, { neon = true, joint = "flake", turn = vec(0, 0, arm * 60) }))
		end
		Behaviors.flutter(kit, kit:rig({ pieces = pieces, joints = { flake = { pivot = vec(0, 0, 0) } } }, kit:between(0.7, 1.1)), {
			center = kit:at((if index % 2 == 0 then 1 else -1) * 76, 6, -index * 10).Position,
			size = vec(10, 8, 22),
			speed = settings.speed,
			jitter = 0.5,
			flee = 6,
			swings = { { joint = "flake", turn = vec(0, 50, 180), rate = 0.15 } },
		})
	end
end

local function narwhalDesign(): Kit.Design
	local blue, spot, belly, ivory = rgb(92, 140, 196), rgb(58, 98, 160), rgb(222, 234, 248), rgb(255, 226, 160)
	return {
		pieces = {
			piece(1.9, 1.7, 2.6, 0, 0, 0, blue),
			piece(1.4, 1.2, 1.8, 0, 0.05, 2, blue),
			piece(1.6, 0.6, 3.4, 0, -0.75, -0.3, belly),
			piece(1.6, 1.5, 1.2, 0, 0, -1.7, blue),
			piece(1.2, 0.2, 1.4, 0.2, 0.85, 0.2, spot, { turn = vec(0, 30, 0) }),
			piece(0.45, 0.45, 2, 0, 0.35, -3.1, ivory),
			piece(0.28, 0.28, 1.6, 0, 0.35, -4.7, ivory:Lerp(WHITE, 0.4), { turn = vec(0, 0, 45) }),
			piece(1.72, 0.3, 0.3, 0, 0.2, -1.9, DARK),
			piece(1.2, 0.2, 0.8, -1.3, -0.4, -0.6, spot, { joint = "finLeft" }),
			piece(1.2, 0.2, 0.8, 1.3, -0.4, -0.6, spot, { joint = "finRight" }),
			piece(2.4, 0.2, 0.9, 0, 0.1, 3.1, spot),
		},
		joints = { finLeft = { pivot = vec(-0.8, -0.4, -0.6) }, finRight = { pivot = vec(0.8, -0.4, -0.6) } },
	}
end

-- Dois narvais sobem no lago, cruzam os chifres três vezes e afundam. Com o jogador perto, só os chifres passeiam.
local function addNarwhals(kit: Kit.Kit, config: any)
	local settings = config.narwhals
	buildPool(kit, config, settings.x, settings.z, settings.radius)
	local splash = createSplash(kit, settings.x, settings.z)
	local center = kit:at(settings.x, 0, settings.z)
	local rigs = { kit:rig(narwhalDesign()), kit:rig(narwhalDesign()) }
	local startsAt: number? = nil
	local shy, shown = 0, 0
	kit:move(nil, function(dt, context)
		local time = context.time
		if not startsAt then
			startsAt = time + settings.delay
		end
		local progress = (time - startsAt :: number) / settings.seconds
		if progress > 1 then
			startsAt = time + random:NextNumber(settings.every[1], settings.every[2])
			progress = -1
		end
		local close = (context.player - center.Position).Magnitude < settings.notice
		shy += math.clamp((if close then 1 else 0) - shy, -dt * 1.5, dt * 1.5)
		local before = shown
		shown = smooth(math.min(progress, 1 - progress) * 7) * (1 - shy)
		if (before < 0.5) ~= (shown < 0.5) then
			splash:Emit(16)
		end
		local duel = math.sin(math.clamp((progress - 0.2) / 0.6, 0, 1) * math.pi * 6)
		for index, rig in rigs do
			local sign = if index == 1 then 1 else -1
			if shown < 0.01 and shy < 0.01 then
				rig.hide()
				continue
			end
			local circle = time * 0.9 + index * math.pi
			local swim = center * CFrame.new(math.cos(circle) * 3.4, -3.4, math.sin(circle) * 3.4) * CFrame.Angles(math.rad(90), 0, 0)
			local fence = center
				* CFrame.new(0, -5 + 6 * shown, sign * 2.6)
				* turn(0, if sign > 0 then 0 else 180, 0)
				* turn(66 - math.abs(duel) * 12, 0, duel * 16)
			rig.pose(fence:Lerp(swim, shy), {
				finLeft = turn(0, 0, 20 + math.sin(time * 9) * 30),
				finRight = turn(0, 0, -20 - math.sin(time * 9) * 30),
			})
		end
	end)
end

-- ===== Momento uau: Sleipnir, o cavalo de oito patas, galopa no ar e deixa a aurora para trás =====

local function sleipnirDesign(config: any): Kit.Design
	local colors = config.colors
	local coat, light, deep = rgb(178, 208, 246), rgb(236, 244, 255), rgb(74, 104, 214)
	local aurora = colors.aurora
	local function glow(joint: string, tilt: number): Kit.Extra
		return { neon = true, joint = joint, turn = vec(tilt, 0, 0) }
	end
	local pieces: Pieces = {
		piece(1.9, 2.1, 2.2, 0, 4.5, -1.6, light),
		piece(1.7, 1.8, 2, 0, 4.4, 0.2, coat),
		piece(1.9, 2.1, 2, 0, 4.5, 2, coat),
		piece(1.1, 2.2, 1.5, 0, 6, -2.7, light, { turn = vec(-32, 0, 0) }),
		piece(0.95, 1.7, 1.2, 0, 7.4, -3.4, light, { turn = vec(-22, 0, 0), joint = "head" }),
		piece(1, 1.1, 1.6, 0, 8.3, -4.2, light, { turn = vec(-22, 0, 0), joint = "head" }),
		piece(0.8, 0.8, 1.1, 0, 7.85, -5.3, coat, { turn = vec(-22, 0, 0), joint = "head" }),
		piece(0.3, 0.7, 0.3, -0.35, 9.2, -3.7, coat, { joint = "head" }),
		piece(0.3, 0.7, 0.3, 0.35, 9.2, -3.7, coat, { joint = "head" }),
		piece(1.06, 0.25, 0.3, 0, 8.5, -4.5, colors.rune, { neon = true, joint = "head" }),
		piece(2, 0.45, 1.6, 0, 5.4, 0.2, colors.gold),
		piece(0.45, 1.5, 1.1, 0, 9, -3.3, aurora[1], glow("head", -20)),
		piece(0.45, 1.7, 1.2, 0, 7.8, -2.5, aurora[2], glow("head", -28)),
		piece(0.45, 1.6, 1.2, 0, 6.5, -1.7, aurora[2], glow("mane", -34)),
		piece(0.45, 1.3, 1, 0, 5.6, -0.9, aurora[3], glow("mane", -50)),
		piece(0.8, 0.8, 1.9, 0, 5.2, 3.7, aurora[1], glow("tail1", 14)),
		piece(0.65, 0.65, 2, 0, 5, 5.4, aurora[2], glow("tail2", -8)),
		piece(0.45, 0.45, 2, 0, 4.9, 7.2, aurora[3], glow("tail3", -4)),
	}
	local joints: { [string]: Kit.Joint } = {
		head = { pivot = vec(0, 6.4, -2.8) },
		mane = { pivot = vec(0, 5.4, -2) },
		tail1 = { pivot = vec(0, 5.2, 2.9) },
		tail2 = { pivot = vec(0, 5.1, 4.5), parent = "tail1" },
		tail3 = { pivot = vec(0, 5, 6.3), parent = "tail2" },
	}
	for index = 1, 8 do
		local x = if index % 2 == 0 then 0.65 else -0.65
		local z = ({ -2.2, -1.1, 1.2, 2.4 })[(index + 1) // 2]
		table.insert(pieces, piece(0.65, 2, 0.8, x, 2.9, z, coat, { joint = `leg{index}` }))
		table.insert(pieces, piece(0.55, 1.9, 0.6, x, 1.05, z, deep, { joint = `shin{index}` }))
		joints[`leg{index}`] = { pivot = vec(x, 3.7, z) }
		joints[`shin{index}`] = { pivot = vec(x, 2, z), parent = `leg{index}` }
	end
	return { pieces = pieces, joints = joints }
end

-- Devolve onde ele está agora, em x do lugar, para a aurora acender por cima.
local function addSleipnir(kit: Kit.Kit, config: any): () -> number?
	local settings = config.sleipnir
	local rig = kit:rig(sleipnirDesign(config), settings.scale)
	local trails: { Trail } = {}
	local body = rig.parts[3]
	for index, color in config.colors.aurora do
		local ends = {}
		for edge = 0, 1 do
			local attachment = Instance.new("Attachment")
			attachment.Position = vec((index - 2) * 1.6, 5.5 - (index - 1) * 3 - edge * 4.2, 2)
			attachment.Parent = body
			ends[edge + 1] = attachment
		end
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = ends[1], ends[2]
		trail.Color = ColorSequence.new(color)
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25),
			NumberSequenceKeypoint.new(0.6, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		})
		trail.WidthScale = NumberSequence.new(1, 1.7)
		trail.LightEmission = 0.25
		trail.LightInfluence = 0
		trail.Lifetime = settings.trail
		trail.Enabled = false
		trail.Parent = body
		trails[index] = trail
	end
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = SPARKLE
	dust.Color = ColorSequence.new(rgb(150, 240, 255), rgb(150, 110, 255))
	dust.LightEmission = 1
	dust.Rate = 50
	dust.Lifetime = NumberRange.new(1, 2.2)
	dust.Speed = NumberRange.new(1, 5)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.Size = NumberSequence.new(1.5, 0)
	dust.Enabled = false
	dust.Parent = body

	local startsAt: number? = nil
	local now: number? = nil
	local running = false
	local function stop()
		running = false
		now = nil
		dust.Enabled = false
		for _, trail in trails do
			trail.Enabled = false
		end
	end
	kit:onSleep(function()
		stop()
		for _, trail in trails do
			trail:Clear()
		end
		rig.hide()
		startsAt = nil
	end)
	local function route(share: number): Vector3
		local flat = settings.from:Lerp(settings.to, share)
		local ease = (2 * share - 1) ^ 2
		return kit:at(flat.X, settings.middle + (flat.Y - settings.middle) * ease, flat.Z).Position
	end
	kit:move(nil, function(_, context)
		local time = context.time
		if not startsAt then
			startsAt = time + settings.delay
		end
		local share = (time - startsAt :: number) / settings.seconds
		if share < 0 then
			return
		elseif share >= 1 + settings.trail / settings.seconds then
			rig.hide()
			startsAt = time + random:NextNumber(settings.every[1], settings.every[2])
			return
		elseif share >= 1 then
			-- Fica parado atrás do penhasco, longe da vista, enquanto a aurora se apaga.
			if running then
				stop()
				for _, part in rig.parts do
					part.Transparency = 1
				end
			end
			return
		end
		local here = route(share)
		now = settings.from.X + (settings.to.X - settings.from.X) * share
		local gallop = time * 2
		local bob = math.sin(gallop * math.pi * 2)
		local joints = {
			head = turn(bob * 9, 0, 0),
			mane = turn(bob * 7, 0, 0),
			tail1 = turn(18 + bob * 10, math.sin(time * 5) * 10, 0),
			tail2 = turn(-bob * 14, math.sin(time * 5 - 0.8) * 14, 0),
			tail3 = turn(bob * 16, math.sin(time * 5 - 1.6) * 18, 0),
		}
		for index = 1, 8 do
			-- A onda corre da frente para trás, um par depois do outro.
			local phase = (gallop - ((index + 1) // 2) * 0.17 - (index % 2) * 0.09) * math.pi * 2
			joints[`leg{index}`] = turn(math.sin(phase) * 46, 0, 0)
			joints[`shin{index}`] = turn(-34 + math.cos(phase) * 34, 0, 0)
		end
		rig.pose(CFrame.lookAt(here, route(share + 0.01)) * CFrame.new(0, bob * 0.8, 0) * turn(-bob * 5, 0, 0), joints)
		if not running then
			running = true
			for _, part in rig.parts do
				part.Transparency = 0
			end
			for _, trail in trails do
				trail:Clear()
				trail.Enabled = true
			end
			dust.Enabled = true
		end
	end)
	return function()
		return now
	end
end

local Nordic = {}

function Nordic.build(kit: Kit.Kit, config: any)
	local colors = config.colors
	local runeGroups: { { BasePart } } = {}
	local cores: { BasePart } = {}

	buildFloor(kit, config)
	Arches.nordic(kit, colors, config.portal.z)
	for _, side in { -1, 1 } do
		table.insert(runeGroups, buildPortal(kit, config, side))
		buildBrazier(kit, config, side)
	end
	buildFrostFlowers(kit, config)
	kit:stretches(config, function(part, spots)
		for _, side in { -1, 1 } do
			if spots.castles then
				buildCastle(part, spots, side)
			end
			if spots.halls then
				buildHall(part, spots, side)
			end
			if spots.ships then
				buildShip(part, spots, side)
			end
		end
		for _, spot in spots.lamps do
			buildLamp(part, spots, spot[1], spot[2])
		end
		for _, spot in spots.doors do
			buildDoor(part, spots, spot[1], spot[2])
		end
		for index, spot in spots.pines do
			buildPine(part, spots, part:at(spot[1] * 80, 0, spot[2], part:between(0, 90)), spot[3], colors.pines[index % 2 + 1])
		end
		for _, spot in spots.runestones do
			table.insert(runeGroups, buildRunestone(part, spots, spot[1], spot[2]))
		end
		for _, spot in spots.crystals do
			local parts = part:build(Props.crystal(colors.ice, colors.rune, spot[3], true), part:at(spot[1] * 80.5, 0, spot[2], part:between(-30, 30)))
			table.insert(cores, parts[1])
		end
		for _, spot in spots.ledgeCrystals do
			local at = part:ledge(spot[1], spot[2], spot[3], 2.6, 3) * turn(0, part:between(-30, 30), 0)
			table.insert(cores, part:build(Props.crystal(colors.ice, colors.rune, spot[4], true), at)[1])
		end
		for _, spot in spots.racks do
			buildRack(part, spots, spot[1], spot[2])
		end
		for index, spot in spots.wallBanners do
			buildWallBanner(part, spots, spot[1], spot[2], spot[3], if index % 2 == 0 then colors.blue else colors.red)
		end
		if spots.frozenFall then
			buildFrozenFall(part, spots, spots.frozenFall.side, spots.frozenFall.z)
		end
		for _, spot in spots.lampLights do
			part:light(part:at(spot[1] * 77, 6, spot[2]), rgb(255, 165, 75), 18, 1.5, true)
		end
		if spots.snowman then
			buildSnowman(part, spots)
		end
		buildSmallThings(part, spots)

		if spots.puffins then
			part:animals(addPuffins, spots)
		end
		if spots.bears then
			part:animals(addBears, spots)
		end
		for _, ends in spots.stoats.spots do
			part:animals(addStoat, spots, ends)
		end
		if spots.narwhals then
			part:animals(addNarwhals, spots)
		end
	end)

	animateGlow(kit, config, runeGroups, cores)
	buildAir(kit)
	kit:animals(addRavens, config)
	kit:animals(addSeals, config)
	kit:animals(addFlakes, config)
	buildAurora(kit, config, (kit:animals(addSleipnir, config)))
end

return Nordic
