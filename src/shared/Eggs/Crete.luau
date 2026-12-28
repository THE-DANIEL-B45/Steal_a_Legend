--!strict
-- Labirinto de Creta: um vaso de mármore com faixas gregas, que vira templo e, no Mítico, o próprio Minotauro.
local EggShape = require(script.Parent.EggShape)

local rgb, v2, v3 = Color3.fromRGB, Vector2.new, Vector3.new
local at, both, on = EggShape.at, EggShape.both, EggShape.on

local MARBLE, SHADE, BLUE = rgb(248, 240, 222), rgb(222, 206, 178), rgb(25, 85, 210)
local RED, GOLD, GOLD_DARK = rgb(215, 40, 35), rgb(250, 185, 35), rgb(200, 130, 25)
local BRONZE, BRONZE_DARK, LAUREL = rgb(150, 80, 45), rgb(95, 48, 30), rgb(95, 165, 60)

-- A grega: ganchos em volta da casca.
local function meander(b: EggShape.Builder, y: number, count: number, color: Color3)
	b:around(count, function(_, index)
		local spot = on(y, (index - 1) * 360 / count, 0.04)
		b:block(v3(0.12, 0.42, 0.14), spot * at(-0.2, 0, 0), color)
		b:block(v3(0.42, 0.12, 0.14), spot * at(0, 0.16, 0), color)
		b:block(v3(0.12, 0.3, 0.14), spot * at(0.16, 0.05, 0), color)
	end)
end

-- Louro: folhas em par ao longo de uma volta aberta na frente.
local function laurel(b: EggShape.Builder, y: number, wide: number, color: Color3)
	both(function(side)
		for step = 1, 6 do
			local turn = CFrame.Angles(0, math.rad(side * (18 + step * 22)), 0)
			b:block(v3(0.46, 0.2, 0.12), turn * at(0, y + 0.1, -wide, 0, 0, side * 32), color)
			b:block(v3(0.46, 0.2, 0.12), turn * at(0, y - 0.08, -wide, 0, 0, side * -26), color)
		end
	end)
end

