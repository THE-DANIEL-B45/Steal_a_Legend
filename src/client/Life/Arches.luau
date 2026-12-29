--!strict
-- O que fecha por cima o portal de cada região, das colunas da entrada (Life/Places) até o meio do corredor.
-- Tudo fica acima de y = 25 e é fino, para não tapar a vista. O torii dos Yokais está em Places/Yokai.
local Kit = require(script.Parent:WaitForChild("Kit"))

local piece = Kit.piece
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new()
local FACING = Vector3.new(0, 90, 0) -- cilindro de frente para quem entra
local SIDES = { -1, 1 }
local NEON = { neon = true }

type Pieces = { Kit.Piece }

local Arches = {}

local function lighter(color: Color3, share: number): Color3
	return color:Lerp(WHITE, share)
end

local function darker(color: Color3, share: number): Color3
	return color:Lerp(BLACK, share)
end

local function tilt(degrees: number): Kit.Extra
	return { turn = Vector3.new(0, 0, degrees) }
end

-- Divide um arco de `count` partes, das pontas (x = ±half, y = base) até o alto (y = base + rise).
-- `share`: 0 no meio e 1 nas pontas.
local function curve(half: number, base: number, rise: number, count: number, draw: (x: number, y: number, length: number, angle: number, share: number, index: number) -> ())
	local function point(index: number): Vector2
		local at = index / count * 2 - 1
		return Vector2.new(at * half, base + rise * (1 - at * at))
	end
	for index = 1, count do
		local from, to = point(index - 1), point(index)
		local middle, step = (from + to) / 2, to - from
		draw(middle.X, middle.Y, step.Magnitude, math.deg(math.atan2(step.Y, step.X)), math.abs(middle.X) / half, index)
	end
end

