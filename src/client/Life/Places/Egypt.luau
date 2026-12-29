--!strict
-- Deserto Egípcio. As quantidades, cores e velocidades ficam em Config/Places/Egypt.
local Arches = require(script.Parent.Parent:WaitForChild("Arches"))
local Behaviors = require(script.Parent.Parent:WaitForChild("Behaviors"))
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Props = require(script.Parent.Parent:WaitForChild("Props"))

local piece = Kit.piece
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local UPRIGHT = Vector3.new(0, 0, 90) -- cilindro em pé
local FACING = Vector3.new(0, 90, 0) -- cilindro de frente, como um disco na parede
local CIRCLE = "rbxasset://textures/whiteCircle.png"
local SPARKLES = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local Egypt = {}

local function turned(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local function fading(alpha: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, alpha),
		NumberSequenceKeypoint.new(0.7, alpha),
		NumberSequenceKeypoint.new(1, 1),
	})
end

-- Encostado na parede, virado para o corredor.
local function wall(kit: Kit.Kit, side: number, x: number, z: number): CFrame
	return kit:at(side * x, 0, z, side * 90)
end

-- Chão ---------------------------------------------------------------------------------------------------------
-- Cada camada tem o seu topo: ondas 0,03; lajes 0,06; desenhos 0,10, 0,14 e 0,18.

local function flat(sx: number, sz: number, x: number, z: number, top: number, color: Color3, turn: number?): Kit.Piece
	return piece(sx, 0.1, sz, x, top - 0.05, z, color, { turn = Vector3.new(0, turn or 0, 0) })
end

local function disc(diameter: number, x: number, z: number, top: number, color: Color3): Kit.Piece
	return piece(0.1, diameter, diameter, x, top - 0.05, z, color, { shape = "Cylinder", turn = UPRIGHT })
end

local function buildFloor(kit: Kit.Kit, config: any)
	local colors, avenue = config.colors, config.avenue
	local step = (avenue.to - avenue.from) / (avenue.pairs - 1)
	local tones = { colors.sandLight, colors.stone, colors.sandDark, colors.stoneDark }
	local slabs = {}
	for index = 0, avenue.pairs - 1 do
		local z = avenue.from + step * index
		for _, side in { -1, 1 } do
			local tone = tones[(index + (if side > 0 then 2 else 0)) % 4 + 1]
			table.insert(slabs, flat(7.4, 7.9, side * 3.95, z, 0.06, tone, kit:between(-1.2, 1.2)))
		end
		if index % 2 == 0 then
			for _, side in { -1, 1 } do
				table.insert(slabs, flat(1.1, 16.4, side * 8.5, z + step / 2, 0.06, if index % 4 == 0 then colors.lapis else colors.turquoise))
			end
		end
	end
	kit:build(slabs, kit:at(0, 0, 0))

	-- Escaravelho segurando o sol, de cabeça para o fundo.
	local scarab = {
		flat(6, 7, 0, 1, 0.1, colors.lapis),
		flat(4, 1.6, 0, 5.2, 0.1, colors.lapis),
		flat(5, 1.6, 0, -3.3, 0.14, colors.turquoise),
		flat(0.5, 7.2, 0, 1.4, 0.14, colors.gold),
		disc(3.4, 0, -6.4, 0.14, colors.gold),
		disc(2.1, 0, -6.4, 0.18, colors.turquoise),
	}
	for _, side in { -1, 1 } do
		table.insert(scarab, flat(3.6, 0.7, side * 3.6, -4.6, 0.1, colors.gold, side * 42))
		table.insert(scarab, flat(3, 0.7, side * 4.4, 0.6, 0.1, colors.gold, side * 12))
		table.insert(scarab, flat(3.4, 0.7, side * 4.2, 4.6, 0.1, colors.gold, side * -36))
		table.insert(scarab, flat(0.6, 5, side * 1.7, 1.6, 0.14, colors.turquoise))
	end
	for _, z in config.scarabs do
		kit:build(scarab, kit:at(0, 0, z))
	end

	local sun = { disc(6.4, 0, 0, 0.1, colors.gold), disc(4.6, 0, 0, 0.14, colors.turquoise), disc(2.4, 0, 0, 0.18, colors.gold) }
	for ray = 0, 7 do
		local angle = ray * 45
		local spot = turned(0, angle, 0) * Vector3.new(0, 0, -5.4)
		table.insert(sun, flat(1, 3, spot.X, spot.Z, 0.1, if ray % 2 == 0 then colors.gold else colors.lapis, angle))
	end
	for _, z in config.suns do
		kit:build(sun, kit:at(0, 0, z))
	end

	for index = 1, config.pebbles do
		local x = (if index % 2 == 0 then 1 else -1) * kit:between(16, 66)
		local z = -8 - (index - 0.5) * (Kit.length - 12) / config.pebbles
		if index % 3 == 0 then
			kit:build(Props.tuft(colors.leaf, 0.6), kit:at(x, 0, z), 1, true)
		else
			kit:build(Props.pebbles(kit:pick({ colors.stoneDark, colors.turquoise, colors.lapis })), kit:at(x, 0, z, kit:between(0, 360)), 0.7, true)
		end
	end
end

local function buildRipples(kit: Kit.Kit, config: any)
	local colors = config.colors
	for index, ripple in config.ripples do
		local color = if index % 2 == 0 then colors.sandDark else colors.sandLight
		kit:build({
			flat(ripple[3], 1.5, 0, 0, 0.03, color, 3),
			flat(ripple[3] * 0.7, 1.1, 1.8, 2.7, 0.03, color, -4),
			flat(ripple[3] * 0.5, 0.8, -1.6, -2.4, 0.03, color, 5),
		}, kit:at(ripple[1], 0, ripple[2], ripple[4]))
	end
end

-- Pé da parede ---------------------------------------------------------------------------------------------------

local function buildPortal(kit: Kit.Kit, config: any)
	local colors = config.colors
	for _, side in { -1, 1 } do
		local tower = {
			piece(7.6, 1.4, 6, 0, 0.7, 0, colors.brick),
			piece(7, 8, 5.2, 0, 4, 0, colors.stone),
			piece(6.4, 7.5, 4.7, 0, 11.7, 0, colors.stoneDark),
			piece(5.8, 7.5, 4.2, 0, 19.2, 0, colors.stone),
			piece(5.2, 7.5, 3.7, 0, 26.6, 0, colors.stoneDark),
			piece(7.2, 0.9, 5.4, 0, 8, 0, colors.lapis),
			piece(6.6, 0.9, 4.9, 0, 15.5, 0, colors.turquoise),
			piece(6, 0.9, 4.4, 0, 23, 0, colors.brick),
			piece(5.8, 1.3, 4.3, 0, 30.7, 0, colors.lapis),
			piece(6.6, 0.9, 5, 0, 31.7, 0, colors.gold),
			-- Pinturas: atravessam a torre, para aparecer dos dois lados.
			piece(3.8, 4.6, 5, 0, 11.7, 0, colors.lapis),
			piece(2, 2, 5.2, 0, 11.7, 0, colors.gold, { turn = Vector3.new(0, 0, 45) }),
			piece(3.4, 4.6, 4.5, 0, 19.2, 0, colors.turquoise),
			piece(1.8, 1.8, 4.7, 0, 19.2, 0, colors.brick, { turn = Vector3.new(0, 0, 45) }),
			piece(4.1, 3.8, 3.8, 0, 26.9, 0, colors.gold, { shape = "Cylinder", turn = FACING }),
			piece(4.3, 2.4, 2.4, 0, 26.9, 0, colors.glow, { shape = "Cylinder", turn = FACING, neon = true }),
			piece(0.35, 9, 0.35, 0, 36, 0, colors.wood),
		}
		kit:build(tower, kit:at(side * config.portalX, 0, config.portalZ))
		local flag = kit:rig({
			pieces = {
				piece(2.4, 2, 0.2, 1.3, 0, 0, colors.brick, { joint = "near" }),
				piece(2, 1.4, 0.2, 3.4, 0, 0, colors.gold, { joint = "far" }),
			},
			joints = { near = { pivot = Vector3.new(0.1, 0, 0) }, far = { pivot = Vector3.new(2.4, 0, 0), parent = "near" } },
		})
		local at = kit:at(side * config.portalX, 39, config.portalZ, 20)
		kit:move(flag, function(_, context)
			local wave = math.sin(context.time * config.flag.rate * math.pi * 2 + side)
			local late = math.sin(context.time * config.flag.rate * math.pi * 2 + side - 1.2)
			flag.pose(at, { near = turned(0, wave * config.flag.turn, 0), far = turned(0, late * config.flag.turn * 1.8, 0) })
		end)
	end
