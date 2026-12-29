--!strict
-- Atlantis, a cidade afundada: mosaico, corais, templos e bichos que nadam no ar.
-- As quantidades, cores e velocidades ficam em Config/Places/Atlantis.
local Arches = require(script.Parent.Parent:WaitForChild("Arches"))
local Behaviors = require(script.Parent.Parent:WaitForChild("Behaviors"))
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Path = require(script.Parent.Parent:WaitForChild("Path"))
local Props = require(script.Parent.Parent:WaitForChild("Props"))

local piece = Kit.piece

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new()
local DARK = Color3.fromRGB(16, 22, 40)
local UPRIGHT = Vector3.new(0, 0, 90)
local SIDES = { -1, 1 }
-- Topo de cada camada rente ao chão, para nada piscar.
local TILE, SAND, WATER, SHINE = 0.05, 0.09, 0.13, 0.17
local DIVE = 6 -- até onde os golfinhos afundam: o chão os esconde

local Atlantis = {}

local function lighter(color: Color3, share: number): Color3
	return color:Lerp(WHITE, share)
end

local function darker(color: Color3, share: number): Color3
	return color:Lerp(BLACK, share)
end

-- Bloco chato com o topo na altura `top`.
local function flat(width: number, depth: number, x: number, z: number, top: number, color: Color3, turn: number?): Kit.Piece
	return piece(width, 0.4, depth, x, top - 0.2, z, color, { turn = Vector3.new(0, turn or 0, 0), shadow = false })
end

local function disc(diameter: number, x: number, z: number, top: number, color: Color3): Kit.Piece
	return piece(0.4, diameter, diameter, x, top - 0.2, z, color, { shape = "Cylinder", turn = UPRIGHT, shadow = false })
end

----- Chão -----

local function buildFloor(kit: Kit.Kit, config: any)
	local colors = config.colors
	local columns, rows = math.round(Kit.half * 2 / 15), math.round(Kit.length / 15)
	local width, length = Kit.half * 2 / columns, Kit.length / rows
	local pieces = {}
	for row = 0, rows - 1 do
		for column = 0, columns - 1 do
			if (row + column) % 2 == 0 then
				local tint = lighter(colors.tile, kit:between(0, 0.1))
				table.insert(pieces, flat(width - 0.4, length - 0.4, (column + 0.5) * width - Kit.half, -(row + 0.5) * length, TILE, tint))
			end
		end
	end
	kit:build(pieces, kit:at(0, 0, 0))

	-- Selo do tridente.
	local gold = colors.gold
	local trident = {
		flat(0.9, 9, 0, 2.5, SAND, gold),
		flat(7, 0.9, 0, -2, SAND + 0.04, gold),
		flat(0.9, 5, -3.05, -4.9, SAND, gold),
		flat(0.9, 5, 3.05, -4.9, SAND, gold),
		flat(1.7, 1.7, 0, -7.4, SAND + 0.04, gold, 45),
		flat(1.4, 1.4, -3.05, -7.4, SAND + 0.04, gold, 45),
		flat(1.4, 1.4, 3.05, -7.4, SAND + 0.04, gold, 45),
		flat(0.9, 5.4, 0, -4.7, SAND, gold),
	}
	for _, z in config.tridents do
		kit:build(trident, kit:at(0, 0, z), 1.15)
	end
end

local function starfish(color: Color3): { Kit.Piece }
	local pieces = { piece(0.7, 0.34, 0.7, 0, 0.17, 0, lighter(color, 0.25)) }
	for arm = 0, 4 do
		local angle = arm * math.pi * 2 / 5
		table.insert(pieces, piece(0.5, 0.26, 1.3, -math.sin(angle) * 0.75, 0.13, -math.cos(angle) * 0.75, color, { turn = Vector3.new(0, arm * 72, 0) }))
	end
	return pieces
end

local function buildPool(kit: Kit.Kit, colors: any, pool: any)
	local width, depth = pool.width, pool.depth
	local reach = (width - depth) / 2
	local pieces = {
		disc(depth, -reach, 0, WATER, colors.water),
		disc(depth, reach, 0, WATER, colors.water),
		flat(width - depth, depth, 0, 0, WATER, colors.water),
		flat(5, 0.5, -3, -2.5, SHINE, colors.shine, 8),
		flat(3.2, 0.4, 3.5, 1.2, SHINE, colors.shine, 8),
		flat(4, 0.45, -1.5, 4.2, SHINE, colors.shine, 8),
	}
	local count = 14
	for index = 1, count do
		local angle = index / count * math.pi * 2
		local x = math.cos(angle) * (depth / 2 + 0.2) + math.sign(math.cos(angle)) * reach
		local z = math.sin(angle) * (depth / 2 + 0.2)
		local color = if index % 4 == 0 then kit:pick(colors.coral) else lighter(colors.stone, kit:between(0, 0.35))
		table.insert(
			pieces,
			piece(kit:between(1.8, 2.8), kit:between(0.4, 0.55), kit:between(1, 1.5), x, 0.2, z, color, { turn = Vector3.new(0, 90 - math.deg(angle), 0) })
		)
	end
	kit:build(pieces, kit:at(pool.x, 0, pool.z))
end

-- Queda d'água que sai do primeiro degrau e corre até a poça.
local function buildWaterfall(kit: Kit.Kit, colors: any, side: number, pool: any)
	local top = kit:ground(side * 86, pool.z) + 0.4
	local length = Kit.half - math.abs(pool.x) - pool.width / 2 + 1
	kit:build({
		piece(5, top, 0.6, 0, top / 2, 0.2, colors.fall),
		piece(5.4, 0.7, 3, 0, top + 0.1, 1.2, colors.fall),
		piece(1.2, top + 2, 1.6, -3.1, top / 2 + 0.5, 0.4, colors.stone),
		piece(1.2, top + 2, 1.6, 3.1, top / 2 + 0.5, 0.4, colors.stone),
		flat(5, length, 0, -length / 2, WATER, colors.water),
		piece(1.8, 0.5, 1.2, -1.5, 0.2, -0.5, WHITE, { turn = Vector3.new(0, 20, 0) }),
		piece(1.6, 0.6, 1.3, 0.3, 0.2, -0.7, lighter(colors.shine, 0.5)),
		piece(1.6, 0.45, 1.1, 1.8, 0.2, -0.4, WHITE, { turn = Vector3.new(0, -25, 0) }),
	}, kit:at(side * 83.4, 0, pool.z, side * 90))
	for index = 1, 2 do
		local streak = kit:rig({ pieces = { piece(0.5, 4, 0.2, 0, 0, 0, colors.shine, { neon = true }) } })
		local x, start = index * 2.2 - 3.3, index * 0.47
		local at = kit:at(side * 83.4, 0, pool.z, side * 90) * CFrame.new(x, 0, -0.18)
		kit:move(streak, function(_, context)
			local progress = (context.time * 0.9 + start) % 1
			streak.pose(at + Vector3.yAxis * (top - 2 - progress * (top - 3.5)))
		end)
	end
