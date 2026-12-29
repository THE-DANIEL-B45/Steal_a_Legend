--!strict
-- Floresta Encantada. As quantidades, cores e velocidades ficam em Config/Places/Forest.
local Arches = require(script.Parent.Parent:WaitForChild("Arches"))
local Behaviors = require(script.Parent.Parent:WaitForChild("Behaviors"))
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Props = require(script.Parent.Parent:WaitForChild("Props"))

type Piece = Kit.Piece
type KitType = Kit.Kit

local piece = Kit.piece
local vec = Vector3.new
local rgb = Color3.fromRGB
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local INK = rgb(24, 22, 34)
local UPRIGHT = vec(0, 0, 90) -- cilindro em pé
local GUARDIAN = vec(-42, 0, -90)
local GLOW_DOT = "rbxasset://textures/whiteCircle.png"
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

local Forest = {}

local function lighter(color: Color3, amount: number): Color3
	return color:Lerp(WHITE, amount)
end

local function darker(color: Color3, amount: number): Color3
	return color:Lerp(BLACK, amount)
end

local function sideOf(x: number): number
	return if x < 0 then -1 else 1
end

-- Some aos poucos no começo e no fim da vida.
local function fading(middle: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, middle),
		NumberSequenceKeypoint.new(0.8, middle),
		NumberSequenceKeypoint.new(1, 1),
	})
end

---------------------------------------------------------------- Chão

local function buildFloor(kit: KitType, config: any)
	local colors = config.colors
	local columns, rows = math.round(Kit.half * 2 / config.tiles), math.round(Kit.length / config.tiles)
	local width, length = Kit.half * 2 / columns, Kit.length / rows
	for column = 0, columns - 1 do
		for row = 0, rows - 1 do
			if (column + row) % 2 == 0 then
				local tint = colors.tile:Lerp(colors.leaves[1], kit:between(0, 0.35))
				-- A imagem da grama cobre o que fica rente demais ao chão.
				kit:build({ piece(width - 0.3, 0.2, length - 0.3, 0, 0, 0, tint) }, kit:at(-Kit.half + (column + 0.5) * width, 0, -(row + 0.5) * length))
			end
		end
	end
	local groups = config.path.groups
	for index = 1, groups do
		local z = -4 - (index - 0.5) * (Kit.length - 6) / groups
		local x = config.path.sway * math.sin(z / 14)
		local big = kit:between(3, 4.2)
		local color = kit:pick(colors.path)
		kit:build({
			piece(0.3, big, big, -0.9, 0.03, 0, color, { shape = "Cylinder", turn = UPRIGHT }),
			piece(0.3, big * 0.55, big * 0.55, big * 0.62, 0.02, kit:between(-1.4, 1.4), lighter(color, 0.12), { shape = "Cylinder", turn = UPRIGHT }),
		}, kit:at(x, 0, z), 1, true)
	end
end

local function buildTufts(kit: KitType, config: any)
	local placed = 0
	while placed < config.tufts do
		local x, z = kit:between(16, 74) * kit:pick({ -1, 1 }), kit:between(-141, -3)
		if (vec(x, 0, z) - GUARDIAN).Magnitude < 22 or (x > 66 and z < -14 and z > -32) then
			continue
		end
		placed += 1
		local pieces = Props.tuft(kit:pick(config.colors.leaves), 0.55)
		local flower = kit:pick(config.colors.flowers)
		table.insert(pieces, piece(0.5, 0.18, 0.5, 0.3, 0.5, -0.3, flower, { turn = vec(12, 30, 0) }))
		kit:build(pieces, kit:at(x, 0, z, kit:between(0, 360)), kit:between(1, 1.15), true)
	end
end

---------------------------------------------------------------- Plantas

-- Copa de blocos tortos, clara em cima e escura embaixo, com uns 10 studs de altura.
local function tree(kit: KitType, leaf: Color3, trunk: Color3, apples: Color3?): { Piece }
	local pieces = {
		piece(1.3, 5.4, 1.3, 0, 2.2, 0, trunk, { turn = vec(0, 20, 0) }),
		piece(2.6, 1, 0.9, 0, 0.3, 0, darker(trunk, 0.12), { turn = vec(0, 35, 0) }),
		piece(0.7, 2.8, 0.7, 1.1, 4.4, 0, trunk, { turn = vec(0, 0, -38) }),
		piece(5.2, 2.2, 5, 0, 6.2, 0, leaf, { turn = vec(0, kit:between(-12, 12), 0) }),
		piece(3.6, 1.8, 3.8, 0.2, 7.9, -0.1, lighter(leaf, 0.12), { turn = vec(3, kit:between(10, 40), 0) }),
		piece(2, 1.1, 2, -0.1, 9.2, 0, lighter(leaf, 0.26), { turn = vec(0, kit:between(0, 60), 4) }),
	}
	local first = kit:between(0, 360)
	for index = 0, 3 do
		local angle = math.rad(first + index * 90 + kit:between(-20, 20))
		local size = kit:between(2, 2.9)
		local shade = if index % 2 == 0 then darker(leaf, 0.13) else lighter(leaf, 0.07)
		table.insert(pieces, piece(size, size * 0.72, size, math.cos(angle) * 2.7, kit:between(5.2, 7.2), math.sin(angle) * 2.7, shade, {
			turn = vec(kit:between(-8, 8), kit:between(0, 90), kit:between(-8, 8)),
		}))
	end
	if apples then
		for index = -1, 1 do
			table.insert(pieces, piece(0.75, 0.75, 0.75, index * 1.7, 5.1 + index * 0.5, -2.75, apples, { shape = "Ball" }))
		end
	end
	return pieces
end

local function pine(color: Color3, trunk: Color3): { Piece }
	local pieces = { piece(1, 2, 1, 0, 0.8, 0, trunk) }
	for layer = 0, 4 do
		local width = 4.6 - layer * 0.9
		table.insert(pieces, piece(width, 1.55, width, 0, 2.3 + layer * 1.4, 0, lighter(color, layer * 0.05), { turn = vec(0, layer * 18, 0) }))
	end
	return pieces
end

-- Chapéu chato em camadas, com pintas na frente.
local function mushroom(cap: Color3, cream: Color3, height: number, x: number, z: number): { Piece }
	local width = height * 1.15
	return {
		piece(height * 0.32, height * 0.75, height * 0.32, x, height * 0.36, z, cream),
		piece(width, height * 0.26, width, x, height * 0.76, z, cap),
		piece(width * 0.68, height * 0.2, width * 0.68, x, height * 0.96, z, lighter(cap, 0.08)),
		piece(width * 0.24, height * 0.1, width * 0.24, x + width * 0.1, height * 1.07, z - width * 0.08, WHITE),
		piece(width * 0.22, height * 0.14, 0.12, x - width * 0.2, height * 0.77, z - width / 2, WHITE),
	}
end