end

local function buildBraziers(kit: Kit.Kit, config: any)
	local colors = config.colors
	for index, spot in config.braziers do
		local at = wall(kit, spot.side, 79.5, spot.z)
		kit:build({
			piece(2, 0.6, 2, 0, 0.3, 0, colors.lapis),
			piece(0.8, 4.4, 0.8, 0, 2.7, 0, colors.stone),
			piece(1.1, 0.5, 1.1, 0, 3.2, 0, colors.turquoise),
			piece(1.6, 0.6, 1.6, 0, 5, 0, colors.gold),
			piece(2.6, 0.7, 2.6, 0, 5.6, 0, colors.gold),
		}, at)
		local flame = kit:rig({
			pieces = {
				piece(1.3, 1.3, 1.3, 0, 0.4, 0, colors.ember, { neon = true, joint = "low" }),
				piece(0.8, 1.7, 0.8, 0, 1.2, 0, colors.glow, { neon = true, joint = "high" }),
			},
			joints = { low = { pivot = Vector3.zero }, high = { pivot = Vector3.new(0, 0.4, 0) } },
		})
		kit:move(flame, function(_, context)
			local time = context.time + index * 1.7
			flame.pose(at * CFrame.new(0, 5.9, 0), {
				low = turned(math.sin(time * 9) * 6, time * 90, math.sin(time * 7) * 8),
				high = CFrame.new(0, math.sin(time * 11) * 0.25, 0) * turned(math.sin(time * 8) * 9, time * -140, math.cos(time * 6) * 9),
			})
		end)
		if spot.lit then
			kit:light(at * CFrame.new(0, 7, 0), Color3.fromRGB(255, 175, 70), 18, 1.6, true)
		end
	end
end

local function buildDoors(kit: Kit.Kit, config: any)
	local colors = config.colors
	for index, spot in config.doors do
		local pieces = Props.door(if index % 2 == 0 then colors.stoneDark else colors.stone, colors.gold)
		table.insert(pieces, piece(5.6, 0.8, 0.3, 0, 7.1, -0.75, if index % 2 == 0 then colors.turquoise else colors.lapis))
		table.insert(pieces, piece(7.4, 0.6, 3.4, 0, 8.1, 0.6, if index % 2 == 0 then colors.lapis else colors.brick))
		kit:build(pieces, wall(kit, spot.side, 83, spot.z), kit:between(1, 1.12))
	end
end

local function buildObelisks(kit: Kit.Kit, config: any)
	local colors = config.colors
	local glyphs = { colors.turquoise, colors.lapis, colors.brick }
	for _, spot in config.obelisks do
		local pieces = {
			piece(3.6, 1, 3.6, 0, 0.5, 0, colors.stoneDark),
			piece(3, 0.7, 3, 0, 1.3, 0, colors.lapis),
			piece(2.2, 6, 2.2, 0, 4.6, 0, colors.cream),
			piece(1.8, 5.4, 1.8, 0, 10.2, 0, colors.cream),
			piece(1.35, 0.9, 1.35, 0, 13.3, 0, colors.gold),
			piece(0.8, 1, 0.8, 0, 14.1, 0, colors.glow, { neon = true }),
		}
		for index, color in glyphs do
			-- Um pouco maior que o fuste: aparece nas quatro faces.
			local width = if index == 3 then 1.95 else 2.35
			table.insert(pieces, piece(width, 0.7, width, 0, 1.4 + index * 2.4, 0, color))
		end
		kit:build(pieces, wall(kit, spot.side, 80, spot.z), kit:between(0.92, 1.08))
	end
end

local function buildCats(kit: Kit.Kit, config: any)
	local colors = config.colors
	local fur = colors.obsidian
	for _, spot in config.cats do
		kit:build({
			piece(3.4, 1, 4, 0, 0.5, 0, colors.stone),
			piece(3.5, 0.35, 4.1, 0, 0.65, 0, colors.turquoise),
			piece(2.4, 1.9, 2.4, 0, 1.95, 0.6, fur),
			piece(1.9, 3.2, 1.6, 0, 3, -0.2, fur, { turn = Vector3.new(10, 0, 0) }),
			piece(2.05, 0.55, 1.8, 0, 4.2, -0.1, colors.gold),
			piece(1.8, 1.4, 1.6, 0, 5.1, -0.35, fur),
			piece(0.9, 0.55, 0.5, 0, 4.8, -1.3, fur:Lerp(WHITE, 0.12)),
			piece(0.5, 0.9, 0.35, -0.6, 6.1, -0.3, fur, { turn = Vector3.new(0, 0, 8) }),
			piece(0.5, 0.9, 0.35, 0.6, 6.1, -0.3, fur, { turn = Vector3.new(0, 0, -8) }),
			piece(0.45, 0.28, 0.2, -0.45, 5.3, -1.12, colors.turquoise, { neon = true }),
			piece(0.45, 0.28, 0.2, 0.45, 5.3, -1.12, colors.turquoise, { neon = true }),
			piece(0.5, 0.5, 2.4, 1.3, 1.3, 0.4, fur),
		}, wall(kit, spot.side, 80, spot.z))
	end
end

