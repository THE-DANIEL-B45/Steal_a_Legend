--!strict
-- Floresta dos Yokais: laca e papel sob as cerejeiras. Ganha orelhas de raposa, um pagode e, no Mítico, o Oni com nove caudas.
local EggShape = require(script.Parent.EggShape)

local rgb, v2, v3 = Color3.fromRGB, Vector2.new, Vector3.new
local at, both, on = EggShape.at, EggShape.both, EggShape.on

local PURPLE, PURPLE_LIGHT, PURPLE_DARK = rgb(105, 45, 150), rgb(165, 90, 210), rgb(65, 28, 100)
local RED, RED_DARK, BLACK, NAVY = rgb(220, 25, 40), rgb(155, 15, 40), rgb(35, 25, 45), rgb(40, 45, 125)
local WHITE, PINK, PINK_LIGHT = rgb(255, 248, 245), rgb(255, 130, 190), rgb(255, 195, 225)
local ROPE, GOLD, LAMP, SPIRIT = rgb(235, 205, 140), rgb(250, 185, 35), rgb(240, 150, 0), rgb(130, 30, 225)
local LIT = { glow = true }

-- Flor de cerejeira, com -Z para fora.
local function blossom(b: EggShape.Builder, spot: CFrame, size: number)
	for petal = 0, 4 do
		b:block(v3(size * 0.36, size * 0.44, 0.12), spot * at(0, 0, 0, 0, 0, petal * 72) * at(0, size * 0.3, 0), if petal % 2 == 0 then PINK_LIGHT else WHITE)
	end
	b:block(v3(size * 0.28, size * 0.28, 0.2), spot, PINK)
end

-- Papel dobrado que pende da corda sagrada.
local function paper(b: EggShape.Builder, spot: CFrame, size: number)
	b:block(v3(0.34, 0.34, 0.08) * size, spot, WHITE)
	b:block(v3(0.34, 0.34, 0.08) * size, spot * at(0.16 * size, -0.3 * size, -0.02), WHITE)
	b:block(v3(0.34, 0.34, 0.08) * size, spot * at(0, -0.6 * size, 0), WHITE)
end

local function lantern(b: EggShape.Builder, spot: CFrame, size: number, color: Color3)
	b:block(v3(0.5, 0.6, 0.5) * size, spot, color, LIT)
	b:block(v3(0.6, 0.14, 0.6) * size, spot * at(0, 0.36 * size, 0), BLACK)
	b:block(v3(0.6, 0.14, 0.6) * size, spot * at(0, -0.36 * size, 0), BLACK)
	b:block(v3(0.12, 0.3, 0.12) * size, spot * at(0, -0.55 * size, 0), RED)
end

-- Corda grossa, com os gomos inclinados.
local function rope(b: EggShape.Builder, y: number, radius: number, count: number, width: number)
	local length = 2 * math.pi * radius / count * 1.25
	b:around(count, function(turn, index)
		b:block(v3(length, width, width), turn * at(0, y, -radius, 0, 0, 24), if index % 2 == 0 then ROPE else rgb(205, 165, 95))
	end)
end

