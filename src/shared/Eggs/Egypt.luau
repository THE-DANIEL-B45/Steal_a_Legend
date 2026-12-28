--!strict
-- Deserto Egípcio: um tesouro de ouro e lápis-lazúli. Ganha o olho de Hórus, a máscara do faraó e, no Mítico, o sol de Rá.
local EggShape = require(script.Parent.EggShape)

local rgb, v2, v3 = Color3.fromRGB, Vector2.new, Vector3.new
local at, both, on = EggShape.at, EggShape.both, EggShape.on

local SAND, SAND_LIGHT, SAND_DARK = rgb(240, 190, 110), rgb(255, 225, 160), rgb(205, 145, 75)
local GOLD, GOLD_DARK = rgb(255, 190, 30), rgb(215, 135, 20)
local LAPIS, TURQUOISE, RED = rgb(25, 65, 200), rgb(0, 185, 190), rgb(215, 50, 40)
local WHITE, BLACK, SUN = rgb(255, 250, 235), rgb(30, 25, 45), rgb(240, 145, 0)
local LIT = { glow = true }

local function obelisk(b: EggShape.Builder, spot: CFrame, height: number, tip: Color3, lit: boolean?)
	b:block(v3(0.72, 0.22, 0.72), spot * at(0, 0.11, 0), SAND_DARK)
	b:block(v3(0.48, height, 0.48), spot * at(0, height / 2 + 0.2, 0), SAND_LIGHT)
	b:block(v3(0.54, 0.16, 0.54), spot * at(0, height * 0.35 + 0.2, 0), LAPIS)
	b:block(v3(0.54, 0.16, 0.54), spot * at(0, height * 0.7 + 0.2, 0), TURQUOISE)
	b:pyramid(0.56, 0.6, spot * at(0, height + 0.2, 0), tip, { glow = lit })
end

-- Ankh, com o meio em `spot`.
local function ankh(b: EggShape.Builder, spot: CFrame, size: number, color: Color3, lit: boolean?)
	local options = { glow = lit }
	b:block(v3(0.2, 0.75, 0.16) * size, spot * at(0, -0.3 * size, 0), color, options)
	b:block(v3(0.72, 0.2, 0.16) * size, spot * at(0, 0.02, 0), color, options)
	both(function(side)
		b:block(v3(0.14, 0.42, 0.16) * size, spot * at(side * 0.18 * size, 0.38 * size, 0), color, options)
	end)
	b:block(v3(0.5, 0.15, 0.16) * size, spot * at(0, 0.62 * size, 0), color, options)
end

