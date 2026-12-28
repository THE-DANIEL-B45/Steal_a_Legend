--!strict
-- Forja Vulcânica: obsidiana com lava por dentro. Racha, ganha ferro e espinhos, e o Mítico é um vulcão com o olho do Ciclope.
local EggShape = require(script.Parent.EggShape)

local rgb, v2, v3 = Color3.fromRGB, Vector2.new, Vector3.new
local at, both, on = EggShape.at, EggShape.both, EggShape.on

local STONE, STONE_LIGHT, STONE_DARK = rgb(70, 50, 72), rgb(98, 70, 92), rgb(44, 32, 50)
local LAVA, FIRE, HOT = rgb(235, 70, 5), rgb(240, 130, 0), rgb(245, 190, 20)
local IRON, STEEL, GOLD = rgb(88, 86, 104), rgb(150, 150, 170), rgb(250, 180, 35)
local LIT = { glow = true }

local function flame(b: EggShape.Builder, spot: CFrame, size: number)
	b:block(v3(size, size, size), spot * at(0, size * 0.4, 0, 0, 45), LAVA, LIT)
	b:block(v3(size * 0.7, size, size * 0.7), spot * at(0, size, 0, 0, 20), FIRE, LIT)
	b:block(v3(size * 0.38, size * 0.8, size * 0.38), spot * at(0, size * 1.65, 0, 0, 45), HOT, LIT)
end