end

----- Rodapé -----

local function branchCoral(kit: Kit.Kit, color: Color3): { Kit.Piece }
	local pale = lighter(color, 0.3)
	local pieces = {
		piece(1.1, 3, 1.1, 0, 1.3, 0, darker(color, 0.12)),
	}
	for index = 1, 5 do
		local angle = index * 72 + kit:between(-15, 15)
		local lean, length = kit:between(18, 42), kit:between(2.6, 3.8)
		local at = CFrame.new(0, 1 + index * 0.35, 0) * CFrame.Angles(0, math.rad(angle), 0) * CFrame.Angles(math.rad(-lean), 0, 0)
		local branch = piece(0.65, length, 0.65, 0, 0, 0, if index % 2 == 0 then pale else color)
		branch.at = at * CFrame.new(0, length / 2, 0)
		table.insert(pieces, branch)
		if index % 2 == 1 then
			local tip = piece(1.05, 0.7, 1.05, 0, 0, 0, pale)
			tip.at = at * CFrame.new(0, length, 0)
			table.insert(pieces, tip)
		end
	end
	return pieces
end

local function tubeCoral(kit: Kit.Kit, color: Color3, glow: Color3): { Kit.Piece }
	local pieces = {}
	for index, spot in { { 0, 0.3, 4 }, { -1.2, -0.3, 2.8 }, { 1.2, -0.2, 2.1 }, { 0.2, -1.2, 1.2 } } do
		local height = spot[3] * kit:between(0.9, 1.15)
		table.insert(pieces, piece(height, 1.3, 1.3, spot[1], height / 2, spot[2], darker(color, index * 0.04), { shape = "Cylinder", turn = UPRIGHT }))
		if index <= 2 then
			table.insert(pieces, piece(0.3, 1, 1, spot[1], height + 0.1, spot[2], glow, { shape = "Cylinder", turn = UPRIGHT, neon = true }))
		end
	end
	return pieces
end

local function anemone(kit: Kit.Kit, color: Color3): { Kit.Piece }
	local pieces = { piece(0.6, 1.5, 1.5, 0, 0.3, 0, darker(color, 0.2), { shape = "Cylinder", turn = UPRIGHT }) }
	for index = 1, 6 do
		local at = CFrame.Angles(0, index * math.pi / 3, 0) * CFrame.new(0, 0.5, -0.45) * CFrame.Angles(math.rad(-kit:between(15, 40)), 0, 0)
		local arm = piece(0.32, 0.9, 0.32, 0, 0, 0, if index % 2 == 0 then color else lighter(color, 0.45))
		arm.at = at * CFrame.new(0, 0.4, 0)
		table.insert(pieces, arm)
	end
	return pieces
end

local function weed(kit: Kit.Kit, color: Color3): { Kit.Piece }
	local pieces = {}
	local height = 0
	for index = 1, 4 do
		local length = 1.9 - index * 0.15
		local bend = if index % 2 == 0 then 16 else -16
		table.insert(
			pieces,
			piece(1 - index * 0.12, length, 0.35, bend * 0.012, height + length / 2, 0, lighter(color, index * 0.07), { turn = Vector3.new(0, kit:between(-30, 30), bend) })
		)
		height += length * 0.88
	end
	return pieces
end

local function clam(colors: any): { Kit.Piece }
	local shell = Color3.fromRGB(250, 170, 190)
	local pieces = { piece(1.5, 1.5, 1.5, 0, 1.2, -0.3, colors.cyan, { shape = "Ball", neon = true }) }
	for index = -1, 1 do
		local tint = if index == 0 then lighter(shell, 0.3) else shell
		table.insert(pieces, piece(1.5, 0.7, 3.2, index * 1.35, 0.35, 0, tint, { turn = Vector3.new(0, -index * 14, 0) }))
		table.insert(pieces, piece(1.5, 3.2, 0.6, index * 1.35, 2.2, 1.7, tint, { turn = Vector3.new(24, 0, -index * 12) }))
	end
	return pieces
end

local function treasure(colors: any): { Kit.Piece }
	local iron, clay = Color3.fromRGB(70, 92, 120), Color3.fromRGB(216, 112, 72)
	return {
		piece(0.5, 4.2, 0.5, 0, 2.1, 0.6, iron, { turn = Vector3.new(0, 0, 18) }),
		piece(2.4, 0.4, 0.4, -0.55, 3.6, 0.6, iron, { turn = Vector3.new(0, 0, 18) }),
		piece(1.9, 0.5, 0.5, 1.2, 0.9, 0.6, iron, { turn = Vector3.new(0, 0, 52) }),
		piece(1.9, 0.5, 0.5, -0.3, 0.4, 0.6, iron, { turn = Vector3.new(0, 0, -20) }),
		piece(1.5, 1.7, 1.5, -2.2, 0.8, -0.2, clay),
		piece(0.8, 0.6, 0.8, -2.2, 1.9, -0.2, darker(clay, 0.15)),
		piece(1.2, 0.3, 1.2, -2.2, 2.3, -0.2, clay),
		piece(0.2, 1, 1, 1.4, 0.12, -1, colors.gold, { shape = "Cylinder", turn = UPRIGHT }),
		piece(0.2, 1, 1, 2.4, 0.12, -0.3, colors.gold, { shape = "Cylinder", turn = UPRIGHT }),
		piece(0.2, 1, 1, 2, 0.32, -0.6, lighter(colors.gold, 0.2), { shape = "Cylinder", turn = Vector3.new(0, 0, 78) }),
	}
end

-- Pilar da entrada: segura o arco de Life/Arches. Coral enrolado e uma pérola no alto.
local function portal(colors: any): { Kit.Piece }
	local marble, gold = colors.marble, colors.gold
	local shell = Color3.fromRGB(255, 150, 176)
	local pieces = {
		piece(5.6, 2, 5.6, 0, 1, 0, colors.stone),
		piece(3.4, 28, 3.4, 0, 16, 0, marble),
		piece(4, 27, 2, 0, 16, 0, lighter(colors.stone, 0.45)),
		piece(4.6, 0.8, 4.6, 0, 2.4, 0, gold),
		piece(4.6, 0.8, 4.6, 0, 29.6, 0, gold),
		piece(5, 1.6, 5, 0, 30.8, 0, marble),
		piece(6, 1, 6, 0, 32.1, 0, colors.roof),
		piece(3.6, 0.7, 3.6, 0, 32.9, 0, gold),
		piece(2.6, 2.6, 2.6, 0, 34.5, 0, colors.cyan, { shape = "Ball", neon = true }),
	}
	for index = -1, 1 do
		table.insert(pieces, piece(1.7, 4.4, 0.7, index * 1.6, 35.2, 1.6, lighter(shell, if index == 0 then 0.3 else 0), { turn = Vector3.new(14, 0, -index * 22) }))
	end
	for index = 0, 5 do
		local color = colors.coral[index % 3 + 1]
		local side = if index % 2 == 0 then 1 else -1
		table.insert(pieces, piece(5, 0.9, 0.9, 0, 5.5 + index * 4.2, -2, color, { turn = Vector3.new(0, 0, side * 24) }))
	end
	return pieces