local function join(list: { Piece }, more: { Piece }): { Piece }
	return table.move(more, 1, #more, #list + 1, list)
end

local function buildPlants(kit: KitType, config: any)
	local colors = config.colors
	for _, spot in config.appleTrees do
		kit:build({ piece(6.4, 0.28, 5, 0, 0, 0, colors.dirt, { turn = vec(0, 15, 0) }) }, kit:at(spot.x, 0, spot.z))
		kit:build(tree(kit, kit:pick(colors.leaves), kit:pick({ colors.wood, colors.birch }), colors.red), kit:at(spot.x, 0, spot.z, sideOf(spot.x) * 90), kit:between(0.88, 1.05))
	end
	for index, spot in config.ledgeTrees do
		local at = kit:ledge(spot.side, spot.tier, spot.z, 3.4) * CFrame.new(0, -0.4, 0)
		kit:build(tree(kit, colors.leaves[index % #colors.leaves + 1], if index % 2 == 0 then colors.birch else colors.wood), at, kit:between(1, 1.25))
	end
	for _, spot in config.pines do
		kit:build(pine(if spot.blue then colors.bluePine else colors.greenPine, colors.woodDark), kit:at(spot.x, 0, spot.z, 20), kit:between(0.95, 1.15))
	end
	for index, spot in config.mushrooms do
		local cap = if index % 2 == 0 then colors.magenta else colors.red
		local pieces = mushroom(cap, colors.cream, if math.abs(spot.x) < 77 then 1.3 else 2.6, 0, 0)
		if math.abs(spot.x) >= 77 then
			pieces = join(pieces, mushroom(cap, colors.cream, 1.4, 2, -1.2))
		end
		kit:build(pieces, kit:at(spot.x, 0, spot.z, sideOf(spot.x) * 90 + kit:between(-25, 25)), 1, true)
	end
	local glowing: { BasePart } = {}
	for _, spot in config.fairyMushrooms do
		local pieces = {}
		for index, height in { 2.2, 1.4, 0.9 } do
			local x, z = (index - 2) * 1.3, (index % 2) * 0.8 - 0.8
			table.insert(pieces, piece(0.3, height, 0.3, x, height / 2, z, colors.cream))
			table.insert(pieces, piece(height * 0.75, height * 0.3, height * 0.75, x, height, z, colors.fairy, { neon = true }))
		end
		local parts = kit:build(pieces, kit:at(spot.x, 0, spot.z, sideOf(spot.x) * 90), 1, true)
		for index = 2, #parts, 2 do
			table.insert(glowing, parts[index])
		end
	end
	kit:nightGlow(glowing, colors.fairy, colors.fairyNight)
	for _, spot in config.vines do
		local edge = kit:ledge(spot.side, 1, spot.z, 0)
		kit:build(Props.hanging(kit:pick(colors.leaves), kit:between(5, 8)), edge * CFrame.new(0, 0.3, -1.4))
	end
end

---------------------------------------------------------------- Madeira, pedra e casas

local function buildWood(kit: KitType, config: any)
	local colors = config.colors
	for _, spot in config.stumps do
		kit:build({
			piece(5, 0.28, 4.4, 0, 0, 0, colors.dirt, { turn = vec(0, 20, 0) }),
			piece(1.3, 2.6, 2.6, 0, 0.65, 0, colors.wood, { shape = "Cylinder", turn = UPRIGHT }),
			piece(0.16, 2.2, 2.2, 0, 1.36, 0, colors.cut, { shape = "Cylinder", turn = UPRIGHT }),
			piece(3.8, 0.6, 0.8, 0, 0.3, 0, colors.woodDark, { turn = vec(0, 25, 0) }),
			piece(0.8, 0.6, 3.6, 0, 0.3, 0, colors.woodDark, { turn = vec(0, 25, 0) }),
			piece(0.9, 0.3, 0.8, -1, 0.95, -0.9, colors.magenta, { turn = vec(0, 40, 0) }),
		}, kit:at(spot.x, 0, spot.z, kit:between(0, 360)))
	end
	for _, spot in config.logs do
		kit:build({
			piece(5.4, 0.36, 8.6, 0, 0, 0, colors.dirt, { turn = vec(0, 8, 0) }),
			piece(7.4, 2.1, 2.1, 0, 1.05, 0, colors.wood, { shape = "Cylinder", turn = vec(0, 90, 0) }),
			piece(7.6, 1.6, 1.6, 0, 1.05, 0, colors.cut, { shape = "Cylinder", turn = vec(0, 90, 0) }),
			piece(1.7, 0.35, 3.4, 0.1, 2.05, 0.8, colors.leaves[2], { turn = vec(0, 6, 0) }),
			piece(0.6, 1.4, 0.6, -0.8, 2.2, -1.9, colors.woodDark, { turn = vec(0, 0, 28) }),
			piece(1.1, 0.3, 1, -1.1 * sideOf(spot.x), 1.4, 1.9, colors.red),
		}, kit:at(spot.x, 0, spot.z, spot.turn))
	end
	for _, spot in config.boulders do
		kit:build({
			piece(3.4, 2.4, 3, 0, 0.9, 0, colors.boulder, { turn = vec(8, 20, 5) }),
			piece(2.2, 1.6, 2, 1.9, 0.5, -0.9, lighter(colors.boulder, 0.14), { turn = vec(-6, 50, 8) }),
			piece(1.8, 0.4, 1.8, -0.1, 2.1, 0, colors.leaves[2], { turn = vec(8, 20, 5) }),
		}, kit:at(spot.x, 0, spot.z, sideOf(spot.x) * 90))
	end
	local glasses: { BasePart } = {}
	for index, spot in config.lamps do
		local at = kit:at(spot.side * 81, 0, spot.z, spot.side * 90)
		local parts = kit:build(Props.lamp(colors.wood, colors.woodDark, colors.lamp), at)
		table.insert(glasses, parts[#parts])
		if index <= config.lampLights then
			kit:light(at * CFrame.new(0, 6, -3.4), rgb(255, 195, 110), 18, 1.5, true)
		end
	end
	kit:nightGlow(glasses, colors.lamp, colors.lampNight)
	for _, spot in config.doors do
		local at = kit:at(spot.side * 83.2, 0, spot.z, spot.side * 90)
		kit:build(Props.door(colors.stone, colors.lamp, true), at)
		kit:build({ piece(1.7, 1.7, 0.2, 0, 4.4, 0.02, colors.lampNight, { neon = true }) }, at, 1, true) -- janelinha
	end
end

-- As duas árvores antigas que abrem a floresta.
local function buildPortal(kit: KitType, config: any)
	local colors = config.colors
	local glowing: { BasePart } = {}
	for _, side in { -1, 1 } do
		local leaf = colors.leaves[1]
		local bark = colors.wood
		local parts = kit:build({
			piece(4.6, 12, 4.6, 0, 6, 0, bark, { turn = vec(0, 8, 0) }),
			piece(4, 12, 4, 0.2, 17, 0.3, lighter(bark, 0.05), { turn = vec(0, 22, 2) }),
			piece(3.4, 11, 3.4, 0, 27, 0.4, bark, { turn = vec(0, 5, -2) }),
			piece(1.4, 3.4, 7.4, 0, 0.9, 0, darker(bark, 0.15), { turn = vec(0, 30, 0) }),
			piece(7, 2.6, 1.4, 0, 0.7, 0, darker(bark, 0.15), { turn = vec(0, 18, 0) }),
			piece(9.5, 4, 8.6, 0, 33.5, 1, leaf, { turn = vec(0, 10, 0) }),
			piece(6.6, 3, 6.4, 0, 36.6, 1, lighter(leaf, 0.14), { turn = vec(0, 32, 0) }),
			piece(4.6, 3.4, 4.8, -4, 32.4, 0, darker(leaf, 0.14), { turn = vec(0, 24, 6) }),
			piece(4.6, 3.2, 4.4, 4, 34.4, -0.4, lighter(leaf, 0.06), { turn = vec(0, -14, -6) }),
			piece(3, 0.7, 2.6, -1.4, 7.4, -2.8, colors.magenta), -- cogumelos-prateleira
			piece(2.4, 0.6, 2.2, 1.2, 9.6, -2.8, lighter(colors.magenta, 0.15)),
			piece(2, 0.5, 1.8, -0.4, 13.2, -2.6, colors.magenta),
			piece(1.8, 0.5, 5.2, -0.6, 19.6, -3.4, bark), -- galho da lanterna
			piece(0.2, 1.8, 0.2, -0.6, 18.6, -5.4, colors.woodDark),
			piece(1.9, 0.4, 1.9, -0.6, 17.7, -5.4, colors.woodDark),
			piece(1.3, 1.8, 1.3, -0.6, 16.6, -5.4, colors.fairy, { neon = true }),
		}, kit:at(side * 80, 0, config.portalZ, side * 90))
		table.insert(glowing, parts[#parts])
	end
	kit:nightGlow(glowing, colors.fairy, colors.fairyNight)
end

local function buildMills(kit: KitType, config: any)
	local colors = config.colors
	for _, spot in config.mills do
		local at = kit:ledge(spot.side, 1, spot.z, 4.6, 7)
		kit:build({
			piece(7.4, 4, 6.6, 0, -1.5, 0.3, colors.stone),
			piece(6.8, 4.4, 6.4, 0, 2.6, 0, colors.cream),
			piece(5.8, 4, 5.6, 0, 6.6, 0, lighter(colors.cream, 0.3)),
			piece(4.8, 3.4, 4.8, 0, 10, 0, colors.cream),
			piece(6.4, 1.3, 6.4, 0, 12.2, 0, colors.red),
			piece(4.4, 1.3, 4.4, 0, 13.5, 0, lighter(colors.red, 0.08)),
			piece(2.2, 1.3, 2.2, 0, 14.8, 0, colors.red),
			piece(2.2, 3.4, 0.4, 0, 2.2, -3.2, colors.wood),
			piece(1.3, 1.3, 0.3, 1.5, 6.8, -2.8, colors.lamp, { neon = true }),
			piece(1.3, 1.3, 0.3, -1.5, 6.8, -2.8, colors.lamp, { neon = true }),
			piece(1.1, 1.1, 2.6, 0, 10.4, -3, colors.woodDark),
		}, at)
		local blades = { piece(1.7, 1.7, 0.8, 0, 0, 0, colors.lampNight) }
		for blade = 0, 3 do
			local turn = CFrame.Angles(0, 0, blade * math.pi / 2)
			local spar = piece(0.45, 6.6, 0.4, 0, 3.6, 0, colors.woodDark)
			local sail = piece(1.9, 4.9, 0.2, 0.95, 4.2, -0.1, if blade % 2 == 0 then WHITE else lighter(colors.red, 0.1))
			spar.at, sail.at = turn * spar.at, turn * sail.at
			table.insert(blades, spar)
			table.insert(blades, sail)
		end
		local rig = kit:rig({ pieces = blades })
		local hub = at * CFrame.new(0, 10.4, -4.6)
		local start = kit:between(0, math.pi)
		kit:move(rig, function(_, context)
			rig.pose(hub * CFrame.Angles(0, 0, start + context.time * spot.turns * math.pi * 2))
		end)
	end
end

-- Cogumelo gigante com saia de luz.
local function buildGiants(kit: KitType, config: any)
	local colors = config.colors
	local cap = colors.magenta
	for _, spot in config.giants do
		local at = kit:ledge(spot.side, 2, spot.z, 3.4, 6) * CFrame.new(0, -0.5, 0)
		local pieces = {
			piece(4, 13, 4, 0, 4.5, 0, colors.cream, { turn = vec(0, 12, 0) }),
			piece(5.2, 0.8, 5.2, 0, 7.6, 0, darker(colors.cream, 0.1), { turn = vec(0, 30, 0) }),
			piece(8.6, 0.7, 8.6, 0, 10.6, 0, colors.fairy, { neon = true }),
			piece(13.4, 2.4, 13.4, 0, 12.1, 0, cap),
			piece(11, 2, 11, 0, 14.2, 0, lighter(cap, 0.05), { turn = vec(0, 8, 0) }),
			piece(7.6, 1.7, 7.6, 0, 16, 0, lighter(cap, 0.12), { turn = vec(0, 20, 0) }),
			piece(4, 1.1, 4, 0, 17.3, 0, lighter(cap, 0.2), { turn = vec(0, 35, 0) }),
		}
		for _, dot in { vec(-4, 12.2, -6.8), vec(0.6, 12, -6.8), vec(4.6, 12.4, -6.8), vec(-2, 14.3, -5.7), vec(3, 14.4, -5.7), vec(0.2, 16.1, -4.2) } do
			local size = kit:between(1.2, 2)
			table.insert(pieces, piece(size, size * 0.8, 0.3, dot.X, dot.Y, dot.Z, WHITE))
		end
		pieces = join(pieces, mushroom(cap, colors.cream, 3.6, 4.6, -0.6))
		local parts = kit:build(pieces, at, spot.scale)
		kit:nightGlow({ parts[3] }, colors.fairy, colors.fairyNight)
		kit:light(at * CFrame.new(0, 8, -5), colors.fairyNight, 26, 1.8, true)
		kit:emitter(at * CFrame.new(0, 10 * spot.scale, -1), vec(11, 0.5, 11), {
			Texture = GLOW_DOT,
			Color = ColorSequence.new(rgb(60, 220, 240)),
			LightEmission = 1,
			Rate = 9,
			Lifetime = NumberRange.new(4, 6),
			Speed = NumberRange.new(1.5, 2.5),
			EmissionDirection = Enum.NormalId.Bottom,
			SpreadAngle = Vector2.new(35, 35),
			Size = NumberSequence.new(0.45, 0.15),
			Transparency = fading(0.15),
		})
	end
end

local function buildHouses(kit: KitType, config: any)
	local colors = config.colors
	for index, spot in config.houses do
		local cap = if index % 2 == 0 then rgb(255, 150, 40) else colors.red
		kit:build({
			piece(4.6, 6, 4.4, 0, 1.4, 0, colors.cream),
			piece(7.4, 1.8, 6.8, 0, 5.1, 0, cap),
			piece(5, 1.5, 4.8, 0, 6.6, 0, lighter(cap, 0.1)),
			piece(1.6, 2.8, 0.3, 0, 1.4, -2.3, colors.wood),
			piece(0.9, 0.9, 0.3, 1.55, 2.9, -2.2, colors.lampNight, { neon = true }),
			piece(0.9, 0.9, 0.3, -1.55, 2.9, -2.2, colors.lampNight, { neon = true }),
			piece(1, 2.6, 1, 1.4, 7.6, 1, colors.stone),
			piece(1.5, 1, 0.3, -2, 5.2, -3.4, WHITE),
			piece(1.2, 0.9, 0.3, 1.6, 5, -3.4, WHITE),
		}, kit:ledge(spot.side, spot.tier, spot.z, 3.6, 4), kit:between(1.05, 1.2))
	end
end

---------------------------------------------------------------- Água

local function buildWater(kit: KitType, config: any)
	local colors, fall, pond = config.colors, config.waterfall, config.pond
	local low = kit:ledge(1, 1, fall.z, 3, fall.width).Position.Y + 0.6
	local high = kit:ledge(1, 2, fall.z, 3, fall.width).Position.Y + 0.6
	local origin = kit:at(0, 0, fall.z)
	local width = fall.width
	kit:build({
		piece(9, low, width, 87.4, low / 2, 0, colors.water),
		piece(8, high - low + 1, width * 0.8, 93.2, (high + low) / 2 - 0.5, 0, colors.water),
		piece(2.4, 1.2, width + 1.6, 83, 0.3, 0, colors.waterLight, { turn = vec(0, 0, 8) }),
		piece(2, 1.1, width + 0.6, 89, low + 0.1, 0, colors.waterLight, { turn = vec(0, 0, 8) }),
		piece(2.4, 2.6, 2.4, 84, low - 0.8, width / 2 + 1, colors.boulder, { turn = vec(10, 25, 0) }),
		piece(2.6, 2.4, 2.4, 84, low - 0.8, -width / 2 - 1, colors.boulder, { turn = vec(-8, 50, 0) }),
	}, origin)
	local water = {
		piece(0.3, pond.radius * 2, pond.radius * 2, 0, -0.02, 0, colors.water, { shape = "Cylinder", turn = UPRIGHT }),
		piece(0.3, pond.radius * 1.5, pond.radius * 1.5, 3, 0.03, 0, lighter(colors.water, 0.12), { shape = "Cylinder", turn = UPRIGHT }),
		piece(0.3, 2.4, 2.4, -2.4, 0.09, 2.2, colors.leaves[1], { shape = "Cylinder", turn = UPRIGHT }),
		piece(0.3, 1.9, 1.9, -0.6, 0.09, -3, colors.leaves[2], { shape = "Cylinder", turn = UPRIGHT }),
		piece(0.7, 0.5, 0.7, -0.6, 0.45, -3, rgb(255, 120, 190), { turn = vec(0, 45, 0) }),
	}
	for index = 0, 9 do
		local angle = math.rad(50 + index * 26 + kit:between(-6, 6))
		local size = kit:between(1.2, 1.9)
		table.insert(water, piece(size * 1.3, size * 0.75, size, math.cos(angle) * (pond.radius + 0.3), 0.2, math.sin(angle) * (pond.radius + 0.3), kit:pick(colors.path), {
			turn = vec(kit:between(-10, 10), kit:between(0, 180), kit:between(-10, 10)),
		}))
	end
	kit:build(water, kit:at(pond.x, 0, pond.z))
	-- Riscos claros que descem com a água.
	for index = 1, 3 do
		local height = low
		local rig = kit:rig({ pieces = { piece(0.3, 3.4, 0.7, 0, 0, 0, colors.waterLight) } })
		local across = (index - 2) * width * 0.3
		kit:move(rig, function(_, context)
			local drop = (context.time * fall.speed * (0.85 + index * 0.1) + index * 5) % (height - 1.5)
			rig.pose(origin * CFrame.new(82.85, height - 1.6 - drop, across))
		end)
	end
	kit:emitter(kit:at(82, 0.8, fall.z), vec(1, 0.5, width), {
		Texture = GLOW_DOT,
		Color = ColorSequence.new(rgb(226, 248, 255)),
		Rate = 14,
		Lifetime = NumberRange.new(0.6, 1.1),
		Speed = NumberRange.new(3, 6),
		Acceleration = vec(0, -9, 0),
		SpreadAngle = Vector2.new(40, 40),
		Size = NumberSequence.new(0.5, 0.2),
		Transparency = NumberSequence.new(0.2, 1),
	})
end

---------------------------------------------------------------- Ar

local function buildAir(kit: KitType, config: any)
	local settings = config.leaves
	-- Folhas pequenas, em toda a região.
	for index, color in { rgb(96, 196, 48), rgb(176, 226, 70) } do
		kit:emitter(kit:at(0, 33, -Kit.length / 2), vec(160, 1, 138), {
			Texture = GLOW_DOT,
			Color = ColorSequence.new(color),
			LightEmission = 0.1,
			Rate = settings.rate,
			Lifetime = NumberRange.new(8, 9.5),
			Speed = NumberRange.new(3, 4.5),
			EmissionDirection = Enum.NormalId.Bottom,
			SpreadAngle = Vector2.new(25, 25),
			Acceleration = vec(if index == 1 then 0.25 else -0.25, 0, 0),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-90, 90),
			Size = NumberSequence.new(0.42, 0.5),
			Squash = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.4),
				NumberSequenceKeypoint.new(0.25, 1.2),
				NumberSequenceKeypoint.new(0.5, 0.4),
				NumberSequenceKeypoint.new(0.75, 1.2),
				NumberSequenceKeypoint.new(1, 0.4),
			}),
			Transparency = fading(0),
		})
	end
	kit:emitter(kit:at(0, 2, -Kit.length / 2), vec(162, 2, 140), {
		Texture = SPARKLE,
		Color = ColorSequence.new(rgb(190, 255, 90)),
		LightEmission = 1,
		Rate = settings.sparkles,
		Lifetime = NumberRange.new(3, 4.5),
		Speed = NumberRange.new(0.5, 1.2),
		SpreadAngle = Vector2.new(30, 30),
		Size = NumberSequence.new(0.45, 0.2),
		Transparency = fading(0.1),
	})
	-- Folhas grandes de bloco, que descem rodopiando.
	for _ = 1, settings.count do
		local color = kit:pick(config.colors.leaves)
		local rig = kit:rig({ pieces = { piece(0.9, 0.08, 0.55, 0, 0, 0, color, { shadow = false }) } })
		local x, z = kit:between(-76, 76), kit:between(-140, -4)
		local speed, phase = kit:between(settings.fall[1], settings.fall[2]), kit:between(0, 30)
		kit:move(nil, function(_, context)
			local time = context.time + phase
			local fallen = time * speed % 36
			-- Cada volta cai num lugar diferente.
			local lap = time * speed // 36
			local drift = vec(math.sin(lap * 12.9) * 9 + math.sin(time * 1.3) * 2.2, 0, math.cos(lap * 7.7) * 3 + math.cos(time * 0.9))
			local at = kit:at(x, 34 - fallen, z) + drift
			rig.pose(at * CFrame.Angles(math.sin(time * 2.1) * 0.8, time * 1.4, math.cos(time * 1.7) * 0.8))
		end)
	end
end

---------------------------------------------------------------- Borboletas e luzinhas

local function butterfly(wing: Color3, glows: boolean): Kit.Design
	local pale = lighter(wing, 0.3)
	return {
		joints = { left = { pivot = vec(-0.08, 0, 0) }, right = { pivot = vec(0.08, 0, 0) } },
		pieces = {
			piece(0.18, 0.2, 1, 0, 0, 0, INK),
			piece(0.95, 0.07, 0.75, -0.55, 0, -0.3, wing, { joint = "left", turn = vec(0, -14, 0), neon = glows }),
			piece(0.95, 0.07, 0.75, 0.55, 0, -0.3, wing, { joint = "right", turn = vec(0, 14, 0), neon = glows }),
			piece(0.62, 0.07, 0.6, -0.4, 0, 0.38, pale, { joint = "left", turn = vec(0, 16, 0) }),
			piece(0.62, 0.07, 0.6, 0.4, 0, 0.38, pale, { joint = "right", turn = vec(0, -16, 0) }),
		},
	}
end

local function wingBeat(degrees: number, rate: number): { Behaviors.Swing }
	return {
		{ joint = "left", turn = vec(0, 0, -degrees), rest = vec(0, 0, -18), rate = rate },
		{ joint = "right", turn = vec(0, 0, degrees), rest = vec(0, 0, 18), rate = rate },
	}
end

local function buildButterflies(kit: KitType, config: any)
	local settings = config.butterflies
	for _, group in settings.groups do
		for _ = 1, group.count do
			local rig = kit:rig(butterfly(kit:pick(settings.colors), false), settings.scale * kit:between(0.88, 1.12))
			Behaviors.flutter(kit, rig, {
				center = kit:at(group.at.X, group.at.Y, group.at.Z).Position,
				size = group.size,
				speed = settings.speed * kit:between(0.85, 1.15),
				swings = wingBeat(58, kit:between(3, 4.2)),
				jitter = 0.5,
				flee = settings.flee,
			})
		end
	end
end

-- A nuvem azul que atravessa o corredor.
local function buildSwarm(kit: KitType, config: any)
	local settings, swarm = config.butterflies, config.swarm
	local rigs, formation = {}, {}
	for index = 1, swarm.count do
		local design = butterfly(settings.glow, true)
		design.pieces = { design.pieces[1], design.pieces[2], design.pieces[3] }
		rigs[index] = kit:rig(design, settings.scale * kit:between(0.88, 1.12))
		formation[index] = vec(kit:between(-3.5, 3.5), kit:between(-1.5, 2), (index - 1) * 2.6)
	end
	local function route(): (Vector3, Vector3)
		local side = if math.random() < 0.5 then -1 else 1
		local first, last = math.random() * (swarm.z[2] - swarm.z[1]) + swarm.z[1], math.random() * (swarm.z[2] - swarm.z[1]) + swarm.z[1]
		return kit:at(side * 90, swarm.height + 4, first).Position, kit:at(-side * 90, swarm.height + 4, last).Position
	end
	local from, to = route()
	Behaviors.cross(kit, rigs, {
		from = from,
		to = to,
		speed = swarm.speed,
		every = swarm.every,
		delay = 3,
		formation = formation,
		arc = -4,
		bob = 0.7,
		swings = wingBeat(60, 3.6),
		changes = route,
	})
end

local function buildLights(kit: KitType, config: any)
	local flies = config.fireflies
	for index = 1, flies.perGroup * #flies.groups do
		local group = flies.groups[index % #flies.groups + 1]
		local rig = kit:rig({ pieces = { piece(0.42, 0.42, 0.42, 0, 0, 0, flies.color, { shape = "Ball", neon = true }) } })
		Behaviors.flutter(kit, rig, {
			center = kit:at(group.x, 4.5, group.z).Position,
			size = vec(12, 6, 12),
			speed = flies.speed,
			jitter = 0.4,
			flee = 5,
		})
		-- Pisca; de dia, mais apagado.
		local phase, rate = kit:between(0, 6), kit:between(2, 3.4)
		kit:move(rig, function(_, context)
			local wave = 0.5 + 0.5 * math.sin(context.time * rate + phase)
			rig.parts[1].Transparency = math.min(1, wave * 0.75 + (1 - context.night) * 0.1)
		end)
	end
end

-- Fogos-fátuos: uma fila por parede, que anda na frente de quem chega perto.
local function buildWisps(kit: KitType, config: any)
	local wisps = config.wisps
	for _, side in { -1, 1 } do
		local z, direction, hurry = kit:between(-130, -20), -1, 0
		for index = 1, wisps.count do
			local rig = kit:rig({
				pieces = {
					piece(0.6, 0.6, 0.6, 0, 0, 0, wisps.core, { shape = "Ball", neon = true }),
					piece(0.85, 0.85, 0.85, 0, 0, 0, wisps.halo, { alpha = 0.6, turn = vec(45, 0, 45), shadow = false }),
				},
			})
			kit:move(rig, function(dt, context)
				if index == 1 then
					local spot = kit.origin:PointToObjectSpace(context.player)
					local near = (vec(side * 79, 0, z) - spot * vec(1, 0, 1)).Magnitude < wisps.flee
					if near then
						hurry = 1
						direction = if z < spot.Z then -1 else 1
					end
					hurry = math.max(0, hurry - dt * 0.4)
					z += direction * (wisps.speed + hurry * 16) * dt
					if z < -138 or z > -18 then
						z = math.clamp(z, -138, -18)
						direction = -direction
					end
				end
				local time = context.time + index * 1.1
				local place = kit:at(side * (78.5 + math.sin(time * 0.6) * 2), 3.4 + math.sin(time * 1.1) * 1.1, z + (index - 1) * 3 * -direction)
				rig.pose(place * CFrame.Angles(0, time * 1.5, 0))
			end)
		end
	end
end

---------------------------------------------------------------- Bichos do chão

local function deerDesign(colors: any): Kit.Design
	local coat, dark, chest = rgb(186, 106, 54), rgb(110, 62, 38), rgb(244, 208, 158)
	local pieces = {
		piece(1.7, 1.8, 3.4, 0, 3.1, 0, coat),
		piece(1.75, 0.4, 2.3, 0, 4, 0.1, colors.leaves[2]), -- manta de musgo
		piece(1.4, 1.5, 0.5, 0, 2.9, -1.6, chest),
		piece(0.6, 0.8, 0.5, 0, 3.8, 1.8, WHITE, { turn = vec(-25, 0, 0) }),
		piece(0.9, 2.2, 0.9, 0, 4.7, -1.9, coat, { joint = "neck", turn = vec(-22, 0, 0) }),
		piece(1.1, 1.1, 1.3, 0, 6, -2.5, coat, { joint = "neck" }),
		piece(0.75, 0.65, 0.9, 0, 5.8, -3.4, chest, { joint = "neck" }),
		piece(1.2, 0.25, 0.25, 0, 6.2, -2.9, INK, { joint = "neck" }), -- olhos
		piece(2.4, 0.5, 0.3, 0, 6.4, -2, dark, { joint = "neck" }), -- orelhas
	}
	for _, side in { -1, 1 } do
		table.insert(pieces, piece(0.28, 1.9, 0.28, side * 0.75, 7.3, -2.2, colors.cut, { joint = "neck", turn = vec(8, 0, side * -28) }))
		table.insert(pieces, piece(0.24, 1, 0.24, side * 1.25, 7.5, -2.6, colors.cut, { joint = "neck", turn = vec(-35, 0, side * -10) }))
	end
	for index, name in { "legA", "legB", "legC", "legD" } do
		local x = if index % 2 == 0 then 0.55 else -0.55
		local z = if index <= 2 then -1.25 else 1.3
		table.insert(pieces, piece(0.42, 2.5, 0.42, x, 1.25, z, if index <= 2 then coat else dark, { joint = name }))
	end
	return {
		pieces = pieces,
		joints = {
			neck = { pivot = vec(0, 3.8, -1.5) },
			legA = { pivot = vec(-0.55, 2.4, -1.25) },
			legB = { pivot = vec(0.55, 2.4, -1.25) },
			legC = { pivot = vec(-0.55, 2.4, 1.3) },
			legD = { pivot = vec(0.55, 2.4, 1.3) },
		},
	}
end

-- Pasta no pé da parede; se alguém chega, salta para o degrau e só desce quando a pessoa vai embora.
local function buildDeer(kit: KitType, config: any, spot: any)
	local rig = kit:rig(deerDesign(config.colors), 0.95)
	local center = kit:at(spot.x, 0, spot.z).Position
	local perch = kit:ledge(spot.side, 1, spot.perchZ, 2.8).Position
	local position, yaw = center, math.rad(kit:between(0, 360))
	local target, waitUntil = center, 0
	local state, startedAt, from, to = "graze", 0, center, center
	local grazing = 0
	local random = Random.new()
	kit:move(rig, function(dt, context)
		local time = context.time
		local distance = ((position - context.player) * vec(1, 0, 1)).Magnitude
		local legs, lift = 0, 0
		local wantedNeck, wantedYaw = 0, yaw
		if state == "graze" then
			local offset = target - position
			if distance < config.deerNotice then
				state, startedAt, from, to = "up", time, position, perch
			elseif time >= waitUntil and offset.Magnitude > 0.3 then
				wantedYaw = math.atan2(-offset.X, -offset.Z)
				position += offset.Unit * math.min(3 * dt, offset.Magnitude)
				legs = 1
			elseif offset.Magnitude <= 0.3 then
				target = center + vec(random:NextNumber(-0.5, 0.5) * spot.area.X, 0, random:NextNumber(-0.5, 0.5) * spot.area.Y)
				waitUntil = time + random:NextNumber(3, 7)
			else
				wantedNeck = 1 + 0.06 * math.sin(time * 7)
			end
		elseif state == "perched" then
			wantedYaw = math.rad(spot.side * 90)
			if time > startedAt + config.deerWait and distance > config.deerNotice * 1.7 then
				state, startedAt, from, to = "down", time, position, center
			end
		else
			local progress = math.min((time - startedAt) / 0.9, 1)
			wantedYaw = math.atan2(from.X - to.X, from.Z - to.Z)
			position = from:Lerp(to, progress)
			lift = 7 * 4 * progress * (1 - progress)
			if progress == 1 then
				state = if state == "up" then "perched" else "graze"
				startedAt, target, waitUntil = time, position, time + 2
			end
		end
		yaw += ((wantedYaw - yaw + math.pi) % (math.pi * 2) - math.pi) * math.min(dt * 7, 1)
		grazing += (wantedNeck - grazing) * math.min(dt * 5, 1)
		local step = math.sin(time * 9) * 26 * legs
		local tuck = if lift > 0 then 45 else 0
		rig.pose(CFrame.new(position + Vector3.yAxis * lift) * CFrame.Angles(0, yaw, 0), {
			neck = CFrame.Angles(math.rad(-95 * grazing), 0, 0),
			legA = CFrame.Angles(math.rad(step + tuck), 0, 0),
			legB = CFrame.Angles(math.rad(-step + tuck), 0, 0),
			legC = CFrame.Angles(math.rad(-step - tuck), 0, 0),
			legD = CFrame.Angles(math.rad(step - tuck), 0, 0),
		})
	end)
end

local function frogDesign(skin: Color3): Kit.Design
	return {
		joints = { throat = { pivot = Vector3.zero } },
		pieces = {
			piece(1.6, 0.9, 1.6, 0, 0.6, 0, skin, { turn = vec(14, 0, 0) }),
			piece(1.4, 0.35, 1.3, 0, 0.25, -0.1, rgb(240, 246, 150)),
			piece(0.56, 0.56, 0.5, -0.5, 1.25, -0.45, rgb(255, 246, 170)),
			piece(0.56, 0.56, 0.5, 0.5, 1.25, -0.45, rgb(255, 246, 170)),
			piece(0.28, 0.34, 0.12, -0.5, 1.25, -0.7, INK),
			piece(0.28, 0.34, 0.12, 0.5, 1.25, -0.7, INK),
			piece(0.5, 0.6, 1.1, -0.95, 0.35, 0.45, darker(skin, 0.15), { turn = vec(0, 18, 0) }),
			piece(0.5, 0.6, 1.1, 0.95, 0.35, 0.45, darker(skin, 0.15), { turn = vec(0, -18, 0) }),
			piece(0.9, 0.9, 0.9, 0, 0.5, -0.45, rgb(255, 224, 90), { shape = "Ball", joint = "throat" }),
		},
	}
end

-- Pulam pela beira do lago, cantam em coro e mergulham quando alguém chega.
local function buildFrogs(kit: KitType, config: any)
	local settings, pond = config.frogs, config.pond
	local random = Random.new()
	for index = 1, settings.count do
		local rig = kit:rig(frogDesign(kit:pick({ rgb(70, 206, 60), rgb(40, 190, 110) })), 1.05)
		-- Cada um tem o seu pedaço da beira.
		local share = 150 / settings.count
		local function rim(): Vector3
			local angle = math.rad(105 + share * (index - 1) + random:NextNumber(4, share - 4))
			local reach = pond.radius + 1.6
			return kit:at(pond.x + math.cos(angle) * reach, 0, pond.z + math.sin(angle) * reach).Position
		end
		local under = kit:at(pond.x, -2.5, pond.z).Position
		local position, from, to = rim(), Vector3.zero, Vector3.zero
		local jumpedAt, nextJump, yaw = -1, 0, math.rad(kit:between(60, 120))
		kit:move(rig, function(_, context)
			local time = context.time
			local near = (position - context.player).Magnitude < settings.notice
			local sunk = position.Y < -1
			if jumpedAt < 0 and (time > nextJump or (near and not sunk)) then
				if nextJump > 0 and not (sunk and near) then
					jumpedAt, from = time, position
					to = if near then under else rim()
					yaw = math.atan2(from.X - to.X, from.Z - to.Z)
				end
				nextJump = time + random:NextNumber(settings.every[1], settings.every[2])
			end
			local lift, tilt = 0, 0
			if jumpedAt >= 0 then
				local progress = math.min((time - jumpedAt) / 0.55, 1)
				position = from:Lerp(to, progress)
				lift, tilt = 2.8 * 4 * progress * (1 - progress), math.rad(35) * (1 - 2 * progress)
				if progress == 1 then
					jumpedAt = -1
				end
			end
			-- Um canta depois do outro; à noite, mais depressa.
			local song = math.max(0, math.sin(time * (2 + 2 * context.night) - index * 1.2))
			rig.pose(
				CFrame.new(position + Vector3.yAxis * lift) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(tilt, 0, 0),
				{ throat = CFrame.new(0, -0.1 * song, -0.65 * song) }
			)
		end)
	end
end

local function buildDragonflies(kit: KitType, config: any)
	local settings, pond = config.dragonflies, config.pond
	local tint = rgb(20, 200, 190)
	for _ = 1, settings.count do
		local rig = kit:rig({
			joints = { left = { pivot = Vector3.zero }, right = { pivot = Vector3.zero } },
			pieces = {
				piece(0.5, 0.45, 0.45, 0, 0, -0.75, rgb(230, 60, 90)),
				piece(0.35, 0.35, 0.7, 0, 0, -0.25, tint),
				piece(0.2, 0.2, 1.6, 0, 0, 0.9, darker(tint, 0.25)),
				piece(1.5, 0.05, 0.38, -0.85, 0.15, -0.35, rgb(206, 246, 255), { joint = "left", turn = vec(0, -8, 0), shadow = false }),
				piece(1.5, 0.05, 0.38, 0.85, 0.15, -0.35, rgb(206, 246, 255), { joint = "right", turn = vec(0, 8, 0), shadow = false }),
				piece(2.6, 0.05, 0.34, 0, 0.15, 0.1, rgb(176, 226, 250), { shadow = false }),
			},
		}, 1.1)
		Behaviors.flutter(kit, rig, {
			center = kit:at(pond.x, 4, pond.z).Position,
			size = vec(13, 4, 14),
			speed = settings.speed,
			pause = settings.pause,
			jitter = 0.12,
			flee = 6,
			swings = wingBeat(24, 11),
		})
	end
end

local function buildSnails(kit: KitType, config: any)
	local colors = config.colors
	for index, spot in config.snails do
		local cap = if index % 2 == 0 then colors.magenta else colors.red
		local skin = rgb(250, 214, 150)
		local rig = kit:rig({
			joints = { horns = { pivot = vec(0, 1.3, -1.3) }, shell = { pivot = vec(0, 0.7, 0.3) } },
			pieces = {
				piece(0.9, 0.6, 3, 0, 0.3, 0, skin),
				piece(0.8, 1.1, 0.8, 0, 0.9, -1.3, skin),
				piece(0.14, 0.9, 0.14, -0.28, 1.8, -1.4, skin, { joint = "horns", turn = vec(-12, 0, 14) }),
				piece(0.14, 0.9, 0.14, 0.28, 1.8, -1.4, skin, { joint = "horns", turn = vec(-12, 0, -14) }),
				piece(0.95, 0.24, 0.2, 0, 1.1, -1.68, INK),
				piece(0.8, 1, 0.8, 0, 1, 0.3, colors.cream, { joint = "shell" }),
				piece(2.4, 0.7, 2.4, 0, 1.7, 0.3, cap, { joint = "shell" }),
				piece(1.5, 0.5, 1.5, 0, 2.25, 0.3, lighter(cap, 0.12), { joint = "shell" }),
			},
		}, 0.95)
		local swings = {
			{ joint = "horns", turn = vec(10, 0, 5), rate = 0.4 },
			{ joint = "shell", turn = vec(3, 0, 5), rate = 0.5 },
		}
		Behaviors.roam(kit, rig, {
			center = kit:at(spot.x, 0, spot.z).Position,
			size = Vector2.new(3.5, 8),
			speed = 0.5,
			pause = { 2, 5 },
			turnSpeed = 1.5,
			walk = swings,
			idle = swings,
		})
	end
end

local function buildPeckers(kit: KitType, config: any)
	local random = Random.new()
	local body, wing, red = rgb(40, 48, 74), rgb(24, 30, 50), config.colors.red
	for _, spot in config.peckers do
		local rig = kit:rig({
			joints = { head = { pivot = vec(0, 0.8, 0.2) } },
			pieces = {
				piece(0.9, 1.8, 0.8, 0, 0, 0, body, { turn = vec(12, 0, 0) }),
				piece(0.7, 1.3, 0.4, 0, 0, -0.35, WHITE, { turn = vec(12, 0, 0) }),
				piece(0.25, 1.4, 0.9, -0.5, -0.1, 0.15, wing, { turn = vec(12, 0, 0) }),
				piece(0.25, 1.4, 0.9, 0.5, -0.1, 0.15, wing, { turn = vec(12, 0, 0) }),
				piece(0.6, 1.1, 0.2, 0, -1.3, -0.1, wing, { turn = vec(-18, 0, 0) }),
				piece(0.8, 0.75, 0.85, 0, 1.15, 0.05, red, { joint = "head" }),
				piece(0.88, 0.4, 0.34, 0, 1.2, -0.1, WHITE, { joint = "head" }), -- olhos
				piece(0.92, 0.2, 0.18, 0, 1.2, -0.14, INK, { joint = "head" }),
				piece(0.35, 0.8, 0.7, 0, 1.6, 0.4, lighter(red, 0.1), { joint = "head", turn = vec(-30, 0, 0) }),
				piece(0.22, 0.22, 0.95, 0, 1.1, -0.75, rgb(255, 196, 70), { joint = "head" }),
			},
		}, 1.5)
		-- Agarrado no tronco, do lado do corredor.
		local at = kit:at(spot.side * 76.1, spot.y, config.portalZ + 0.4, -spot.side * 90)
		local startsAt = 0
		kit:move(rig, function(_, context)
			local time = context.time
			if time > startsAt + 0.8 then
				startsAt = time + random:NextNumber(2.5, 6) * (1 + 3 * context.night)
			end
			local pecking = time > startsAt
			local angle = if pecking then 14 - 24 * math.abs(math.sin((time - startsAt) * math.pi * 7)) else 14 + 4 * math.sin(time * 2)
			rig.pose(at, { head = CFrame.Angles(math.rad(angle), if pecking then 0 else math.sin(time * 0.9) * 0.6, 0) })
		end)
	end
end

---------------------------------------------------------------- O alce-colina

local function mooseDesign(colors: any): Kit.Design
	local fur, dark, antler = rgb(134, 84, 54), rgb(92, 58, 42), rgb(236, 196, 128)
	local grass = colors.leaves[2]
	local pieces = {
		piece(10, 9, 18, 0, 4.5, 0, fur),
		piece(10.6, 1.6, 8, 0, 9.4, -3.6, grass, { turn = vec(0, 4, 0) }),
		piece(9.6, 1.4, 9, 0, 9.1, 4.6, darker(grass, 0.1), { turn = vec(0, -5, 0) }),
		piece(6.4, 1.6, 6, 0, 10.6, -3.6, lighter(grass, 0.1), { turn = vec(0, 14, 0) }),
		piece(1, 3, 1, 1, 11, 4.5, colors.birch), -- árvore nas costas
		piece(4.4, 2.8, 4.4, 1, 13.6, 4.5, colors.leaves[1], { turn = vec(0, 20, 0) }),
		piece(2.8, 1.6, 2.8, 1, 15.6, 4.5, colors.leaves[4], { turn = vec(0, 40, 0) }),
		piece(4.6, 3, 4.6, -1.6, 12.4, -2.4, colors.bluePine, { turn = vec(0, 15, 0) }),
		piece(2.6, 3.4, 2.6, -1.6, 15, -2.4, lighter(colors.bluePine, 0.12), { turn = vec(0, 35, 0) }),
		piece(6.4, 9, 6.4, 0, 8.6, -10, dark, { turn = vec(-32, 0, 0) }),
		piece(6.8, 2.4, 5, 0, 13, -11, grass, { turn = vec(-20, 0, 0) }), -- musgo no pescoço
		piece(5, 5.2, 6.6, 0, 14.4, -16, fur, { joint = "head" }),
		piece(4.4, 4, 4.8, 0, 13.2, -21, lighter(fur, 0.16), { joint = "head" }),
		piece(3, 0.9, 0.4, 0, 14, -23.4, INK, { joint = "head" }),
		piece(1.4, 4, 1.4, 0, 10.2, -18, dark, { joint = "head" }),
		piece(9.4, 1.6, 1, 0, 15.8, -13.8, dark, { joint = "head" }), -- orelhas
		piece(5.3, 1.1, 1.1, 0, 15.4, -18.2, rgb(255, 206, 60), { joint = "head", neon = true }), -- olhos
	}
	for _, side in { -1, 1 } do
		local function horn(sx: number, sy: number, sz: number, x: number, y: number, z: number, tilt: number, color: Color3?, neon: boolean?)
			table.insert(pieces, piece(sx, sy, sz, side * x, y, z, color or antler, { joint = "head", turn = vec(0, 0, side * tilt), neon = neon }))
		end
		horn(5.4, 1.4, 1.4, 4, 18, -14.6, 28)
		horn(5.6, 4.4, 1.2, 8, 20.6, -14.8, 32)
		horn(1.2, 4.4, 1.2, 6.4, 23.4, -14.8, -8)
		horn(1.2, 4.2, 1.2, 9.4, 24.2, -14.8, -18)
		horn(1.2, 3.6, 1.2, 11.8, 22.8, -14.8, -36)
	end
	-- Só até o joelho: o penhasco esconde o resto.
	for index, name in { "legA", "legB", "legC", "legD" } do
		table.insert(pieces, piece(2.8, 10, 3, if index % 2 == 0 then 3.4 else -3.4, -3, if index <= 2 then -6.6 else 6.6, dark, { joint = name }))
	end
	return {
		pieces = pieces,
		joints = {
			head = { pivot = vec(0, 13, -13) },
			legA = { pivot = vec(-3.4, 1, -6.6) },
			legB = { pivot = vec(3.4, 1, -6.6) },
			legC = { pivot = vec(-3.4, 1, 6.6) },
			legD = { pivot = vec(3.4, 1, 6.6) },
		},
	}
end

-- Sobe por trás do penhasco, passeia, para no meio, olha para o corredor e se esconde de novo. Uma vez de cada lado.
local function buildMoose(kit: KitType, config: any)
	local settings = config.moose
	local rig = kit:rig(mooseDesign(config.colors), settings.scale)
	local random = Random.new()
	local side = 1
	local startsAt: number? = nil
	local walking = math.abs(settings.to - settings.from) / settings.speed
	local total = walking + settings.stop
	kit:onSleep(function()
		rig.hide()
		startsAt = nil
	end)
	kit:move(nil, function(_, context)
		local begin = startsAt or context.time + settings.delay
		startsAt = begin
		local time = context.time - begin
		if time < 0 then
			rig.hide()
			return
		elseif time > total then
			rig.hide()
			side = -side
			startsAt = context.time + random:NextNumber(settings.every[1], settings.every[2])
			return
		end
		local stopped = math.clamp(time - walking / 2, 0, settings.stop)
		local walked = time - stopped
		local looking = math.clamp(math.min(stopped, settings.stop - stopped) / 0.9, 0, 1)
		looking = looking * looking * (3 - 2 * looking)
		local moving = if stopped > 0 and stopped < settings.stop then 0 else 1
		local edge = math.clamp(math.min(time, total - time) / 3, 0, 1)
		local hidden = (1 - edge) ^ 2 * 45
		local stride = walked * math.pi * 2 / 1.8
		local bounce = math.abs(math.sin(stride / 2)) * 1.1
		local z = settings.from + (settings.to - settings.from) * walked / walking
		local leg = math.sin(stride / 2) * 24 * moving
		rig.pose(kit:at(side * settings.x, settings.y + bounce - hidden, z) * CFrame.Angles(math.sin(stride / 2) * 0.015, 0, 0), {
			head = CFrame.Angles(math.rad(math.sin(stride / 2) * 3 - looking * 10), math.rad(side * 62 * looking), 0),
			legA = CFrame.Angles(math.rad(leg), 0, 0),
			legB = CFrame.Angles(math.rad(-leg), 0, 0),
			legC = CFrame.Angles(math.rad(-leg), 0, 0),
			legD = CFrame.Angles(math.rad(leg), 0, 0),
		})
	end)
end

function Forest.build(kit: Kit.Kit, config: any)
	buildPortal(kit, config)
	Arches.forest(kit, config.colors, config.portalZ)
	buildFloor(kit, config)
	buildTufts(kit, config)
	buildAir(kit, config)
	kit:stretches(config, function(part, spots)
		buildPlants(part, spots)
		buildWood(part, spots)
		buildMills(part, spots)
		buildGiants(part, spots)
		buildHouses(part, spots)
		part:animals(buildButterflies, spots)
		part:animals(buildLights, spots)
		for _, spot in spots.deer do
			part:animals(buildDeer, spots, spot)
		end
		if spots.pond and spots.waterfall then
			buildWater(part, spots)
			part:animals(buildFrogs, spots)
			part:animals(buildDragonflies, spots)
		end
		part:animals(buildSnails, spots)
	end)
	kit:animals(buildSwarm, config)
	kit:animals(buildWisps, config)
	kit:animals(buildPeckers, config)
	kit:animals(buildMoose, config)
end

return Forest