return {
	nest = function(b)
		b:cylinder(0.24, 6, at(0, 0.12, 0), STONE_DARK)
		b:cylinder(0.2, 4.3, at(0, 0.34, 0), LAVA, LIT)
		b:cylinder(0.2, 2.6, at(0, 0.38, 0), FIRE, LIT)
		-- Rochas em volta da poça, umas mais altas
		b:around(10, function(turn, index)
			local height = 0.8 + index * 7 % 4 * 0.18
			b:block(v3(1.35, height, 0.95), turn * at(0, height / 2, -2.45, -10, index * 13 % 20 - 10, index * 17 % 16 - 8), if index % 3 == 0 then STONE_LIGHT elseif index % 3 == 1 then STONE else STONE_DARK)
			if index % 2 == 0 then
				b:block(v3(0.16, height * 0.9, 0.12), turn * at(0.2, height * 0.5, -2.98, -10, 0, 18), LAVA, LIT)
			end
		end)
		b:around(5, function(turn, index)
			b:crystal(0.55, 1.1 + index % 2 * 0.5, turn * at(0.75, 0.2, -2.8, -24, 20), STONE_DARK)
			-- Lava que escapa
			b:block(v3(0.32, 0.1, 1), turn * at(-0.6, 0.08, -3, 0, 14), FIRE, LIT)
		end)
		-- Bigorna e martelo de miniatura
		b:block(v3(0.5, 0.35, 0.4), at(2.7, 0.75, -1.4, 0, 60), IRON)
		b:block(v3(1, 0.3, 0.5), at(2.7, 1.05, -1.4, 0, 60), STEEL)
	end,

	body = function(b, level, tone)
		local metal = if level >= 5 then GOLD else IRON
		EggShape.shell(b, { STONE_DARK, STONE, STONE, STONE_LIGHT, STONE, STONE, STONE_LIGHT, STONE_DARK })
		-- Rachaduras de lava
		local cracks = if level >= 3 then 6 else if level == 2 then 4 else 3
		b:around(cracks, function(_, index)
			local degrees = (index - 1) * 360 / cracks + 20
			local points = {}
			for step, wave in { 0, 14, -6, 12, -4 } do
				table.insert(points, on(0.55 + step * 0.35, degrees + wave).Position)
			end
			b:curve(CFrame.identity, points, 0.24, 0.12, LAVA, LIT, HOT)
		end)
		b:block(v3(0.6, 0.2, 0.6), at(0, 2.85, 0), LAVA, LIT)
		EggShape.gems(b, level, tone, metal)
		if level >= 2 then
			EggShape.band(b, 0.35, 0.2, metal)
			b:around(6, function(turn)
				b:block(v3(0.45, 0.45, 0.4), turn * at(0, 2.85, -0.5, -20, 0, 8), STONE_DARK)
			end)
		end
		if level >= 3 then
			-- Cinta de ferro rebitada, com espinhos
			EggShape.band(b, 1.92, 0.26, metal)
			b:around(8, function(_, index)
				local spot = on(1.92, (index - 1) * 45)
				if index % 2 == 1 then
					b:block(v3(0.24, 0.24, 0.2), spot, STEEL)
				else
					b:pyramid(0.42, 0.85, spot * at(0, 0, 0, -90), STEEL)
				end
			end)
		end
		if level >= 4 then
			-- Cratera acesa
			for step = 0, 2 do
				local width = 1.7 - step * 0.32
				b:block(v3(width, 0.3, width), at(0, 2.75 + step * 0.28, 0, 0, step * 22), if step % 2 == 0 then STONE_DARK else STONE_LIGHT)
			end
			flame(b, at(0, 3.4, 0), 0.7)
			b:around(5, function(turn, index)
				b:crystal(0.4, 1.1 + index % 2 * 0.4, turn * at(0, 0.3, -1.05, -52), STONE_DARK)
				b:block(v3(0.22, 0.8 + index % 2 * 0.3, 0.16), turn * at(0.2, 2.5, -0.92, -16), FIRE, LIT)
			end)
		end
		if level >= 5 then
			-- Chifres de ferro em brasa e placas de ouro
			both(function(side)
				b:curve(at(side * 0.8, 2.3, 0), { v3(0, 0, 0), v3(side * 0.7, 0.1, 0), v3(side * 1.2, 0.6, 0), v3(side * 1.3, 1.4, 0), v3(side * 1, 2.1, 0) }, 0.5, 0.18, STONE_DARK, nil, LAVA)
				b:block(v3(0.6, 0.6, 0.3), on(1.45, side * 90, 0.05), GOLD)
				b:block(v3(0.32, 0.32, 0.42), on(1.45, side * 90, 0.05) * at(0, 0, 0, 0, 0, 45), LAVA, LIT)
			end)
			b:around(4, function(turn)
				b:pyramid(0.4, 0.75, turn * CFrame.Angles(0, math.pi / 4, 0) * at(0, 2.9, -0.85, -18), GOLD)
			end)
		end
		if level >= 6 then
			-- O olho do Ciclope
			local eye = on(1.5, 0, 0.08)
			b:block(v3(1.5, 1.15, 0.3), eye, STONE_DARK)
			b:block(v3(1.25, 0.8, 0.4), eye, rgb(255, 240, 205))
			b:block(v3(0.66, 0.74, 0.5), eye, LAVA, LIT)
			b:block(v3(0.2, 0.62, 0.6), eye, STONE_DARK)
			b:block(v3(1.75, 0.35, 0.65), eye * at(0, 0.65, 0, 0, 0, -5), GOLD)
			b:block(v3(1.4, 0.22, 0.5), eye * at(0, -0.55, 0), GOLD)
			-- Asas de fogo
			both(function(side)
				for feather = 0, 4 do
					local long = 2.6 - feather * 0.32
					local blade = at(side * 0.75, 1.7, 0.95, 0, side * 14, -side * (28 + feather * 21))
					b:block(v3(0.46, long, 0.2), blade * at(0, long / 2, 0), if feather % 2 == 0 then LAVA else FIRE, LIT)
					b:block(v3(0.5, long * 0.42, 0.3), blade * at(0, long * 0.21, 0), STONE_DARK)
				end
			end)
			b:around(4, function(turn)
				flame(b, turn * CFrame.Angles(0, math.pi / 4, 0) * at(0, 0.1, -1.7), 0.42)
			end)
		end
	end,

	aura = function(b, level, tone)
		if level >= 3 then
			-- Pedras derretidas
			b:spin(at(0, 1.3, 0, 12), 0.13, 0.2, function()
				b:around(if level >= 5 then 7 else 4, function(turn, index)
					local size = 0.32 + index % 3 * 0.1
					b:block(Vector3.one * size, turn * at(0, 0, -2.2, 35, 20, 40), STONE)
					b:block(Vector3.one * size * 0.8, turn * at(0, 0, -2.2, 70, 50, 10), LAVA, LIT)
				end)
			end)
		end
		if level >= 4 then
			-- Martelos da forja
			b:spin(at(0, 1.9, 0, -6), -0.1, 0.3, function()
				b:around(if level >= 6 then 4 else 2, function(turn)
					local hammer = turn * at(0, 0, -2.75, 0, 0, 20)
					b:block(v3(0.18, 1.5, 0.18), hammer, rgb(125, 70, 45))
					b:block(v3(1, 0.5, 0.5), hammer * at(0, 0.8, 0), if level >= 5 then GOLD else STEEL)
					b:block(v3(0.24, 0.54, 0.54), hammer * at(0, 0.8, 0), tone, LIT)
				end)
			end)
		end
		if level >= 5 then
			b:spin(at(0, 3.4, 0), 0.3, 0.12, function()
				b:around(4, function(turn)
					flame(b, turn * at(0, 0, -0.55), 0.34)
				end)
			end)
		end
		if level >= 6 then
			-- Correntes em brasa cruzadas
			both(function(side)
				b:spin(at(0, 1.6, 0, side * 24), side * 0.07, 0.15, function()
					b:around(20, function(turn, index)
						b:block(v3(0.78, 0.36, 0.16), turn * at(0, 0, -3.1, if index % 2 == 0 then 0 else 90), if index % 5 == 0 then LAVA else STEEL, { glow = index % 5 == 0 })
					end)
				end)
			end)
		end
	end,
} :: EggShape.Theme