end

local function buildPortals(kit: Kit.Kit, colors: any)
	for _, side in SIDES do
		kit:build(portal(colors), kit:at(side * 80, 0, -5, 180))
		kit:light(kit:at(side * 78, 34, -7), colors.cyan, 24, 1.6, true)
	end
end

local function buildFoot(kit: Kit.Kit, config: any)
	local colors = config.colors
	local sand = {}
	for _, spot in config.sandSpots do
		table.insert(sand, disc(kit:between(6, 7.5), spot[1], spot[2], SAND, colors.sand))
		table.insert(sand, disc(kit:between(3.5, 4.5), spot[1] - math.sign(spot[1]) * 4, spot[2] + kit:between(-2, 2), SAND, colors.sand))
	end
	kit:build(sand, kit:at(0, 0, 0))
	local lamps: { BasePart } = {}
	local function put(pieces: { Kit.Piece }, x: number, z: number, scale: number?, spread: number?, detail: boolean?)
		local turn = math.sign(x) * 90 + kit:between(-1, 1) * (spread or 0)
		return kit:build(pieces, kit:at(x, 0, z, turn), scale, detail)
	end
	for _, spot in config.lamps do
		local parts = put(Props.lamp(colors.bronze, colors.gold, colors.cyan), spot[1], spot[2])
		table.insert(lamps, parts[#parts])
	end
	kit:nightGlow(lamps, colors.cyan, lighter(colors.cyan, 0.35))
	for _, spot in config.doors do
		put(Props.door(colors.marble, colors.gold), spot[1], spot[2])
	end
	for index, spot in config.branchCorals do
		put(branchCoral(kit, colors.coral[(index - 1) % 4 + 1]), spot[1], spot[2], kit:between(1, 1.35), 40)
	end
	for index, spot in config.tubeCorals do
		put(tubeCoral(kit, colors.coral[(index + 1) % 4 + 1], if index % 2 == 0 then colors.cyan else colors.magenta), spot[1], spot[2], kit:between(1, 1.4), 40)
	end
	for index, spot in config.anemones do
		put(anemone(kit, colors.coral[(index + 2) % 4 + 1]), spot[1], spot[2], 1.1, 90, true)
	end
	for _, spot in config.weeds do
		put(weed(kit, kit:pick(colors.weed)), spot[1], spot[2], kit:between(0.9, 1.3), 30)
	end
	for _, spot in config.clams do
		put(clam(colors), spot[1], spot[2], 1.15, 15)
	end
	for _, spot in config.treasures do
		put(treasure(colors), spot[1], spot[2], 1, 10)
	end

	for _, spot in config.pebbles do
		put(Props.pebbles(colors.marble), spot[1], spot[2], kit:between(1, 1.4), 180, true)
	end
	for index, spot in config.starfish do
		put(starfish(colors.coral[(index - 1) % 4 + 1]), spot[1], spot[2], kit:between(1.1, 1.5), 180, true)
	end
end

----- Degraus -----

local function temple(colors: any): { Kit.Piece }
	local marble, stone, gold = colors.marble, colors.stone, colors.gold
	local pieces = {
		piece(15, 6, 8, 0, -1.6, 0.4, stone),
		piece(13.4, 0.7, 7.4, 0, 1.7, 0.6, lighter(stone, 0.25)),
		piece(12.4, 0.7, 6.8, 0, 2.3, 0.8, marble),
		piece(8, 6.4, 0.6, 0, 5.8, 3, darker(stone, 0.55)),
		piece(3, 5.2, 0.4, 0, 5.2, 2.6, colors.cyan, { neon = true }),
		piece(13.4, 1.2, 6.8, 0, 9.4, 0.8, marble),
		piece(13.6, 0.5, 7, 0, 10.2, 0.8, gold),
		piece(8, 3.4, 7.4, -3.75, 12.1, 0.8, colors.roof, { shape = "Wedge", turn = Vector3.new(0, 90, 0) }),
		piece(8, 3.4, 7.4, 3.75, 12.1, 0.8, colors.roof, { shape = "Wedge", turn = Vector3.new(0, -90, 0) }),
		-- Frontão claro, um pouco à frente do telhado.
		piece(0.5, 2.3, 5, -2.5, 11.6, -3.2, marble, { shape = "Wedge", turn = Vector3.new(0, 90, 0) }),
		piece(0.5, 2.3, 5, 2.5, 11.6, -3.2, marble, { shape = "Wedge", turn = Vector3.new(0, -90, 0) }),
		-- Tridente.
		piece(0.5, 4.5, 0.5, 0, 15.6, 0.4, gold),
		piece(3, 0.5, 0.5, 0, 16.4, 0.4, gold),
		piece(0.5, 1.8, 0.5, -1.3, 17.2, 0.4, gold),
		piece(0.5, 1.8, 0.5, 1.3, 17.2, 0.4, gold),
	}
	for index = 0, 3 do
		local x = -5.25 + index * 3.5
		table.insert(pieces, piece(6.2, 1.2, 1.2, x, 5.7, -1.7, marble, { shape = "Cylinder", turn = UPRIGHT }))
		table.insert(pieces, piece(1.7, 0.6, 1.7, x, 8.5, -1.7, gold))
	end
	return pieces
end

local function ruin(colors: any): { Kit.Piece }
	local marble = colors.marble
	return {
		piece(7.2, 1.3, 1.3, -3.2, 2.6, 0, marble, { shape = "Cylinder", turn = UPRIGHT }),
		piece(7.2, 1.3, 1.3, 0.6, 2.6, 0, marble, { shape = "Cylinder", turn = UPRIGHT }),
		piece(4.4, 1.3, 1.3, 3.8, 1.2, 0.3, lighter(colors.stone, 0.4), { shape = "Cylinder", turn = Vector3.new(0, 0, 84) }),
		piece(6, 1.1, 1.8, -1.3, 6.7, 0, colors.roof, { turn = Vector3.new(0, 0, -3) }),
		piece(1.9, 0.6, 1.9, -3.2, 5.9, 0, colors.gold),
		piece(1.9, 0.6, 1.9, 0.6, 5.9, 0, colors.gold),
	}
end

local function buildLedges(kit: Kit.Kit, config: any)
	local colors = config.colors
	for _, side in SIDES do
		for _, z in config.temples do
			local at = kit:ledge(side, 1, z, 4, 15)
			kit:build(temple(colors), at)
			kit:light(at * CFrame.new(0, 5, -1), colors.cyan, 22, 1.6, true)
		end
		for _, z in config.ruins do
			kit:build(ruin(colors), kit:ledge(side, 2, z, 3, 8) * CFrame.Angles(0, math.rad(kit:between(-10, 10)), 0), 1.15)
		end
		for _, spot in config.ledgeCrystals do
			local at2 = kit:ledge(side, spot.tier, spot.z, 3, 4)
			kit:build(Props.crystal(colors.crystal, colors.cyan, kit:between(5.5, 8), true), at2 * CFrame.new(0, -0.6, 0))
		end
		-- Corais na beira do primeiro degrau.
		for index, z in config.ledgeCorals do
			kit:build(tubeCoral(kit, colors.coral[(index + side) % 4 + 1], colors.magenta), kit:ledge(side, 1, z, 2.5, 4) * CFrame.new(0, -0.4, 0), 1.1, true)
		end
		for _, z in if side == -1 then config.hangingLeft else config.hangingRight do
			local top = kit:ground(side * 86, z) + 0.3
			kit:build(Props.hanging(kit:pick(colors.weed), kit:between(4.5, 7.5)), kit:at(side * 83.3, top, z, side * 90), 1.25)
		end
		for _, z in config.hangingHigh do
			local top = kit:ground(side * 92.5, z) + 0.3
			kit:build(Props.hanging(kit:pick(colors.weed), kit:between(5, 8)), kit:at(side * 89.2, top, z, side * 90), 1.25)
		end
	end
end

----- Golfinhos -----

local function dolphin(config: any): Kit.Design
	local body = config.body
	return {
		pieces = {
			piece(1.7, 1.9, 3, 0, 0, 0, body),
			piece(1.35, 1.5, 1.7, 0, -0.05, -2.1, lighter(body, 0.08)),
			piece(0.7, 0.5, 1.3, 0, -0.35, -3.4, lighter(body, 0.16)),
			piece(1.4, 0.4, 4, 0, -0.85, -0.7, config.belly),
			piece(0.3, 1.4, 1.6, 0, 1.5, 0.3, darker(body, 0.15), { shape = "Wedge" }),
			piece(1.7, 0.2, 0.9, -1.4, -0.6, -0.7, darker(body, 0.15), { joint = "left", turn = Vector3.new(0, 25, 0) }),
			piece(1.7, 0.2, 0.9, 1.4, -0.6, -0.7, darker(body, 0.15), { joint = "right", turn = Vector3.new(0, -25, 0) }),
			piece(1.1, 1.25, 2.2, 0, 0, 2.3, body, { joint = "tail" }),
			piece(3.2, 0.28, 1.2, 0, 0, 3.8, darker(body, 0.15), { joint = "fluke" }),
			piece(1.45, 0.3, 0.3, 0, 0.1, -2.35, DARK),
			piece(1.78, 0.25, 2.6, 0, 0.1, 0, config.stripe, { neon = true }),
		},
		joints = {
			left = { pivot = Vector3.new(-0.8, -0.6, -0.7) },
			right = { pivot = Vector3.new(0.8, -0.6, -0.7) },
			tail = { pivot = Vector3.new(0, 0, 1.3) },
			fluke = { pivot = Vector3.new(0, 0, 3.3), parent = "tail" },
		},
	}
end

local DOLPHIN_SWINGS: { Behaviors.Swing } = {
	{ joint = "tail", turn = Vector3.new(20, 0, 0), rate = 1.8 },
	{ joint = "fluke", turn = Vector3.new(26, 0, 0), rate = 1.8, phase = -0.18 },
	{ joint = "left", turn = Vector3.new(0, 0, 14), rate = 0.9, rest = Vector3.new(0, 0, 18) },
	{ joint = "right", turn = Vector3.new(0, 0, -14), rate = 0.9, rest = Vector3.new(0, 0, -18) },
}

type Diver = { rig: Kit.Rig, trail: Trail }
type Jump = {
	diver: Diver,
	from: Vector3,
	to: Vector3,
	height: number,
	seconds: number,
	startsAt: number,
	power: number, -- 2 é uma parábola; mais que isso, o salto sobe de pé e fica mais tempo no alto
	turns: number, -- piruetas no alto
	stage: "under" | "air" | "down",
}
type Splash = (position: Vector3, strength: number) -> ()

local function createSplash(kit: Kit.Kit, colors: any): Splash
	local pairsOf: { { ParticleEmitter } } = {}
	local fade = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.3), NumberSequenceKeypoint.new(1, 1) })
	for _ = 1, 3 do
		table.insert(pairsOf, {
			kit:emitter(kit:at(0, 0.3, 0), Vector3.new(3, 0.2, 3), {
				Texture = "rbxasset://textures/whiteCircle.png",
				Color = ColorSequence.new(WHITE, colors.shine),
				Size = NumberSequence.new(0.7, 0.2),
				Transparency = fade,
				Lifetime = NumberRange.new(0.7, 1.2),
				Speed = NumberRange.new(14, 28),
				SpreadAngle = Vector2.new(28, 28),
				Acceleration = Vector3.new(0, -46, 0),
				LightEmission = 0.3,
			}),
			-- Onda que se abre na água.
			kit:emitter(kit:at(0, 0.35, 0), Vector3.one * 0.2, {
				Texture = "rbxasset://textures/whiteCircle.png",
				Color = ColorSequence.new(WHITE),
				Size = NumberSequence.new(2, 12),
				Transparency = NumberSequence.new(0.45, 1),
				Lifetime = NumberRange.new(0.9),
				Speed = NumberRange.new(0.05),
				SpreadAngle = Vector2.zero,
				Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
			}),
		})
	end
	local turn = 0
	return function(position, strength)
		turn = turn % #pairsOf + 1
		for index, emitter in pairsOf[turn] do
			(emitter.Parent :: BasePart).CFrame = CFrame.new(position.X, position.Y + 0.25 + index * 0.05, position.Z)
			emitter:Emit(if index == 1 then math.round(32 * strength) else 1)
		end
	end
