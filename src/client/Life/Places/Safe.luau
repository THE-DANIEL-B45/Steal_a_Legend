--!strict
-- Zona segura. As quantidades, cores e velocidades ficam em Config/Places/Safe.
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Behaviors = require(script.Parent.Parent:WaitForChild("Behaviors"))
local Path = require(script.Parent.Parent:WaitForChild("Path"))
local Props = require(script.Parent.Parent:WaitForChild("Props"))

local piece = Kit.piece
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new()
local FLAT = Vector3.new(1, 0, 1)
local UPRIGHT = Vector3.new(0, 0, 90) -- cilindro em pé
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local DOT = "rbxasset://textures/whiteCircle.png"
local FIRE = "rbxasset://textures/particles/fire_main.dds"

type Circle = { position: Vector3, radius: number, bush: boolean? }
type Bush = { position: Vector3, taken: boolean }

local Safe = {}

local random = Random.new() -- só para os bichos: cada cliente vê o seu

local function rad(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local function between(range: { number }): number
	return random:NextNumber(range[1], range[2])
end

local function disc(diameter: number, top: number, color: Color3, x: number?, z: number?): Kit.Piece
	return piece(0.3, diameter, diameter, x or 0, top - 0.15, z or 0, color, { shape = "Cylinder", turn = UPRIGHT, shadow = false })
end

local function pillar(diameter: number, height: number, x: number, y: number, z: number, color: Color3): Kit.Piece
	return piece(height, diameter, diameter, x, y, z, color, { shape = "Cylinder", turn = UPRIGHT })
end

local function fade(): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.1),
		NumberSequenceKeypoint.new(0.7, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
end

local function headingTo(offset: Vector3): number
	return math.atan2(-offset.X, -offset.Z)
end

local function turnTowards(yaw: number, wanted: number, share: number): number
	local difference = (wanted - yaw + math.pi) % (math.pi * 2) - math.pi
	return yaw + difference * math.min(share, 1)
end

---- Chão ----

local function buildMedallion(kit: Kit.Kit, config: any)
	local colors = config.colors
	local pieces = {
		disc(27, 0.07, colors.shade),
		disc(22.4, 0.12, colors.gold),
		disc(21.4, 0.16, colors.blue),
		disc(9.6, 0.21, colors.gold),
		disc(8.6, 0.25, colors.deepBlue),
	}
	for index = 1, 22 do
		local angle = index / 22 * 360
		local at = rad(0, angle, 0) * CFrame.new(0, 0, -12.35)
		table.insert(pieces, piece(3.2, 0.3, 1.9, at.X, 0, at.Z, kit:pick(colors.slabs), { turn = Vector3.new(0, angle, 0), shadow = false }))
	end
	for index = 1, 8 do
		local angle = index * 45
		local ray = rad(0, angle, 0) * CFrame.new(0, 0, -7)
		table.insert(pieces, piece(1.1, 0.3, 4.4, ray.X, 0.06, ray.Z, colors.gold, { turn = Vector3.new(0, angle, 0), shadow = false }))
		local gem = rad(0, angle + 22.5, 0) * CFrame.new(0, 0, -8.2)
		table.insert(pieces, piece(1.3, 0.3, 1.3, gem.X, 0.06, gem.Z, colors.waterLight, { turn = Vector3.new(0, angle + 67.5, 0), shadow = false }))
	end
	-- O raio de Zeus.
	for _, stroke in { { 0.3, -1.8, -27, 4.2 }, { 0, 0, 105, 3 }, { -0.3, 1.8, -27, 4.2 } } do
		table.insert(pieces, piece(1.2, 0.3, stroke[4], stroke[1], 0.15, stroke[2], colors.flame, { turn = Vector3.new(0, stroke[3], 0), neon = true }))
	end
	local center = kit:at(config.medallion.x, 0, config.medallion.z, 180)
	kit:build(pieces, center)
	kit:emitter(center * CFrame.new(0, 0.6, 0), Vector3.new(22, 0.2, 22), {
		Texture = SPARKLE,
		Color = ColorSequence.new(Color3.fromRGB(255, 214, 90)),
		Size = NumberSequence.new(0.45, 0),
		Transparency = fade(),
		Lifetime = NumberRange.new(2, 3.5),
		Speed = NumberRange.new(0.6, 1.8),
		LightEmission = 1,
		Rate = 8,
	})
end

local function buildSlabs(kit: Kit.Kit, config: any)
	local center = Vector3.new(config.medallion.x, 0, config.medallion.z)
	local function slab(x: number, z: number, width: number, depth: number)
		if (Vector3.new(x, 0, z) - center).Magnitude < 16 then
			return
		end
		local stone = piece(width * kit:between(0.9, 0.99), 0.3, depth * kit:between(0.88, 0.98), 0, 0, 0, kit:pick(config.colors.slabs), { shadow = false })
		kit:build({ stone }, kit:at(x, kit:between(-0.05, 0), z, kit:between(-3, 3)), 1, true)
	end
	local half = config.pathHalfWidth
	-- Da linha segura à frente dos templos; o medalhão abre espaço no meio.
	for row = 0, math.floor((config.rowsZ - 7.2) / 3.6) do
		for column = 0, 4 do
			slab(-half + (column + 0.5 + row % 2 * 0.25) * half / 2.5, 3.6 + row * 3.6, half / 2.5, 3.5)
		end
	end
	-- Do medalhão às fontes.
	for _, side in { -1, 1 } do
		for column = 0, 7 do
			slab(side * (17.5 + column * 8.4), center.Z - 1.8, 8.4, 3.4)
			slab(side * (18.8 + column * 8.4), center.Z + 1.8, 8.4, 3.4)
		end
	end
	local length = 8.4
	for row = 0, 1 do
		local x = -config.rowsEnd + row * length / 2
		while x < config.rowsEnd do
			slab(x, config.rowsZ + row * 3.5, length, 3.4)
			x += length
		end
	end
end

---- Enfeites ----

local function lampPieces(colors: any): { Kit.Piece }
	local pieces = {
		piece(1.9, 0.8, 1.9, 0, 0.4, 0, colors.marble),
		piece(0.65, 8.8, 0.65, 0, 5, 0, colors.bronze),
		piece(5.2, 0.5, 0.5, 0, 8.8, 0, colors.bronze),
		piece(1, 1, 1, 0, 9.8, 0, colors.gold, { turn = Vector3.new(0, 45, 0) }),
	}
	for _, side in { -1, 1 } do
		table.insert(pieces, piece(1.8, 0.4, 1.8, side * 2.3, 8.3, 0, colors.gold))
		table.insert(pieces, piece(1.25, 1.5, 1.25, side * 2.3, 7.35, 0, colors.flame, { neon = true }))
	end
	return pieces
end

-- Os postes acendem um a um, piscando, do corredor para os templos.
local function buildLamps(kit: Kit.Kit, config: any)
	local glass = config.lampGlass
	local lamps: { { glass: { BasePart }, light: PointLight?, threshold: number, litAt: number?, shown: number } } = {}
	for index, spot in config.lamps do
		local cframe = kit:at(spot.x, 0, spot.z)
		local parts = kit:build(lampPieces(config.colors), cframe)
		local light = config.lampLight
		table.insert(lamps, {
			glass = { parts[6], parts[8] },
			light = if spot.light then kit:light(cframe * CFrame.new(0, 7, 0), light.color, light.range, 0) else nil,
			threshold = 0.2 + 0.5 * (index - 1) / #config.lamps,
			shown = -1,
		})
	end
	kit:move(nil, function(_, context)
		for _, lamp in lamps do
			local level = 0
			if context.night > lamp.threshold then
				lamp.litAt = lamp.litAt or context.time
				local lit = context.time - lamp.litAt :: number
				level = if lit < 0.08 then 1 elseif lit < 0.2 then 0.15 elseif lit < 0.27 then 0.8 elseif lit < 0.36 then 0.3 else 1
			else
				lamp.litAt = nil
			end
			if level ~= lamp.shown then
				lamp.shown = level
				for _, part in lamp.glass do
					part.Color = glass.day:Lerp(glass.night, level)
				end
				if lamp.light then
					lamp.light.Brightness = config.lampLight.brightness * level
				end
			end
		end
	end)
end

local function buildGates(kit: Kit.Kit, config: any)
	local colors = config.colors
	for _, side in { -1, 1 } do
		local cframe = kit:at(side * 81, 0, 2.2, 180)
		local pieces = {
			piece(5, 2, 5, 0, 1, 0, colors.shade),
			piece(4.2, 0.8, 4.2, 0, 2.3, 0, colors.gold),
			piece(3.2, 18, 3.2, 0, 11.5, 0, colors.marble),
			piece(0.7, 16, 0.4, -0.95, 11.5, -1.6, colors.shade),
			piece(0.7, 16, 0.4, 0.95, 11.5, -1.6, colors.shade),
			piece(3.6, 0.7, 3.6, 0, 19.2, 0, colors.gold),
			piece(5, 1.6, 5, 0, 21, 0, colors.marble),
			piece(3, 0.8, 3, 0, 22.1, 0, colors.gold),
			piece(4, 1.1, 4, 0, 23, 0, colors.gold, { turn = Vector3.new(0, 45, 0) }),
			piece(1.9, 1.9, 1.9, 0, 24.2, 0, colors.flame, { neon = true, turn = Vector3.new(35, 20, 40) }),
			-- Estandarte do raio
			piece(2.6, 8, 0.25, 0, 13.6, -2, colors.blue),
			piece(1.84, 1.84, 0.25, 0, 9.6, -2, colors.blue, { turn = Vector3.new(0, 0, 45) }),
			piece(3, 0.5, 0.5, 0, 17.7, -2, colors.gold),
			piece(0.6, 2.5, 0.2, 0.2, 15, -2.15, colors.gold, { turn = Vector3.new(0, 0, -27) }),
			piece(0.6, 2.5, 0.2, -0.2, 12.8, -2.15, colors.gold, { turn = Vector3.new(0, 0, -27) }),
			piece(1.9, 0.6, 0.2, 0, 13.9, -2.16, colors.gold, { turn = Vector3.new(0, 0, -16) }),
		}
		kit:build(pieces, cframe)
		kit:light(cframe * CFrame.new(0, 25.5, 0), Color3.fromRGB(255, 150, 50), 24, 1, true)
		kit:emitter(cframe * CFrame.new(0, 24.4, 0), Vector3.new(1.6, 0.4, 1.6), {
			Texture = FIRE,
			Color = ColorSequence.new(Color3.fromRGB(255, 190, 60), Color3.fromRGB(255, 80, 20)),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(0.3, 2.4), NumberSequenceKeypoint.new(1, 0.3) }),
			Transparency = NumberSequence.new(0.2, 1),
			Lifetime = NumberRange.new(0.5, 0.9),
			Speed = NumberRange.new(3, 5),
			Rotation = NumberRange.new(-20, 20),
			LightEmission = 0.8,
			Rate = 16,
		})
	end