return {
	nest = function(b)
		b:cylinder(0.3, 6, at(0, 0.15, 0), BLACK)
		b:cylinder(0.24, 5.4, at(0, 0.32, 0), RED)
		b:cylinder(0.16, 3.9, at(0, 0.46, 0), PINK_LIGHT)
		rope(b, 0.78, 2.25, 14, 0.62)
		b:around(6, function(turn)
			paper(b, turn * at(0, 0.6, -2.68), 0.85)
		end)
		b:around(4, function(turn, index)
			local corner = turn * CFrame.Angles(0, math.pi / 6, 0) * at(0, 0, -2.85)
			b:block(v3(0.34, 1.1, 0.34), corner * at(0, 0.6, 0), RED)
			b:block(v3(0.46, 0.2, 0.46), corner * at(0, 1.2, 0), BLACK)
			if index % 2 == 0 then
				lantern(b, corner * at(0, 1.72, 0), 0.9, LAMP)
			else
				b:block(v3(0.3, 0.3, 0.3), corner * at(0, 1.42, 0, 45, 45), GOLD)
			end
		end)
		b:around(5, function(turn, index)
			blossom(b, turn * at(0.5, 1.1, -2.3, 65, index * 20), 0.62)
		end)
	end,

	body = function(b, level, tone)
		EggShape.shell(b, { PURPLE_DARK, PURPLE_DARK, PURPLE, PURPLE, PURPLE_LIGHT, WHITE, WHITE, if level >= 5 then GOLD else RED })
		-- Nuvens que sobem no branco e flores
		b:around(7, function(_, index)
			b:block(v3(0.5, 0.2 + index % 2 * 0.16, 0.16), on(1.72, index * 360 / 7), WHITE)
		end)
		blossom(b, on(1.3, 28, 0.06), 0.72)
		blossom(b, on(1.55, 150, 0.06), 0.72)
		blossom(b, on(1.2, 215, 0.06), 0.6)
		blossom(b, on(1.55, 300, 0.06), 0.6)
		b:block(v3(0.5, 0.2, 0.5), at(0, 2.88, 0, 0, 45), GOLD)
		EggShape.gems(b, level, tone, GOLD)
		if level >= 2 then
			-- Corda sagrada
			rope(b, 0.45, 1.05, 10, 0.32)
			b:around(5, function(_, index)
				paper(b, on(0.4, index * 72 + 36, 0.28), 0.62)
			end)
			EggShape.band(b, 2.08, 0.14, RED)
		end
		if level >= 3 then
			-- Orelhas de raposa e riscos da máscara
			both(function(side)
				local ear = at(side * 0.58, 2.35, -0.1, 0, 0, side * -14)
				b:block(v3(0.62, 0.42, 0.36), ear * at(0, 0.2, 0), WHITE)
				b:pyramid(0.62, 0.95, ear * at(0, 0.4, 0), WHITE)
				b:block(v3(0.3, 0.5, 0.12), ear * at(0, 0.35, -0.2), PINK)
				if level < 6 then
					b:block(v3(0.5, 0.15, 0.14), on(1.92, side * -26) * at(0, 0, 0, 0, 0, side * 20), BLACK)
					b:block(v3(0.42, 0.12, 0.14), on(1.62, side * -48, 0.05) * at(0, 0, 0, 0, 0, side * -12), RED)
				end
			end)
			if level < 6 then
				b:block(v3(0.22, 0.4, 0.14), on(2.25, 0, 0.02), RED)
			end
		end
		if level >= 4 then
			-- Torii por trás, com lanternas
			both(function(side)
				b:block(v3(0.34, 3.5, 0.34), at(side * 1.65, 1.75, 0.5), RED)
				b:block(v3(0.46, 0.35, 0.46), at(side * 1.65, 0.18, 0.5), BLACK)
				lantern(b, at(side * 1.65, 2.35, -0.05), 0.85, LAMP)
			end)
			b:block(v3(3.9, 0.26, 0.3), at(0, 3, 0.5), RED)
			b:block(v3(4.5, 0.32, 0.5), at(0, 3.62, 0.5), RED)
			b:block(v3(4.8, 0.2, 0.64), at(0, 3.86, 0.5), if level >= 5 then GOLD else BLACK)
			both(function(side)
				b:block(v3(0.65, 0.22, 0.66), at(side * 2.45, 3.98, 0.5, 0, 0, side * 22), if level >= 5 then GOLD else BLACK)
			end)
			b:block(v3(0.5, 0.62, 0.36), at(0, 3.3, 0.5), GOLD)
		end
		if level >= 5 then
			-- Telhado de pagode
			for roof = 0, 1 do
				local width = 2.3 - roof * 0.75
				local y = 2.85 + roof * 0.62
				b:block(v3(width, 0.22, width), at(0, y, 0), NAVY)
				b:block(v3(width * 0.62, 0.4, width * 0.62), at(0, y + 0.3, 0), RED)
				b:around(4, function(turn)
					b:block(v3(width, 0.12, 0.14), turn * at(0, y - 0.08, -width / 2), GOLD)
					b:block(v3(0.24, 0.24, 0.6), turn * at(width / 2, y + 0.12, -width / 2, 32, -45), GOLD)
				end)
			end
			b:crystal(0.3, 1, at(0, 4.05, 0), GOLD)
		end
		if level >= 6 then
			-- A máscara do Oni
			local face = on(1.65, 0, 0.12)
			b:block(v3(1.7, 1.3, 0.45), face, RED)
			b:block(v3(1.3, 0.5, 0.5), face * at(0, -0.75, 0), RED_DARK)
			b:block(v3(0.4, 0.42, 0.4), face * at(0, -0.1, -0.3), rgb(250, 70, 65))
			b:block(v3(1.1, 0.3, 0.14), face * at(0, -0.58, -0.24), BLACK)
			both(function(side)
				b:block(v3(0.48, 0.22, 0.14), face * at(side * 0.45, 0.2, -0.22, 0, 0, side * 18), rgb(245, 180, 0), LIT)
				b:block(v3(0.68, 0.2, 0.3), face * at(side * 0.45, 0.45, -0.2, 0, 0, side * 22), BLACK)
				b:pyramid(0.2, 0.58, face * at(side * 0.38, -0.74, -0.32), WHITE)
				b:curve(face, { v3(side * 0.6, 0.6, 0), v3(side * 0.95, 0.95, -0.3), v3(side * 1.15, 1.5, -0.55), v3(side * 1, 2.05, -0.7) }, 0.42, 0.14, BLACK, nil, GOLD)
			end)
			-- Nove caudas em leque
			for tail = -4, 4 do
				local lean = math.rad(tail * 20)
				local out, up = math.sin(lean), math.cos(lean)
				local points = {}
				for step = 0, 4 do
					local far = step * 0.8
					local wave = math.sin(step * 1.1 + tail) * 0.22
					table.insert(points, v3(out * far + up * wave, up * far - out * wave, step * 0.14))
				end
				local root = at(tail * 0.14, 1.1, 1.15)
				b:curve(root, points, 0.42, 0.52, WHITE, nil, PINK)
				b:block(Vector3.one * 0.5, root * CFrame.new(points[5]) * at(0, 0, 0, 45, 0, tail * 20), if tail % 2 == 0 then rgb(225, 25, 95) else SPIRIT, LIT)
			end
		end
	end,

	aura = function(b, level, tone)
		if level >= 3 then
			-- Pétalas
			b:spin(at(0, 1.5, 0, 12), 0.12, 0.3, function()
				b:around(if level >= 5 then 9 else 5, function(turn, index)
					b:block(v3(0.42, 0.08, 0.28), turn * at(0, index % 3 * 0.45 - 0.4, -2.3, 35, 25, 20), if index % 2 == 0 then PINK else PINK_LIGHT)
				end)
			end)
		end
		if level >= 4 then
			-- Fogos-fátuos
			b:spin(at(0, 1.9, 0, -8), -0.12, 0.35, function()
				b:around(if level >= 6 then 7 else 4, function(turn, index)
					local flame = turn * at(0, 0, -2.8)
					local color = if index % 2 == 0 then SPIRIT else tone
					b:block(Vector3.one * 0.42, flame * at(0, 0, 0, 0, 45), color, LIT)
					b:block(v3(0.26, 0.4, 0.26), flame * at(0.04, 0.38, 0), color, LIT)
					b:block(v3(0.14, 0.32, 0.14), flame * at(-0.04, 0.68, 0), PINK_LIGHT, LIT)
				end)
			end)
		end
		if level >= 5 then
			b:spin(at(0, 0.4, 0), 0.08, 0.05, function()
				b:ring(2.6, 18, v2(0.2, 0.2), GOLD)
				b:around(6, function(turn)
					paper(b, turn * at(0, 0.1, -2.75), 0.7)
				end)
			end)
		end
		if level >= 6 then
			-- Katanas de ponta para baixo
			b:spin(at(0, 1.7, 0), 0.09, 0.35, function()
				b:around(6, function(turn)
					local sword = turn * at(0, 0, -3.4, 10)
					b:block(v3(0.28, 1.9, 0.1), sword * at(0, -0.5, 0), rgb(215, 220, 235))
					b:block(v3(0.09, 1.9, 0.14), sword * at(0.15, -0.5, 0), tone, LIT)
					b:block(v3(0.6, 0.12, 0.4), sword * at(0, 0.5, 0), GOLD)
					b:block(v3(0.22, 0.8, 0.22), sword * at(0, 0.95, 0), BLACK)
				end)
			end)
		end
	end,
} :: EggShape.Theme