return {
	nest = function(b)
		b:cylinder(0.28, 6.2, at(0, 0.14, 0), SHADE)
		b:cylinder(0.3, 5.4, at(0, 0.32, 0), MARBLE)
		b:cylinder(0.16, 3.9, at(0, 0.5, 0), RED)
		-- Muro baixo de mármore com a grega azul
		b:around(12, function(turn, index)
			b:block(v3(1.3, 0.55, 0.5), turn * at(0, 0.7, -2.25), if index % 2 == 0 then MARBLE else SHADE)
			b:block(v3(1.05, 0.2, 0.12), turn * at(0, 0.62, -2.5), BLUE)
			b:block(v3(0.22, 0.42, 0.12), turn * at(if index % 2 == 0 then 0.3 else -0.3, 0.7, -2.52), BLUE)
		end)
		b:around(4, function(turn)
			local corner = turn * at(0, 0, -2.75, 0, 0) * at(0, 0, 0)
			b:cylinder(1.3, 0.5, corner * at(0, 0.9, 0), RED)
			b:block(v3(0.75, 0.22, 0.75), corner * at(0, 0.36, 0), GOLD)
			b:block(v3(0.8, 0.24, 0.8), corner * at(0, 1.62, 0), GOLD)
			b:block(v3(0.4, 0.4, 0.4), corner * at(0, 1.92, 0, 0, 45), BLUE)
		end)
		b:around(8, function(turn, index)
			b:block(v3(0.7, 0.14, 0.34), turn * CFrame.Angles(0, math.pi / 8, 0) * at(0, 1.02, -2.25, 0, 0, if index % 2 == 0 then 16 else -16), LAUREL)
		end)
	end,

	body = function(b, level, tone)
		EggShape.shell(b, { SHADE, MARBLE, MARBLE, MARBLE, BLUE, MARBLE, MARBLE, if level >= 2 then GOLD else SHADE })
		meander(b, 1.575, 8, GOLD)
		EggShape.band(b, 0.2, 0.16, BLUE)
		EggShape.gems(b, level, tone, GOLD)
		if level >= 2 then
			EggShape.band(b, 1.33, 0.12, GOLD)
			EggShape.band(b, 1.82, 0.12, GOLD)
			laurel(b, 2.3, 0.95, LAUREL)
		end
		if level >= 3 then
			EggShape.band(b, 0.4, 0.2, RED)
			-- Chifres pequenos e alças de ânfora
			local long = if level >= 6 then 1.75 elseif level >= 5 then 1.35 else 1
			both(function(side)
				b:curve(
					at(side * 0.55, 2.35, 0),
					{ v3(0, 0, 0), v3(side * 0.6 * long, 0.12, 0), v3(side * 1.05 * long, 0.55 * long, -0.1), v3(side * 1.05 * long, 1.15 * long, -0.25), v3(side * 0.8 * long, 1.6 * long, -0.35) },
					0.5 * math.sqrt(long),
					0.16,
					if level >= 5 then GOLD_DARK else MARBLE,
					nil,
					if level >= 5 then rgb(255, 225, 110) else BRONZE
				)
			end)
		end
		if level >= 4 then
			-- Colunas de um templo em volta
			b:around(4, function(turn)
				local corner = turn * at(1.25, 0, -1.25)
				b:cylinder(1.9, 0.36, corner * at(0, 1.05, 0), if level >= 5 then GOLD else RED)
				b:block(v3(0.6, 0.2, 0.6), corner * at(0, 0.1, 0), MARBLE)
				b:block(v3(0.62, 0.22, 0.62), corner * at(0, 2.05, 0), GOLD)
				b:block(v3(0.32, 0.32, 0.32), corner * at(0, 2.36, 0, 45, 45), tone, { glow = true })
			end)
		end
		if level >= 5 then
			-- Elmo de hoplita: crista vermelha sobre ouro
			b:block(v3(1.35, 0.3, 1.35), at(0, 2.85, 0), GOLD)
			b:block(v3(0.34, 0.5, 1.9), at(0, 3.2, 0.1), GOLD_DARK)
			for step = -3, 3 do
				b:block(v3(0.42, 1.05 - math.abs(step) * 0.14, 0.42), at(0, 3.75 - math.abs(step) * 0.1, step * 0.36 + 0.15, step * 9), if step % 2 == 0 then RED else rgb(250, 80, 50))
			end
			laurel(b, 2.3, 1.05, GOLD)
		end
		if level >= 6 then
			-- A cara do touro
			local face = on(1.55, 0, 0.2)
			b:block(v3(1.5, 1.25, 0.6), face * at(0, 0.2, 0), BRONZE)
			b:block(v3(1.05, 0.65, 0.7), face * at(0, -0.55, -0.2), rgb(200, 125, 75))
			both(function(side)
				b:block(v3(0.42, 0.26, 0.2), face * at(side * 0.42, 0.35, -0.3, 0, 0, side * 16), rgb(230, 25, 10), { glow = true })
				b:block(v3(0.58, 0.18, 0.3), face * at(side * 0.42, 0.6, -0.3, 0, 0, side * 20), BRONZE_DARK)
				b:block(v3(0.18, 0.18, 0.12), face * at(side * 0.25, -0.5, -0.55), BRONZE_DARK)
				b:block(v3(0.7, 0.3, 0.2), face * at(side * 1.05, 0.35, 0.1, 0, 0, side * -14), BRONZE_DARK)
			end)
			b:block(v3(0.55, 0.12, 0.14), face * at(0, -0.92, -0.6), GOLD)
			both(function(side)
				b:block(v3(0.12, 0.34, 0.14), face * at(side * 0.22, -0.76, -0.6), GOLD)
			end)
		end
	end,

	aura = function(b, level, tone)
		if level >= 3 then
			b:spin(at(0, 1.3, 0, 8), 0.1, 0.12, function()
				b:around(if level >= 5 then 8 else 4, function(turn)
					b:block(v3(0.36, 0.36, 0.14), turn * at(0, 0, -2.2, 0, 0, 45), GOLD)
				end)
			end)
		end
		if level >= 4 then
			-- Machados duplos
			b:spin(at(0, 1.7, 0), -0.09, 0.3, function()
				b:around(if level >= 6 then 4 else 2, function(turn)
					local axe = turn * at(0, 0, -2.75, 0, 0, 14)
					b:block(v3(0.16, 1.7, 0.16), axe, BRONZE)
					both(function(side)
						b:block(v3(0.42, 0.5, 0.14), axe * at(side * 0.28, 0.5, 0), GOLD)
						b:block(v3(0.22, 0.95, 0.12), axe * at(side * 0.55, 0.5, 0), tone, { glow = true })
					end)
				end)
			end)
		end
		if level >= 5 then
			b:spin(at(0, 0.3, 0), 0.07, 0, function()
				b:ring(2.55, 16, v2(0.24, 0.24), GOLD)
			end)
		end
		if level >= 6 then
			-- O labirinto: muros com passagens, em voltas contrárias
			for lap = 1, 2 do
				b:spin(at(0, 0.25, 0), if lap == 1 then 0.05 else -0.05, 0, function()
					local radius = 2.45 + lap * 0.35
					b:around(12, function(turn, index)
						if index % 4 ~= 0 then
							b:block(v3(radius * 0.54, 0.5, 0.24), turn * at(0, 0, -radius), if lap == 1 then MARBLE else BLUE)
							b:block(v3(radius * 0.54, 0.14, 0.3), turn * at(0, 0.3, -radius), GOLD)
						end
					end)
				end)
			end
		end
	end,
} :: EggShape.Theme