return {
	nest = function(b)
		-- Base de pirâmide, em degraus
		b:block(v3(5.7, 0.26, 5.7), at(0, 0.13, 0), SAND_DARK)
		b:block(v3(4.9, 0.26, 4.9), at(0, 0.37, 0), SAND)
		b:cylinder(0.16, 3.8, at(0, 0.5, 0), RED)
		b:around(4, function(turn)
			b:block(v3(3.7, 0.5, 0.5), turn * at(0, 0.72, -2.1), SAND_LIGHT)
			for mark = -2, 2 do
				b:block(v3(0.4, 0.3, 0.12), turn * at(mark * 0.66, 0.72, -2.36), if mark % 2 == 0 then LAPIS else TURQUOISE)
			end
			b:block(v3(3.8, 0.14, 0.6), turn * at(0, 1.03, -2.1), GOLD)
			b:block(v3(0.55, 0.42, 0.2), turn * at(0, 0.36, -2.75), GOLD)
			b:block(v3(0.28, 0.28, 0.28), turn * at(0, 0.36, -2.78, 0, 0, 45), RED)
			obelisk(b, turn * at(2.25, 0.25, -2.25), 1.35, GOLD)
			-- Almofada nos cantos
			b:block(v3(0.95, 0.36, 0.95), turn * at(1.3, 0.62, -1.3, 0, 45), rgb(235, 80, 60))
		end)
	end,

	body = function(b, level, tone)
		EggShape.shell(b, { SAND_DARK, SAND, LAPIS, SAND_LIGHT, SAND_LIGHT, LAPIS, SAND, GOLD })
		-- Losangos e degraus pintados
		b:around(8, function(_, index)
			local spot = on(1.4, (index - 1) * 45 + 22.5)
			b:block(v3(0.32, 0.32, 0.14), spot * at(0, 0, 0, 0, 0, 45), if index % 2 == 0 then TURQUOISE else RED)
			b:block(v3(0.22, 0.2, 0.12), on(1.92, (index - 1) * 45), GOLD)
		end)
		b:pyramid(0.8, 0.5, at(0, 2.78, 0), GOLD)
		EggShape.gems(b, level, tone, GOLD)
		if level >= 2 then
			EggShape.band(b, 0.35, 0.2, GOLD)
			EggShape.band(b, 2.2, 0.2, GOLD)
			-- Colar de contas
			b:around(12, function(_, index)
				b:block(v3(0.28, 0.34, 0.16), on(1.98, index * 30, 0.06), if index % 3 == 0 then RED elseif index % 3 == 1 then TURQUOISE else GOLD)
			end)
		end
		if level == 3 or level == 4 then
			-- Olho de Hórus
			local eye = on(1.5, 0, 0.1)
			b:block(v3(1.05, 0.5, 0.2), eye, WHITE)
			b:block(v3(0.4, 0.46, 0.28), eye, LAPIS)
			b:block(v3(1.25, 0.15, 0.3), eye * at(0, 0.32, 0, 0, 0, -6), BLACK)
			b:block(v3(0.5, 0.13, 0.28), eye * at(0.68, -0.1, 0, 0, 0, -28), BLACK)
			b:block(v3(0.15, 0.5, 0.26), eye * at(-0.15, -0.42, 0, 0, 0, 14), BLACK)
		end
		if level >= 3 then
			-- Escaravelhos dos lados e atrás
			for _, degrees in { 90, 180, 270 } do
				local bug = on(1.5, degrees, 0.08)
				b:block(v3(0.72, 0.85, 0.32), bug, TURQUOISE)
				b:block(v3(0.1, 0.8, 0.38), bug, GOLD)
				b:block(v3(0.5, 0.26, 0.34), bug * at(0, 0.52, 0), LAPIS)
				both(function(side)
					b:block(v3(0.4, 0.12, 0.14), bug * at(side * 0.5, 0.28, 0, 0, 0, side * 32), GOLD)
					b:block(v3(0.4, 0.12, 0.14), bug * at(side * 0.5, -0.22, 0, 0, 0, side * -32), GOLD)
				end)
			end
		end
		if level >= 4 then
			-- Nemes, o lenço listrado do faraó
			b:block(v3(1.9, 0.4, 1.9), at(0, 2.35, 0.06), GOLD)
			b:block(v3(1.6, 0.35, 1.6), at(0, 2.7, 0.06), LAPIS)
			b:block(v3(1.15, 0.3, 1.15), at(0, 3, 0.06), GOLD)
			both(function(side)
				for stripe = 0, 4 do
					b:block(v3(0.5, 0.34, 0.95), at(side * (1.02 + stripe * 0.08), 2.2 - stripe * 0.33, 0.15), if stripe % 2 == 0 then LAPIS else GOLD)
				end
			end)
			-- Naja na testa
			b:curve(at(0, 2.45, -0.95), { v3(0, 0, 0), v3(0, 0.3, -0.2), v3(0, 0.65, -0.12), v3(0, 0.85, -0.38) }, 0.26, 0.24, TURQUOISE)
			b:block(v3(0.55, 0.45, 0.14), at(0, 3, -1.06), GOLD)
		end
		if level >= 5 then
			-- Máscara de ouro
			local face = on(1.6, 0, 0.1)
			b:block(v3(1.35, 1.25, 0.4), face, GOLD)
			b:block(v3(0.24, 0.45, 0.24), face * at(0, -0.08, -0.26), GOLD_DARK)
			b:block(v3(0.5, 0.12, 0.14), face * at(0, -0.42, -0.2), GOLD_DARK)
			b:block(v3(0.28, 0.7, 0.28), face * at(0, -0.9, -0.15), LAPIS)
			both(function(side)
				b:block(v3(0.46, 0.2, 0.14), face * at(side * 0.36, 0.2, -0.2), WHITE)
				b:block(v3(0.18, 0.2, 0.2), face * at(side * 0.34, 0.2, -0.2), if level >= 6 then SUN else BLACK, { glow = level >= 6 })
				b:block(v3(0.62, 0.12, 0.2), face * at(side * 0.4, 0.4, -0.2, 0, 0, side * 6), LAPIS)
				-- Asas de Ísis
				for feather = 0, 5 do
					local long = 2.5 - math.abs(feather - 1) * 0.24
					local blade = at(side * 1, 1.5, 0.85, 0, side * 14, -side * (24 + feather * 16))
					b:block(v3(0.44, long, 0.14), blade * at(0, long / 2, feather * 0.03), if feather % 2 == 0 then LAPIS else TURQUOISE)
					b:block(v3(0.46, long * 0.64, 0.2), blade * at(0, long * 0.32, feather * 0.03), if feather % 2 == 0 then RED else GOLD)
					b:block(v3(0.48, long * 0.34, 0.28), blade * at(0, long * 0.17, feather * 0.03), GOLD)
				end
			end)
		end
		if level >= 6 then
			-- O sol de Rá nas costas
			local sun = at(0, 3.3, 0.95)
			b:cylinder(0.26, 2.5, sun * at(0, 0, 0, 90), GOLD)
			b:cylinder(0.36, 2, sun * at(0, 0, 0, 90), SUN, LIT)
			for ray = 0, 11 do
				local long = if ray % 2 == 0 then 0.95 else 0.6
				b:block(v3(0.26, long, 0.2), sun * at(0, 0, 0, 0, 0, ray * 30) * at(0, 1.35 + long / 2, 0), if ray % 2 == 0 then GOLD else SUN, { glow = ray % 2 == 1 })
			end
			b:around(4, function(turn)
				obelisk(b, turn * CFrame.Angles(0, math.pi / 4, 0) * at(0, 0, -1.95), 1.5, SUN, true)
			end)
		end
	end,

	aura = function(b, level, tone)
		if level >= 3 then
			b:spin(at(0, 1.5, 0), 0.09, 0.2, function()
				b:around(if level >= 5 then 6 else 4, function(turn)
					ankh(b, turn * at(0, 0, -2.3), 0.85, GOLD)
				end)
			end)
		end
		if level >= 4 then
			-- Pirâmides flutuantes
			b:spin(at(0, 0.8, 0, 7), -0.08, 0.25, function()
				b:around(if level >= 6 then 5 else 3, function(turn)
					b:pyramid(0.85, 0.75, turn * at(0, 0, -2.8), SAND_LIGHT)
					b:block(v3(0.88, 0.12, 0.88), turn * at(0, -0.04, -2.8), tone, LIT)
				end)
			end)
		end
		if level >= 5 then
			b:spin(at(0, 1.4, 0, 20), 0.08, 0.1, function()
				b:ring(2.95, 20, v2(0.2, 0.2), GOLD)
				b:around(6, function(turn)
					b:block(Vector3.one * 0.4, turn * at(0, 0, -2.95, 45, 45), tone, LIT)
				end)
			end)
		end
		if level >= 6 then
			b:spin(at(0, 1.6, 0, -24), -0.08, 0.1, function()
				b:ring(3.4, 24, v2(0.22, 0.22), TURQUOISE)
				b:around(8, function(turn)
					b:block(Vector3.one * 0.45, turn * at(0, 0, -3.4, 45, 45), SUN, LIT)
				end)
			end)
		end
	end,
} :: EggShape.Theme
