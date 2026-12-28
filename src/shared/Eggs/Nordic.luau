--!strict
-- Reinos Nórdicos: gelo com neve em cima e runas. Vira um guerreiro de elmo e, no Mítico, Jörmungandr se enrola nele.
local EggShape = require(script.Parent.EggShape)

local rgb, v2, v3 = Color3.fromRGB, Vector2.new, Vector3.new
local at, both, on = EggShape.at, EggShape.both, EggShape.on

local ICE, ICE_LIGHT, ICE_DARK = rgb(85, 170, 245), rgb(170, 220, 255), rgb(30, 90, 205)
local SNOW, FUR = rgb(248, 252, 255), rgb(225, 205, 180)
local WOOD, WOOD_DARK, STEEL = rgb(135, 80, 50), rgb(95, 55, 38), rgb(150, 162, 190)
local RED, GOLD, RUNE = rgb(205, 40, 45), rgb(250, 185, 35), rgb(0, 150, 225)
local SCALE, SCALE_LIGHT, SCALE_DARK = rgb(15, 135, 120), rgb(150, 220, 130), rgb(8, 85, 90)
local LIT = { glow = true }

-- Três desenhos de runa, que se alternam.
local function rune(b: EggShape.Builder, spot: CFrame, size: number, kind: number, color: Color3)
	b:block(v3(0.13, 1, 0.12) * size, spot, color, LIT)
	if kind % 3 == 0 then
		b:block(v3(0.13, 0.5, 0.12) * size, spot * at(0.17 * size, 0.27 * size, 0, 0, 0, 45), color, LIT)
		b:block(v3(0.13, 0.5, 0.12) * size, spot * at(-0.17 * size, 0.27 * size, 0, 0, 0, -45), color, LIT)
	elseif kind % 3 == 1 then
		b:block(v3(0.13, 0.5, 0.12) * size, spot * at(0.16 * size, 0.34 * size, 0, 0, 0, 50), color, LIT)
		b:block(v3(0.13, 0.5, 0.12) * size, spot * at(0.16 * size, 0.02, 0, 0, 0, 50), color, LIT)
	else
		b:block(v3(0.13, 0.62, 0.12) * size, spot * at(0, 0, 0, 0, 0, 52), color, LIT)
	end
end

local function shield(b: EggShape.Builder, spot: CFrame, size: number, paint: Color3)
	b:cylinder(0.16, size, spot * at(0, 0, 0, 90), STEEL)
	b:cylinder(0.22, size * 0.8, spot * at(0, 0, 0, 90), paint)
	b:block(v3(size * 0.78, size * 0.16, 0.26), spot, SNOW)
	b:block(v3(size * 0.16, size * 0.78, 0.26), spot, SNOW)
	b:block(v3(size * 0.3, size * 0.3, 0.38), spot, GOLD)
end

