--!strict
-- Floresta Encantada: uma semente viva. Brota, ganha cogumelos e galhadas, e o Mítico é um espírito da mata com asas.
local EggShape = require(script.Parent.EggShape)

local rgb, v2, v3 = Color3.fromRGB, Vector2.new, Vector3.new
local at, both, on = EggShape.at, EggShape.both, EggShape.on

local BARK, BARK_DARK, TWIG = rgb(120, 70, 40), rgb(84, 48, 30), rgb(170, 112, 62)
local LEAF, LEAF_LIGHT, LEAF_DARK = rgb(70, 175, 55), rgb(150, 220, 65), rgb(25, 105, 55)
local PINK, PINK_LIGHT, WHITE = rgb(240, 85, 165), rgb(255, 170, 210), rgb(250, 245, 230)
local RED, GOLD, CYAN = rgb(220, 45, 45), rgb(250, 190, 40), rgb(0, 190, 200)

local function flower(b: EggShape.Builder, spot: CFrame, size: number, color: Color3)
	b:block(v3(size, size * 0.42, 0.14), spot, color)
	b:block(v3(size * 0.42, size, 0.14), spot, color)
	b:block(v3(size * 0.4, size * 0.4, 0.24), spot, GOLD)
end

-- Com o pé em `spot` e o Y para cima.
local function mushroom(b: EggShape.Builder, spot: CFrame, size: number, cap: Color3, glow: boolean?)
	b:block(v3(size * 0.35, size * 0.8, size * 0.35), spot * at(0, size * 0.4, 0), WHITE)
	b:block(v3(size, size * 0.35, size), spot * at(0, size * 0.85, 0), cap, { glow = glow })
	b:block(v3(size * 0.65, size * 0.3, size * 0.65), spot * at(0, size * 1.1, 0), cap, { glow = glow })
	if not glow then
		b:block(v3(size * 0.25, size * 0.2, size * 1.04), spot * at(size * 0.15, size * 0.87, 0), WHITE)
	end
end

local BED_LEAVES = { LEAF_DARK, rgb(45, 130, 50), rgb(120, 135, 40), rgb(205, 110, 40), rgb(225, 165, 45), rgb(160, 75, 40) }

-- Metade da frente de uma folha, com a ponta em -Z. A base fica escondida debaixo da camada de dentro.
local function leaf(b: EggShape.Builder, spot: CFrame, width: number, length: number, color: Color3)
	both(function(side)
		b:wedge(v3(0.14, width / 2, length), spot * at(side * width / 4, 0, 0, 0, 0, -side * 90), color)
	end)
end