end

-- Bacia, duas taças e a água que transborda. As gotas são um rig, em arco sem parar.
local function buildFountain(kit: Kit.Kit, config: any, spot: any)
	local colors = config.colors
	local center = kit:at(spot.x, 0, spot.z)
	local pieces = {
		pillar(12.4, 0.5, 0, 0.25, 0, colors.shade),
		pillar(11, 1.5, 0, 0.75, 0, colors.marble),
		pillar(9.6, 0.4, 0, 1.4, 0, colors.water),
		pillar(1.9, 4, 0, 2.6, 0, colors.marble),
		pillar(5.6, 0.7, 0, 4.3, 0, colors.marble),
		pillar(4.8, 0.3, 0, 4.6, 0, colors.water),
		pillar(1.1, 2.4, 0, 5.8, 0, colors.gold),
		pillar(2.9, 0.5, 0, 7, 0, colors.marble),
		pillar(2.3, 0.3, 0, 7.2, 0, colors.waterLight),
	}
	for index = 0, 3 do
		local at = rad(0, index * 90 + 45, 0) * CFrame.new(0, 0, -2.9)
		table.insert(pieces, piece(1.5, 3, 0.25, at.X, 2.9, at.Z, colors.waterLight, { turn = Vector3.new(0, index * 90 + 45, 0), shadow = false }))
	end
	kit:build(pieces, center)
	local design: Kit.Design = { pieces = {}, joints = {} }
	for index = 1, 4 do
		local name = "drop" .. index
		design.joints = design.joints or {};
		(design.joints :: any)[name] = { pivot = Vector3.zero }
		table.insert(design.pieces, piece(0.55, 0.75, 0.55, 0, 0, 0, colors.waterLight, { shape = "Ball", joint = name }))
	end
	local rig = kit:rig(design)
	kit:move(rig, function(_, context)
		local joints = {}
		for index = 1, 4 do
			local progress = (context.time * 0.9 + index * 0.27) % 1
			joints["drop" .. index] = rad(0, index * 90, 0) * CFrame.new(0, 7.4 + 5 * progress - 11 * progress * progress, -4 * progress)
		end
		rig.pose(center, joints)
	end)
end

local function buildLake(kit: Kit.Kit, config: any, lake: any)
	local colors = config.colors
	local reach = lake.width / 2 - 8
	local pieces = { piece(6, 0.3, 6, 0, 0.02, -9.6, colors.water, { shadow = false }) } -- o riacho que vem da cascata
	for index, x in { -reach, reach, 0 } do
		local z = if index == 3 then -0.8 else kit:between(-0.3, 0.3)
		table.insert(pieces, disc(17.2, 0.02 + index * 0.02, colors.waterLight, x, z))
		table.insert(pieces, disc(15.8, 0.12 + index * 0.02, colors.water, x, z))
		table.insert(pieces, disc(9, 0.21 + index * 0.02, colors.waterDeep, x * 0.9, z))
	end
	kit:build(pieces, kit:at(lake.x, 0, lake.z))
	for index = 1, 15 do
		local angle = index / 15 * math.pi * 2 + kit:between(-0.1, 0.1)
		local x, z = math.cos(angle) * (reach + 8.4), math.sin(angle) * 8.6
		if z < -5 and math.abs(x) < 4.5 then
			continue -- a boca do riacho
		end
		local size = kit:between(1.1, 2.4)
		local stone = piece(size * 1.3, size * 0.75, size, 0, size * 0.2, 0, kit:pick(colors.stones), { turn = Vector3.new(kit:between(-12, 12), 0, kit:between(-12, 12)) })
		kit:build({ stone }, kit:at(lake.x + x, 0, lake.z + z, kit:between(0, 180)))
	end
	local lotus = {}
	for index = 1, 4 do
		local angle = (index * 90 + kit:between(20, 60)) * math.pi / 180
		local pink = kit:pick(colors.lotus)
		local parts = kit:build({
			disc(2.4, 0.36, colors.leaves[1]),
			piece(0.9, 0.35, 0.9, 0.2, 0.5, 0, pink, { turn = Vector3.new(0, 20, 0) }),
			piece(0.55, 0.5, 0.55, 0.2, 0.7, 0, Color3.fromRGB(255, 120, 190), { neon = true, turn = Vector3.new(0, 45, 0) }),
		}, kit:at(lake.x + math.cos(angle) * (reach + 5.8), 0, lake.z + math.sin(angle) * 6.2, kit:between(0, 360)), kit:between(0.85, 1.2), true)
		table.insert(lotus, parts[3])
	end
	kit:nightGlow(lotus, Color3.fromRGB(196, 110, 150), Color3.fromRGB(255, 50, 160))
end

local function buildCypress(kit: Kit.Kit, config: any, spot: any)
	local color = kit:pick(config.colors.cypress)
	local pieces = { piece(0.8, 1.6, 0.8, 0, 0.8, 0, config.colors.wood) }
	for index, width in { 2.7, 2.4, 1.9, 1.1 } do
		table.insert(
			pieces,
			piece(width, 3.8, width, 0, 0.6 + index * 2.7, 0, color:Lerp(WHITE, index * 0.05 - 0.05), { turn = Vector3.new(0, index * 24, 0) })
		)
	end
	kit:build(pieces, kit:at(spot.x, 0, spot.z, kit:between(0, 90)), kit:between(0.95, 1.2))
end