local function buildVases(kit: Kit.Kit, config: any)
	local colors = config.colors
	local tones = { colors.turquoise, colors.lapis, colors.brick, colors.cream }
	for index, spot in config.vases do
		local tone = tones[index % #tones + 1]
		kit:build({
			piece(1.6, 1.5, 1.5, 0, 0.8, 0, tone, { shape = "Cylinder", turn = UPRIGHT }),
			piece(0.4, 1.62, 1.62, 0, 1, 0, colors.gold, { shape = "Cylinder", turn = UPRIGHT }),
			piece(0.8, 0.7, 0.8, 0, 1.95, 0, colors.obsidian),
			piece(0.35, 0.3, 0.5, 0, 1.85, -0.6, colors.gold),
		}, kit:at(spot[1], 0, spot[2], (if spot[1] > 0 then 90 else -90) + kit:between(-20, 20)), kit:between(0.95, 1.3), true)
	end
end

local function buildPalm(kit: Kit.Kit, colors: any, at: CFrame, height: number)
	local lean = kit:between(5, 10)
	local pieces, top = {}, CFrame.identity
	for index = 1, 3 do
		top *= turned(0, 0, lean)
		local width = 1.5 - index * 0.2
		local center = top * CFrame.new(0, height / 6, 0)
		table.insert(pieces, {
			size = Vector3.new(width, height / 3 + 0.3, width),
			at = center,
			color = if index == 2 then colors.trunk:Lerp(BLACK, 0.14) else colors.trunk,
			extra = {},
		})
		top *= CFrame.new(0, height / 3, 0)
	end
	for leaf = 1, 5 do
		local color = if leaf % 2 == 0 then colors.leaf else colors.leafLight
		local out = top * turned(0, leaf * 72, 0) * turned(14, 0, 0) * CFrame.new(0, 0, -1.6)
		local tip = out * CFrame.new(0, 0, -1.5) * turned(-48, 0, 0) * CFrame.new(0, 0, -1.4)
		table.insert(pieces, { size = Vector3.new(1.3, 0.3, 3.4), at = out, color = color, extra = {} })
		table.insert(pieces, { size = Vector3.new(1, 0.28, 3), at = tip, color = color:Lerp(BLACK, 0.08), extra = {} })
	end
	table.insert(pieces, { size = Vector3.new(1.7, 1, 1.2), at = top * CFrame.new(0.2, -0.7, -0.5), color = colors.brick, extra = {} })
	kit:build(pieces, at)
end

local function buildPlants(kit: Kit.Kit, config: any)
	local colors = config.colors
	for _, spot in config.groundPalms do
		buildPalm(kit, colors, kit:at(spot[1], -0.3, spot[2], if spot[1] < 0 then 0 else 180), kit:between(8.5, 10.5))
	end
	for _, spot in config.ledgePalms do
		buildPalm(kit, colors, kit:ledge(spot.side, 1, spot.z, 3) * turned(0, 90, 0), kit:between(7, 8))
	end
	for _, spot in config.cacti do
		local green = kit:pick({ colors.leaf, colors.leafLight })
		kit:build({
			piece(1.1, 4.6, 1.1, 0, 2.1, 0, green),
			piece(1.6, 0.7, 0.7, 1, 2, 0, green),
			piece(0.7, 1.8, 0.7, 1.5, 2.8, 0, green),
			piece(1.6, 0.7, 0.7, -1, 1.5, 0, green),
			piece(0.7, 1.5, 0.7, -1.5, 2.1, 0, green),
			piece(1, 0.6, 1, 0, 4.6, 0, colors.pink, { turn = Vector3.new(0, 45, 0) }),
		}, kit:ledge(spot.side, 1, spot.z, 2), kit:between(0.9, 1.2))
	end
	for _, spot in config.vines do
		-- A frente do degrau varia: a moita de cima vai da rocha até a beira.
		local at = kit:ledge(spot.side, spot.tier, spot.z, 3.5) * CFrame.new(0, 0.1, -4)
		local pieces = { piece(4.6, 0.7, 3.6, 0, 0, 1.3, colors.leaf) }
		for index = -1, 1 do
			local length = kit:between(3, 7.5)
			local color = if index == 0 then colors.leafLight else colors.leaf:Lerp(BLACK, 0.1 + index * 0.05)
			table.insert(pieces, piece(1.2, length, 0.5, index * 1.4, -length / 2, -0.4 - math.abs(index) * 0.1, color))
			table.insert(pieces, piece(1.7, 1, 0.8, index * 1.4 + 0.2, -length * 0.55, -0.55, color:Lerp(WHITE, 0.1), { turn = Vector3.new(0, 0, 18 * (index * 2 + 1)) }))
		end
		kit:build(pieces, at)
	end
end

local function buildStalls(kit: Kit.Kit, config: any)
	local colors = config.colors
	for index, spot in config.stalls do
		local stripe = if index == 1 then colors.brick else colors.lapis
		local pieces = {
			piece(6.6, 0.5, 1.6, 0, 2.4, -0.9, colors.wood),
			piece(6.2, 1.9, 0.3, 0, 1.1, -0.7, if index == 1 then colors.turquoise else colors.gold),
		}
		for _, x in { -3.4, 3.4 } do
			table.insert(pieces, piece(0.4, 5, 0.4, x, 2.5, -1.7, colors.wood))
			table.insert(pieces, piece(0.4, 6.4, 0.4, x, 3.2, 1.7, colors.wood))
		end
		for strip = -2, 2 do
			table.insert(pieces, piece(1.7, 0.3, 5, strip * 1.7, 5.8, -0.2, if strip % 2 == 0 then stripe else colors.cream, { turn = Vector3.new(-18, 0, 0) }))
		end
		for good, color in { colors.brick, colors.leafLight, colors.gold, colors.pink } do
			table.insert(pieces, piece(1.2, 0.8, 1.1, -3.7 + good * 1.5, 3, -0.9, color, { turn = Vector3.new(0, good * 25, 0) }))
		end
		kit:build(pieces, wall(kit, spot.side, 80.6, spot.z))
	end
end

local function buildTreasures(kit: Kit.Kit, config: any)
	local colors = config.colors
	for _, spot in config.treasures do
		kit:build({
			piece(4.6, 0.7, 3.2, 0, 0.2, 0, colors.gold, { turn = Vector3.new(0, 8, 0) }),
			piece(3.2, 0.8, 2.2, 0.2, 0.8, 0.2, colors.gold:Lerp(WHITE, 0.15), { turn = Vector3.new(4, -14, 0) }),
			piece(1.8, 0.8, 1.4, 0.1, 1.5, 0.3, colors.gold, { turn = Vector3.new(0, 24, 6) }),
			piece(0.8, 0.8, 0.8, -1.2, 1.3, -0.5, colors.turquoise, { turn = Vector3.new(35, 45, 0) }),
			piece(0.7, 0.7, 0.7, 1.5, 0.9, -1, colors.brick, { turn = Vector3.new(45, 20, 0) }),
			piece(0.8, 0.8, 0.8, 0.3, 2.1, 0.2, colors.lapis, { turn = Vector3.new(45, 0, 45) }),
			piece(0.35, 3, 0.35, 1.5, 1.8, 0.7, colors.gold, { turn = Vector3.new(0, 0, -22) }),
			piece(1.1, 0.35, 0.35, 1.95, 2.9, 0.7, colors.turquoise, { turn = Vector3.new(0, 0, -22) }),
		}, wall(kit, spot.side, 80, spot.z))
	end
	for index, spot in config.ruins do
		kit:build({
			piece(1.6, 1.2, 1.6, 0, 0.3, 0, colors.stone, { turn = Vector3.new(14, 20, 10) }),
			piece(3.4, 1, 1, 2.6, 0.35, 0.8, colors.cream, { turn = Vector3.new(0, 28, 9) }),
			piece(1.3, 0.9, 1.3, -1.8, 0.2, 1.2, colors.stoneDark, { turn = Vector3.new(0, 40, -16) }),
			piece(1.05, 0.3, 1.05, 2.6, 0.9, 0.8, if index % 2 == 0 then colors.lapis else colors.brick, { turn = Vector3.new(0, 28, 9) }),
		}, wall(kit, spot.side, 74.5, spot.z), 1, true)
	end
end

-- Oásis ------------------------------------------------------------------------------------------------------------

local function buildOasis(kit: Kit.Kit, config: any)
	local colors = config.colors
	local center = kit:at(config.oasis.x, 0, config.oasis.z)
	local pieces = {
		disc(18.6, 0, 0, 0.07, colors.leaf),
		disc(8, 4.5, 7.5, 0.03, colors.leafLight),
		disc(7, 5.5, -7.5, 0.03, colors.leafLight),
		disc(14.6, 0, 0, 0.11, colors.water),
		disc(9, -1.2, 0.6, 0.15, colors.water:Lerp(colors.waterLight, 0.35)),
	}
	for stone = 1, 9 do
		local angle = stone / 9 * math.pi * 2 + kit:between(-0.15, 0.15)
		local size = kit:between(1.2, 2.1)
		table.insert(
			pieces,
			piece(size, kit:between(0.6, 1), size * 0.8, math.cos(angle) * 7.6, 0.15, math.sin(angle) * 7.6, kit:pick({ colors.stone, colors.stoneDark, colors.cream }), {
				turn = Vector3.new(0, math.deg(-angle) + 90, 0),
			})
		)
	end
	for _, spot in { { 2.6, 4 }, { 4.4, -2.6 }, { -3.4, 4.6 } } do
		table.insert(pieces, disc(1.9, spot[1], spot[2], 0.22, colors.leaf))
		table.insert(pieces, piece(0.8, 0.5, 0.8, spot[1] + 0.2, 0.45, spot[2], colors.pink, { turn = Vector3.new(0, 45, 0) }))
	end
	kit:build(pieces, center)
	for _, spot in { { -3.5, 7.4 }, { -5.6, 6.4 }, { -4, -7.4 }, { -6, -6.2 } } do -- papiros
		local height = kit:between(3, 4.4)
		kit:build({
			piece(0.25, height, 0.25, 0, height / 2, 0, colors.leaf),
			piece(1.5, 0.6, 1.5, 0, height, 0, colors.leafLight, { turn = Vector3.new(8, 30, 0) }),
			piece(0.25, height * 0.7, 0.25, 0.7, height * 0.35, 0.3, colors.leaf),
			piece(1.1, 0.5, 1.1, 0.7, height * 0.7, 0.3, colors.leafLight, { turn = Vector3.new(0, 10, 12) }),
		}, center * CFrame.new(spot[1], 0, spot[2]))
	end

	-- Cachoeira que desce do primeiro degrau.
	local top = kit:ledge(-1, 1, config.oasis.z, 3.5, 5).Position.Y
	local fall = kit:at(-82.9, 0, config.oasis.z, -90)
	kit:build({
		piece(5, top + 0.5, 1.4, 0, (top + 0.5) / 2, 0.4, colors.water),
		piece(5, 0.5, 6, 0, top + 0.3, 2.8, colors.water),
		piece(1.8, 1.8, 2.4, -3.1, top + 0.4, 0.8, colors.stone, { turn = Vector3.new(0, 14, 6) }),
		piece(1.8, 1.6, 2.4, 3.1, top + 0.4, 0.8, colors.stoneDark, { turn = Vector3.new(0, -12, -4) }),
		piece(5.6, 0.7, 1.4, 0, 0.3, -0.9, WHITE),
		piece(3.8, 0.5, 1, 0.3, 0.25, -1.9, colors.waterLight),
	}, fall)
	local streaks: { Kit.Piece } = {}
	local joints: { [string]: Kit.Joint } = {}
	for index = 1, 4 do
		joints[tostring(index)] = { pivot = Vector3.zero }
		table.insert(streaks, piece(0.5 + index % 2 * 0.4, 3.4, 0.3, index * 1.15 - 2.9, 0, -0.35, colors.waterLight, { joint = tostring(index), shadow = false }))
	end
	local water = kit:rig({ pieces = streaks, joints = joints })
	kit:move(water, function(_, context)
		local turns = {}
		for index = 1, 4 do
			local progress = (context.time * 0.75 + index * 0.37) % 1
			turns[tostring(index)] = CFrame.new(0, top - 1.4 - progress * (top + 0.4), 0)
		end
		water.pose(fall, turns)
	end)
	kit:emitter(fall * CFrame.new(0, 0.8, -1.6), Vector3.new(5, 0.4, 1.5), {
		Texture = SMOKE,
		Color = ColorSequence.new(Color3.fromRGB(225, 250, 255)),
		Size = NumberSequence.new(1, 2.6),
		Transparency = fading(0.6),
		Lifetime = NumberRange.new(0.9, 1.5),
		Rate = 9,
		Speed = NumberRange.new(1.5, 3),
		SpreadAngle = Vector2.new(35, 35),
	})
end

-- Degraus ----------------------------------------------------------------------------------------------------------

local function buildAnubis(kit: Kit.Kit, config: any, side: number)
	local colors = config.colors
	local skin = colors.obsidian
	local pieces = {
		piece(7.4, 5, 6, 0, -1.8, 0, colors.stone),
		piece(7.8, 0.7, 6.3, 0, 0.7, 0, colors.lapis),
		piece(5.4, 3.6, 3, 0, 2.8, 1.2, colors.stoneDark),
		piece(5.4, 7.4, 1, 0, 4.8, 2.6, colors.brick),
		piece(5.9, 0.7, 1.4, 0, 8.6, 2.6, colors.gold),
		piece(4.3, 1.5, 3.8, 0, 5, -0.3, colors.gold),
		piece(1.1, 3.2, 0.3, 0, 3.8, -2.35, colors.lapis),
		piece(3.4, 3.6, 1.8, 0, 7.4, 0.9, skin),
		piece(3.7, 0.7, 2.2, 0, 8.4, 0.9, colors.turquoise),
		piece(4.7, 0.8, 2.4, 0, 9.1, 0.9, colors.gold),
		piece(3, 2.8, 1.6, 0, 10.7, 1.4, colors.lapis),
		piece(2, 1.9, 2.1, 0, 11.3, 0.2, skin),
		piece(1, 0.9, 1.8, 0, 10.9, -1.6, skin:Lerp(WHITE, 0.08)),
		piece(0.35, 10.6, 0.35, 3, 6.1, -2, colors.gold),
		piece(1.3, 0.7, 0.9, 3, 11.6, -2, colors.turquoise),
	}
	for _, x in { -1, 1 } do
		table.insert(pieces, piece(1.4, 4.4, 1.4, x * 1.3, 3, -1.6, skin))
		table.insert(pieces, piece(1.4, 0.7, 2, x * 1.3, 1.3, -2.1, skin))
		table.insert(pieces, piece(1, 2.9, 1.1, x * 2.35, 7.6, 0.7, skin))
		table.insert(pieces, piece(0.9, 0.9, 2.8, x * 2.35, 6.1, -0.7, skin))
		table.insert(pieces, piece(0.65, 2.4, 0.7, x * 0.7, 13.2, 0.7, skin, { turn = Vector3.new(0, 0, x * -5) }))
		table.insert(pieces, piece(0.45, 0.3, 0.2, x * 0.6, 11.6, -0.88, colors.glow, { neon = true }))
	end
	kit:build(pieces, kit:ledge(side, 1, config.anubisZ, 2.9, 8))
end

local function buildFacade(kit: Kit.Kit, config: any, side: number)
	local colors = config.colors
	local pieces = {
		piece(12.6, 15.4, 2.4, 0, 3.7, 1, colors.stone),
		piece(2.6, 5.4, 0.4, 0, 2.7, -0.3, Color3.fromRGB(22, 18, 28)),
		piece(13, 1.3, 3.4, 0, 8.6, 0, colors.lapis),
		piece(14, 0.9, 4, 0, 9.7, 0, colors.gold),
		piece(0.5, 2.6, 2.6, 0, 11, 0, colors.gold, { shape = "Cylinder", turn = FACING }),
		piece(0.7, 1.6, 1.6, 0, 11, 0, colors.glow, { shape = "Cylinder", turn = FACING, neon = true }),
		piece(4, 0.8, 0.5, -3, 11.1, 0, colors.lapis, { turn = Vector3.new(0, 0, -8) }),
		piece(4, 0.8, 0.5, 3, 11.1, 0, colors.lapis, { turn = Vector3.new(0, 0, 8) }),
	}
	for index, x in { -5.2, -2.5, 2.5, 5.2 } do
		table.insert(pieces, piece(1.3, 11, 1.3, x, 1.7, -0.9, if index == 1 or index == 4 then colors.brick else colors.turquoise))
		table.insert(pieces, piece(1.9, 1, 1.9, x, 7.4, -0.9, if index == 1 or index == 4 then colors.turquoise else colors.gold))
	end
	kit:build(pieces, kit:ledge(side, 1, config.facadeZ, 4.6, 13))
end

local function buildPyramid(kit: Kit.Kit, config: any, side: number): BasePart
	local colors = config.colors
	local at = kit:ledge(side, 3, config.pyramidZ, 6, 24) * CFrame.new(0, 0, 7)
	local pieces = { piece(24.6, 5, 24.6, 0, -2.3, 0, colors.stoneDark) }
	for step = 0, 6 do
		local width = 23.5 - step * 3.3
		local color = if step == 3 then colors.lapis elseif step % 2 == 0 then colors.cream else colors.stone
		table.insert(pieces, piece(width, 2.35, width, 0, 1.2 + step * 2.3, 0, color))
	end
	table.insert(pieces, piece(4, 5, 3, 0, 2.5, -11, colors.stoneDark))
	table.insert(pieces, piece(2.4, 4, 0.4, 0, 2, -12.5, Color3.fromRGB(22, 18, 28)))
	table.insert(pieces, piece(5, 0.9, 3.6, 0, 5.4, -11, colors.turquoise))
	table.insert(pieces, piece(0.9, 1.4, 0.9, -3.6, 3, -11.9, colors.ember, { neon = true }))
	table.insert(pieces, piece(0.9, 1.4, 0.9, 3.6, 3, -11.9, colors.ember, { neon = true }))
	table.insert(pieces, piece(3, 0.7, 3, 0, 16.5, 0, colors.gold))
	table.insert(pieces, piece(2.1, 1.9, 2.1, 0, 17.6, 0, colors.glow, { neon = true }))
	local parts = kit:build(pieces, at)
	local tip = at * CFrame.new(0, 19, 0)
	kit:light(tip, Color3.fromRGB(255, 190, 60), 34, 2, true)
	kit:emitter(tip, Vector3.new(2.4, 2, 2.4), {
		Texture = SPARKLES,
		Color = ColorSequence.new(Color3.fromRGB(255, 200, 80)),
		LightEmission = 1,
		Size = NumberSequence.new(0.9),
		Transparency = fading(0.1),
		Lifetime = NumberRange.new(2, 3),
		Rate = 7,
		Speed = NumberRange.new(1.5, 2.5),
		SpreadAngle = Vector2.new(180, 180),
	})
	return parts[#parts]
end

local function buildLedges(kit: Kit.Kit, config: any)
	local colors = config.colors
	local tips = {}
	for _, side in { -1, 1 } do
		buildAnubis(kit, config, side)
		buildFacade(kit, config, side)
		table.insert(tips, buildPyramid(kit, config, side))
		for index, z in config.awnings do
			local stripe = if (index == 1) == (side < 0) then colors.turquoise else colors.brick
			local pieces = { piece(6, 0.3, 3.6, 0, 0.2, 0, colors.brick) }
			for _, x in { -3.4, 3.4 } do
				table.insert(pieces, piece(0.4, 7, 0.4, x, 2.4, -1.7, colors.wood))
				table.insert(pieces, piece(0.4, 8.4, 0.4, x, 3, 1.7, colors.wood))
			end
			for strip = -1, 1 do
				table.insert(pieces, piece(2.7, 0.3, 5.2, strip * 2.7, 6.4, -0.2, if strip == 0 then colors.cream else stripe, { turn = Vector3.new(-18, 0, 0) }))
			end
			kit:build(pieces, kit:ledge(side, 2, z, 3, 7))
		end
	end
	kit:move(nil, function(_, context)
		local color = colors.glow:Lerp(colors.ember, 0.5 + 0.5 * math.sin(context.time * math.pi / 2))
		for _, tip in tips do
			tip.Color = color
		end
	end)
	-- Faixas pintadas na parede do segundo degrau.
	for index, spot in config.friezes do
		local pieces = {
			piece(9, 2.6, 3, 0, 0, 0, if index % 2 == 0 then colors.turquoise else colors.lapis),
			piece(9.4, 0.4, 3.3, 0, 1.4, 0, colors.gold),
			piece(9.4, 0.4, 3.3, 0, -1.4, 0, colors.gold),
		}
		for diamond = -1, 1 do
			table.insert(pieces, piece(1.3, 1.3, 3.2, diamond * 2.9, 0, 0, if diamond == 0 then colors.gold else colors.brick, { turn = Vector3.new(0, 0, 45) }))
		end
		kit:build(pieces, kit:at(spot.side * 90.6, 21.5, spot.z, spot.side * 90))
	end
end

-- Bichos -----------------------------------------------------------------------------------------------------------

local function startIbises(kit: Kit.Kit, config: any)
	local options, colors = config.creatures.ibis, config.colors
	local white, dark = Color3.fromRGB(250, 248, 240), Color3.fromRGB(40, 38, 50)
	local design: Kit.Design = {
		pieces = {
			piece(1, 1, 1.9, 0, 2.4, 0, white),
			piece(0.9, 0.6, 0.9, 0, 2.5, 1.2, dark),
			piece(0.16, 1.2, 1.9, -0.58, 2.35, 0.15, white:Lerp(BLACK, 0.06), { joint = "wingL" }),
			piece(0.16, 1.2, 1.9, 0.58, 2.35, 0.15, white:Lerp(BLACK, 0.06), { joint = "wingR" }),
			piece(0.34, 1.5, 0.34, 0, 3.4, -0.9, dark, { joint = "neck", turn = Vector3.new(-8, 0, 0) }),
			piece(0.5, 0.5, 0.65, 0, 4.2, -1.1, dark, { joint = "neck" }),
			piece(0.17, 0.17, 0.8, 0, 4.12, -1.75, dark, { joint = "neck", turn = Vector3.new(-14, 0, 0) }),
			piece(0.15, 0.15, 0.7, 0, 3.82, -2.35, dark, { joint = "neck", turn = Vector3.new(-42, 0, 0) }),
			piece(0.16, 2.1, 0.16, -0.28, 1, 0, colors.brick, { joint = "legL" }),
			piece(0.16, 2.1, 0.16, 0.28, 1, 0, colors.brick, { joint = "legR" }),
		},
		joints = {
			wingL = { pivot = Vector3.new(-0.5, 2.9, 0) },
			wingR = { pivot = Vector3.new(0.5, 2.9, 0) },
			neck = { pivot = Vector3.new(0, 2.7, -0.8) },
			legL = { pivot = Vector3.new(-0.28, 2, 0) },
			legR = { pivot = Vector3.new(0.28, 2, 0) },
		},
	}
	local pond = kit:at(config.oasis.x, 0.1, config.oasis.z).Position
	local random = Random.new()
	for index = 1, options.count do
		local rig = kit:rig(design, options.scale * kit:between(0.92, 1.1))
		local perch = kit:ledge(-1, 1, config.oasis.z + 4 + index * 2.6, 1.6).Position
		-- Cada um no seu pedaço da metade da frente; a de trás é do hipopótamo.
		local sector = ((index - 0.5) / options.count - 0.5) * 3.3
		local function choose(): Vector3
			local angle, radius = sector + random:NextNumber(-0.4, 0.4), random:NextNumber(3, 6.5)
			return pond + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
		end
		local position, target = choose(), choose()
		local heading = Vector3.xAxis
		local flight: { from: Vector3, to: Vector3, started: number }? = nil
		local perched, waitUntil = false, 0
		kit:move(rig, function(dt, context)
			local time = context.time + index * 2.3
			local near = (context.player - position).Magnitude < options.notice
			if flight then
				local progress = (context.time - flight.started) / 2.4
				if progress >= 1 then
					perched = not perched
					position, target = flight.to, choose()
					waitUntil = context.time + (if perched then random:NextNumber(options.away[1], options.away[2]) else 1)
					flight = nil
				else
					local share = progress * progress * (3 - 2 * progress)
					position = flight.from:Lerp(flight.to, share) + Vector3.yAxis * math.sin(progress * math.pi) * 4
					heading = (flight.to - flight.from) * Vector3.new(1, 0, 1)
					local flap = math.sin(context.time * 2.5 * math.pi * 2) * 42
					rig.pose(CFrame.lookAlong(position, heading), {
						wingL = turned(0, 0, -95 - flap),
						wingR = turned(0, 0, 95 + flap),
						neck = turned(-50, 0, 0),
						legL = turned(-65, 0, 0),
						legR = turned(-65, 0, 0),
					})
					return
				end
			end
			if (perched and context.time > waitUntil and not near) or (not perched and near) then
				flight = { from = position, to = if perched then choose() else perch, started = context.time }
			end
			local turns: { [string]: CFrame } = {}
			local offset = target - position
			if perched then
				heading = Vector3.xAxis
				turns.neck = turned(math.sin(time) * 5, math.sin(time * 0.7) * 40, 0)
			elseif offset.Magnitude < 0.3 then
				target = choose()
				waitUntil = context.time + 3
			elseif context.time < waitUntil then
				turns.legR = turned(-50, 0, 0) -- descansa numa perna só
			else
				position += offset.Unit * math.min(options.speed * dt, offset.Magnitude)
				heading = heading:Lerp(offset.Unit, math.min(dt * 3, 1))
				local walk = math.sin(time * 5) * 28
				turns.legL, turns.legR = turned(walk, 0, 0), turned(-walk, 0, 0)
			end
			local beat = time % 3.4
			if not perched and beat < 0.9 then -- bica a água
				turns.neck = turned(-95 * math.sin(beat / 0.9 * math.pi), 0, 0)
			end
			rig.pose(CFrame.lookAlong(position, if heading.Magnitude > 0.05 then heading else Vector3.xAxis), turns)
		end)
	end
end

local function camelDesign(colors: any, lying: boolean): Kit.Design
	local fur = Color3.fromRGB(196, 132, 74)
	local dark = fur:Lerp(BLACK, 0.25)
	local pieces = {
		piece(2, 1.9, 4, 0, 3.7, 0, fur),
		piece(1.3, 1.2, 1.1, 0, 5, -1.1, dark),
		piece(1.3, 1.2, 1.1, 0, 5, 1.2, dark),
		piece(2.15, 1.7, 1.3, 0, 4.15, 0.05, colors.lapis),
		piece(2.25, 0.35, 1.35, 0, 3.4, 0.05, colors.gold),
		piece(0.9, 0.9, 1.7, 0, 3.8, -2.5, fur, { joint = "neck", turn = Vector3.new(25, 0, 0) }),
		piece(0.75, 2.3, 0.75, 0, 5, -3.2, fur, { joint = "neck", turn = Vector3.new(-6, 0, 0) }),
		piece(1, 0.95, 1.3, 0, 6.3, -3.6, fur, { joint = "neck" }),
		piece(0.8, 0.55, 0.9, 0, 6.15, -4.5, fur:Lerp(WHITE, 0.25), { joint = "neck" }),
		piece(0.7, 0.25, 0.8, 0, 5.75, -4.4, dark, { joint = "jaw" }),
		piece(1.06, 0.26, 0.26, 0, 6.5, -3.95, Color3.fromRGB(30, 22, 22), { joint = "neck" }),
		piece(1.5, 0.35, 0.3, 0, 6.8, -3.2, dark, { joint = "neck" }),
		piece(0.8, 0.5, 0.8, 0, 4.9, -3.2, colors.brick, { joint = "neck" }),
		piece(0.25, 1.5, 0.25, 0, 3.6, 2.2, dark, { joint = "tail", turn = Vector3.new(-14, 0, 0) }),
	}
	local joints: { [string]: Kit.Joint } = {
		neck = { pivot = Vector3.new(0, 3.8, -1.9) },
		jaw = { pivot = Vector3.new(0, 5.8, -4), parent = "neck" },
		tail = { pivot = Vector3.new(0, 4.3, 2) },
	}
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local name = (if z < 0 then "front" else "back") .. (if x < 0 then "L" else "R")
			joints[name] = { pivot = Vector3.new(x * 0.65, 2.9, z * 1.5) }
			table.insert(pieces, if lying
				then piece(0.65, 0.6, 1.9, x * 0.95, 2.85, z * 1.3 - 0.3, dark, { joint = name })
				else piece(0.55, 3, 0.55, x * 0.65, 1.5, z * 1.5, dark, { joint = name }))
		end
	end
	return { pieces = pieces, joints = joints }
end

local function startCamels(kit: Kit.Kit, config: any)
	local options, colors = config.creatures.camels, config.colors
	local chew = { joint = "jaw", turn = Vector3.new(7, 5, 0), rate = 1, rest = Vector3.new(-7, 0, 0) }
	local tail = { joint = "tail", turn = Vector3.new(0, 0, 22), rate = 0.6 }
	local walk: { Behaviors.Swing } = { chew, tail, { joint = "neck", turn = Vector3.new(4, 0, 0), rate = 0.7 } }
	for index, name in { "frontL", "backR", "frontR", "backL" } do
		table.insert(walk, { joint = name, turn = Vector3.new(20, 0, 0), rate = 0.7, phase = if index > 2 then 0.5 else 0 })
	end
	Behaviors.roam(kit, kit:rig(camelDesign(colors, false)), {
		center = kit:at(options.x, 0, options.z).Position,
		size = Vector2.new(3, 7),
		speed = options.speed,
		pause = { 5, 11 },
		walk = walk,
		idle = { chew, tail, { joint = "neck", turn = Vector3.new(4, 22, 0), rate = 0.12 } },
		turnSpeed = 1.5,
	})
	Behaviors.perch(kit, kit:rig(camelDesign(colors, true)), {
		at = kit:at(options.x + 0.5, -2.5, options.lyingZ, -65),
		head = "neck",
		turn = 50,
		every = { 2, 6 },
		notice = options.notice,
		swings = { chew, tail },
	})
end

local function startFalcons(kit: Kit.Kit, config: any)
	local options, colors = config.creatures.falcons, config.colors
	local brown = Color3.fromRGB(150, 84, 42)
	local design: Kit.Design = {
		pieces = {
			piece(0.9, 0.8, 2.4, 0, 0, 0, brown),
			piece(0.8, 0.4, 1.7, 0, -0.35, -0.2, colors.cream),
			piece(0.75, 0.75, 0.8, 0, 0.15, -1.5, colors.lapis),
			piece(0.3, 0.35, 0.5, 0, 0, -2, colors.gold),
			piece(1.3, 0.16, 1.4, 0, 0, 1.7, colors.gold),
			piece(2, 0.18, 1.4, -1.35, 0.15, -0.1, brown, { joint = "wingL" }),
			piece(2, 0.18, 1.4, 1.35, 0.15, -0.1, brown, { joint = "wingR" }),
			piece(1.9, 0.16, 1, -3.2, 0.15, 0.1, colors.gold, { joint = "tipL", turn = Vector3.new(0, 14, 0) }),
			piece(1.9, 0.16, 1, 3.2, 0.15, 0.1, colors.gold, { joint = "tipR", turn = Vector3.new(0, -14, 0) }),
		},
		joints = {
			wingL = { pivot = Vector3.new(-0.4, 0.15, 0) },
			wingR = { pivot = Vector3.new(0.4, 0.15, 0) },
			tipL = { pivot = Vector3.new(-2.3, 0.15, 0), parent = "wingL" },
			tipR = { pivot = Vector3.new(2.3, 0.15, 0), parent = "wingR" },
		},
	}
	for index, height in options.heights do
		local points = {}
		for step = 1, 8 do
			local angle = step / 8 * math.pi * 2 * (if index % 2 == 0 then 1 else -1)
			table.insert(points, kit:at(math.cos(angle) * options.radius, height, -72 + math.sin(angle) * options.radius).Position)
		end
		Behaviors.circuit(kit, kit:rig(design, options.scale), {
			points = points,
			speed = options.speed,
			glide = 0.7,
			bank = 22,
			bob = 0.8,
			swings = {
				{ joint = "wingL", turn = Vector3.new(0, 0, -30), rate = 1.6, rest = Vector3.new(0, 0, -6) },
				{ joint = "wingR", turn = Vector3.new(0, 0, 30), rate = 1.6, rest = Vector3.new(0, 0, 6) },
				{ joint = "tipL", turn = Vector3.new(0, 0, -24), rate = 1.6, phase = -0.15 },
				{ joint = "tipR", turn = Vector3.new(0, 0, 24), rate = 1.6, phase = -0.15 },
			},
		})
	end
end

local function startJerboas(kit: Kit.Kit, config: any)
	local options = config.creatures.jerboas
	local fur, dark = Color3.fromRGB(206, 128, 72), Color3.fromRGB(34, 24, 26)
	local cream = Color3.fromRGB(255, 240, 214)
	local design: Kit.Design = {
		pieces = {
			piece(0.95, 0.9, 1.2, 0, 0.85, 0, fur),
			piece(0.75, 0.7, 0.7, 0, 1.25, -0.75, fur:Lerp(WHITE, 0.12)),
			piece(0.8, 0.2, 0.2, 0, 1.38, -0.92, dark),
			piece(0.3, 1.1, 0.14, -0.3, 2, -0.6, Color3.fromRGB(255, 170, 150), { turn = Vector3.new(0, 0, 14) }),
			piece(0.3, 1.1, 0.14, 0.3, 2, -0.6, Color3.fromRGB(255, 170, 150), { turn = Vector3.new(0, 0, -14) }),
			piece(1.1, 0.25, 1.2, 0, 0.15, 0.1, cream, { joint = "legs" }),
			piece(0.16, 0.16, 1.7, 0, 0.8, 1.3, fur, { joint = "tail", turn = Vector3.new(-20, 0, 0) }),
			piece(0.4, 0.4, 0.6, 0, 1.2, 2.2, cream, { joint = "tail" }),
		},
		joints = { legs = { pivot = Vector3.new(0, 0.5, 0.4) }, tail = { pivot = Vector3.new(0, 0.6, 0.5) } },
	}
	for _, spot in options.spots do
		Behaviors.roam(kit, kit:rig(design, options.scale * kit:between(0.9, 1.15)), {
			center = kit:at(spot[1], 0.05, spot[2]).Position,
			size = Vector2.new(5, 12),
			speed = options.speed,
			hop = options.hop,
			pause = options.pause,
			flee = options.flee,
			walk = {
				{ joint = "legs", turn = Vector3.new(35, 0, 0), rate = 1.4, rest = Vector3.new(-25, 0, 0) },
				{ joint = "tail", turn = Vector3.new(24, 0, 0), rate = 1.4 },
			},
			idle = { { joint = "tail", turn = Vector3.new(0, 26, 0), rate = 0.7 } },
		})
	end
end

local function startHippo(kit: Kit.Kit, config: any)
	local options, colors = config.creatures.hippo, config.colors
	local blue = Color3.fromRGB(24, 124, 214)
	local rig = kit:rig({
		pieces = {
			piece(3.2, 2.6, 4.4, 0, 1.2, 0.8, blue),
			piece(3.26, 1.2, 1.2, 0, 1.6, 0.7, colors.lapis:Lerp(BLACK, 0.2), { turn = Vector3.new(45, 0, 0) }),
			piece(1.2, 2.66, 1.2, 0, 1.2, 1, colors.pink, { turn = Vector3.new(0, 45, 0) }),
			piece(2.2, 1.5, 1.7, 0, 2.2, -1.9, blue, { joint = "head" }),
			piece(2.4, 1, 1.5, 0, 2, -3.2, blue:Lerp(WHITE, 0.15), { joint = "head" }),
			piece(1.4, 0.2, 0.4, 0, 2.52, -3.6, colors.lapis, { joint = "head" }),
			piece(2.2, 0.5, 2, 0, 1.2, -3, blue, { joint = "jaw" }),
			piece(1.8, 0.15, 1.7, 0, 1.5, -3, colors.pink, { joint = "jaw" }),
			piece(1.6, 0.6, 0.3, 0, 1.7, -3.75, WHITE, { joint = "jaw" }),
			piece(0.5, 0.5, 0.5, -0.75, 3, -2.1, WHITE, { joint = "head" }),
			piece(0.5, 0.5, 0.5, 0.75, 3, -2.1, WHITE, { joint = "head" }),
			piece(1.8, 0.28, 0.2, 0, 3.05, -2.36, BLACK, { joint = "head" }),
			piece(2.5, 0.5, 0.3, 0, 3, -1.2, blue:Lerp(BLACK, 0.12), { joint = "head" }),
		},
		joints = { head = { pivot = Vector3.new(0, 2, -1.2) }, jaw = { pivot = Vector3.new(0, 1.4, -2), parent = "head" } },
	})
	local at = kit:at(config.oasis.x - 2.6, 0, config.oasis.z + 0.5, -80)
	local splash = kit:emitter(at * CFrame.new(0, 0.5, -1.5), Vector3.new(4, 0.3, 4), {
		Texture = CIRCLE,
		Color = ColorSequence.new(colors.waterLight),
		Size = NumberSequence.new(0.45, 0.1),
		Lifetime = NumberRange.new(0.5, 0.8),
		Speed = NumberRange.new(8, 13),
		SpreadAngle = Vector2.new(40, 40),
		Acceleration = Vector3.new(0, -34, 0),
	})
	local depth, wasUp = -1.9, false
	kit:move(rig, function(dt, context)
		local beat = context.time % options.period
		local up = beat > 5 and (context.player - at.Position).Magnitude > options.notice
		if up ~= wasUp then
			wasUp = up
			splash:Emit(18)
		end
		depth += ((if up then -0.3 else -1.9) - depth) * math.min(dt * 3, 1)
		local yawn = if up and beat > 7 and beat < 10 then math.sin((beat - 7) / 3 * math.pi) else 0
		rig.pose(at * CFrame.new(0, depth + math.sin(context.time * 1.4) * 0.08, 0), {
			head = turned(yawn * 24, math.sin(context.time * 0.5) * 14, 0),
			jaw = turned(-yawn * 46, 0, 0),
		})
	end)
end

local function startMeerkats(kit: Kit.Kit, config: any)
	local options = config.creatures.meerkats
	local fur, dark = Color3.fromRGB(176, 112, 66), Color3.fromRGB(58, 36, 34)
	local cream = Color3.fromRGB(255, 232, 196)
	local design: Kit.Design = {
		pieces = {
			piece(0.9, 1.9, 0.8, 0, 1, 0, fur),
			piece(0.6, 1.4, 0.2, 0, 1.05, -0.36, cream),
			piece(1.1, 0.25, 0.7, 0, 0.12, -0.15, dark),
			piece(1.1, 0.25, 0.3, 0, 1.35, -0.45, fur:Lerp(BLACK, 0.15)),
			piece(0.8, 0.7, 0.8, 0, 2.25, -0.05, fur, { joint = "head" }),
			piece(0.84, 0.25, 0.4, 0, 2.35, -0.3, dark, { joint = "head" }),
			piece(0.4, 0.3, 0.4, 0, 2.1, -0.6, cream, { joint = "head" }),
			piece(0.2, 0.2, 1.4, 0, 0.3, 0.9, dark, { joint = "tail" }),
		},
		joints = { head = { pivot = Vector3.new(0, 1.9, 0) }, tail = { pivot = Vector3.new(0, 0.3, 0.3) } },
	}
	-- Todos viram a cabeça juntos, como quem assiste a uma partida de tênis; perto do jogador, olham para ele.
	for index, spot in options.spots do
		local rig = kit:rig(design, options.scale * kit:between(0.88, 1.12))
		local at = kit:ledge(spot.side, 1, spot.z, 1.3)
		local yaw = 0
		kit:move(rig, function(dt, context)
			local goal = if math.floor(context.time / options.lookSeconds) % 2 == 0 then 55 else -55
			if (context.player - at.Position).Magnitude < options.notice then
				local offset = at:PointToObjectSpace(context.player)
				goal = math.clamp(math.deg(math.atan2(-offset.X, -offset.Z)), -80, 80)
			end
			yaw += (goal - yaw) * math.min(dt * 8, 1)
			rig.pose(at * CFrame.new(0, math.abs(math.sin(context.time * 2 + index)) * 0.08, 0), {
				head = turned(0, yaw, 0),
				tail = turned(0, math.sin(context.time * 3 + index) * 25, 0),
			})
		end)
	end
end

local function startInsects(kit: Kit.Kit, config: any)
	local colors, locusts, beetles = config.colors, config.creatures.locusts, config.creatures.beetles
	local green = Color3.fromRGB(120, 200, 40)
	for _, spot in locusts.spots do
		local rig = kit:rig({
			pieces = {
				piece(0.35, 0.4, 1.3, 0, 0.45, 0, green),
				piece(0.42, 0.42, 0.35, 0, 0.6, -0.7, colors.gold),
				piece(0.8, 0.8, 0.2, 0, 0.5, 0.4, green:Lerp(BLACK, 0.2), { turn = Vector3.new(35, 0, 0) }),
			},
		}, 1.2)
		Behaviors.roam(kit, rig, {
			center = kit:at(spot[1], 0.05, spot[2]).Position,
			size = Vector2.new(4, 7),
			speed = locusts.speed,
			hop = { height = 1.8, length = 3 },
			pause = { 1.5, 5 },
			flee = locusts.flee,
		})
	end
	for _, spot in beetles.spots do
		local rig = kit:rig({
			pieces = {
				piece(0.9, 0.55, 1.2, 0, 0, 0, colors.lapis),
				piece(0.6, 0.4, 0.4, 0, 0, -0.75, colors.gold),
				piece(1.3, 0.1, 0.7, -0.95, 0.25, 0.1, Color3.fromRGB(0, 160, 150), { joint = "wingL", neon = true }),
				piece(1.3, 0.1, 0.7, 0.95, 0.25, 0.1, Color3.fromRGB(0, 160, 150), { joint = "wingR", neon = true }),
			},
			joints = { wingL = { pivot = Vector3.new(-0.3, 0.25, 0) }, wingR = { pivot = Vector3.new(0.3, 0.25, 0) } },
		}, 1.1)
		Behaviors.flutter(kit, rig, {
			center = kit:at(spot[1], 5.5, spot[2]).Position,
			size = Vector3.new(9, 6, 13),
			speed = beetles.speed,
			flee = 8,
			swings = {
				{ joint = "wingL", turn = Vector3.new(0, 0, 48), rate = 7 },
				{ joint = "wingR", turn = Vector3.new(0, 0, -48), rate = 7 },
			},
		})
	end
end

-- Momento uau: a barca solar de Rá desce por cima do corredor; à noite, o disco vira lua.
local function startBarge(kit: Kit.Kit, config: any)
	local options, colors = config.creatures.barge, config.colors
	local pieces = {
		piece(5, 1.8, 8.4, 0, 0, 0, colors.gold),
		piece(5.2, 0.6, 8.5, 0, 0.3, 0, colors.lapis),
		piece(1.2, 3, 1.2, 0, 2.2, 0, colors.gold),
		piece(0.8, 8.6, 8.6, 0, 7.4, 0, colors.gold, { shape = "Cylinder" }),
		piece(1.3, 7, 7, 0, 7.4, 0, options.sun, { shape = "Cylinder", neon = true }),
		piece(3.6, 3, 4, 0, 2.6, 6.4, colors.cream),
		piece(4.4, 0.7, 5, 0, 4.4, 6.4, colors.brick),
		piece(1.3, 2.6, 1, 0, 2.4, -7, colors.brick), -- Rá, na proa
		piece(1.1, 1, 1.2, 0, 4.2, -7.1, colors.turquoise),
		piece(0.35, 0.4, 0.5, 0, 4.1, -7.9, colors.gold),
	}
	for _, z in { -1, 1 } do
		table.insert(pieces, piece(4.6, 1.7, 5, 0, 0.6, z * 6.2, colors.gold, { turn = Vector3.new(z * -14, 0, 0) }))
		table.insert(pieces, piece(4.8, 0.6, 5, 0, 0.9, z * 6.2, colors.lapis, { turn = Vector3.new(z * -14, 0, 0) }))
		table.insert(pieces, piece(3.6, 1.5, 4.6, 0, 2.3, z * 10.2, colors.gold, { turn = Vector3.new(z * -34, 0, 0) }))
		table.insert(pieces, piece(2.2, 1.2, 4.2, 0, 5.2, z * 12.7, colors.gold, { turn = Vector3.new(z * -64, 0, 0) }))
		table.insert(pieces, piece(2.6, 1.2, 2.6, 0, 7.4, z * 13.4, colors.turquoise, { turn = Vector3.new(0, 45, 0) }))
		table.insert(pieces, piece(1.6, 1.4, 1.6, 0, 8.4, z * 13.4, colors.brick, { turn = Vector3.new(0, 45, 0) }))
	end
	local joints: { [string]: Kit.Joint } = {}
	for _, x in { -1, 1 } do
		local wing, tip, oars = `wing{x}`, `tip{x}`, `oars{x}`
		joints[wing] = { pivot = Vector3.new(x * 2.4, 2, 0) }
		joints[tip] = { pivot = Vector3.new(x * 8.2, 2, 0), parent = wing }
		joints[oars] = { pivot = Vector3.new(x * 2.2, 0.8, 5) }
		table.insert(pieces, piece(3, 0.4, 4.4, x * 3.9, 2, 0, colors.gold, { joint = wing }))
		table.insert(pieces, piece(3, 0.36, 4, x * 6.8, 2, 0.2, colors.turquoise, { joint = wing }))
		table.insert(pieces, piece(3.2, 0.34, 3.4, x * 9.7, 2, 0.5, colors.lapis, { joint = tip }))
		table.insert(pieces, piece(2.4, 0.3, 2.4, x * 12.3, 2, 0.9, colors.brick, { joint = tip }))
		for _, z in { 4, 7 } do
			table.insert(pieces, piece(4.4, 0.25, 0.4, x * 4, -0.2, z, colors.wood, { joint = oars, turn = Vector3.new(0, 0, x * -28) }))
		end
	end
	local rig = kit:rig({ pieces = pieces, joints = joints })
	local disk = rig.parts[5]

	-- O rastro de brilho acompanha o casco; sem barca, não solta nada.
	local trail = kit:emitter(kit:at(0, 0, 0), Vector3.one, {
		Texture = SPARKLES,
		Color = ColorSequence.new(Color3.fromRGB(255, 200, 80)),
		LightEmission = 1,
		Size = NumberSequence.new(1.3, 0.3),
		Transparency = fading(0.05),
		Lifetime = NumberRange.new(1.6, 2.6),
		Speed = NumberRange.new(0.5, 2),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0, -3, 0),
	})
	local holder = trail.Parent :: BasePart
	trail.Parent = rig.parts[1]
	holder:Destroy()

	local random = Random.new()
	local startsAt: number? = nil
	local direction, alpha = 1, 0
	local function fade(value: number)
		if math.abs(value - alpha) > 0.01 then
			alpha = value
			for _, part in rig.parts do
				part.Transparency = value
			end
		end
	end
	local function stop()
		rig.hide()
		trail.Rate = 0
		startsAt = nil
	end
	kit:onSleep(stop)
	local function spot(progress: number): Vector3
		local share = (progress * 2 - 1) * direction
		return kit:at(share * options.reach, options.low + options.climb * share * share, options.z).Position
	end
	kit:move(nil, function(_, context)
		if not startsAt then
			startsAt = context.time + options.delay
		end
		local elapsed = context.time - startsAt :: number
		if elapsed < 0 then
			return
		elseif elapsed > options.seconds then
			stop()
			startsAt = context.time + random:NextNumber(options.every[1], options.every[2])
			direction = -direction
			return
		end
		trail.Rate = 26
		fade(1 - math.clamp(math.min(elapsed, options.seconds - elapsed), 0, 1))
		disk.Color = options.sun:Lerp(options.moon, context.night)
		local progress = elapsed / options.seconds
		local here = spot(progress)
		local along = (spot(progress + 0.01) - here) * Vector3.new(1, 0.5, 1)
		local flap = math.sin(context.time * 0.55 * math.pi * 2)
		local row = math.sin(context.time * 0.6 * math.pi * 2)
		local turns: { [string]: CFrame } = {}
		for _, x in { -1, 1 } do
			turns[`wing{x}`] = turned(0, 0, x * (14 + flap * 22))
			turns[`tip{x}`] = turned(0, 0, x * (6 + math.sin(context.time * 0.55 * math.pi * 2 - 0.8) * 26))
			turns[`oars{x}`] = turned(0, x * row * 24, 0)
		end
		rig.pose(CFrame.lookAlong(here, along) * turned(0, 0, math.sin(context.time * 1.1) * 4), turns)
	end)
end

function Egypt.build(kit: Kit.Kit, config: any)
	buildFloor(kit, config)
	buildPortal(kit, config)
	Arches.egypt(kit, config.colors, config.portalZ)
	kit:stretches(config, function(part, spots)
		buildRipples(part, spots)
		buildLedges(part, spots)
		buildBraziers(part, spots)
		buildDoors(part, spots)
		buildObelisks(part, spots)
		buildCats(part, spots)
		buildStalls(part, spots)
		buildTreasures(part, spots)
		buildVases(part, spots)
		buildPlants(part, spots)

		if spots.oasis then
			buildOasis(part, spots)
			part:animals(startIbises, spots)
			part:animals(startHippo, spots)
		end
		if spots.creatures.camels then
			part:animals(startCamels, spots)
		end
		part:animals(startMeerkats, spots)
		part:animals(startJerboas, spots)
		part:animals(startInsects, spots)
	end)
	kit:animals(startFalcons, config)
	kit:animals(startBarge, config)

	kit:emitter(kit:at(0, 1, -Kit.length / 2), Vector3.new(162, 1, 140), {
		Texture = SPARKLES,
		Color = ColorSequence.new(Color3.fromRGB(255, 210, 80)),
		LightEmission = 1,
		Size = NumberSequence.new(0.35),
		Transparency = fading(0.1),
		Lifetime = NumberRange.new(2, 3),
		Rate = 36,
		Speed = NumberRange.new(0.4, 0.9),
	})
end

return Egypt