return {
	guardianNestScale = 1.35,
	-- A cama do Ent Ancestral: um tapete redondo de folhas caídas, cercado de gravetos trançados.
	guardianNest = function(b)
		b:cylinder(0.2, 15, at(0, 0.1, 0), BARK_DARK)
		-- De fora para dentro, cada camada cobre a base da anterior: raio, folhas e altura.
		for _, layer in { v3(6.7, 22, 0.36), v3(5.3, 18, 0.42), v3(3.9, 14, 0.48), v3(2.5, 9, 0.54), v3(1.1, 5, 0.6) } do
			b:around(layer.Y, function(turn, index)
				local color = BED_LEAVES[b.random:NextInteger(1, #BED_LEAVES)]
				local spot = turn * at(0, layer.Z + index % 2 * 0.03, -layer.X, 6, b.random:NextNumber(-22, 22))
				leaf(b, spot, 2.5, 2.7, color)
			end)
		end
		b:around(20, function(turn, index)
			local even = index % 2 == 0
			b:block(v3(3.1, 0.5, 0.5), turn * at(0, 0.5, -7.7, 0, 12, if even then 9 else -7), if index % 3 == 0 then TWIG elseif even then BARK else BARK_DARK)
			b:block(v3(2.5, 0.42, 0.42), turn * at(0.7, 0.95, -7.5, 0, -14, if even then -11 else 8), if even then TWIG else BARK)
		end)
		b:around(10, function(turn, index)
			leaf(b, turn * at(0.5, 1.15, -8, 20, 25), 1.5, 1.9, if index % 2 == 0 then LEAF else LEAF_LIGHT)
		end)
		mushroom(b, at(-8, 0.1, 3.8), 1.5, RED)
		mushroom(b, at(-7, 0.1, 5.4), 0.95, RED)
		mushroom(b, at(7.8, 0.1, 4.2), 1.2, CYAN, true)
		mushroom(b, at(8.6, 0.1, 2.4), 0.75, CYAN, true)
		flower(b, at(-7.7, 1.35, -2.2, 60, 70), 1, PINK)
		flower(b, at(7.4, 1.35, -3.2, 60, -60), 0.9, WHITE)
		flower(b, at(2.4, 1.35, 7.7, 60, 160), 0.9, PINK_LIGHT)
	end,

	nest = function(b)
		b:cylinder(0.3, 5.6, at(0, 0.15, 0), BARK_DARK)
		b:cylinder(0.3, 4, at(0, 0.36, 0), LEAF_LIGHT)
		-- Gravetos trançados em duas voltas
		b:around(11, function(turn, index)
			local color = if index % 3 == 0 then TWIG elseif index % 3 == 1 then BARK else BARK_DARK
			b:block(v3(2.3, 0.42, 0.42), turn * at(0, 0.45, -2.45, 0, 12, if index % 2 == 0 then 10 else -8), color)
			b:block(v3(1.9, 0.36, 0.36), turn * at(0.5, 0.85, -2.3, 0, -14, if index % 2 == 0 then -12 else 9), if index % 2 == 0 then TWIG else BARK)
		end)
		b:around(5, function(turn, index)
			b:block(v3(0.9, 0.12, 0.6), turn * at(0.4, 1.02, -2.4, 18, 30, 10), if index % 2 == 0 then LEAF else LEAF_LIGHT)
			b:block(v3(0.24, 0.24, 1), turn * at(-0.7, 0.8, -2.9, 25, 15), TWIG)
		end)
		mushroom(b, at(2.5, 0.1, -1.7), 0.85, RED)
		mushroom(b, at(-2.9, 0.1, 0.5), 0.65, CYAN, true)
		flower(b, at(-1.5, 0.95, -2.5, 25, 30), 0.6, PINK)
		flower(b, at(1.2, 0.95, -2.65, 25, -24), 0.5, WHITE)
	end,

	body = function(b, level, tone)
		local golden = level >= 5
		EggShape.shell(b, { LEAF_DARK, LEAF_DARK, rgb(40, 135, 55), LEAF, LEAF, rgb(105, 200, 60), LEAF_LIGHT })
		-- Pintas claras
		for _, spot in { v3(1.55, 35, 0.5), v3(1.95, -40, 0.4), v3(1.3, -20, 0.32), v3(1.7, 120, 0.5), v3(1.3, 165, 0.4), v3(2, 200, 0.4), v3(1.45, 250, 0.5) } do
			b:block(v3(spot.Z, spot.Z, 0.12), on(spot.X, spot.Y), rgb(215, 245, 120))
		end
		-- O broto
		b:block(v3(0.22, 0.6, 0.22), at(0, 3, 0), BARK)
		both(function(side)
			b:block(v3(0.75, 0.16, 0.42), at(side * 0.42, 3.25, 0, 0, 0, side * 24), LEAF_LIGHT)
			b:block(v3(0.4, 0.14, 0.26), at(side * 0.88, 3.4, 0, 0, 0, side * 8), LEAF)
		end)
		EggShape.gems(b, level, tone, if golden then GOLD else BARK)
		if level >= 2 then
			EggShape.wrap(b, v2(-30, 0.3), v2(330, 2.4), 12, v2(0.24, 0.16), BARK)
			flower(b, on(1.5, -58, 0.12), 0.7, PINK)
			flower(b, on(2.2, 65, 0.1), 0.55, WHITE)
			flower(b, on(1.4, 190, 0.12), 0.7, PINK_LIGHT)
		end
		if level >= 3 then
			b:around(8, function(turn, index)
				b:block(v3(0.62, 0.14, 0.8), turn * at(0, 2.6, -0.75, 28), if index % 2 == 0 then LEAF_LIGHT else LEAF_DARK)
			end)
			mushroom(b, on(0.75, 60, 0.2), 0.75, RED)
			mushroom(b, on(1.75, 100, 0.1), 0.5, CYAN, true)
			mushroom(b, on(0.75, 285, 0.2), 0.75, CYAN, true)
			mushroom(b, on(1.3, 235, 0.15), 0.55, RED)
		end
		if level >= 4 then
			local wood = if golden then GOLD else BARK
			-- Raízes e galhada
			b:around(6, function(turn)
				b:curve(turn, { v3(0, 0.75, -0.9), v3(0.1, 0.35, -1.35), v3(-0.15, 0.1, -1.8), v3(0.15, 0.05, -2.2) }, 0.4, 0.18, wood)
			end)
			both(function(side)
				b:curve(CFrame.identity, { v3(side * 0.5, 2.4, 0), v3(side * 1.1, 2.9, 0), v3(side * 1.5, 3.6, 0), v3(side * 1.35, 4.4, 0) }, 0.36, 0.18, wood)
				b:curve(CFrame.identity, { v3(side * 1.2, 3, 0), v3(side * 1.8, 3.2, -0.1), v3(side * 2.15, 3.8, -0.2) }, 0.26, 0.15, wood)
				for index, spot in { v3(1.35, 4.5, 0), v3(2.15, 3.95, -0.2), v3(1.55, 3.7, 0.2) } do
					b:block(v3(0.75, 0.5, 0.75), at(side * spot.X, spot.Y, spot.Z, 0, index * 25), if index == 2 then LEAF_LIGHT else LEAF)
				end
			end)
		end
		if level >= 5 then
			EggShape.band(b, 0.45, 0.2, GOLD)
			EggShape.band(b, 2.2, 0.18, GOLD)
			-- Copa dourada com frutos
			b:block(v3(1.7, 0.5, 1.7), at(0, 3.5, 0, 0, 20), LEAF)
			b:block(v3(1.3, 0.5, 1.3), at(0, 3.95, 0, 0, 50), LEAF_LIGHT)
			b:block(v3(0.75, 0.45, 0.75), at(0, 4.4, 0, 0, 10), GOLD)
			b:around(5, function(turn)
				b:block(v3(0.32, 0.32, 0.32), turn * at(0, 3.3, -0.95, 0, 45), rgb(235, 130, 0), { glow = true })
			end)
		end
		if level >= 6 then
			-- O rosto do espírito
			both(function(side)
				b:block(v3(0.5, 0.36, 0.2), on(1.75, side * -24, 0.05) * at(0, 0, 0, 0, 0, side * 16), rgb(235, 165, 0), { glow = true })
				b:block(v3(0.62, 0.18, 0.3), on(2.02, side * -24, 0.1) * at(0, 0, 0, 0, 0, side * 20), BARK_DARK)
				-- Asas de fada: duas de cada lado
				local root = at(side * 0.5, 1.6, 1.15)
				for index, wing in { v3(38, 2.9, 1), v3(98, 2.1, 0.8) } do
					local blade = root * at(0, 0, 0, 0, side * 20, -side * wing.X)
					b:block(v3(wing.Z, wing.Y, 0.12), blade * at(0, wing.Y / 2 + 0.2, 0), if index == 1 then rgb(225, 45, 150) else CYAN, { glow = true, clear = 0.15 })
					b:block(v3(wing.Z * 0.6, wing.Y * 0.35, 0.14), blade * at(0, wing.Y + 0.3, 0), WHITE, { glow = true, clear = 0.1 })
					b:block(v3(0.16, wing.Y + 0.5, 0.2), blade * at(0, wing.Y / 2, 0), GOLD)
				end
			end)
			b:block(v3(0.7, 0.16, 0.2), on(1.35, 0, 0.05), BARK_DARK)
			-- Coroa de flores
			b:around(6, function(turn, index)
				flower(b, turn * at(0, 2.85, -1, 30), 0.72, if index % 2 == 0 then PINK else WHITE)
			end)
		end
	end,

	aura = function(b, level, tone)
		if level >= 3 then
			-- Folhas ao vento
			b:spin(at(0, 1.4, 0, 10), 0.14, 0.25, function()
				b:around(if level >= 5 then 7 else 4, function(turn, index)
					b:block(v3(0.55, 0.1, 0.32), turn * at(0, index % 3 * 0.35, -2.1, 30, 20, 25), if index % 2 == 0 then LEAF_LIGHT else LEAF)
				end)
			end)
		end
		if level >= 4 then
			b:spin(at(0, 2, 0, -14), -0.1, 0.4, function()
				b:around(5, function(turn, index)
					b:block(v3(0.2, 0.2, 0.2), turn * at(0, index % 2 * 0.8, -2.4, 45, 45), rgb(150, 215, 20), { glow = true })
				end)
			end)
		end
		if level >= 5 then
			b:spin(at(0, 3.9, 0), 0.12, 0.15, function()
				b:ring(1.9, 14, v2(0.14, 0.14), tone, { glow = true })
			end)
		end
		if level >= 6 then
			b:spin(at(0, 0.7, 0, 8), 0.08, 0.15, function()
				b:ring(2.9, 20, v2(0.2, 0.2), BARK)
				b:around(10, function(turn, index)
					flower(b, turn * at(0, 0, -2.9, 90), 0.8, if index % 2 == 0 then PINK else WHITE)
					b:block(v3(0.7, 0.12, 0.4), turn * at(0.7, 0.05, -2.9, 0, 30), LEAF)
				end)
			end)
		end
	end,
} :: EggShape.Theme