end

local function poseJump(jump: Jump, time: number, splash: Splash)
	local progress = (time - jump.startsAt) / jump.seconds
	local rig = jump.diver.rig
	if progress < 0 then
		return
	end
	local function spot(share: number): Vector3
		local rise = 1 - math.abs(2 * share - 1) ^ jump.power
		return jump.from:Lerp(jump.to, share) + Vector3.yAxis * ((jump.height + DIVE) * rise - DIVE)
	end
	local here = spot(progress)
	local water = jump.from.Y
	if jump.stage == "under" and here.Y > water - 1.5 then
		jump.stage = "air"
		splash(Vector3.new(here.X, water, here.Z), 1)
	elseif jump.stage == "air" and progress > 0.5 and here.Y < water + 2 then
		jump.stage = "down"
		splash(Vector3.new(here.X, water, here.Z), 1.4)
	end
	local twist = math.clamp((progress - 0.3) / 0.4, 0, 1)
	twist = twist * twist * (3 - 2 * twist) * jump.turns * math.pi * 2
	rig.pose(CFrame.lookAt(here, spot(progress + 0.015)) * CFrame.Angles(0, 0, twist), Behaviors.swing(DOLPHIN_SWINGS, time))
end

local function buildDolphins(kit: Kit.Kit, config: any, pools: { any }, splash: Splash)
	local common, wow = config.common, config.wow
	local divers: { Diver } = {}
	for index = 1, config.count do
		local rig = kit:rig(dolphin(config), config.size * (0.94 + index % 3 * 0.06))
		local body = rig.parts[1]
		local trail = Instance.new("Trail")
		for name, y in { Attachment0 = 0.7, Attachment1 = -0.7 } do
			local attachment = Instance.new("Attachment")
			attachment.Position = Vector3.new(0, y, 2)
			attachment.Parent = body;
			(trail :: any)[name] = attachment
		end
		local color = wow.trails[(index - 1) % #wow.trails + 1]
		trail.Color = ColorSequence.new(color)
		trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.2), NumberSequenceKeypoint.new(1, 1) })
		trail.WidthScale = NumberSequence.new(1, 0.2)
		trail.Lifetime = wow.trail
		trail.LightEmission = 0.1
		trail.FaceCamera = true
		trail.Enabled = false
		trail.Parent = body
		table.insert(divers, { rig = rig, trail = trail })
	end

	local jumps: { Jump } = {}
	local nextJump: number, nextWow: number = 0, 0
	local forward, sides, crossings = true, 0, 0
	local function between(range: { number }): number
		return kit:between(range[1], range[2])
	end
	local function finish(jump: Jump)
		jump.diver.trail.Enabled = false
		jump.diver.trail:Clear()
		jump.diver.rig.hide()
	end
	local function add(index: number, from: Vector3, to: Vector3, options: any, time: number, power: number, turns: number)
		table.insert(jumps, {
			diver = divers[index],
			from = from,
			to = to,
			height = options.height,
			seconds = options.seconds,
			startsAt = time + (index - 1) * options.gap,
			power = power,
			turns = turns,
			stage = "under" :: "under",
		})
	end
	local function jumpAlongSide(time: number)
		local route = common.routes[sides % #common.routes + 1]
		local first, second = pools[route[1]], pools[route[2]]
		for index = 1, common.together do
			local x = first.x - 8.5 + (index - 1) * 5
			local from = kit:at(x, WATER, first.z + 3).Position
			local to = kit:at(x, WATER, second.z - 3).Position
			if not forward then
				from, to = to, from
			end
			add(index, from, to, common, time, 2, 0)
		end
		-- Vai e volta em cada rota.
		if not forward then
			sides += 1
		end
		forward = not forward
	end
	local function jumpOverCorridor(time: number)
		local route = wow.routes[crossings % #wow.routes + 1]
		crossings += 1
		local first, last = pools[route[1]], pools[route[2]]
		for index = 1, #divers do
			local lane = index - (#divers + 1) / 2
			local from = kit:at(first.x - 11, WATER, first.z - lane * 3).Position
			local to = kit:at(last.x + 8.5, WATER, last.z - lane * 2.4).Position
			add(index, from, to, wow, time, 4.2, 1)
		end
	end

	kit:onSleep(function()
		for _, jump in jumps do
			finish(jump)
		end
		table.clear(jumps)
		nextJump, nextWow = 0, 0
	end)
	kit:move(nil, function(_, context)
		local time = context.time
		if nextWow == 0 then
			nextJump, nextWow = time + 1, time + between(wow.every) / 2
		end
		if #jumps == 0 then
			if time > nextWow then
				jumpOverCorridor(time)
				nextWow = time + between(wow.every)
			elseif time > nextJump then
				jumpAlongSide(time)
			end
		end
		for index = #jumps, 1, -1 do
			local jump = jumps[index]
			if time - jump.startsAt >= jump.seconds then
				-- O rastro do salto grande some antes de o golfinho sair dali.
				if jump.turns == 0 or time - jump.startsAt > jump.seconds + wow.trail then
					finish(jump)
					table.remove(jumps, index)
					nextJump = time + between(common.every)
				end
			else
				poseJump(jump, time, splash)
				if jump.turns > 0 then
					jump.diver.trail.Enabled = jump.stage == "air"
				end
			end
		end
	end)
end

----- Águas-vivas -----

local TENTACLES = 4

-- O sino: por fora, plástico que pega sombra; por dentro, a luz.
local function bell(kind: any): { Kit.Piece }
	local color = kind.color
	return {
		piece(2.8, 0.8, 2.8, 0, 2, 0, lighter(color, 0.2), { joint = "bell" }),
		piece(4, 1.6, 4, 0, 0.9, 0, color, { alpha = 0.25, joint = "bell" }),
		piece(2.7, 1.2, 2.7, 0, 0.8, 0, kind.core, { neon = true, joint = "bell" }),
		piece(3.9, 0.5, 3.9, 0, -0.05, 0, color, { neon = true, turn = Vector3.new(0, 45, 0) }),
	}
end

local function jellyfish(kind: any): Kit.Design
	local color = kind.color
	local pieces = bell(kind)
	table.insert(pieces, piece(0.8, 2.4, 0.8, 0, -1.3, 0, kind.core, { neon = true, joint = "heart" }))
	table.insert(pieces, piece(0.5, 2.6, 0.5, 0, -3.6, 0, darker(color, 0.15), { neon = true, joint = "heartTip" }))
	local joints: { [string]: Kit.Joint } = {
		bell = { pivot = Vector3.zero },
		heart = { pivot = Vector3.new(0, -0.2, 0) },
		heartTip = { pivot = Vector3.new(0, -2.4, 0), parent = "heart" },
	}
	for index = 1, TENTACLES do
		local angle = (index - 0.5) * math.pi / 2
		local x, z = math.sin(angle) * 2.2, math.cos(angle) * 2.2
		local length = if index % 2 == 0 then 5.6 else 4
		table.insert(pieces, piece(0.36, length, 0.36, x, -0.2 - length / 2, z, if index % 2 == 0 then color else darker(color, 0.4), { neon = true, joint = `arm{index}` }))
		joints[`arm{index}`] = { pivot = Vector3.new(x, -0.2, z) }
	end
	return { pieces = pieces, joints = joints }
end

local function giantJellyfish(kind: any): Kit.Design
	local color = kind.color
	local pieces = bell(kind)
	local joints: { [string]: Kit.Joint } = { bell = { pivot = Vector3.zero } }
	for index = 1, TENTACLES do
		local angle = (index - 0.5) * math.pi / 2
		local x, z = math.sin(angle) * 2, math.cos(angle) * 2
		table.insert(pieces, piece(0.6, 2.2, 0.6, x, -1.3, z, color, { neon = true, joint = `arm{index}` }))
		table.insert(pieces, piece(0.4, 2.2, 0.4, x, -3.4, z, darker(color, 0.4), { neon = true, joint = `tip{index}` }))
		joints[`arm{index}`] = { pivot = Vector3.new(x, -0.2, z) }
		joints[`tip{index}`] = { pivot = Vector3.new(x, -2.35, z), parent = `arm{index}` }
	end
	return { pieces = pieces, joints = joints }
end

-- Aperta o sino e sobe, relaxa e desce. Os tentáculos seguem com atraso.
local function drift(kit: Kit.Kit, rig: Kit.Rig, home: CFrame, options: { rate: number, bob: number, sway: number, flee: number, giant: boolean })
	local phase = kit:between(0, 20)
	local lift = 0
	kit:move(rig, function(dt, context)
		local time = context.time + phase
		local beat = time * options.rate * math.pi * 2
		local near = options.flee > 0 and (context.player - rig.cframe.Position).Magnitude < options.flee
		lift += ((if near then 5 else 0) - lift) * math.min(dt * 2, 1)
		local squeeze = math.sin(beat)
		local joints: { [string]: CFrame } = {
			bell = CFrame.new(0, squeeze * 0.22, 0),
			heart = CFrame.Angles(math.sin(beat - 0.8) * 0.12, 0, math.cos(time * 0.7) * 0.14),
			heartTip = CFrame.Angles(math.sin(beat - 1.8) * 0.25, 0, math.cos(time * 0.7 - 0.8) * 0.2),
		}
		for index = 1, TENTACLES do
			local angle = (index - 0.5) * math.pi / 2
			local open = math.rad(4) + math.sin(beat - 1 - index * 0.25) * math.rad(11)
			-- Gira para fora do sino, qualquer que seja o canto.
			local axis = Vector3.new(-math.cos(angle), 0, math.sin(angle))
			joints[`arm{index}`] = CFrame.fromAxisAngle(axis, open)
			if options.giant then
				joints[`tip{index}`] = CFrame.fromAxisAngle(axis, math.sin(beat - 2.2 - index * 0.25) * math.rad(18))
			end
		end
		local offset = Vector3.new(
			math.sin(time * 0.31) * options.sway,
			math.sin(beat - 0.9) * options.bob + lift,
			math.cos(time * 0.23) * options.sway
		)
		rig.pose((home + offset) * CFrame.Angles(math.sin(time * 0.5) * 0.08, time * 0.12, math.cos(time * 0.4) * 0.08), joints)
	end)
end

local function buildJellyfish(kit: Kit.Kit, config: any)
	local function glow(rig: Kit.Rig)
		for _, part in rig.parts do
			if part.Material == Enum.Material.Neon then
				kit:nightGlow({ part }, part.Color, lighter(part.Color, 0.2))
			end
		end
	end
	for _, item in config.list do
		local kind = config.kinds[item.kind]
		local rig = kit:rig(jellyfish(kind), item.size)
		glow(rig)
		drift(kit, rig, kit:at(item.x, item.y, item.z), {
			rate = config.rate * kit:between(0.85, 1.15),
			bob = 0.9 * item.size,
			sway = 2,
			flee = config.flee,
			giant = false,
		})
	end
	local giant = config.giant
	for index, side in SIDES do
		local kind = config.kinds[if side == 1 then 1 else 2]
		local rig = kit:rig(giantJellyfish(kind), giant.size * (0.97 + index * 0.02))
		glow(rig)
		local home = kit:at(side * giant.x, giant.y, giant.z)
		drift(kit, rig, home, { rate = 0.18, bob = 2.5, sway = 1.5, flee = 0, giant = true })
		kit:light(home * CFrame.new(-side * 5, -4, 0), kind.color, 34, 2, true)
	end
end

----- Peixes e outros bichos -----

local function fish(color: Color3, stripe: Color3): Kit.Design
	return {
		pieces = {
			piece(0.7, 1.3, 1.9, 0, 0, 0, color),
			piece(0.76, 1.34, 0.45, 0, 0, -0.3, stripe),
			piece(0.25, 1.3, 1, 0, 0, 1.3, lighter(color, 0.2), { shape = "Wedge", joint = "tail" }),
		},
		joints = { tail = { pivot = Vector3.new(0, 0, 0.9) } },
	}
end

-- O cardume segue um circuito e se abre em volta de quem chega perto.
local function buildSchool(kit: Kit.Kit, school: any, config: any)
	local side, near, far = school.side, school.near, school.far
	local function spot(x: number, y: number, z: number): Vector3
		return kit:at(side * x, y, z).Position
	end
	local middle = (far + near) / 2
	local path = Path.new({ spot(71, 5, near), spot(77, 8, middle), spot(71, 6, far), spot(74, 9, far + 4), spot(70, 4, middle), spot(76, 7, near - 4) }, true)
	local members = {}
	for index = 1, school.count do
		table.insert(members, {
			rig = kit:rig(fish(school.color, school.stripe), kit:between(0.95, 1.35)),
			lag = index * 1.7,
			offset = Vector3.new(kit:between(-2, 2), kit:between(-1.6, 1.6), kit:between(-1, 1)),
			push = Vector3.zero,
		})
	end
	local travelled = 0
	kit:move(members[1].rig, function(dt, context)
		travelled = (travelled + config.speed * dt) % path.length
		for index, member in members do
			local at = path.at(travelled - member.lag) * CFrame.new(member.offset)
			local away = at.Position - context.player
			local wanted = Vector3.zero
			if away.Magnitude < config.scare and away.Magnitude > 0.1 then
				wanted = (away.Unit + Vector3.yAxis * 0.5) * (config.scare - away.Magnitude)
			end
			member.push += (wanted - member.push) * math.min(dt * 6, 1)
			local wag = math.sin(context.time * 13 + index)
			member.rig.pose(at + member.push + Vector3.yAxis * math.sin(context.time * 1.6 + index) * 0.4, {
				tail = CFrame.Angles(0, wag * 0.5, 0),
			})
		end
	end)
end

local function gull(): Kit.Design
	local white, gray, tip = Color3.fromRGB(248, 250, 252), Color3.fromRGB(168, 184, 208), Color3.fromRGB(46, 52, 70)
	local pieces = {
		piece(0.9, 0.85, 3, 0, 0, 0.2, white),
		piece(0.8, 0.8, 0.9, 0, 0.3, -1.6, white),
		piece(0.35, 0.3, 0.8, 0, 0.2, -2.3, Color3.fromRGB(255, 178, 30)),
	}
	local joints: { [string]: Kit.Joint } = {}
	for _, side in SIDES do
		local inner, outer = `wing{side}`, `tip{side}`
		table.insert(pieces, piece(2, 0.18, 1.3, side * 1.35, 0.2, -0.1, gray, { joint = inner }))
		table.insert(pieces, piece(1.9, 0.15, 0.95, side * 3.2, 0.2, 0.15, tip, { joint = outer, turn = Vector3.new(0, -side * 14, 0) }))
		joints[inner] = { pivot = Vector3.new(side * 0.4, 0.2, 0) }
		joints[outer] = { pivot = Vector3.new(side * 2.3, 0.2, 0), parent = inner }
	end
	return { pieces = pieces, joints = joints }
end

local function buildGulls(kit: Kit.Kit, config: any)
	local swings: { Behaviors.Swing } = {
		{ joint = "wing-1", turn = Vector3.new(0, 0, -30), rate = 1.5, rest = Vector3.new(0, 0, -8) },
		{ joint = "wing1", turn = Vector3.new(0, 0, 30), rate = 1.5, rest = Vector3.new(0, 0, 8) },
		{ joint = "tip-1", turn = Vector3.new(0, 0, -24), rate = 1.5, phase = -0.15, rest = Vector3.new(0, 0, 14) },
		{ joint = "tip1", turn = Vector3.new(0, 0, 24), rate = 1.5, phase = -0.15, rest = Vector3.new(0, 0, -14) },
	}
	for index = 1, config.count do
		local y = 27 + index * 3
		local width, far = 72 - index * 3, -138 + index * 3
		local points = {
			Vector3.new(-width, y, -20),
			Vector3.new(-width - 3, if index == 1 then 4 else y + 3, -31), -- a primeira mergulha na poça
			Vector3.new(-width, y + 2, -100),
			Vector3.new(-20, y - 2, far),
			Vector3.new(width - 8, y + 3, far + 4),
			Vector3.new(width, y, -72),
			Vector3.new(26, y + 4, -14),
		}
		for point, position in points do
			points[point] = kit:at(position.X, position.Y, position.Z).Position
		end
		Behaviors.circuit(kit, kit:rig(gull(), config.size), {
			points = points,
			speed = config.speed * kit:between(0.9, 1.1),
			start = index / config.count,
			swings = swings,
			glide = 0.55,
			bank = 32,
			bob = 0.4,
		})
	end
end

local function turtle(): Kit.Design
	local shell, plate, skin = Color3.fromRGB(34, 128, 78), Color3.fromRGB(150, 206, 84), Color3.fromRGB(120, 196, 140)
	return {
		pieces = {
			piece(3.4, 0.8, 4, 0, 0, 0, shell),
			piece(2.5, 0.7, 3, 0, 0.7, 0.1, lighter(shell, 0.12)),
			piece(1.3, 0.3, 1.6, 0, 1.1, 0.1, plate),
			piece(3, 0.4, 3.5, 0, -0.5, 0, Color3.fromRGB(240, 226, 160)),
			piece(1.2, 1.1, 1.4, 0, 0.1, -2.7, skin, { joint = "head" }),
			piece(1.26, 0.3, 0.3, 0, 0.3, -3, DARK, { joint = "head" }),
			piece(3.2, 0.3, 1.2, -2.8, -0.1, -1, skin, { joint = "left", turn = Vector3.new(0, 28, 0) }),
			piece(3.2, 0.3, 1.2, 2.8, -0.1, -1, skin, { joint = "right", turn = Vector3.new(0, -28, 0) }),
			piece(1.5, 0.3, 0.9, -1.7, -0.1, 2, skin, { joint = "backLeft", turn = Vector3.new(0, 45, 0) }),
			piece(1.5, 0.3, 0.9, 1.7, -0.1, 2, skin, { joint = "backRight", turn = Vector3.new(0, -45, 0) }),
		},
		joints = {
			head = { pivot = Vector3.new(0, 0, -2) },
			left = { pivot = Vector3.new(-1.5, 0, -1) },
			right = { pivot = Vector3.new(1.5, 0, -1) },
			backLeft = { pivot = Vector3.new(-1.2, 0, 1.6) },
			backRight = { pivot = Vector3.new(1.2, 0, 1.6) },
		},
	}
end

local function buildTurtles(kit: Kit.Kit, config: any)
	local swings: { Behaviors.Swing } = {
		{ joint = "head", turn = Vector3.new(6, 12, 0), rate = 0.17 },
		{ joint = "left", turn = Vector3.new(0, 12, -30), rate = 0.5 },
		{ joint = "right", turn = Vector3.new(0, -12, 30), rate = 0.5 },
		{ joint = "backLeft", turn = Vector3.new(0, 0, -16), rate = 0.5, phase = 0.4 },
		{ joint = "backRight", turn = Vector3.new(0, 0, 16), rate = 0.5, phase = 0.4 },
	}
	-- Uma cruza o meio, à vista de quem chega; as outras rondam as paredes.
	for index, loop in {
		{ x = -3, y = 17, z = -85, width = 42, depth = 36 },
		{ x = -77, y = 23, z = -45, width = 4, depth = 34 },
		{ x = 77, y = 23, z = -100, width = 4, depth = 34 },
	} do
		local points = {}
		for step = 0, 5 do
			local angle = step * math.pi / 3
			table.insert(points, kit:at(loop.x + math.cos(angle) * loop.width, loop.y + math.sin(angle * 2) * 1.5, loop.z + math.sin(angle) * loop.depth).Position)
		end
		Behaviors.circuit(kit, kit:rig(turtle(), config.size * (1.15 - index * 0.1)), {
			points = points,
			speed = config.speed,
			start = index * 0.36,
			swings = swings,
			bank = 14,
			bob = 0.6,
		})
	end
end

local function puffer(): Kit.Design
	local yellow = Color3.fromRGB(255, 206, 50)
	local spike = Color3.fromRGB(240, 130, 30)
	return {
		pieces = {
			piece(1.9, 1.9, 1.9, 0, 0, 0, yellow, { shape = "Ball" }),
			piece(1.2, 1.2, 1.2, 0, 0, 0, spike, { turn = Vector3.new(45, 0, 45) }),
			piece(1.2, 1.2, 1.2, 0, 0, 0, spike, { turn = Vector3.new(0, 45, 45) }),
			piece(0.6, 0.6, 0.6, -0.55, 0.3, -0.68, DARK, { shape = "Ball", joint = "face" }),
			piece(0.6, 0.6, 0.6, 0.55, 0.3, -0.68, DARK, { shape = "Ball", joint = "face" }),
			piece(0.25, 1, 1, 0, 0, 1.3, spike, { shape = "Wedge", joint = "tail" }),
			piece(2.9, 0.2, 0.6, 0, -0.1, 0.1, spike, { joint = "fins" }),
		},
		joints = {
			face = { pivot = Vector3.zero },
			tail = { pivot = Vector3.new(0, 0, 0.9) },
			fins = { pivot = Vector3.new(0, -0.1, 0.1) },
		},
	}
end

local function buildPuffers(kit: Kit.Kit, config: any)
	for index, item in config.list do
		local rig = kit:rig(puffer(), 1.3)
		local home = kit:at(item.x, item.y, item.z)
		local bodySize, spikeSize = rig.parts[1].Size, rig.parts[2].Size
		local puff, shown = 0, 0
		kit:move(rig, function(dt, context)
			local time = context.time + index * 3
			local near = (context.player - rig.cframe.Position).Magnitude < config.scare
			puff += ((if near then 1 else 0) - puff) * math.min(dt * (if near then 14 else 1.2), 1)
			if math.abs(puff - shown) > 0.02 then
				shown = puff
				rig.parts[1].Size = bodySize * (1 + puff * 0.8)
				rig.parts[2].Size = spikeSize * (1 + puff)
				rig.parts[3].Size = spikeSize * (1 + puff)
			end
			local offset = Vector3.new(math.sin(time * 0.5) * 2, math.sin(time * 1.3) * 0.5 + puff * 3, math.cos(time * 0.4) * 2.5)
			rig.pose((home + offset) * CFrame.Angles(0, time * 0.35 + puff * 2, math.sin(time) * 0.08), {
				face = CFrame.new(0, puff * 0.4, -puff * 0.95),
				tail = CFrame.new(0, 0, puff) * CFrame.Angles(0, math.sin(time * 9) * 0.5, 0),
				fins = CFrame.Angles(math.sin(time * 12) * 0.5, 0, 0),
			})
		end)
	end
end

local function manta(glow: Color3): Kit.Design
	local top = Color3.fromRGB(34, 66, 140)
	local pieces = {
		piece(2.6, 0.9, 4.4, 0, 0, 0, top),
		piece(1.7, 0.3, 3, 0, -0.45, -0.2, glow, { neon = true }),
		piece(0.35, 0.3, 3, 0, 0, 3.6, darker(top, 0.2), { joint = "tail" }),
		piece(0.22, 0.22, 2.8, 0, 0, 6.3, darker(top, 0.2), { joint = "tailTip" }),
	}
	local joints: { [string]: Kit.Joint } = {
		tail = { pivot = Vector3.new(0, 0, 2.2) },
		tailTip = { pivot = Vector3.new(0, 0, 5), parent = "tail" },
	}
	for _, side in SIDES do
		table.insert(pieces, piece(0.4, 0.4, 1.3, side * 0.95, -0.05, -2.7, lighter(top, 0.25), { turn = Vector3.new(0, side * 10, 0) }))
		local parent: string? = nil
		for index, width in { 3.8, 2.8, 1.5 } do
			local name = `wing{side * index}`
			local x = 0.35 + index * 1.45
			table.insert(pieces, piece(1.7, 0.7 - index * 0.13, width, side * x, 0, -0.5 + index * 0.35, lighter(top, index * 0.08), { joint = name }))
			joints[name] = { pivot = Vector3.new(side * (x - 0.75), 0, 0), parent = parent }
			parent = name
		end
	end
	return { pieces = pieces, joints = joints }
end

local function buildManta(kit: Kit.Kit, config: any, glow: Color3)
	local swings: { Behaviors.Swing } = {
		{ joint = "tail", turn = Vector3.new(5, 8, 0), rate = 0.35 },
		{ joint = "tailTip", turn = Vector3.new(6, 12, 0), rate = 0.35, phase = -0.2 },
	}
	for _, side in SIDES do
		for index = 1, 3 do
			table.insert(swings, { joint = `wing{side * index}`, turn = Vector3.new(0, 0, side * 14), rate = 0.45, phase = -index * 0.1 })
		end
	end
	local points = {}
	for step = 0, 7 do
		local angle = step * math.pi / 4
		points[step + 1] = kit:at(math.sin(angle) * 50, 31 + math.cos(angle) * 2, -98 + math.sin(angle * 2) * 24).Position
	end
	Behaviors.circuit(kit, kit:rig(manta(glow), config.size), {
		points = points,
		speed = config.speed,
		swings = swings,
		bank = 26,
		bob = 0.5,
	})
end

----- Partículas -----

local function buildParticles(kit: Kit.Kit, config: any)
	local rates = config.bubbles
	local fading = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, 0.35),
		NumberSequenceKeypoint.new(0.85, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	local function bubbles(cframe: CFrame, size: Vector3, rate: number, large: number, life: number)
		kit:emitter(cframe, size, {
			Texture = "rbxasset://textures/whiteCircle.png",
			Color = ColorSequence.new(Color3.fromRGB(190, 245, 255)),
			Size = NumberSequence.new(large * 0.6, large),
			Transparency = fading,
			Lifetime = NumberRange.new(life * 0.8, life),
			Speed = NumberRange.new(2.5, 5),
			SpreadAngle = Vector2.new(14, 14),
			Rate = rate,
			LightEmission = 0.4,
		})
	end
	bubbles(kit:at(0, 0.5, -Kit.length / 2), Vector3.new(162, 1, 140), rates.region, 0.45, 6)
	for _, pool in config.pools do
		bubbles(kit:at(pool.x, 0.3, pool.z), Vector3.new(pool.width * 0.7, 0.2, pool.depth * 0.7), rates.pool, 0.4, 3)
	end
	for _, side in SIDES do
		kit:emitter(kit:at(side * 85, 14, -Kit.length / 2), Vector3.new(14, 12, 138), {
			Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(Color3.fromRGB(120, 240, 255)),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.7), NumberSequenceKeypoint.new(1, 0) }),
			Lifetime = NumberRange.new(1.5, 2.2),
			Speed = NumberRange.new(0, 0.4),
			Rate = rates.sparkles,
			LightEmission = 1,
		})
	end
end

function Atlantis.build(kit: Kit.Kit, config: any)
	local colors = config.colors
	buildFloor(kit, config)
	for _, pool in config.pools do
		buildPool(kit, colors, pool)
		if pool.fall then
			buildWaterfall(kit, colors, math.sign(pool.x), pool)
		end
	end
	buildPortals(kit, colors)
	Arches.atlantis(kit, colors, -5)
	kit:stretches(config, function(part, spots)
		buildFoot(part, spots)
		buildLedges(part, spots)
		part:animals(buildJellyfish, spots.jellyfish)
		part:animals(buildPuffers, spots.puffers)
	end)

	kit:animals(buildDolphins, config.dolphins, config.pools, createSplash(kit, colors))
	for _, school in config.fish.schools do
		kit:animals(buildSchool, school, config.fish)
	end
	kit:animals(buildGulls, config.gulls)
	kit:animals(buildTurtles, config.turtles)
	kit:animals(buildManta, config.manta, colors.cyan)
	buildParticles(kit, config)
end

return Atlantis