-- Dois galhos que se encontram, com folhas, cipós floridos e lanternas de fada.
function Arches.forest(kit: Kit.Kit, colors: any, z: number)
	local pieces: Pieces = {}
	curve(79, 28, 14, 20, function(x, y, length, angle, share, index)
		local thick = 1.3 + share * 1.9
		table.insert(pieces, piece(length + 1, thick, thick, x, y, 0, if index % 2 == 0 then colors.wood else lighter(colors.wood, 0.06), tilt(angle)))
		local leaf = colors.leaves[index % #colors.leaves + 1]
		table.insert(pieces, piece(7.4 + share * 1.6, 2.4 + share, 4.6 + share * 2, x, y + 1.6 + share, 0.3, leaf, { turn = Vector3.new(0, index * 23 % 40 - 20, angle * 0.7) }))
		if index % 3 == 1 then
			table.insert(pieces, piece(4.2, 2, 3.6, x + 1.5, y + 3.6 + share, 0, lighter(leaf, 0.16), { turn = Vector3.new(0, 20, angle * 0.5) }))
		end
		local drop = 2.6 + index * 7 % 5 * 0.7
		table.insert(pieces, piece(0.35, drop, 0.35, x + 1, y - drop / 2 - 0.6, 0.6, colors.leaves[3]))
		table.insert(pieces, piece(1.1, 1.1, 1.1, x + 1, y - drop - 0.8, 0.6, colors.flowers[index % #colors.flowers + 1], { turn = Vector3.new(45, 0, 45) }))
	end)
	local lanterns: Pieces = {}
	for _, spot in { Vector2.new(-42, 34.4), Vector2.new(0, 38), Vector2.new(42, 34.4) } do
		table.insert(pieces, piece(0.2, 3, 0.2, spot.X, spot.Y + 1.6, 0, colors.woodDark))
		table.insert(pieces, piece(2, 0.4, 2, spot.X, spot.Y, 0, colors.woodDark))
		table.insert(lanterns, piece(1.4, 1.9, 1.4, spot.X, spot.Y - 1.1, 0, colors.fairy, NEON))
	end
	kit:build(pieces, kit:at(0, 0, z))
	kit:nightGlow(kit:build(lanterns, kit:at(0, 0, z)), colors.fairy, colors.fairyNight)
end

-- Viga azul com meandros e um frontão vazado, com o machado de duas lâminas no meio.
function Arches.crete(kit: Kit.Kit, colors: any, z: number)
	local pieces: Pieces = {
		piece(155, 1.7, 2.4, 0, 30.6, 0, colors.cobalt),
		piece(155, 0.5, 2.9, 0, 29.6, 0, colors.gold),
		piece(155, 0.5, 2.9, 0, 31.6, 0, colors.gold),
		-- Machado
		piece(0.7, 7, 0.7, 0, 35, 0, colors.goldDark),
		piece(1.4, 0.8, 1.4, 0, 38.6, 0, colors.gold),
	}
	for _, side in SIDES do
		table.insert(pieces, piece(77, 1.1, 2.2, side * 38, 36, 0, colors.cream, tilt(-side * 5.9)))
		table.insert(pieces, piece(77.4, 0.6, 2.8, side * 38, 36.9, 0, colors.red, tilt(-side * 5.9)))
		table.insert(pieces, piece(2.4, 2.2, 0.6, side * 1.3, 35.6, 0, colors.gold))
		table.insert(pieces, piece(1, 4.4, 0.6, side * 2.9, 35.6, 0, lighter(colors.gold, 0.35)))
	end
	for index = -12, 12 do
		local color = if index % 2 == 0 then colors.gold else colors.white
		table.insert(pieces, piece(1.1, 1.1, 2.7, index * 6, 30.6, 0, color, tilt(if index % 2 == 0 then 45 else 0)))
	end
	-- Buganvília caindo das pontas da viga.
	for _, side in SIDES do
		for index = 1, 3 do
			local color = colors.bougainvillea[index]
			table.insert(pieces, piece(3.4, 1.8, 2.6, side * (76 - index * 3.4), 29.6 - (3 - index) * 0.9, 0.6, color, tilt(side * index * 9)))
		end
	end
	kit:build(pieces, kit:at(0, 0, z))
end

-- Arco de basalto rachado de lava, com um martelo gigante pendurado por correntes.
function Arches.forge(kit: Kit.Kit, colors: any, z: number)
	local pieces: Pieces = {}
	curve(78, 28, 14, 19, function(x, y, length, angle, share, index)
		local thick = 2 + share * 1.4
		local color = if index % 2 == 0 then colors.basalt else colors.basaltLight
		table.insert(pieces, piece(length + 0.8, thick, 2.8 + share, x, y + index * 5 % 3 * 0.25, 0, color, tilt(angle + index * 7 % 5 - 2)))
		if index % 2 == 0 then
			table.insert(pieces, piece(length * 0.7, 0.45, 3.2 + share, x, y, 0, colors.lava, { turn = Vector3.new(0, 0, angle + 6), neon = true }))
		else
			table.insert(pieces, piece(1.1, thick + 0.8, 3.4 + share, x, y, 0, colors.bronze, tilt(angle)))
		end
	end)
	for index = 0, 3 do
		local wide = index % 2 == 0
		table.insert(pieces, piece(if wide then 1.1 else 0.4, 1.3, if wide then 0.4 else 1.1, 0, 40.4 - index * 1.05, 0, colors.ironLight))
	end
	for _, item in {
		piece(1.1, 4.4, 1.1, 0, 35, 0, colors.wood),
		piece(1.6, 0.7, 1.6, 0, 36.6, 0, colors.gold),
		piece(7.6, 3.4, 3.2, 0, 32, 0, colors.iron),
		piece(1.4, 4, 3.8, -3.6, 32, 0, colors.bronze),
		piece(1.4, 4, 3.8, 3.6, 32, 0, colors.bronze),
		piece(1.7, 1.7, 3.6, 0, 32, 0, colors.lavaHot, { turn = Vector3.new(0, 0, 45), neon = true }),
	} do
		table.insert(pieces, item)
	end
	kit:build(pieces, kit:at(0, 0, z))
end

-- Onda de mármore e ouro com corais, pérolas acesas e uma concha no alto.
function Arches.atlantis(kit: Kit.Kit, colors: any, z: number)
	local pieces: Pieces = {}
	local pearls: Pieces = {}
	curve(78, 29, 12, 22, function(x, y, length, angle, share, index)
		table.insert(pieces, piece(length + 0.5, 1.5 + share * 0.7, 2.2, x, y, 0, colors.marble, tilt(angle)))
		table.insert(pieces, piece(length + 0.5, 0.5, 2.7, x, y - 0.9 - share * 0.35, 0, colors.gold, tilt(angle)))
		if share < 0.12 then
			return -- a concha fica aqui
		elseif index % 2 == 0 then
			table.insert(pearls, piece(1.4, 1.4, 1.4, x, y + 1.6 + share * 0.3, 0, colors.cyan, { shape = "Ball", neon = true }))
		else
			local color = colors.coral[index % #colors.coral + 1]
			for branch = -1, 1 do
				local size = if branch == 0 then 3.4 else 2.4
				table.insert(pieces, piece(0.8, size, 0.8, x + branch * 1, y + 0.6 + size / 2, 0, lighter(color, (branch + 1) * 0.1), tilt(-branch * 26)))
			end
		end
	end)
	for index = -3, 3 do
		local color = lighter(Color3.fromRGB(255, 130, 165), if index % 2 == 0 then 0.35 else 0)
		local turn = CFrame.new(0, 40.6, 0) * CFrame.Angles(0, 0, math.rad(-index * 24))
		local rib = piece(2.1, 5.6 - math.abs(index) * 0.35, 1.3, 0, 0, 0, color)
		rib.at = turn * CFrame.new(0, 2.8, 0)
		table.insert(pieces, rib)
	end
	table.insert(pieces, piece(4.6, 1.2, 2.4, 0, 40.6, 0, colors.gold))
	table.insert(pearls, piece(2.6, 2.6, 2.6, 0, 42.2, 0.9, colors.shine, { shape = "Ball", neon = true }))
	kit:build(pieces, kit:at(0, 0, z))
	kit:nightGlow(kit:build(pearls, kit:at(0, 0, z)), colors.cyan, lighter(colors.cyan, 0.35))
end

-- Duas vigas cruzadas no alto, como a frente de uma casa viking, com neve, gelo e um escudo.
function Arches.nordic(kit: Kit.Kit, colors: any, z: number)
	local pieces: Pieces = {}
	local ANGLE, LENGTH = 10.5, 83
	for _, side in SIDES do
		-- Desenhado ao longo da viga, da coluna para o meio; a ponta passa do cruzamento.
		local root = CFrame.new(side * 78, 27, side * 0.7) * CFrame.Angles(0, if side > 0 then math.pi else 0, 0) * CFrame.Angles(0, 0, math.rad(ANGLE))
		local function add(item: Kit.Piece)
			item.at = root * item.at
			table.insert(pieces, item)
		end
		add(piece(LENGTH, 1.7, 1.5, LENGTH / 2, 0, 0, colors.wood))
		add(piece(LENGTH - 6, 0.5, 1.8, LENGTH / 2 - 3, -0.9, 0, colors.woodDark))
		add(piece(LENGTH - 8, 0.7, 2.1, LENGTH / 2 - 4, 1.1, 0, colors.snow))
		add(piece(3.4, 2.4, 2, LENGTH + 1, 0.3, 0, colors.red))
		add(piece(2.6, 0.8, 0.8, LENGTH - 0.4, 2, 0, colors.gold, tilt(-30)))
		for index = 1, 8 do
			add(piece(1, 2.2, 1.9, index * 9.5, 0, 0, colors.gold))
			add(piece(0.5, 0.9, 1.9, index * 9.5 + 4.6, 0, 0, colors.rune, NEON))
		end
		-- Pingentes de gelo, sempre na vertical.
		for index = 1, 13 do
			local at = (root * CFrame.new(index * 5.6, -1, 0)).Position
			local drop = 1.4 + index * 5 % 4 * 0.6
			table.insert(pieces, piece(0.7, drop, 0.7, at.X, at.Y - drop / 2, at.Z, lighter(colors.rune, 0.55)))
			table.insert(pieces, piece(0.35, drop * 0.6, 0.35, at.X, at.Y - drop * 1.2, at.Z, lighter(colors.rune, 0.7)))
		end
	end
	for _, item in {
		piece(1.8, 6.6, 6.6, 0, 40.6, 0, colors.gold, { shape = "Cylinder", turn = FACING }),
		piece(2.2, 5.6, 5.6, 0, 40.6, 0, colors.blue, { shape = "Cylinder", turn = FACING }),
		piece(0.9, 5.2, 2.5, 0, 40.6, 0, colors.snow),
		piece(5.2, 0.9, 2.5, 0, 40.6, 0, colors.snow),
		piece(2.9, 1.8, 1.8, 0, 40.6, 0, colors.gold, { shape = "Cylinder", turn = FACING }),
	} do
		table.insert(pieces, item)
	end
	kit:build(pieces, kit:at(0, 0, z))
end

-- Viga pintada com o sol alado no meio.
function Arches.egypt(kit: Kit.Kit, colors: any, z: number)
	local pieces: Pieces = {
		piece(157, 1.8, 2.6, 0, 29.6, 0, colors.stone),
		piece(157, 0.5, 3, 0, 28.5, 0, colors.lapis),
		piece(157, 0.7, 3.2, 0, 30.8, 0, colors.gold),
		piece(1.6, 6.4, 6.4, 0, 34.6, 0, colors.gold, { shape = "Cylinder", turn = FACING }),
		piece(1.9, 4.8, 4.8, 0, 34.6, 0, colors.glow, { shape = "Cylinder", turn = FACING, neon = true }),
	}
	for index = -18, 18 do
		if index ~= 0 then
			local color = if index % 3 == 0 then colors.brick elseif index % 3 == 1 then colors.turquoise else colors.lapis
			table.insert(pieces, piece(1.1, 1.1, 2.9, index * 4.2, 29.6, 0, color, tilt(if index % 3 == 0 then 45 else 0)))
		end
	end
	for _, side in SIDES do
		-- Penas em três fileiras, abertas para cima.
		for row, look in { { 19, colors.lapis }, { 15, colors.turquoise }, { 10, colors.gold } } :: { { any } } do
			local length = look[1]
			table.insert(pieces, piece(length, 1.5, 1.4 - row * 0.2, side * (2.6 + length / 2), 37.4 - row * 1.4 + length * 0.05, 0, look[2], tilt(side * 6)))
			table.insert(pieces, piece(1.6, 1.5, 1.3 - row * 0.2, side * (3 + length), 37.7 - row * 1.4 + length * 0.1, 0, lighter(look[2], 0.25), tilt(side * 30)))
		end
		-- Naja de cada lado do sol.
		table.insert(pieces, piece(0.8, 3, 0.9, side * 3.9, 32.4, 0.4, colors.gold, tilt(side * 10)))
		table.insert(pieces, piece(1.7, 1.6, 0.7, side * 4.2, 33.8, 0.5, darker(colors.gold, 0.12)))
	end
	kit:build(pieces, kit:at(0, 0, z))
end

return Arches