local function buildPlanter(kit: Kit.Kit, config: any, spot: any)
	local colors = config.colors
	local pieces = {
		piece(6, 1.1, 2.4, 0, 0.55, 0, colors.marble),
		piece(6.3, 0.3, 2.7, 0, 1.1, 0, colors.gold),
		piece(5.4, 0.8, 1.8, 0, 1.3, 0, colors.leaves[3], { turn = Vector3.new(0, 0, 2) }),
	}
	for index = 1, 5 do
		local height = kit:between(1.8, 2.2)
		local x, z = (index - 3) * 1.08, (index % 2 - 0.5) * 0.9
		table.insert(pieces, piece(1, 0.6, 1, x, height, z, colors.petals[(index + kit.random:NextInteger(0, 1)) % #colors.petals + 1], { turn = Vector3.new(kit:between(-15, 15), 45 * index, kit:between(-15, 15)) }))
	end
	kit:build(pieces, kit:at(spot.x, 0, spot.z, spot.turn), 1, true)
end

local function buildBench(kit: Kit.Kit, config: any, spot: any)
	local colors = config.colors
	kit:build({
		piece(5.4, 0.5, 1.8, 0, 1.6, 0, colors.marble),
		piece(0.8, 1.4, 1.6, -1.9, 0.7, 0, colors.shade),
		piece(0.8, 1.4, 1.6, 1.9, 0.7, 0, colors.shade),
		piece(5.4, 1.6, 0.4, 0, 2.7, 0.9, colors.blue, { turn = Vector3.new(8, 0, 0) }),
		piece(5.7, 0.35, 0.6, 0, 3.55, 1.02, colors.gold, { turn = Vector3.new(8, 0, 0) }),
	}, kit:at(spot.x, 0, spot.z, spot.turn))
end

local function buildAmphora(kit: Kit.Kit, config: any, spot: any)
	local colors = config.colors
	kit:build({
		pillar(1.2, 0.5, 0, 0.25, 0, colors.shade),
		piece(2.2, 2.2, 2.2, 0, 1.6, 0, colors.terracotta, { shape = "Ball" }),
		pillar(2.28, 0.35, 0, 1.7, 0, colors.blue),
		pillar(0.95, 1.1, 0, 2.9, 0, colors.terracotta),
		pillar(1.5, 0.3, 0, 3.4, 0, colors.gold),
	}, kit:at(spot.x, 0, spot.z), kit:between(1, 1.25), true)
end

local function buildBanner(kit: Kit.Kit, config: any, spot: any)
	local colors = config.colors
	local cframe = kit:at(spot.x, 0, spot.z, 180)
	kit:build({
		piece(1.5, 0.7, 1.5, 0, 0.35, 0, colors.marble),
		piece(0.45, 10.5, 0.45, 0, 5.4, 0, colors.bronze),
		piece(3.4, 0.4, 0.4, 0, 9.7, -0.2, colors.gold),
		piece(0.9, 0.9, 0.9, 0, 11, 0, colors.gold, { turn = Vector3.new(0, 45, 0) }),
	}, cframe)
	local rig = kit:rig({
		pieces = {
			piece(2.7, 2.1, 0.18, 0, 8.6, -0.45, colors.blue, { joint = "top" }),
			piece(2.7, 2.1, 0.18, 0, 6.6, -0.45, colors.gold, { joint = "middle" }),
			piece(2.7, 2.1, 0.18, 0, 4.6, -0.45, colors.blue, { joint = "low" }),
		},
		joints = {
			top = { pivot = Vector3.new(0, 9.6, -0.45) },
			middle = { pivot = Vector3.new(0, 7.6, -0.45), parent = "top" },
			low = { pivot = Vector3.new(0, 5.6, -0.45), parent = "middle" },
		},
	})
	local phase = kit:between(0, 6)
	kit:move(rig, function(_, context)
		local time = context.time * 3.2 + phase
		rig.pose(cframe, {
			top = rad(6 + 6 * math.sin(time), 0, 0),
			middle = rad(10 * math.sin(time - 1), 0, 0),
			low = rad(14 * math.sin(time - 2), 0, 0),
		})
	end)
end

---- Penhascos ----

-- Beira do primeiro degrau, procurada de fora para dentro da parede.
local function findRim(kit: Kit.Kit, x: number, z: number, inward: Vector3): Vector3?
	for step = 0, 12 do
		local spot = Vector3.new(x, 0, z) + inward * (step * 0.4 - 1.2)
		local height = kit:ground(spot.X, spot.Z)
		if height > 5 then
			return Vector3.new(spot.X, height, spot.Z)
		end
	end
	return nil
end

local function buildVines(kit: Kit.Kit, config: any)
	local half, back = Kit.plazaHalf, Kit.plazaDepth
	-- Pé da parede, direção para dentro da rocha e giro de quem olha para a praça.
	local walls = {
		{ x = -90, z = 0, inward = -Vector3.zAxis, turn = 180 },
		{ x = 87.5, z = 0, inward = -Vector3.zAxis, turn = 180 },
		{ x = 110, z = 0, inward = -Vector3.zAxis, turn = 180 },
		{ x = -134, z = 0, inward = -Vector3.zAxis, turn = 180 },
		{ x = 158, z = 0, inward = -Vector3.zAxis, turn = 180 },
		{ x = -172, z = 0, inward = -Vector3.zAxis, turn = 180 },
		{ x = -half, z = 18, inward = -Vector3.xAxis, turn = -90 },
		{ x = half, z = 18, inward = Vector3.xAxis, turn = 90 },
		{ x = -half, z = 56, inward = -Vector3.xAxis, turn = -90 },
		{ x = half, z = 56, inward = Vector3.xAxis, turn = 90 },
		{ x = -half, z = 102, inward = -Vector3.xAxis, turn = -90 },
		{ x = half, z = 102, inward = Vector3.xAxis, turn = 90 },
		{ x = -30.5, z = back, inward = Vector3.zAxis, turn = 0 },
		{ x = 30.5, z = back, inward = Vector3.zAxis, turn = 0 },
		{ x = 0, z = back, inward = Vector3.zAxis, turn = 0 },
	}
	for index = 1, math.min(config.vines, #walls) do
		local wall = walls[index]
		local rim = findRim(kit, wall.x, wall.z, wall.inward)
		if not rim then
			continue -- sem parede ali, ela ficaria solta no ar
		end
		local color = config.colors.vines[index % #config.colors.vines + 1]
		kit:build(Props.hanging(color, kit:between(5, 7.5)), kit:at(rim.X, rim.Y + 0.1, rim.Z, wall.turn) * CFrame.new(0, 0, -0.35), 1.6)
	end
end

local function buildColumns(kit: Kit.Kit, config: any)
	local colors = config.colors
	for _, x in config.columns do
		local height = kit:between(4, 7.5)
		local base = kit:at(x, kit:ground(x, -3.2) - 0.4, -3.2, 180)
		local pieces = {
			piece(3.2, 1, 3.2, 0, 0.5, 0, colors.shade),
			pillar(2.1, height, 0, height / 2 + 0.8, 0, colors.marble),
			piece(1.6, 1.4, 1.6, 0.2, height + 0.7, 0, colors.marble, { turn = Vector3.new(14, 30, 18) }),
			piece(0.7, height * 0.8, 0.5, 0.6, height * 0.45 + 0.8, -0.95, colors.leaves[3], { turn = Vector3.new(0, 0, 14) }),
		}
		kit:build(pieces, base)
	end
end

local function buildZeus(kit: Kit.Kit, config: any)
	local colors, spot = config.colors, config.zeus
	local marble, shade, gold = colors.marble, colors.shade, colors.gold
	local robe = marble:Lerp(WHITE, 0.7)
	local neon: Kit.Extra = { neon = true }
	local function tilted(degrees: number, glows: boolean?): Kit.Extra
		return { turn = Vector3.new(0, 0, degrees), neon = glows }
	end
	local base = kit:at(spot.x, kit:ground(spot.x, spot.z) - 0.5, spot.z, 180)
	local parts = kit:build({
		piece(11, 5, 7.6, 0, -1.4, 0, shade),
		piece(11.5, 0.6, 8, 0, 1, 0, gold),
		piece(8.4, 15, 1.6, 0, 8.6, 3.2, shade), -- trono
		piece(1.8, 1.8, 1.8, -4.2, 16.6, 3.2, gold, { turn = Vector3.new(0, 45, 0) }),
		piece(1.8, 1.8, 1.8, 4.2, 16.6, 3.2, gold, { turn = Vector3.new(0, 45, 0) }),
		piece(1.7, 4.4, 6, -4.1, 3.4, 0.4, shade),
		piece(1.7, 4.4, 6, 4.1, 3.4, 0.4, shade),
		piece(6.2, 2.4, 5.4, 0, 5.2, -0.6, robe), -- colo e pernas
		piece(2.5, 4.6, 2.2, -1.6, 3.3, -2.5, robe),
		piece(2.5, 4.6, 2.2, 1.6, 3.3, -2.5, robe),
		piece(5.6, 0.7, 1.2, 0, 1.6, -3.7, gold),
		piece(5.2, 5.8, 3, 0, 8.8, 1, marble),
		piece(1.7, 7, 3.3, 0, 8.9, 0.95, colors.blue, tilted(36)), -- faixa do manto
		piece(7.4, 2, 3.2, 0, 11, 1, marble),
		piece(1.7, 3.8, 1.8, -4.2, 9.2, 0.8, marble),
		piece(1.6, 1.5, 3.8, -4.2, 6.6, -0.8, marble),
		piece(1.8, 4.6, 1.8, 4.6, 12.6, 0.8, marble, tilted(-22)), -- braço erguido
		piece(1.7, 3.8, 1.7, 5.2, 16, 0.4, marble, tilted(6)),
		piece(2, 1.6, 2, 5, 18.4, 0.2, marble),
		piece(2.7, 3, 2.7, 0, 13.8, 0.5, marble),
		piece(2.9, 2.6, 1.3, 0, 12.3, -0.9, WHITE:Lerp(shade, 0.15)), -- barba
		piece(3.3, 1.7, 3, 0, 15, 1, WHITE:Lerp(shade, 0.15)),
		piece(3.5, 0.7, 3.5, 0, 15.3, 0.7, gold),
		piece(0.6, 0.35, 0.3, -0.65, 14.3, -0.9, colors.bolt, neon),
		piece(0.6, 0.35, 0.3, 0.65, 14.3, -0.9, colors.bolt, neon),
		piece(1.1, 4.6, 0.7, 6, 22, 0.2, colors.bolt, tilted(-26, true)),
		piece(3, 1, 0.7, 5, 19.6, 0.2, colors.bolt, tilted(14, true)),
		piece(1.1, 4.4, 0.7, 4, 17.2, 0.2, colors.bolt, tilted(-26, true)),
	}, base, spot.scale)
	local bolt = { parts[24], parts[25], parts[26], parts[27], parts[28] }
	local light = kit:light(base * CFrame.new(6, 21, -4), Color3.fromRGB(90, 170, 255), 34, 1.4)
	local shown = false
	-- O raio na mão dele pisca três vezes.
	kit:move(nil, function(_, context)
		local time = context.time % spot.flashEvery
		local flash = time < 0.45 and time % 0.15 < 0.08
		if flash ~= shown then
			shown = flash
			light.Brightness = if flash then 4 else 1.4
			for _, part in bolt do
				part.Color = if flash then colors.boltFlash else colors.bolt
			end
		end
	end)
end

local function buildOlympus(kit: Kit.Kit, config: any)
	local colors, spot = config.colors, config.olympus
	local marble, shade, gold = colors.marble, colors.shade, colors.gold
	local height = math.min(kit:ground(spot.x, spot.z), kit:ground(spot.x - 12, spot.z), kit:ground(spot.x + 12, spot.z))
	local base = kit:at(spot.x, height - 0.6, spot.z, 180)
	local pieces = {
		piece(28, 5, 11, 0, -1.6, 0, shade),
		piece(26, 0.9, 10, 0, 1.3, 0, marble),
		piece(24.4, 0.9, 9, 0, 2.2, 0, marble),
		piece(21, 9, 6, 0, 7, 1, colors.dark),
		piece(4, 7, 0.3, 0, 6, -2.05, colors.flame, { neon = true }), -- a porta acesa
		piece(25.4, 1.4, 9.4, 0, 12.2, 0, marble),
		piece(25.6, 0.9, 9.6, 0, 13.2, 0, colors.blue),
		piece(26.4, 0.6, 10, 0, 13.9, 0, gold),
		piece(9.4, 5, 13, -6.5, 16.6, 0, marble, { shape = "Wedge", turn = Vector3.new(0, 90, 0) }),
		piece(9.4, 5, 13, 6.5, 16.6, 0, marble, { shape = "Wedge", turn = Vector3.new(0, -90, 0) }),
		piece(14.8, 0.9, 10.4, -7, 17, 0, colors.terracotta, { turn = Vector3.new(0, 0, 21) }),
		piece(14.8, 0.9, 10.4, 7, 17, 0, colors.terracotta, { turn = Vector3.new(0, 0, -21) }),
		piece(0.5, 3, 3, 0, 16.2, -4.7, gold, { shape = "Cylinder", turn = Vector3.new(0, 90, 0) }),
		piece(1.6, 1.6, 1.6, 0, 20.3, -4, gold, { turn = Vector3.new(45, 0, 45) }),
		piece(1.4, 1.4, 1.4, -13.4, 15.4, -4, gold, { turn = Vector3.new(0, 45, 0) }),
		piece(1.4, 1.4, 1.4, 13.4, 15.4, -4, gold, { turn = Vector3.new(0, 45, 0) }),
	}
	for index = 0, 5 do
		local x = -11 + index * 4.4
		table.insert(pieces, pillar(1.8, 8.8, x, 7, -3.4, marble))
		table.insert(pieces, piece(2.4, 0.8, 2.4, x, 11.2, -3.4, gold))
	end
	for _, side in { -1, 1 } do
		table.insert(pieces, piece(1.6, 2.2, 1.6, side * 13, 2.6, -4.6, shade))
		table.insert(pieces, piece(1.7, 1.7, 1.7, side * 13, 4.4, -4.6, colors.flame, { neon = true, turn = Vector3.new(40, 20, 35) }))
	end
	kit:build(pieces, base)
	kit:light(base * CFrame.new(0, 7, -9), Color3.fromRGB(255, 190, 90), 30, 1.8, true)
end

---- Coelhos ----

local function rabbitDesign(fur: Color3): Kit.Design
	local light, dark = fur:Lerp(WHITE, 0.55), fur:Lerp(BLACK, 0.1)
	return {
		pieces = {
			piece(1.25, 1.15, 1.75, 0, 0.85, 0.1, fur),
			piece(0.45, 0.85, 1.05, -0.58, 0.5, 0.45, dark, { joint = "legs" }),
			piece(0.45, 0.85, 1.05, 0.58, 0.5, 0.45, dark, { joint = "legs" }),
			piece(0.95, 0.4, 0.55, 0, 0.2, -0.75, light, { joint = "paws" }),
			piece(0.68, 0.68, 0.68, 0, 1, 1.12, light, { shape = "Ball" }),
			piece(1.1, 1, 0.98, 0, 1.6, -0.95, fur, { joint = "head" }),
			piece(0.62, 0.42, 0.3, 0, 1.36, -1.5, light, { joint = "head" }),
			piece(0.24, 0.17, 0.14, 0, 1.55, -1.64, Color3.fromRGB(255, 120, 150), { joint = "head" }),
			piece(0.2, 0.32, 0.3, -0.5, 1.72, -1.33, Color3.fromRGB(28, 22, 34), { joint = "head" }),
			piece(0.2, 0.32, 0.3, 0.5, 1.72, -1.33, Color3.fromRGB(28, 22, 34), { joint = "head" }),
			piece(0.36, 1.35, 0.22, -0.28, 2.68, -0.8, fur, { joint = "earLeft" }),
			piece(0.36, 1.35, 0.22, 0.28, 2.68, -0.8, fur, { joint = "earRight" }),
		},
		joints = {
			legs = { pivot = Vector3.new(0, 0.55, 0.75) },
			paws = { pivot = Vector3.new(0, 0.6, -0.5) },
			head = { pivot = Vector3.new(0, 1.2, -0.5) },
			earLeft = { pivot = Vector3.new(-0.28, 2.05, -0.8), parent = "head" },
			earRight = { pivot = Vector3.new(0.28, 2.05, -0.8), parent = "head" },
		},
	}
end

-- Distância de `point` ao trecho `from`-`to`, no chão.
local function distanceToPath(from: Vector3, to: Vector3, point: Vector3): number
	local line = to - from
	local share = if line.Magnitude > 0.01 then math.clamp((point - from):Dot(line) / line:Dot(line), 0, 1) else 0
	return (from + line * share - point).Magnitude
end

-- Passeia em pulinhos, para, olha em volta. Assustado, foge em zigue-zague até uma moita e espia de dentro dela.
local function addRabbit(kit: Kit.Kit, settings: any, garden: any, fur: Color3, bushes: { Bush }, blocked: { Circle }, mates: { Vector3 }, me: number)
	local scale = between(settings.scale)
	local rig = kit:rig(rabbitDesign(fur), scale)
	local center = kit:at(garden.x, 0, garden.z).Position
	local half = Vector3.new(garden.width / 2, 0, garden.depth / 2)

	local function isFree(from: Vector3, to: Vector3, running: boolean): boolean
		local offset = to - center
		local margin = if running then settings.fleeMargin else 0
		if math.abs(offset.X) > half.X + margin or math.abs(offset.Z) > half.Z + margin then
			return false
		end
		for _, circle in blocked do
			if circle.bush and running then
				continue
			end
			-- Quem já está encostado pode sair.
			if distanceToPath(from, to, circle.position) < circle.radius and (to - circle.position).Magnitude < (from - circle.position).Magnitude + 0.1 then
				return false
			end
		end
		return true
	end
	local function choose(from: Vector3): Vector3
		for _ = 1, 14 do
			local spot = center + Vector3.new(random:NextNumber(-half.X, half.X), 0, random:NextNumber(-half.Z, half.Z))
			local free = isFree(from, spot, false)
			for index, mate in mates do
				free = free and (index == me or (mate - spot).Magnitude > 3.5)
			end
			if free then
				return spot
			end
		end
		return from
	end

	local position = center
	for _ = 1, 40 do
		local spot = center + Vector3.new(random:NextNumber(-half.X, half.X), 0, random:NextNumber(-half.Z, half.Z))
		if isFree(spot, spot, false) then
			position = spot
			break
		end
	end
	mates[me] = position
	local yaw, wantedYaw = random:NextNumber(0, 6), 0
	wantedYaw = yaw
	local target = position
	local hopsLeft = 0
	local restUntil, action = 0, "look"
	local hop: { from: Vector3, to: Vector3, startsAt: number, seconds: number, height: number }? = nil
	local scaredAt: number? = nil
	local goal: Bush? = nil
	local hidden = false
	local calmSince = 0
	local phase = random:NextNumber(0, 10)
	-- Pose atual, que corre atrás da desejada: nada muda de repente.
	local pose = { lift = 0, pitch = 0, head = 0, look = 0, left = 14, right = 14, legs = 0, paws = 0 }

	-- De -1 (direto para o jogador) a 1 (direto para longe dele).
	local function getAway(offset: Vector3, player: Vector3): number
		local away = position - player
		return if offset.Magnitude > 0.1 and away.Magnitude > 0.1 then offset.Unit:Dot(away.Unit) else 0
	end
	local function chooseBush(player: Vector3): Bush?
		local best: Bush? = nil
		local bestScore = -math.huge
		for _, bush in bushes do
			local mine = bush == goal
			if (bush.taken and not mine) or (hidden and mine) then
				continue
			end
			-- De costas para o jogador é melhor que passando por ele.
			local score = getAway(bush.position - position, player) * 12
				+ math.min((bush.position - player).Magnitude, 25) * 0.6
				- (bush.position - position).Magnitude * 0.3
				+ (if mine then 4 else 0)
			if score > bestScore then
				best, bestScore = bush, score
			end
		end
		return best
	end
	local function setGoal(bush: Bush?)
		if goal then
			goal.taken = false
		end
		goal = bush
		if bush then
			bush.taken = true
		end
	end
	local function jump(to: Vector3, settingsOfHop: any, time: number)
		local length = (to - position).Magnitude
		if length > 0.1 then
			wantedYaw = headingTo(to - position)
		end
		hop = {
			from = position,
			to = to,
			startsAt = time,
			seconds = settingsOfHop.seconds * math.clamp(length / settingsOfHop.length, 0.6, 1.1),
			height = settingsOfHop.height * math.clamp(length / settingsOfHop.length, 0.5, 1.4),
		}
	end
	-- O próximo pulo da fuga: o que mais aproxima da moita sem chegar perto do jogador.
	local function flee(player: Vector3, time: number)
		local bush = chooseBush(player)
		setGoal(bush)
		hidden = false
		-- Quanto mais perto o jogador, maior o salto: nem um corredor rápido o pisa.
		local close = math.clamp(1 - (position - player).Magnitude / settings.fleeDistance, 0, 1)
		local length = settings.fleeHop.length + settings.fleeHop.panic * close
		if bush and (bush.position - position).Magnitude <= length and (bush.position - player).Magnitude > settings.bushDistance then
			jump(bush.position, settings.fleeHop, time)
			return
		end
		local best: Vector3? = nil
		local bestScore = -math.huge
		for index = 0, 15 do
			local angle = index / 16 * math.pi * 2 + random:NextNumber(-0.15, 0.15)
			local spot = position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * length
			if isFree(position, spot, true) then
				local score = math.min((spot - player).Magnitude, 18)
					+ getAway(spot - position, player) * (2 + 9 * close)
					- (if bush then (spot - bush.position).Magnitude * 0.8 else 0)
					+ random:NextNumber(0, 1.5)
				if score > bestScore then
					best, bestScore = spot, score
				end
			end
		end
		if best then
			jump(best, settings.fleeHop, time)
		end
	end

	kit:move(rig, function(dt, context)
		local time = context.time
		local player = context.player * FLAT
		local distance = if context.player.Y < 14 then (position - player).Magnitude else math.huge
		local asleep = false

		if hop and time >= hop.startsAt + hop.seconds then
			position = hop.to
			hop = nil
			if goal and (position - goal.position).Magnitude < 0.1 then
				hidden = true
				calmSince = time + between(settings.hideSeconds)
			end
		end
		if not hop then
			if hidden then
				if distance < settings.bushDistance then
					flee(player, time)
				elseif distance < settings.safeDistance then
					calmSince = math.max(calmSince, time + settings.hideSeconds[1])
				elseif time > calmSince then
					hidden = false
					scaredAt = nil
					setGoal(nil)
					target, hopsLeft = choose(position), 6
				end
			elseif distance < settings.fleeDistance or scaredAt then
				scaredAt = scaredAt or time
				if time - scaredAt :: number > settings.alertSeconds then
					flee(player, time)
				end
			elseif time > restUntil then
				asleep = context.night > settings.sleepNight
				if not asleep then
					local offset = target - position
					if hopsLeft > 0 and offset.Magnitude > 0.5 then
						hopsLeft -= 1
						local step = position + offset.Unit * math.min(settings.hop.length, offset.Magnitude)
						jump(step, settings.hop, time)
					else
						restUntil = time + between(settings.rest)
						action = ({ "look", "nibble", "stand", "groom" })[random:NextInteger(1, 4)]
						target = choose(position)
						hopsLeft = math.round(between(settings.hopsInRow))
					end
				end
			end
		end
		mates[me] = position

		local lift, rise = 0, 0
		local wave = time + phase
		local flick = if wave % 2.3 < 0.25 then math.sin(wave * 50) * 14 else 0
		local wanted = { lift = 0, pitch = 0, head = 0, look = 0, left = 14 + flick, right = 14, legs = 0, paws = 0 }
		local place = position
		if hop then
			local progress = math.clamp((time - hop.startsAt) / hop.seconds, 0, 1)
			place = hop.from:Lerp(hop.to, progress)
			rise = 4 * hop.height * progress * (1 - progress)
			lift = rise
			local fast = scaredAt ~= nil
			wanted.pitch = (if fast then 24 else 18) * (1 - 2 * progress)
			wanted.head = -wanted.pitch * 0.5
			wanted.legs = -60 * math.sin(progress * math.pi)
			wanted.paws = 55 * math.sin(progress * math.pi)
			wanted.left = if fast then 62 else 34
			wanted.right = wanted.left
		elseif hidden then
			wanted.lift = -0.25 + 0.3 * math.max(math.sin(wave * 1.3), 0) -- espia por cima das folhas
			wanted.left, wanted.right = 2 + flick, 2
			wantedYaw = headingTo(player - position)
		elseif scaredAt then
			wanted.left, wanted.right, wanted.head = -4, -4, 12
		elseif asleep then
			wanted.lift, wanted.head, wanted.left, wanted.right = -0.28, -14, 84, 84
		elseif action == "look" then
			wanted.look = math.sin(wave * 1.4) * 38
			wanted.right = 14 - flick
		elseif action == "nibble" then
			wanted.head = -34 + math.sin(wave * 16) * 5
			wanted.pitch = -5
		elseif action == "stand" then
			wanted.pitch, wanted.legs, wanted.paws = 48, -48, -34
			wanted.head = -40
			wanted.look = math.sin(wave * 1.8) * 30
			wanted.left, wanted.right = flick, 0
		else
			wanted.pitch, wanted.legs = 26, -26
			wanted.paws = 40 + math.sin(wave * 14) * 22
			wanted.head = -44 + math.sin(wave * 14) * 6
		end
		local speed = dt * (if hop then 22 else 9)
		for name, value in pose :: any do
			(pose :: any)[name] = value + ((wanted :: any)[name] - value) * math.min(speed, 1)
		end
		yaw = turnTowards(yaw, wantedYaw, dt * (if scaredAt then 26 else 12))
		-- Em pé, gira em volta das patas de trás.
		local hinge = CFrame.new(0, 0, if hop then 0 else 0.7 * scale)
		rig.pose(
			CFrame.new(place + Vector3.yAxis * (lift + pose.lift * scale)) * CFrame.Angles(0, yaw, 0) * hinge * rad(pose.pitch, 0, 0) * hinge:Inverse(),
			{
				legs = rad(pose.legs, 0, 0),
				paws = rad(pose.paws, 0, 0),
				head = rad(pose.head, pose.look, 0),
				earLeft = rad(pose.left, 0, 5),
				earRight = rad(pose.right, 0, -5),
			}
		)
	end)
end

local function buildGardens(kit: Kit.Kit, config: any, blocked: { Circle })
	local colors, settings = config.colors, config.rabbit
	for _, garden in settings.gardens do
		local bushes: { Bush } = {}
		for index, spot in garden.bushes do
			local cframe = kit:at(spot.x, 0, spot.z, kit:between(0, 180))
			local leaf = colors.leaves[index % #colors.leaves + 1]
			kit:build({
				piece(4.4, 1.9, 3.8, 0, 0.9, 0, leaf, { turn = Vector3.new(3, 0, -4) }),
				piece(3, 1.3, 2.7, 0.2, 2.1, 0.1, leaf:Lerp(WHITE, 0.1), { turn = Vector3.new(-4, 28, 5) }),
				piece(2.8, 2, 3, 1.9, 0.9, 0.5, leaf:Lerp(WHITE, 0.12), { turn = Vector3.new(0, 25, 6) }),
				piece(2.6, 1.8, 2.8, -1.9, 0.8, -0.4, leaf:Lerp(BLACK, 0.1), { turn = Vector3.new(0, -18, -5) }),
				piece(0.9, 0.4, 0.9, 1, 2.8, -0.5, kit:pick(colors.petals), { turn = Vector3.new(8, 45, 0) }),
				piece(0.9, 0.4, 0.9, -2.1, 1.85, -0.8, kit:pick(colors.petals), { turn = Vector3.new(0, 45, 8) }),
			}, cframe)
			local position = cframe.Position
			table.insert(bushes, { position = position, taken = false })
			table.insert(blocked, { position = position, radius = 3.4, bush = true })
		end
		local mates: { Vector3 } = {}
		for index = 1, garden.count do
			local fur = settings.furs[(index + #blocked) % #settings.furs + 1]
			kit:animals(addRabbit, settings, garden, fur, bushes, blocked, mates, index)
		end
	end
end

---- Outros bichos ----

-- Só deixa o bicho aparecer de dia ou de noite, com o movimento de Behaviors.
local function during(kit: Kit.Kit, when: "day" | "night"): Kit.Kit
	local proxy = {
		move = function(_, rig: Kit.Rig, step: Kit.Step, far: boolean?)
			kit:move(rig, function(dt, context)
				if (context.night > 0.45) == (when == "night") then
					step(dt, context)
				else
					rig.hide()
				end
			end, far)
		end,
	}
	return proxy :: any
end

local function addButterflies(kit: Kit.Kit, config: any)
	local settings = config.butterflies
	for index, spot in settings.spots do
		local color = settings.wings[index % #settings.wings + 1]
		local rig = kit:rig({
			pieces = {
				piece(0.18, 0.18, 0.85, 0, 0, 0, Color3.fromRGB(52, 38, 62)),
				piece(0.85, 0.07, 1, 0.48, 0, 0, color, { joint = "right" }),
				piece(0.85, 0.07, 1, -0.48, 0, 0, color, { joint = "left" }),
			},
			joints = { right = { pivot = Vector3.zero }, left = { pivot = Vector3.zero } },
		}, settings.scale * between({ 0.9, 1.15 }))
		Behaviors.flutter(during(kit, "day"), rig, {
			center = kit:at(spot.x, 4, spot.z).Position,
			size = Vector3.new(12, 3.5, 7),
			speed = settings.speed,
			pause = { 0.2, 1.5 },
			flee = 7,
			swings = {
				{ joint = "right", turn = Vector3.new(0, 0, 58), rate = 5, rest = Vector3.new(0, 0, 14) },
				{ joint = "left", turn = Vector3.new(0, 0, -58), rate = 5, rest = Vector3.new(0, 0, -14) },
			},
		})
	end
end

local function addFireflies(kit: Kit.Kit, config: any)
	local settings = config.fireflies
	for _, spot in settings.spots do
		local rig = kit:rig({ pieces = { piece(0.45, 0.45, 0.45, 0, 0, 0, settings.color, { shape = "Ball", neon = true }) } }, settings.scale)
		Behaviors.flutter(during(kit, "night"), rig, {
			center = kit:at(spot.x, 4, spot.z).Position,
			size = Vector3.new(16, 5, 6),
			speed = settings.speed,
			jitter = 0.5,
			flee = 6,
		})
	end
	-- O resto da nuvem de vagalumes é de partículas, na praça toda.
	kit:emitter(kit:at(0, 4, 35), Vector3.new(356, 7, 56), {
		Texture = DOT,
		Color = ColorSequence.new(Color3.fromRGB(214, 255, 90)),
		Size = NumberSequence.new(0.32),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0),
			NumberSequenceKeypoint.new(0.4, 0.9),
			NumberSequenceKeypoint.new(0.6, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Lifetime = NumberRange.new(3, 5),
		Speed = NumberRange.new(0.4, 1.4),
		SpreadAngle = Vector2.new(180, 180),
		LightEmission = 1,
		Rate = 60,
	}, "night")
	-- De dia, pólen dourado no lugar deles.
	kit:emitter(kit:at(0, 6, 35), Vector3.new(356, 10, 56), {
		Texture = DOT,
		Color = ColorSequence.new(Color3.fromRGB(255, 240, 170)),
		Size = NumberSequence.new(0.18),
		Transparency = fade(),
		Lifetime = NumberRange.new(5, 8),
		Speed = NumberRange.new(0.3, 1),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0.25, 0, 0.1),
		LightEmission = 0.6,
		Rate = 25,
	}, "day")
end

-- O bando cisca em volta de uma fonte; quando o jogador chega, voa para a outra.
local function addDoves(kit: Kit.Kit, config: any)
	local settings = config.doves
	local dark = Color3.fromRGB(40, 36, 52)
	local homes = {}
	for index, fountain in config.fountains do
		homes[index] = kit:at(fountain.x, 0, fountain.z).Position
	end
	local home, settled = 1, 0
	local birds = {}
	for index = 1, settings.count do
		local rig = kit:rig({
			pieces = {
				piece(0.75, 0.7, 1.35, 0, 0.6, 0, settings.color, { turn = Vector3.new(12, 0, 0) }),
				piece(0.52, 0.55, 0.55, 0, 1.12, -0.62, settings.color, { joint = "head" }),
				piece(0.2, 0.2, 0.4, 0, 1.08, -1, settings.beak, { joint = "head" }),
				piece(1.15, 0.1, 0.8, 0.85, 0.85, 0, settings.wing, { joint = "right" }),
				piece(1.15, 0.1, 0.8, -0.85, 0.85, 0, settings.wing, { joint = "left" }),
			},
			joints = {
				head = { pivot = Vector3.new(0, 0.85, -0.45) },
				right = { pivot = Vector3.new(0.3, 0.85, 0) },
				left = { pivot = Vector3.new(-0.3, 0.85, 0) },
			},
		}, 1.3)
		-- Duas ficam na beira da bacia; as outras, no chão em volta.
		local onRim = index <= 2
		local angle = index / settings.count * math.pi * 2
		local radius = if onRim then 5.2 else 7.6
		local function spot(where: number): Vector3
			return homes[where] + Vector3.new(math.cos(angle) * radius, if onRim then 1.5 else 0, math.sin(angle) * radius)
		end
		local bird = { rig = rig, spot = spot, position = spot(1), yaw = angle, angle = angle, walkTo = angle, waitUntil = 0, leavesAt = nil :: number?, from = spot(1), index = index }
		birds[index] = bird
		kit:move(rig, function(dt, context)
			local time = context.time
			local peck = time * 0.55 + index * 0.37
			local joints = {}
			if bird.leavesAt and time >= bird.leavesAt then
				local to = spot(home)
				local seconds = (to - bird.from).Magnitude / settings.speed
				local progress = (time - bird.leavesAt :: number) / seconds
				if progress >= 1 then
					bird.leavesAt = nil
					bird.position = to
				else
					local function along(share: number): Vector3
						local side = math.sin(share * math.pi) * (index - (settings.count + 1) / 2) * 2.6
						return bird.from:Lerp(to, share) + Vector3.new(0, settings.height * 4 * share * (1 - share) + side * 0.3, side)
					end
					bird.position = along(progress)
					local ahead = along(math.min(progress + 0.02, 1)) - bird.position
					bird.yaw = headingTo(ahead)
					local flap = if progress > 0.55 and progress < 0.85 then 8 else 58
					local beat = math.sin((time * 6.5 + index * 0.2) * math.pi * 2) * flap + 10
					joints.right, joints.left = rad(0, 0, beat), rad(0, 0, -beat)
					rig.pose(CFrame.lookAlong(bird.position, ahead), joints)
					return
				end
			end
			-- Asas dobradas junto do corpo.
			joints.right, joints.left = rad(0, -62, -72), rad(0, 62, 72)
			local height = 0
			if context.night > 0.7 then
				joints.head = rad(-20, 130, 0)
			elseif onRim then
				joints.head = rad(0, math.sin(peck * 3) * 50, 0)
				bird.yaw = -bird.angle - math.pi / 2
			else
				if time > bird.waitUntil then
					local offset = bird.walkTo - bird.angle
					if math.abs(offset) < 0.03 then
						bird.walkTo = bird.angle + random:NextNumber(-0.7, 0.7)
						bird.waitUntil = time + random:NextNumber(1.5, 4)
					else
						bird.angle += math.sign(offset) * math.min(dt * 0.16, math.abs(offset))
						angle = bird.angle
						local next = spot(home)
						bird.yaw = turnTowards(bird.yaw, headingTo(next - bird.position), dt * 8)
						bird.position = next
						height = math.abs(math.sin(time * 9)) * 0.08
					end
					joints.head = CFrame.new(0, 0, math.sin(time * 18) * 0.12) -- a cabecinha vai e vem
				else
					joints.head = rad(if peck % 1 < 0.4 then -62 * math.abs(math.sin(peck * 24)) else 0, 0, 0)
				end
			end
			rig.pose(CFrame.new(bird.position + Vector3.yAxis * height) * CFrame.Angles(0, bird.yaw, 0), joints)
		end)
	end
	kit:move(nil, function(_, context)
		if context.time < settled or context.night > 0.7 or context.player.Y > 14 then
			return
		end
		if (context.player * FLAT - homes[home]).Magnitude < settings.scare then
			home = 3 - home
			settled = context.time + 9
			for _, bird in birds do
				bird.from = bird.position
				bird.leavesAt = context.time + bird.index * 0.09
			end
		end
	end)
end

local function addSwan(kit: Kit.Kit, config: any, lake: any)
	local settings = config.swan
	local white, gold = Color3.fromRGB(252, 252, 255), config.colors.gold
	local rig = kit:rig({
		pieces = {
			piece(1.9, 1.3, 3.2, 0, 0.7, 0, white),
			piece(1.2, 0.9, 1.3, 0, 1.3, 1.8, white, { shape = "Wedge", turn = Vector3.new(0, 0, 0) }),
			piece(0.4, 1.4, 2.7, 1.05, 1.2, 0.3, Color3.fromRGB(226, 234, 250), { joint = "right" }),
			piece(0.4, 1.4, 2.7, -1.05, 1.2, 0.3, Color3.fromRGB(226, 234, 250), { joint = "left" }),
			piece(0.6, 2.8, 0.6, 0, 2.3, -1.6, white, { joint = "neck", turn = Vector3.new(-10, 0, 0) }),
			piece(0.8, 0.75, 1, 0, 3.8, -1.95, white, { joint = "head" }),
			piece(0.45, 0.35, 0.7, 0, 3.7, -2.7, Color3.fromRGB(255, 120, 30), { joint = "head" }),
			piece(0.86, 0.26, 0.26, 0, 3.92, -2.25, Color3.fromRGB(30, 26, 40), { joint = "head" }),
			piece(1, 0.22, 1.05, 0, 4.22, -1.9, gold, { joint = "head" }),
		},
		joints = {
			right = { pivot = Vector3.new(0.9, 0.9, -0.8) },
			left = { pivot = Vector3.new(-0.9, 0.9, -0.8) },
			neck = { pivot = Vector3.new(0, 1, -1.3) },
			head = { pivot = Vector3.new(0, 3.6, -1.8), parent = "neck" },
		},
	}, 1.1)
	local center = kit:at(lake.x, 0.1, lake.z).Position
	local angle, open, look, tuck = random:NextNumber(0, 6), 0, 0, 0
	local flapsAt: number? = nil
	kit:move(rig, function(dt, context)
		local time = context.time
		flapsAt = flapsAt or time + between(settings.flapEvery)
		local since = time - flapsAt :: number
		if since > 2 then
			flapsAt = time + between(settings.flapEvery)
		end
		angle += settings.speed / settings.radiusX * dt
		local position = center + Vector3.new(math.cos(angle) * settings.radiusX, 0, math.sin(angle) * settings.radiusZ)
		local forward = Vector3.new(-math.sin(angle) * settings.radiusX, 0, math.cos(angle) * settings.radiusZ)
		local base = CFrame.lookAlong(position + Vector3.yAxis * math.sin(time * 1.6) * 0.06, forward)
		local wantedLook = math.sin(time * 0.6) * 20
		if (context.player - position).Magnitude < settings.notice then
			local spot = base:PointToObjectSpace(context.player)
			wantedLook = math.clamp(math.deg(headingTo(spot)), -100, 100)
		end
		local share = math.min(dt * 5, 1)
		open += ((if since > 0 then 1 else 0) - open) * share
		look += (wantedLook - look) * share
		tuck += ((if context.night > 0.7 then 1 else 0) - tuck) * share * 0.4
		local beat = open * (62 + math.sin(time * 16) * 24)
		rig.pose(base, {
			right = rad(0, open * 24, -beat),
			left = rad(0, -open * 24, beat),
			neck = rad(math.sin(time * 1.2) * 4 + tuck * 46, 0, 0),
			head = rad(-tuck * 60, look, 0),
		})
	end)
end

-- Passeia e, de tempos em tempos ou perto do jogador, abre a cauda em leque.
local function addPeacock(kit: Kit.Kit, config: any)
	local settings = config.peacock
	local blue, green = Color3.fromRGB(20, 80, 226), Color3.fromRGB(16, 158, 92)
	local pieces = {
		piece(1.3, 1.4, 2.2, 0, 1.9, 0, blue),
		piece(0.6, 1.9, 0.6, 0, 3, -1, blue, { joint = "neck", turn = Vector3.new(-8, 0, 0) }),
		piece(0.8, 0.75, 0.9, 0, 4.1, -1.25, blue, { joint = "neck" }),
		piece(0.3, 0.3, 0.55, 0, 4, -1.9, config.colors.gold, { joint = "neck" }),
		piece(0.86, 0.24, 0.24, 0, 4.22, -1.5, Color3.fromRGB(250, 250, 255), { joint = "neck" }),
		piece(0.7, 0.8, 0.15, 0, 4.85, -1.1, Color3.fromRGB(60, 220, 210), { joint = "neck" }),
		piece(0.25, 1.4, 0.25, 0.35, 0.65, 0, config.colors.gold, { joint = "right" }),
		piece(0.25, 1.4, 0.25, -0.35, 0.65, 0, config.colors.gold, { joint = "left" }),
	}
	local joints: { [string]: Kit.Joint } = {
		neck = { pivot = Vector3.new(0, 2.2, -0.8) },
		right = { pivot = Vector3.new(0.35, 1.3, 0) },
		left = { pivot = Vector3.new(-0.35, 1.3, 0) },
		fan = { pivot = Vector3.new(0, 2, 0.9) },
	}
	for index = -3, 3 do
		local name = "feather" .. index
		local layer = 0.9 + math.abs(index) * 0.06
		joints[name] = { pivot = Vector3.new(0, 2, 0.9), parent = "fan" }
		table.insert(pieces, piece(1.35, 3.7, 0.08, 0, 4.1, layer, green:Lerp(BLACK, math.abs(index) % 2 * 0.16), { joint = name }))
		table.insert(pieces, piece(0.7, 0.7, 0.2, 0, 5.2, layer, if index % 2 == 0 then Color3.fromRGB(0, 170, 220) else config.colors.gold, { joint = name, neon = index % 2 == 0, turn = UPRIGHT / 2 }))
	end
	local rig = kit:rig({ pieces = pieces, joints = joints }, settings.scale)
	local center = kit:at(settings.x, 0, settings.z).Position
	local position, target = center, center
	local yaw, open, moving = 0, 0, 0
	local opensAt: number? = nil
	kit:move(rig, function(dt, context)
		local time = context.time
		opensAt = opensAt or time + between(settings.openEvery) / 2
		local near = (context.player - position).Magnitude < settings.notice
		local since = time - opensAt :: number
		if near and since < 0 then
			opensAt = time
			since = 0
		elseif since > settings.openSeconds then
			opensAt = time + (if near then 0 else between(settings.openEvery))
		end
		local showing = since >= 0
		local offset = target - position
		if showing then
			local toPlayer = (context.player - position) * FLAT
			if near and toPlayer.Magnitude > 0.5 then
				yaw = turnTowards(yaw, headingTo(toPlayer), dt * 4)
			end
		elseif offset.Magnitude < 0.3 then
			target = center + Vector3.new(random:NextNumber(-0.5, 0.5) * settings.width, 0, random:NextNumber(-0.5, 0.5) * settings.depth)
		else
			position += offset.Unit * math.min(settings.speed * dt, offset.Magnitude)
			yaw = turnTowards(yaw, headingTo(offset), dt * 4)
		end
		local share = math.min(dt * 5, 1)
		open += ((if showing then 1 else 0) - open) * share
		moving += ((if showing then 0 else 1) - moving) * share
		local stride = math.sin(time * 7) * 26 * moving
		local tremble = if showing then math.sin(time * 34) * 2 * open else 0
		local turns: { [string]: CFrame } = {
			neck = rad(math.sin(time * 7) * 5 * moving, math.sin(time * 1.1) * 16, 0),
			right = rad(stride, 0, 0),
			left = rad(-stride, 0, 0),
			fan = rad(97 - 88 * open, 0, 0),
		}
		for index = -3, 3 do
			turns["feather" .. index] = rad(0, 0, index * (2.5 + 23 * open) + tremble)
		end
		rig.pose(CFrame.new(position) * CFrame.Angles(0, yaw, 0), turns)
	end)
end

local function addRam(kit: Kit.Kit, config: any)
	local settings = config.ram
	local gold, wool = Color3.fromRGB(250, 178, 30), Color3.fromRGB(255, 212, 80)
	local face, horn, dark = Color3.fromRGB(236, 196, 142), Color3.fromRGB(150, 88, 44), Color3.fromRGB(92, 58, 40)
	local rig = kit:rig({
		pieces = {
			piece(3, 2.7, 4.4, 0, 3.2, 0, gold),
			piece(2.4, 1.2, 1.8, 0, 4.7, -1.1, wool, { turn = Vector3.new(0, 20, 0) }),
			piece(2.4, 1.2, 1.8, 0, 4.6, 1, wool, { turn = Vector3.new(0, -14, 0) }),
			piece(3.5, 1.7, 1.7, 0, 3.4, -1, wool),
			piece(3.5, 1.7, 1.7, 0, 3.3, 1.1, wool),
			piece(1.4, 1.4, 1.4, 0, 3.8, 2.6, wool, { shape = "Ball", joint = "tail" }),
			piece(1.6, 1.6, 1.7, 0, 5, -2.8, face, { joint = "head" }),
			piece(1.1, 0.9, 0.8, 0, 4.6, -3.8, face:Lerp(WHITE, 0.3), { joint = "head" }),
			piece(1.72, 0.35, 0.3, 0, 5.3, -3.3, dark, { joint = "head" }),
			piece(0.6, 0.8, 1.5, 1.1, 5.9, -2.3, horn, { joint = "head", turn = Vector3.new(24, 0, 0) }),
			piece(0.6, 0.8, 1.5, -1.1, 5.9, -2.3, horn, { joint = "head", turn = Vector3.new(24, 0, 0) }),
			piece(0.6, 1.5, 0.7, 1.25, 5, -1.7, horn, { joint = "head", turn = Vector3.new(-20, 0, 0) }),
			piece(0.6, 1.5, 0.7, -1.25, 5, -1.7, horn, { joint = "head", turn = Vector3.new(-20, 0, 0) }),
			piece(0.7, 2.2, 0.7, 0.9, 1.1, -1.5, dark, { joint = "frontRight" }),
			piece(0.7, 2.2, 0.7, -0.9, 1.1, -1.5, dark, { joint = "frontLeft" }),
			piece(0.7, 2.2, 0.7, 0.9, 1.1, 1.5, dark, { joint = "backRight" }),
			piece(0.7, 2.2, 0.7, -0.9, 1.1, 1.5, dark, { joint = "backLeft" }),
		},
		joints = {
			head = { pivot = Vector3.new(0, 4, -2) },
			tail = { pivot = Vector3.new(0, 3.6, 2) },
			frontRight = { pivot = Vector3.new(0.9, 2.2, -1.5) },
			frontLeft = { pivot = Vector3.new(-0.9, 2.2, -1.5) },
			backRight = { pivot = Vector3.new(0.9, 2.2, 1.5) },
			backLeft = { pivot = Vector3.new(-0.9, 2.2, 1.5) },
		},
	}, settings.scale)
	-- Rastro de brilhos, preso ao corpo.
	local trail = kit:emitter(kit:at(0, -50, 0), Vector3.one, {
		Texture = SPARKLE,
		Color = ColorSequence.new(Color3.fromRGB(255, 226, 110), Color3.fromRGB(255, 150, 40)),
		Size = NumberSequence.new(1.5, 0),
		Transparency = NumberSequence.new(0, 1),
		Lifetime = NumberRange.new(0.9, 1.8),
		Speed = NumberRange.new(0.5, 3),
		SpreadAngle = Vector2.new(180, 180),
		LightEmission = 1,
	})
	trail.Parent = rig.parts[1]

	local left, right = config.lakes[1].x, config.lakes[2].x
	local width, top = right - left, settings.height
	local leftY, rightY = kit:ground(left, -3), kit:ground(right, -3)
	local points = {
		Vector3.new(left, leftY, -11),
		Vector3.new(left + 1, leftY, -3),
		Vector3.new(left + width * 0.1, leftY + (top - leftY) * 0.5, 6),
		Vector3.new(left + width * 0.27, top * 0.93, 15),
		Vector3.new(left + width * 0.5, top, 19),
		Vector3.new(right - width * 0.27, top * 0.93, 15),
		Vector3.new(right - width * 0.1, rightY + (top - rightY) * 0.5, 6),
		Vector3.new(right - 1, rightY, -3),
		Vector3.new(right, rightY, -11),
	}
	local back = table.clone(points)
	for index, point in points do
		back[#points + 1 - index] = point
	end
	local paths = { Path.new(points, false), Path.new(back, false) }
	local way = 1
	local startsAt: number? = nil
	kit:onSleep(function()
		rig.hide()
		trail.Rate = 0
		startsAt = nil
	end)
	kit:move(nil, function(_, context)
		startsAt = startsAt or context.time + settings.firstDelay
		local travelled = (context.time - startsAt :: number) * settings.speed
		local path = paths[way]
		if travelled < 0 then
			if context.night > 0.3 then
				startsAt = math.max(startsAt :: number, context.time + 1)
			end
			rig.hide()
			return
		elseif travelled > path.length then
			rig.hide()
			trail.Rate = 0
			way = 3 - way
			startsAt = context.time + between(settings.every)
			return
		end
		trail.Rate = 45
		local time = context.time
		local gallop = time * 2.3 * math.pi * 2
		local front, rear = math.sin(gallop) * 48, math.sin(gallop - 1.9) * 48
		rig.pose(path.at(travelled) * CFrame.new(0, math.sin(gallop) * 0.5, 0) * rad(math.sin(gallop - 0.6) * 9, 0, 0), {
			head = rad(math.sin(gallop - 1.2) * 9, 0, 0),
			tail = rad(0, math.sin(gallop) * 25, 0),
			frontRight = rad(front, 0, 0),
			frontLeft = rad(front * 0.8 + 12, 0, 0),
			backRight = rad(rear, 0, 0),
			backLeft = rad(rear * 0.8 - 12, 0, 0),
		})
	end)
end

---- Montagem ----

local function buildTufts(kit: Kit.Kit, config: any, blocked: { Circle })
	local colors = config.colors
	local placed = 0
	for _ = 1, config.tufts * 12 do
		if placed == config.tufts then
			return
		end
		local x = kit:pick({ -1, 1 }) * kit:between(17, 158)
		local z = if math.abs(x) < 74 then kit:between(8, 60) else kit:between(12, 60)
		local spot = Vector3.new(x, 0, z)
		local free = true
		for _, circle in blocked do
			free = free and (circle.position - spot).Magnitude > circle.radius + 0.8
		end
		if free then
			placed += 1
			local pieces = Props.tuft(kit:pick(colors.leaves), 0.9)
			table.insert(pieces, piece(0.5, 0.25, 0.5, 0.1, 0.95, 0, kit:pick(colors.petals), { turn = Vector3.new(10, 45, 0) }))
			kit:build(pieces, kit:at(x, 0, z, kit:between(0, 360)), kit:between(1, 1.5), true)
		end
	end
end

function Safe.build(kit: Kit.Kit, config: any)
	-- O que os coelhos contornam.
	local blocked: { Circle } = {}
	local function block(list: { any }, radius: number)
		for _, spot in list do
			table.insert(blocked, { position = kit:at(spot.x, 0, spot.z).Position, radius = radius })
		end
	end
	block(config.fountains, 8)
	block(config.lamps, 2.2)
	block(config.planters, 4.4)
	block(config.benches, 3.8)
	block(config.amphoras, 2.5)
	for _, lake in config.lakes do
		local reach = lake.width / 2 - 8
		block({ { x = lake.x - reach, z = lake.z }, { x = lake.x, z = lake.z }, { x = lake.x + reach, z = lake.z } }, 11)
	end

	buildMedallion(kit, config)
	buildSlabs(kit, config)
	buildGates(kit, config)
	buildLamps(kit, config)
	for _, fountain in config.fountains do
		buildFountain(kit, config, fountain)
	end
	for _, lake in config.lakes do
		buildLake(kit, config, lake)
		kit:animals(addSwan, config, lake)
	end
	for _, spot in config.cypresses do
		buildCypress(kit, config, spot)
	end
	for _, spot in config.planters do
		buildPlanter(kit, config, spot)
	end
	for _, spot in config.benches do
		buildBench(kit, config, spot)
	end
	for _, spot in config.amphoras do
		buildAmphora(kit, config, spot)
	end
	for _, spot in config.banners do
		buildBanner(kit, config, spot)
	end
	buildVines(kit, config)
	buildColumns(kit, config)
	buildZeus(kit, config)
	buildOlympus(kit, config)
	buildGardens(kit, config, blocked)
	buildTufts(kit, config, blocked)

	kit:animals(addDoves, config)
	kit:animals(addButterflies, config)
	kit:animals(addPeacock, config)
	kit:animals(addRam, config)
	kit:animals(addFireflies, config)
end

return Safe