return {
	nest = function(b)
		b:cylinder(0.26, 6.2, at(0, 0.13, 0), SNOW)
		b:cylinder(0.26, 4.2, at(0, 0.36, 0), FUR)
		-- Toras com neve em cima
		b:around(8, function(turn, index)
			b:block(v3(2.1, 0.62, 0.62), turn * at(0, 0.55, -2.35, 0, 7, if index % 2 == 0 then 5 else -5), if index % 2 == 0 then WOOD else WOOD_DARK)
			b:block(v3(1.45, 0.22, 0.74), turn * at(if index % 2 == 0 then 0.2 else -0.2, 0.94, -2.35, 0, 7), SNOW)
			b:block(v3(0.7, 0.3, 0.6), turn * at(0.3, 0.52, -1.75, -20, index * 19), rgb(245, 230, 210))
		end)
		b:around(5, function(turn, index)
			b:crystal(0.55, 1.25 + index % 2 * 0.55, turn * at(0.4, 0, -2.75, -26), ICE, { clear = 0.08 })
			b:crystal(0.38, 0.95, turn * at(-0.25, 0, -2.95, -38, 0, 14), ICE_LIGHT, { clear = 0.08 })
		end)
		-- Pedras com runas
		b:around(3, function(turn, index)
			local stone = turn * CFrame.Angles(0, math.rad(35), 0) * at(0, 0.7, -3, -8)
			b:block(v3(0.85, 1.4, 0.4), stone, rgb(105, 125, 165))
			b:block(v3(0.9, 0.2, 0.46), stone * at(0, 0.74, 0), SNOW)
			rune(b, stone * at(0, 0, -0.2), 0.9, index, RUNE)
		end)
	end,

	body = function(b, level, tone)
		EggShape.shell(b, { ICE_DARK, ICE_DARK, ICE, ICE, ICE_LIGHT, ICE_LIGHT, SNOW, SNOW })
		-- Neve que escorre do alto
		b:around(9, function(_, index)
			local drop = 0.3 + index * 5 % 4 * 0.14
			b:block(v3(0.48, drop, 0.2), on(2.08 - drop / 2, index * 40), SNOW)
		end)
		b:block(v3(0.7, 0.22, 0.7), at(0, 2.86, 0, 0, 20), SNOW)
		for _, spot in { v3(1.5, 25, 0.6), v3(0.6, 330, 0.5), v3(1.3, 160, 0.6), v3(1.5, 260, 0.5) } do
			b:block(v3(0.14, spot.Z, 0.12), on(spot.X, spot.Y) * at(0, 0, 0, 0, 0, 35), SNOW)
		end
		EggShape.gems(b, level, tone, if level >= 5 then GOLD else STEEL)
		if level >= 2 then
			b:around(6, function(_, index)
				rune(b, on(1.42, (index - 1) * 60 + 30, 0.02), 0.62, index, RUNE)
			end)
			EggShape.band(b, 0.35, 0.22, WOOD)
		end
		if level >= 3 then
			-- Cristais que brotam da base
			b:around(7, function(turn, index)
				b:crystal(0.42 + index % 2 * 0.12, 1.15 + index % 3 * 0.3, turn * at(0, 0.1, -0.85, -46 + index % 2 * 10), if index % 2 == 0 then ICE else ICE_LIGHT, { clear = 0.06 })
			end)
		end
		if level >= 4 then
			-- Elmo com chifres
			local metal = if level >= 5 then GOLD else STEEL
			b:block(v3(1.85, 0.3, 1.85), at(0, 2.2, 0), metal)
			b:block(v3(1.55, 0.45, 1.55), at(0, 2.55, 0), if level >= 5 then rgb(225, 150, 30) else rgb(110, 122, 155))
			b:block(v3(1.05, 0.35, 1.05), at(0, 2.92, 0), metal)
			b:block(v3(0.28, 1.05, 1.7), at(0, 2.7, 0), metal)
			b:block(v3(0.3, 0.75, 0.2), at(0, 1.85, -1.08), metal)
			both(function(side)
				b:curve(at(side * 0.85, 2.4, 0), { v3(0, 0, 0), v3(side * 0.55, 0.05, 0), v3(side * 1, 0.45, 0), v3(side * 1.1, 1.1, 0), v3(side * 0.9, 1.65, 0) }, 0.48, 0.16, rgb(245, 232, 205), nil, WOOD)
				shield(b, on(1.4, side * 90, 0.2), 1.25, if side > 0 then RED else ICE_DARK)
			end)
		end
		if level >= 5 then
			-- Asas de valquíria e coroa de gelo
			both(function(side)
				for feather = 0, 4 do
					local long = 2.9 - feather * 0.32
					local blade = at(side * 0.95, 1.75, 0.75, 0, side * 18, -side * (30 + feather * 17))
					b:block(v3(0.4, long, 0.16), blade * at(0, long / 2, 0), if feather % 2 == 0 then SNOW else ICE_LIGHT)
					b:block(v3(0.44, long * 0.4, 0.26), blade * at(0, long * 0.2, 0), GOLD)
				end
			end)
			b:around(6, function(turn)
				b:crystal(0.3, 0.9, turn * at(0, 3, -0.45, -16), rgb(40, 165, 230), LIT)
			end)
		end
		if level >= 6 then
			-- Jörmungandr: duas voltas e a cabeça por cima do ombro
			EggShape.wrap(b, v2(150, 0.2), v2(660, 1.85), 22, v2(0.42, 0.62), SCALE, nil, 0.3, SCALE_DARK)
			for step = 0, 10 do
				local spot = on(0.3 + step * 0.15, 172 + step * 46, 0.62)
				b:pyramid(0.26, 0.42, spot * at(0, 0, 0, -90), SCALE_LIGHT)
			end
			local neck = on(1.85, 300, 0.3).Position
			b:curve(CFrame.identity, { neck, neck + v3(0.45, 0.45, -0.35), neck + v3(0.1, 1.05, -0.75), neck + v3(-0.45, 1.35, -1) }, 0.62, 0.58, SCALE_DARK)
			local head = CFrame.new(neck + v3(-0.85, 1.4, -1.2)) * at(0, 0, 0, 0, 25)
			b:block(v3(0.95, 0.52, 1.25), head * at(0, 0.12, 0), SCALE)
			b:block(v3(0.8, 0.2, 1.1), head * at(0, -0.34, 0.05, 14), SCALE_LIGHT)
			both(function(side)
				b:block(v3(0.16, 0.24, 0.32), head * at(side * 0.45, 0.24, -0.2), rgb(245, 190, 0), LIT)
				b:pyramid(0.14, 0.38, head * at(side * 0.28, -0.1, -0.55, 180), SNOW)
				b:pyramid(0.24, 0.8, head * at(side * 0.3, 0.32, 0.4, 42), GOLD)
			end)
			b:block(v3(0.12, 0.06, 0.7), head * at(0, -0.2, -0.9), RED)
		end
	end,

	aura = function(b, level, tone)
		if level >= 3 then
			-- Flocos
			b:spin(at(0, 1.6, 0, 8), 0.1, 0.25, function()
				b:around(if level >= 5 then 8 else 4, function(turn, index)
					local flake = turn * at(0, index % 3 * 0.5 - 0.4, -2.2)
					for arm = 0, 2 do
						b:block(v3(0.1, 0.6, 0.1), flake * at(0, 0, 0, 0, 0, arm * 60), SNOW)
					end
				end)
			end)
		end
		if level >= 4 then
			-- Pedras com runas
			b:spin(at(0, 1.4, 0, -7), -0.07, 0.25, function()
				b:around(if level >= 6 then 6 else 4, function(turn, index)
					local stone = turn * at(0, 0, -2.75)
					b:block(v3(0.7, 1.15, 0.3), stone, rgb(105, 125, 165))
					rune(b, stone * at(0, 0, -0.16), 0.8, index, tone)
				end)
			end)
		end
		if level >= 5 then
			b:spin(at(0, 0.35, 0), 0.06, 0, function()
				b:ring(2.6, 18, v2(0.2, 0.2), RUNE, LIT)
			end)
		end
		if level >= 6 then
			-- Mjölnir com raios
			b:spin(at(0, 5, 0), 0.12, 0.25, function()
				b:block(v3(1.9, 0.95, 0.95), at(0, 0, 0), STEEL)
				both(function(side)
					b:block(v3(0.22, 1.12, 1.12), at(side * 0.9, 0, 0), GOLD)
					b:curve(at(side * 1.05, 0, 0), { v3(0, 0, 0), v3(side * 0.35, 0.35, 0.1), v3(side * 0.6, -0.2, 0), v3(side * 1.15, 0.2, 0) }, 0.18, 0.08, RUNE, LIT)
				end)
				b:block(v3(0.3, 1.02, 1.02), at(0, 0, 0), tone, LIT)
				b:block(v3(0.28, 1.4, 0.28), at(0, 1.1, 0), WOOD)
				b:block(v3(0.42, 0.3, 0.42), at(0, 1.85, 0), GOLD)
			end)
			b:spin(at(0, 1.6, 0, 20), 0.35, 0, function()
				b:around(3, function(turn)
					b:curve(turn, { v3(-1.3, 0, -3), v3(-0.6, 0.4, -3.25), v3(-0.1, -0.3, -3.3), v3(0.6, 0.35, -3.25), v3(1.3, 0, -3) }, 0.16, 0.08, RUNE, LIT)
				end)
			end)
		end
	end,
} :: EggShape.Theme
