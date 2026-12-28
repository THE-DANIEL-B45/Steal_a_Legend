--!strict
-- Atlantis: um ovo de escamas do fundo do mar. Ganha corais, uma concha e, no Mítico, o Kraken inteiro o abraça.
local EggShape = require(script.Parent.EggShape)

local rgb, v2, v3 = Color3.fromRGB, Vector2.new, Vector3.new
local at, both, on = EggShape.at, EggShape.both, EggShape.on

local DEEP, SEA, FOAM = rgb(20, 70, 195), rgb(0, 150, 225), rgb(130, 235, 250)
local SAND, PEARL = rgb(250, 225, 160), rgb(250, 240, 250)
local CORAL, ORANGE, YELLOW, PINK = rgb(250, 80, 95), rgb(255, 140, 45), rgb(255, 210, 40), rgb(255, 150, 195)
local PURPLE, PURPLE_LIGHT = rgb(150, 25, 175), rgb(210, 80, 225)
local GOLD, WATER = rgb(250, 185, 35), rgb(0, 150, 205)

-- Coral de blocos, com o pé em `spot`.
local function coral(b: EggShape.Builder, spot: CFrame, size: number, color: Color3)
	b:block(v3(0.32, 1.2, 0.32) * size, spot * at(0, 0.6 * size, 0), color)
	b:block(v3(0.55, 0.26, 0.28) * size, spot * at(0.3 * size, 0.6 * size, 0), color)
	b:block(v3(0.26, 0.65, 0.26) * size, spot * at(0.5 * size, 0.95 * size, 0), color)
	b:block(v3(0.45, 0.24, 0.26) * size, spot * at(-0.26 * size, 0.85 * size, 0), color)
	b:block(v3(0.24, 0.5, 0.24) * size, spot * at(-0.42 * size, 1.15 * size, 0), color)
end

local function starfish(b: EggShape.Builder, spot: CFrame, size: number, color: Color3)
	for arm = 0, 4 do
		b:block(v3(size * 0.32, size * 0.6, 0.16), spot * at(0, 0, 0, 0, 0, arm * 72) * at(0, size * 0.3, 0), color)
	end
	b:block(v3(size * 0.34, size * 0.34, 0.24), spot, YELLOW)
end

return {
	nest = function(b)
		b:cylinder(0.26, 6, at(0, 0.13, 0), SAND)
		b:cylinder(0.24, 4.2, at(0, 0.36, 0), rgb(255, 240, 200))
		-- Uma concha aberta: cada gomo se inclina para fora
		b:around(12, function(turn, index)
			local color = if index % 2 == 0 then PINK else rgb(255, 205, 220)
			b:block(v3(1.12, 1.15, 0.34), turn * at(0, 0.65, -2.35, -32), color)
			b:block(v3(0.8, 0.28, 0.42), turn * at(0, 1.18, -2.72, -32), PEARL)
		end)
		b:around(4, function(turn, index)
			b:ball(Vector3.one * 0.62, turn * at(0.75, 0.3, -3), PEARL)
			coral(b, turn * at(-1.2, 0.1, -2.95, 0, 40), 0.8 + index % 2 * 0.25, if index % 2 == 0 then ORANGE else CORAL)
		end)
		starfish(b, at(0.2, 0.32, -3.05, 80, 20), 0.75, ORANGE)
		-- Algas
		both(function(side)
			b:curve(at(side * 2.6, 0.1, 1.3), { v3(0, 0, 0), v3(0.15, 0.5, 0), v3(-0.12, 1, 0), v3(0.12, 1.5, 0) }, 0.3, 0.18, rgb(35, 185, 95))
		end)
	end,

	body = function(b, level, tone)
		EggShape.shell(b, { DEEP, DEEP, rgb(10, 100, 210), SEA, SEA, rgb(40, 185, 235), rgb(75, 210, 240), FOAM })
		-- Escamas, em fileiras alternadas
		for row = 0, 2 do
			b:around(8, function(_, index)
				local spot = on(1.25 + row * 0.42, (index - 1) * 45 + row % 2 * 22.5, 0.02)
				b:block(v3(0.52, 0.34, 0.12), spot * at(0, 0, 0, -10), if (index + row) % 3 == 0 then FOAM elseif row == 1 then rgb(10, 100, 210) else rgb(0, 200, 220))
			end)
		end
		EggShape.gems(b, level, tone, if level >= 5 then GOLD else PEARL)
		if level >= 2 then
			-- Ondas de espuma
			b:around(10, function(_, index)
				b:block(v3(0.5, 0.2 + index % 2 * 0.16, 0.22), on(0.45, index * 36, 0.04), rgb(240, 252, 255))
			end)
			starfish(b, on(2, 35, 0.1), 0.62, ORANGE)
			starfish(b, on(1.5, 205, 0.1), 0.62, CORAL)
		end
		if level >= 3 then
			coral(b, on(0.35, 55, 0.15), 1, CORAL)
			coral(b, on(0.35, 125, 0.15), 0.85, YELLOW)
			coral(b, on(0.35, 235, 0.15), 1, PINK)
			coral(b, on(0.35, 305, 0.15), 0.85, ORANGE)
			b:ball(Vector3.one * 0.7, at(0, 3.05, 0), PEARL)
		end
		if level >= 4 then
			-- Leque de concha atrás e uma pérola acesa em cima
			for rib = -4, 4 do
				local long = 2.5 - math.abs(rib) * 0.16
				local blade = at(0, 1.7, 0.95, 10, 0, rib * -20)
				b:block(v3(0.6, long, 0.24), blade * at(0, long / 2, 0), if rib % 2 == 0 then PINK else rgb(255, 215, 225))
				b:block(v3(0.5, 0.3, 0.32), blade * at(0, long, 0), if level >= 5 then GOLD else PEARL)
			end
			b:ball(Vector3.one * 0.95, at(0, 3.15, 0), rgb(120, 215, 240), { glow = true })
		end
		if level >= 5 then
			-- Coroa de Poseidon: tridentes de ouro
			EggShape.band(b, 2.35, 0.26, GOLD, nil, 0.25)
			b:around(5, function(turn)
				local spot = turn * at(0, 2.45, -0.92, -12)
				b:block(v3(0.7, 0.16, 0.16), spot * at(0, 0.3, 0), GOLD)
				for prong = -1, 1 do
					b:crystal(0.17, if prong == 0 then 0.95 else 0.65, spot * at(prong * 0.27, 0.3, 0), GOLD)
				end
			end)
			-- Barbatanas
			both(function(side)
				for spine = 0, 2 do
					b:block(v3(0.2, 1.7 - spine * 0.35, 0.42), at(side * 1.15, 1.5 - spine * 0.35, 0.1, 0, side * 12, -side * (38 + spine * 26)) * at(0, 0.75, 0), if spine % 2 == 0 then rgb(0, 200, 220) else DEEP)
				end
			end)
		end
		if level >= 6 then
			-- O Kraken: tentáculos que sobem do chão e os olhos na frente
			b:around(8, function(_, index)
				local start = (index - 1) * 45 + 22.5
				local points = {}
				for step = 0, 5 do
					local out = ({ 1.15, 0.8, 0.3, 0.2, 0.42, 0.9 })[step + 1]
					table.insert(points, on(({ 0.15, 0.25, 0.8, 1.45, 2, 2.35 })[step + 1], start + step * 9, out).Position)
				end
				b:curve(CFrame.identity, points, 0.56, 0.24, PURPLE, nil, PURPLE_LIGHT)
				for step = 3, 5 do
					b:block(Vector3.one * 0.22, CFrame.new(points[step] * v3(1.14, 1, 1.14)), rgb(255, 190, 235))
				end
			end)
			b:block(v3(1.85, 0.85, 0.6), on(1.85, 0, 0.12), PURPLE)
			both(function(side)
				local eye = on(1.85, 0, 0.45) * at(side * 0.46, 0.05, 0, 0, 0, side * 10)
				b:block(v3(0.62, 0.6, 0.2), eye, rgb(245, 200, 0), { glow = true })
				b:block(v3(0.16, 0.46, 0.28), eye, rgb(35, 10, 45))
				b:block(v3(0.76, 0.2, 0.36), eye * at(0, 0.36, 0, 0, 0, side * 8), PURPLE_LIGHT)
			end)
		end
	end,

	aura = function(b, level, tone)
		if level >= 3 then
			-- Bolhas
			b:spin(at(0, 1.5, 0), 0.1, 0.35, function()
				b:around(if level >= 5 then 9 else 5, function(turn, index)
					b:ball(Vector3.one * (0.28 + index % 3 * 0.14), turn * at(0, index % 4 * 0.5 - 0.5, -2.15), rgb(190, 240, 255), { clear = 0.25 })
				end)
			end)
		end
		if level >= 4 then
			-- Anéis de água
			both(function(side)
				if side == 1 or level >= 5 then
					b:spin(at(0, 1.35, 0, side * 14), side * 0.16, 0.15, function()
						b:ring(2.55, 18, v2(0.34, 0.13), WATER, { glow = true, clear = 0.25 })
						b:around(3, function(turn)
							b:block(v3(0.42, 0.42, 0.42), turn * at(0, 0.2, -2.55, 0, 45, 45), tone, { glow = true })
						end)
					end)
				end
			end)
		end
		if level >= 5 then
			-- Peixes de ouro nadando em volta
			b:spin(at(0, 2.4, 0, 6), -0.12, 0.3, function()
				b:around(4, function(turn)
					local fish = turn * at(0, 0, -2.9)
					b:block(v3(0.8, 0.42, 0.26), fish, YELLOW)
					b:block(v3(0.3, 0.55, 0.14), fish * at(0.52, 0, 0), ORANGE)
					b:block(v3(0.32, 0.22, 0.12), fish * at(0, 0.3, 0), ORANGE)
				end)
			end)
		end
		if level >= 6 then
			-- Tridentes de pé, em roda
			b:spin(at(0, 1.6, 0), 0.06, 0.35, function()
				b:around(5, function(turn)
					local spear = turn * at(0, 0, -3.35)
					b:block(v3(0.18, 2.5, 0.18), spear, GOLD)
					b:block(v3(0.95, 0.18, 0.18), spear * at(0, 1.2, 0), GOLD)
					for prong = -1, 1 do
						b:crystal(0.2, if prong == 0 then 1 else 0.75, spear * at(prong * 0.38, 1.2, 0), tone, { glow = true })
					end
				end)
			end)
		end
	end,
} :: EggShape.Theme
