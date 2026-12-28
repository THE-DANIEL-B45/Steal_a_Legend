--!strict
-- A aparência do caixote de cada região. A cada uma ele fica maior, mais enfeitado e com mais aura.
-- Medidas em studs a partir do centro da base, com a frente em -Z (de onde o jogador chega).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CrateConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("CrateConfig"))
local CrateBuilder = require(script.Parent:WaitForChild("CrateBuilder"))

export type Builder = typeof(CrateBuilder.new(workspace, 1))
export type Look = {
	glow: Color3, -- luz, faíscas, feixe e brilho ao quebrar
	light: number, -- alcance da luz
	motes: number, -- partículas por segundo em volta dele
	beam: number, -- altura do feixe de luz, que se vê de longe; 0 = sem feixe
	build: (Builder) -> (),
}

local rgb = Color3.fromRGB
local v2 = Vector2.new
local v3 = Vector3.new

local GOLD, GOLD_DARK = rgb(240, 180, 50), rgb(190, 125, 30)
local WHITE = rgb(240, 238, 230)

local function at(x: number, y: number, z: number, angleX: number?, angleY: number?, angleZ: number?): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(angleY or 0), 0) * CFrame.Angles(math.rad(angleX or 0), 0, math.rad(angleZ or 0))
end

-- Um de cada lado; `side` vale 1 e -1.
local function both(build: (side: number) -> ())
	build(1)
	build(-1)
end

-- Marca de luz no chão, girando.
local function sigil(b: Builder, radius: number, count: number, color: Color3, speed: number)
	b:spin(at(0, 0.12, 0), speed, 0, function()
		b:ring(radius, 24, v2(0.22, 0.08), color, { glow = true })
		b:around(count, function(turn)
			b:block(v3(0.9, 0.08, 0.9), turn * at(0, 0, -radius, 0, 45), color, { glow = true })
			b:block(v3(0.16, 0.08, radius * 0.45), turn * at(0, 0, -radius * 0.76), color, { glow = true })
		end)
	end)
end

local looks: { Look } = {}

-- 1. Floresta Encantada: baú vivo, preso ao chão por raízes, com galhos como chifres.
looks[1] = {
	glow = rgb(110, 255, 90),
	light = 12,
	motes = 3,
	beam = 0,
	build = function(b)
		local size = CrateConfig.sizes[1]
		local half = size / 2
		local bark, moss, leaf = rgb(88, 56, 36), rgb(90, 165, 60), rgb(125, 205, 70)
		local shine = rgb(70, 185, 60)
		b:shell({ size = size, colors = { rgb(165, 110, 62), rgb(140, 90, 50) }, core = shine, columns = 3, rows = 2 })
		b:around(4, function(turn, index)
			local corner = turn * at(-half, 0, -half)
			b:cylinder(size + 0.3, 0.9, corner * at(0, half, 0), bark)
			b:curve(corner, { v3(0, 1.5, 0), v3(-0.6, 0.7, -0.5), v3(-1.3, 0.25, -0.8), v3(-2.1, 0, -1.4) }, 0.75, 0.3, bark)
			b:curve(corner, { v3(0, 1.1, 0), v3(-0.3, 0.5, -0.9), v3(0.2, 0.1, -1.7) }, 0.55, 0.3, bark)
			-- Cogumelos, dois deles acesos
			local cap = if index % 2 == 0 then shine else rgb(215, 60, 60)
			local foot = turn * at(-half + 1.2, 0, -half - 0.9)
			b:cylinder(0.8, 0.28, foot * at(0, 0.4, 0), WHITE, { loose = 0.5 })
			b:ball(v3(1, 0.65, 1), foot * at(0, 0.85, 0), cap, { glow = index % 2 == 0, loose = 0.5 })
		end)
		-- Musgo que escorre pelas bordas
		b:block(v3(size + 0.7, 0.45, size + 0.7), at(0, size + 0.15, 0), moss)
		b:around(4, function(turn)
			for _, drop in { v2(-1.3, 0.9), v2(-0.3, 0.5), v2(0.8, 1.2) } do
				b:block(v3(0.7, drop.Y, 0.2), turn * at(drop.X, size - drop.Y / 2, -half - 0.25), moss, { loose = 0.6 })
			end
		end)
		b:ball(v3(2.4, 1, 2.2), at(0.6, size + 0.4, 0.5), leaf)
		b:ball(v3(1.6, 0.8, 1.6), at(-1.1, size + 0.4, -0.8), moss)
		both(function(side)
			local base = at(side * 1, size + 0.2, 0)
			b:curve(base, { v3(0, 0, 0), v3(side * 0.9, 0.9, 0), v3(side * 1.4, 2, 0), v3(side * 1.1, 3.1, 0) }, 0.55, 0.25, bark)
			b:curve(base, { v3(side * 0.9, 0.9, 0), v3(side * 1.9, 1.3, 0), v3(side * 2.4, 2.1, 0) }, 0.35, 0.2, bark)
			for _, spot in { v3(1.1, 3.2, 0), v3(2.4, 2.2, 0), v3(1.5, 2.1, 0.2) } do
				b:ball(v3(0.95, 0.6, 0.95), base * at(side * spot.X, spot.Y, spot.Z), leaf, { loose = 0.75 })
			end
		end)
		-- Fecho dourado com uma folha de luz
		both(function(side)
			local face = at(0, half, side * (half + 0.12))
			b:block(v3(1.5, 1.7, 0.3), face, GOLD, { loose = 0.85 })
			b:block(v3(0.65, 0.65, 0.4), face * at(0, 0, 0, 0, 0, 45), shine, { glow = true, loose = 0.85 })
		end)
		for index = 1, 3 do
			b:spin(at(0, 2 + index * 1.4, 0), 0.05 + index * 0.02, 0.5, function()
				b:ball(v3(0.3, 0.3, 0.3), at(3.6, 0, 0), shine, { glow = true })
				b:ball(v3(0.22, 0.22, 0.22), at(-3.2, 0.6, 1), shine, { glow = true })
			end)
		end
	end,
}

-- 2. Labirinto de Creta: um templo grego em miniatura com os chifres do Minotauro.
looks[2] = {
	glow = rgb(255, 205, 80),
	light = 14,
	motes = 3,
	beam = 14,
	build = function(b)
		local size = CrateConfig.sizes[2]
		local half = size / 2
		local marble, shade, blue = rgb(238, 232, 218), rgb(205, 196, 180), rgb(45, 95, 170)
		local bronze, shine = rgb(150, 85, 45), rgb(225, 125, 20)
		b:shell({ size = size, colors = { marble, rgb(222, 212, 194) }, core = shine, columns = 3, rows = 3 })
		-- Degraus
		b:around(4, function(turn)
			b:block(v3(size + 2.6, 0.35, 1.3), turn * at(0, 0.18, -half - 0.65), shade)
			b:block(v3(size + 1.4, 0.35, 0.7), turn * at(0, 0.52, -half - 0.35), marble)
			-- Coluna no canto
			local corner = turn * at(-half - 0.25, 0, -half - 0.25)
			b:cylinder(size - 0.3, 0.95, corner * at(0, half + 0.35, 0), marble)
			b:block(v3(1.25, 0.35, 1.25), corner * at(0, 0.85, 0), GOLD)
			b:block(v3(1.35, 0.4, 1.35), corner * at(0, size + 0.2, 0), GOLD)
			-- Friso azul com quadrados dourados
			b:block(v3(size + 1.6, 0.8, 0.35), turn * at(0, size + 0.8, -half - 0.65), blue)
			for index = -2, 2 do
				b:block(v3(0.45, 0.45, 0.2), turn * at(index * 1.1, size + 0.8, -half - 0.88, 0, 0, 45), GOLD, { loose = 0.6 })
			end
		end)
		b:block(v3(size + 1.7, 0.4, size + 1.7), at(0, size + 1.35, 0), marble)
		-- Telhado em duas águas
		both(function(side)
			b:wedge(v3(size + 1.5, 1.5, (size + 1.7) / 2), at(0, size + 2.3, side * (size + 1.7) / 4, 0, if side > 0 then 180 else 0), rgb(200, 90, 55))
		end)
		-- Cabeça de touro na frente e atrás
		both(function(side)
			local face = at(0, half + 0.5, side * -(half + 0.4), 0, if side > 0 then 0 else 180)
			b:block(v3(1.9, 1.7, 0.9), face, bronze, { loose = 0.85 })
			b:block(v3(1.2, 1.1, 1), face * at(0, -1, -0.3), rgb(180, 110, 60), { loose = 0.85 })
			b:cylinder(0.18, 0.9, face * at(0, -1.6, -0.85, 90), GOLD, { loose = 0.85 })
			both(function(eye)
				b:block(v3(0.35, 0.28, 0.2), face * at(eye * 0.5, 0.2, -0.45, 0, 0, eye * 15), shine, { glow = true, loose = 0.85 })
				b:curve(face, { v3(eye * 0.8, 0.5, 0), v3(eye * 1.6, 0.6, -0.1), v3(eye * 2, 1.3, -0.3) }, 0.45, 0.2, WHITE, { loose = 0.85 })
			end)
		end)
		-- Chifres de ouro no alto
		both(function(side)
			b:curve(
				at(side * 2, size + 1.9, 0),
				{ v3(0, 0, 0), v3(side * 1.4, 0.4, 0), v3(side * 2.4, 1.4, 0), v3(side * 2.6, 2.8, 0), v3(side * 2.1, 4, 0) },
				1,
				0.3,
				GOLD_DARK,
				nil,
				rgb(255, 215, 90)
			)
		end)
		-- Machado duplo girando
		b:spin(at(0, size + 5, 0), 0.12, 0.3, function()
			b:cylinder(3.6, 0.28, at(0, 0, 0), bronze)
			both(function(side)
				b:block(v3(0.9, 1, 0.22), at(side * 0.6, 0.9, 0), GOLD)
				b:block(v3(0.5, 1.9, 0.2), at(side * 1.15, 0.9, 0), shine, { glow = true })
			end)
		end)
	end,
}

-- 3. Forja Vulcânica: obsidiana rachada de lava, correntes e um vulcão aceso em cima.
looks[3] = {
	glow = rgb(255, 120, 30),
	light = 18,
	motes = 5,
	beam = 22,
	build = function(b)
		local size = CrateConfig.sizes[3]
		local half = size / 2
		local stone, iron, steel = rgb(48, 42, 50), rgb(72, 70, 82), rgb(125, 125, 140)
		local lava, fire = rgb(235, 75, 10), rgb(235, 120, 15)
		b:shell({ size = size, colors = { stone, rgb(62, 52, 58) }, core = lava, columns = 3, rows = 3 })
		b:around(4, function(turn, index)
			local corner = turn * at(-half, 0, -half)
			b:block(v3(0.9, size + 0.5, 0.9), corner * at(0, half, 0), iron)
			b:block(v3(size, 0.7, 0.6), turn * at(0, 0.35, -half), iron)
			b:block(v3(size, 0.7, 0.6), turn * at(0, size, -half), iron)
			for rivet = -1, 1 do
				b:ball(v3(0.35, 0.35, 0.35), turn * at(rivet * 1.4, size, -half - 0.32), steel)
			end
			-- Espinhos para fora e para cima
			b:pyramid(0.9, 1.9, corner * at(-0.3, half + 0.9, -0.3, -90, 45), steel, { loose = 0.7 })
			b:pyramid(0.9, 1.9, corner * at(-0.3, half - 1.2, -0.3, -90, 45), steel, { loose = 0.55 })
			b:crystal(0.8, 2.6, corner * at(0, size + 0.2, 0, -12, 45), stone)
			-- Lava escorrendo até uma poça
			local x = if index % 2 == 0 then 1.1 else -1.3
			b:block(v3(0.45, 2.4, 0.2), turn * at(x, size - 1.4, -half - 0.12), lava, { glow = true, loose = 0.8 })
			b:block(v3(0.3, 1.2, 0.2), turn * at(x + 0.5, size - 0.8, -half - 0.12), fire, { glow = true, loose = 0.8 })
			-- Rachadura acesa no chão
			b:curve(turn * at(0, 0.08, -half - 0.2), { v3(0, 0, 0), v3(0.7, 0, -1), v3(-0.1, 0, -1.9), v3(0.6, 0, -3) }, 0.4, 0.12, lava, { glow = true })
			b:curve(corner * at(0, 0.08, 0, 0, 45), { v3(0, 0, 0), v3(-0.5, 0, -1.1), v3(0.2, 0, -2.2) }, 0.35, 0.12, lava, { glow = true })
		end)
		-- Correntes cruzadas
		both(function(side)
			local face = at(0, half, side * -(half + 0.4), 0, if side > 0 then 0 else 180)
			both(function(slope)
				for link = -3, 3 do
					local tilt = if link % 2 == 0 then 0 else 70
					b:block(v3(0.85, 0.42, 0.2), face * at(link * 0.62, link * 0.62 * slope, -0.1) * CFrame.Angles(0, 0, slope * math.pi / 4) * CFrame.Angles(math.rad(tilt), 0, 0), steel, { loose = 0.6 })
				end
			end)
			b:block(v3(1.5, 1.6, 0.6), face * at(0, 0, -0.25), iron, { loose = 0.6 })
			b:block(v3(0.35, 0.8, 0.7), face * at(0, -0.1, -0.25), fire, { glow = true, loose = 0.6 })
		end)
		-- O vulcão
		for level = 0, 3 do
			local width = size - 0.4 - level * 0.95
			b:block(v3(width, 0.75, width), at(0, size + 0.6 + level * 0.7, 0, 0, level * 11), if level % 2 == 0 then stone else iron)
		end
		b:block(v3(1.5, 0.3, 1.5), at(0, size + 3.15, 0, 0, 30), fire, { glow = true })
		for index = 1, 3 do
			b:spin(at(0, size + 3.2, 0), 0.35 * (if index == 2 then -1 else 1), 0.25, function()
				b:pyramid(1.4 - index * 0.3, 1 + index * 0.75, at(index * 0.12, -0.2, 0, 0, index * 30), if index == 3 then fire else lava, { glow = true })
			end)
		end
		-- Pedras derretidas em órbita
		b:spin(at(0, half + 1, 0, 14), 0.14, 0.4, function()
			b:around(5, function(turn, index)
				local width = 0.7 + index % 3 * 0.2
				b:block(Vector3.one * width, turn * at(0, 0, -half - 3, 35, 20, 40), stone)
				b:block(Vector3.one * width * 0.8, turn * at(0, 0, -half - 3, 70, 50, 10), lava, { glow = true })
			end)
		end)
	end,
}

-- 4. Atlantis: concha gigante com uma pérola, nos braços do Kraken.
looks[4] = {
	glow = rgb(70, 235, 255),
	light = 20,
	motes = 5,
	beam = 32,
	build = function(b)
		local size = CrateConfig.sizes[4]
		local half = size / 2
		local deep, teal, shell = rgb(25, 75, 125), rgb(30, 145, 155), rgb(255, 175, 185)
		local purple, sucker = rgb(125, 60, 165), rgb(235, 165, 220)
		local shine = rgb(20, 150, 190)
		b:shell({ size = size, colors = { teal, deep }, core = shine, columns = 3, rows = 3 })
		b:around(4, function(turn, index)
			local corner = turn * at(-half, 0, -half)
			b:block(v3(0.75, size + 0.3, 0.75), corner * at(0, half, 0), GOLD)
			b:block(v3(size, 0.55, 0.5), turn * at(0, 0.3, -half), GOLD_DARK)
			b:block(v3(size, 0.55, 0.5), turn * at(0, size, -half), GOLD)
			b:ball(v3(1.1, 1.1, 1.1), corner * at(-0.15, size + 0.5, -0.15), rgb(250, 240, 250))
			-- Corais
			local coral = if index % 2 == 0 then rgb(255, 105, 90) else rgb(255, 150, 60)
			local foot = turn * at(1.2, 0, -half - 0.7)
			b:curve(foot, { v3(0, 0, 0), v3(0.1, 0.9, 0), v3(-0.4, 1.7, -0.1), v3(-0.3, 2.4, 0) }, 0.45, 0.25, coral, { loose = 0.5 })
			b:curve(foot, { v3(0.1, 0.7, 0), v3(0.7, 1.3, -0.2), v3(0.8, 2, 0) }, 0.35, 0.22, coral, { loose = 0.5 })
			-- Tentáculo que sai do chão e abraça o canto
			local tentacle = {
				v3(-2.4, -0.2, -2.4),
				v3(-2.9, 1.3, -2),
				v3(-2.1, 2.9, -1.3),
				v3(-0.9, 4.2, -0.9),
				v3(-0.6, 5.7, -0.4),
				v3(-1.2, 7, -0.6),
				v3(-2.2, 7.5, -1.2),
			}
			b:curve(corner, tentacle, 1.2, 0.35, purple, nil, rgb(180, 90, 210))
			for joint = 2, 5 do
				local spot = tentacle[joint]
				b:ball(v3(0.5, 0.5, 0.5), corner * at(spot.X - 0.45, spot.Y, spot.Z - 0.45), sucker)
			end
		end)
		-- Concha: um leque atrás, outro deitado, e a pérola
		local hinge = at(0, size + 0.5, 1.4)
		for rib = -3, 3 do
			local color = if rib % 2 == 0 then shell else rgb(255, 215, 205)
			b:block(v3(1, 3.9 - math.abs(rib) * 0.25, 0.4), hinge * at(0, 0, 0, 12, 0, rib * -17) * at(0, 2, 0), color)
			b:block(v3(1, 0.4, 3.4 - math.abs(rib) * 0.25), hinge * at(0, 0, 0, 0, rib * -15) * at(0, 0, -1.8), color)
		end
		b:spin(at(0, size + 2.3, -0.3), 0.1, 0.25, function()
			b:ball(v3(2, 2, 2), at(0, 0, 0), rgb(200, 235, 245), { glow = true })
		end)
		-- Tridentes de ouro
		both(function(side)
			local face = at(0, half, side * -(half + 0.35), 0, if side > 0 then 0 else 180)
			b:cylinder(4.4, 0.3, face * at(0, -0.4, 0), GOLD, { loose = 0.8 })
			b:block(v3(2, 0.3, 0.3), face * at(0, 1, 0), GOLD, { loose = 0.8 })
			for prong = -1, 1 do
				b:crystal(0.36, if prong == 0 then 1.7 else 1.3, face * at(prong * 0.9, 1, 0), GOLD, { loose = 0.8 })
			end
		end)
		-- Anéis de água
		both(function(side)
			b:spin(at(0, half + 0.6, 0, side * 16), side * 0.16, 0.3, function()
				b:ring(half + 3.2, 22, v2(0.5, 0.18), shine, { glow = true, clear = 0.35 })
				b:around(5, function(turn)
					b:ball(v3(0.6, 0.6, 0.6), turn * at(0, 0.5, -half - 3.2), rgb(190, 240, 255), { clear = 0.25 })
				end)
			end)
		end)
		sigil(b, half + 3, 6, shine, -0.04)
	end,
}

-- 5. Reinos Nórdicos: gelo e runas, quatro dragões e o Mjölnir por cima.
looks[5] = {
	glow = rgb(140, 205, 255),
	light = 22,
	motes = 6,
	beam = 44,
	build = function(b)
		local size = CrateConfig.sizes[5]
		local half = size / 2
		local slate, wood, ice = rgb(70, 85, 112), rgb(100, 62, 42), rgb(150, 215, 250)
		local steel, shine = rgb(150, 160, 180), rgb(35, 120, 225)
		b:shell({ size = size, colors = { slate, rgb(86, 104, 134) }, core = shine, columns = 3, rows = 3 })
		b:around(4, function(turn, index)
			local corner = turn * at(-half, 0, -half)
			b:block(v3(1, size + 0.4, 1), corner * at(0, half, 0), wood)
			b:block(v3(size, 0.7, 0.6), turn * at(0, 0.35, -half), steel)
			b:block(v3(size, 0.7, 0.6), turn * at(0, size, -half), steel)
			-- Dragão de proa
			local prow = corner * at(0, size, 0, 0, 45)
			b:curve(prow, { v3(0, -0.6, 0), v3(0, 0.8, -1), v3(0, 2.1, -1.3), v3(0, 3.2, -0.9) }, 1, 0.75, wood)
			b:block(v3(1, 0.9, 1.9), prow * at(0, 3.6, -1.6, -8), wood)
			b:block(v3(0.75, 0.3, 1.5), prow * at(0, 3, -1.7, 14), rgb(80, 48, 32))
			both(function(side)
				b:block(v3(0.12, 0.3, 0.4), prow * at(side * 0.52, 3.85, -1.9), shine, { glow = true })
				b:pyramid(0.35, 1.2, prow * at(side * 0.35, 3.9, -0.9, 40), GOLD)
			end)
			for spike = 1, 3 do
				b:pyramid(0.4, 0.7, prow * at(0, 0.3 + spike * 0.95, -0.4 - spike % 2 * 0.2, 80), GOLD)
			end
			-- Cristais de gelo no chão
			for _, shard in { { -1.1, -1.1, 2.9, 24 }, { 0.4, -1.4, 2.1, 30 }, { -1.5, 0.5, 1.8, 34 } } do
				local spot = v3(shard[1], 0, shard[2])
				b:crystal(0.85, shard[3], corner * CFrame.lookAt(spot, spot * 2) * at(0, -0.2, 0, -shard[4]), ice, { clear = 0.12, loose = 0.65 })
			end
			-- Escudo redondo com uma runa
			local face = turn * at(0, half, -half - 0.3)
			local paint = if index % 2 == 0 then rgb(190, 50, 55) else rgb(45, 90, 170)
			b:cylinder(0.35, 3.1, face * at(0, 0, 0, 90), steel, { loose = 0.75 })
			b:cylinder(0.45, 2.6, face * at(0, 0, 0, 90), paint, { loose = 0.75 })
			local rune = face * at(0, 0, -0.28)
			b:block(v3(0.22, 1.8, 0.12), rune, shine, { glow = true, loose = 0.75 })
			b:block(v3(0.2, 0.95, 0.12), rune * at(0.32, 0.5, 0, 0, 0, 45), shine, { glow = true, loose = 0.75 })
			b:block(v3(0.2, 0.95, 0.12), rune * at(-0.32, 0.5, 0, 0, 0, -45), shine, { glow = true, loose = 0.75 })
		end)
		-- Coroa de gelo
		b:block(v3(size - 1, 0.6, size - 1), at(0, size + 0.4, 0), ice, { clear = 0.1 })
		b:around(6, function(turn, index)
			b:crystal(0.9, 1.6 + index % 2 * 0.8, turn * at(0, size + 0.5, -1.7, -20), ice, { clear = 0.12, loose = 0.9 })
		end)
		-- Mjölnir
		b:spin(at(0, size + 5.6, 0), 0.1, 0.45, function()
			b:block(v3(3.6, 1.8, 1.8), at(0, 0, 0), steel)
			both(function(side)
				b:block(v3(0.35, 2.1, 2.1), at(side * 1.7, 0, 0), GOLD)
			end)
			b:block(v3(0.5, 1.9, 1.9), at(0, 0, 0), shine, { glow = true })
			b:cylinder(2.4, 0.5, at(0, 1.9, 0), wood)
			b:ball(v3(0.8, 0.8, 0.8), at(0, 3.1, 0), GOLD)
			-- Raios presos nele
			both(function(side)
				b:curve(at(side * 1.9, 0, 0), { v3(0, 0, 0), v3(side * 0.6, 0.5, 0.2), v3(side * 0.8, -0.3, -0.1), v3(side * 1.6, 0.2, 0.1) }, 0.24, 0.1, ice, { glow = true })
			end)
		end)
		-- Pedras com runas em órbita
		b:spin(at(0, half + 1, 0, 8), 0.07, 0.35, function()
			b:around(8, function(turn)
				local stone = turn * at(0, 0, -half - 3.6)
				b:block(v3(0.9, 1.5, 0.45), stone, slate)
				b:block(v3(0.16, 1, 0.5), stone, shine, { glow = true })
				b:block(v3(0.5, 0.16, 0.5), stone * at(0, 0.2, 0, 0, 0, 35), shine, { glow = true })
			end)
		end)
		sigil(b, half + 3.4, 8, shine, 0.04)
	end,
}

-- 6. Deserto Egípcio: tesouro de faraó com as asas de Ísis, obeliscos e a pirâmide do olho.
looks[6] = {
	glow = rgb(255, 200, 60),
	light = 26,
	motes = 7,
	beam = 58,
	build = function(b)
		local size = CrateConfig.sizes[6]
		local half = size / 2
		local lapis, turquoise, red = rgb(30, 60, 150), rgb(25, 170, 165), rgb(200, 55, 45)
		local sand, shine = rgb(215, 170, 105), rgb(230, 120, 15)
		b:shell({ size = size, colors = { GOLD, lapis }, core = rgb(40, 200, 205), columns = 5, rows = 3 })
		b:around(4, function(turn)
			b:block(v3(size + 3, 0.4, 1.5), turn * at(0, 0.2, -half - 0.75), sand)
			b:block(v3(size + 1.6, 0.45, 0.8), turn * at(0, 0.6, -half - 0.4), rgb(235, 195, 130))
			b:block(v3(size + 0.6, 0.8, 0.6), turn * at(0, size + 0.1, -half), GOLD)
			for index = -3, 3 do
				b:block(v3(0.45, 0.5, 0.2), turn * at(index * 0.85, size + 0.1, -half - 0.35), if index % 2 == 0 then turquoise else red, { loose = 0.6 })
			end
			-- Obelisco
			local corner = turn * at(-half - 1.2, 0, -half - 1.2)
			b:block(v3(1.9, 0.8, 1.9), corner * at(0, 0.4, 0), sand)
			for level = 0, 2 do
				local width = 1.35 - level * 0.18
				b:block(v3(width, 2.9, width), corner * at(0, 2.2 + level * 2.9, 0), if level == 1 then rgb(235, 195, 130) else sand)
				b:block(v3(width + 0.15, 0.3, width + 0.15), corner * at(0, 3.6 + level * 2.9, 0), GOLD)
			end
			b:pyramid(1.2, 1.6, corner * at(0, 9.6, 0), shine, { glow = true })
			for mark = 0, 2 do
				b:block(v3(0.5, 0.2, 1.45 - mark * 0.05), corner * at(0, 1.7 + mark * 0.55, 0), turquoise)
			end
		end)
		-- Escaravelho com o sol, na frente e atrás
		both(function(side)
			local face = at(0, half - 0.2, side * -(half + 0.35), 0, if side > 0 then 0 else 180)
			b:ball(v3(2, 2.5, 0.9), face, turquoise, { loose = 0.85 })
			b:block(v3(0.14, 2, 0.3), face * at(0, -0.1, -0.35), GOLD, { loose = 0.85 })
			b:ball(v3(1.3, 0.9, 0.8), face * at(0, 1.4, 0), lapis, { loose = 0.85 })
			b:cylinder(0.5, 1.4, face * at(0, 2.35, 0, 90), shine, { glow = true, loose = 0.85 })
			both(function(leg)
				b:curve(face, { v3(leg * 0.8, 0.9, 0), v3(leg * 1.5, 1.4, -0.1), v3(leg * 1.1, 2.2, -0.1) }, 0.3, 0.2, GOLD, { loose = 0.85 })
				b:curve(face, { v3(leg * 0.9, -0.4, 0), v3(leg * 1.6, -0.8, -0.1), v3(leg * 1.4, -1.6, -0.1) }, 0.3, 0.2, GOLD, { loose = 0.85 })
			end)
		end)
		-- Asas abertas: três camadas de penas
		both(function(side)
			local shoulder = at(side * (half - 0.2), size - 0.6, 0.6)
			for feather = 0, 7 do
				local angle = -(14 + feather * 13) * side
				local tilt = shoulder * at(0, 0, feather * 0.04, 0, 0, angle)
				local length = 6.6 - math.abs(feather - 2) * 0.45
				b:block(v3(0.95, length, 0.22), tilt * at(0, length / 2, 0), if feather % 2 == 0 then lapis else turquoise)
				b:block(v3(1, length * 0.62, 0.32), tilt * at(0, length * 0.31, 0), if feather % 2 == 0 then red else GOLD)
				b:block(v3(1.05, length * 0.34, 0.42), tilt * at(0, length * 0.17, 0), GOLD)
			end
		end)
		-- Pirâmide partida, com o olho aceso
		for level = 0, 2 do
			local width = size - 0.6 - level * 1.1
			b:block(v3(width, 0.7, width), at(0, size + 0.8 + level * 0.7, 0), if level % 2 == 0 then sand else GOLD)
		end
		b:block(v3(1.8, 0.3, 1.8), at(0, size + 2.7, 0), shine, { glow = true })
		b:spin(at(0, size + 4, 0), 0.05, 0.35, function()
			b:pyramid(3.4, 3.2, at(0, 0, 0), GOLD)
			b:block(v3(3.4, 0.15, 3.4), at(0, -0.05, 0), shine, { glow = true })
			b:around(4, function(turn)
				local eye = turn * at(0, 1.05, -1.2, 28)
				b:ball(v3(1.4, 0.75, 0.3), eye, WHITE)
				b:ball(v3(0.6, 0.6, 0.45), eye, shine, { glow = true })
			end)
		end)
		-- Anéis de ouro cruzados
		both(function(side)
			b:spin(at(0, half + 0.8, 0, side * 24), side * 0.09, 0.3, function()
				b:ring(half + 4.6, 32, v2(0.4, 0.4), GOLD)
				b:around(8, function(turn)
					b:block(v3(0.8, 0.8, 0.8), turn * at(0, 0, -half - 4.6, 45, 45), shine, { glow = true })
				end)
			end)
		end)
		sigil(b, half + 4.4, 8, shine, -0.05)
	end,
}

-- 7. Floresta dos Yokais: santuário amaldiçoado, com a máscara do Oni e nove caudas de raposa.
looks[7] = {
	glow = rgb(255, 50, 110),
	light = 32,
	motes = 9,
	beam = 80,
	build = function(b)
		local size = CrateConfig.sizes[7]
		local half = size / 2
		local lacquer, black, roof = rgb(170, 25, 40), rgb(32, 24, 36), rgb(52, 40, 66)
		local rope, shine, spirit = rgb(225, 200, 145), rgb(215, 20, 70), rgb(120, 40, 215)
		b:shell({ size = size, colors = { lacquer, rgb(135, 18, 36) }, core = rgb(190, 120, 255), columns = 4, rows = 3 })
		b:around(4, function(turn)
			local corner = turn * at(-half, 0, -half)
			b:block(v3(size + 2.4, 0.5, 1.4), turn * at(0, 0.25, -half - 0.6), black)
			b:cylinder(size + 0.6, 1.1, corner * at(0, half, 0), black)
			b:cylinder(0.5, 1.35, corner * at(0, 0.9, 0), GOLD)
			b:cylinder(0.5, 1.35, corner * at(0, size - 0.4, 0), GOLD)
			-- Corda sagrada com papéis dobrados
			for index = -3, 3 do
				b:cylinder(1.15, 0.62, turn * at(index * 1.05, size - 1.1 - (9 - index * index) * 0.07, -half - 0.45, 0, 0, 78), rope, { loose = 0.5 })
			end
			for index = -1, 1 do
				local paper = turn * at(index * 2.2, size - 2.4, -half - 0.6)
				b:block(v3(0.6, 0.75, 0.1), paper, WHITE, { loose = 0.5 })
				b:block(v3(0.6, 0.75, 0.1), paper * at(0.28, -0.65, 0), WHITE, { loose = 0.5 })
				b:block(v3(0.6, 0.75, 0.1), paper * at(0, -1.3, 0), WHITE, { loose = 0.5 })
			end
			-- Telhado de duas camadas, com as pontas viradas
			for layer = 0, 1 do
				local width = size + 3.4 - layer * 3
				local height = size + 0.7 + layer * 2.1
				b:block(v3(width, 0.45, width / 2), turn * at(0, height, -width / 4 + 0.02, 9), roof)
				b:block(v3(width - 0.4, 0.3, 0.4), turn * at(0, height - 0.6, -width / 2 + 0.2, 9), GOLD)
				b:curve(turn * at(-width / 2 + 0.5, height - 0.5, -width / 2 + 0.5, 0, 45), { v3(0, 0, 0.6), v3(0, 0.1, -0.6), v3(0, 0.7, -1.4), v3(0, 1.7, -1.7) }, 0.6, 0.25, GOLD)
				-- Lanterna
				if layer == 0 then
					local lantern = turn * at(-width / 2 - 0.1, height - 2.3, -width / 2 - 0.1)
					b:block(v3(0.1, 1.5, 0.1), lantern * at(0, 1.2, 0), black, { loose = 0.7 })
					b:cylinder(1.3, 1.15, lantern, shine, { glow = true, loose = 0.7 })
					b:cylinder(0.25, 1.3, lantern * at(0, 0.7, 0), black, { loose = 0.7 })
					b:cylinder(0.25, 1.3, lantern * at(0, -0.7, 0), black, { loose = 0.7 })
				end
			end
		end)
		b:block(v3(size - 0.5, 1.7, size - 0.5), at(0, size + 1.6, 0), lacquer)
		-- Máscara do Oni, na frente e atrás
		both(function(side)
			local face = at(0, half + 0.1, side * -(half + 0.6), 0, if side > 0 then 0 else 180)
			local loose = { loose = 0.88 }
			local lit = { loose = 0.88, glow = true }
			b:block(v3(3.9, 3.4, 1), face, rgb(215, 35, 45), loose)
			b:block(v3(3, 1.2, 1.1), face * at(0, -1.9, -0.05), rgb(185, 25, 40), loose)
			b:block(v3(0.9, 1, 0.9), face * at(0, -0.2, -0.7), rgb(235, 60, 60), loose)
			b:block(v3(2.6, 0.75, 0.3), face * at(0, -1.45, -0.6), black, loose)
			both(function(eye)
				b:block(v3(1.15, 0.5, 0.3), face * at(eye * 1, 0.45, -0.5, 0, 0, eye * 18), rgb(255, 190, 0), lit)
				b:block(v3(1.5, 0.45, 0.6), face * at(eye * 1, 1, -0.5, 0, 0, eye * 22), black, loose)
				b:pyramid(0.45, 1.3, face * at(eye * 0.95, -1.9, -0.75), WHITE, loose)
				b:pyramid(0.35, 0.6, face * at(eye * 0.3, -1.1, -0.75, 180), WHITE, loose)
				b:curve(face, { v3(eye * 1.2, 1.5, 0), v3(eye * 1.9, 2.2, -0.4), v3(eye * 2.2, 3.2, -0.9), v3(eye * 1.8, 4.2, -1.2) }, 0.85, 0.25, black, loose, GOLD)
			end)
		end)
		-- Nove caudas em leque
		for tail = -4, 4 do
			local lean = math.rad(tail * 17)
			local out, up = math.sin(lean), math.cos(lean)
			local points = {}
			for step = 0, 6 do
				local far = step * 1.45
				local wave = math.sin(step * 0.9 + tail) * 0.55
				table.insert(points, v3(out * far + up * wave * 0.6, up * far - out * wave * 0.6, step * 0.25))
			end
			b:curve(at(tail * 0.35, size + 2, half - 1.2), points, 1.05, 0.4, WHITE, nil, rgb(255, 120, 170))
			b:ball(v3(1.05, 1.05, 1.05), at(tail * 0.35, size + 2, half - 1.2) * CFrame.new(points[7]), if tail % 2 == 0 then shine else spirit, { glow = true })
		end
		-- Katanas em volta, de ponta para baixo
		b:spin(at(0, half + 1.4, 0), 0.08, 0.5, function()
			b:around(6, function(turn)
				local sword = turn * at(0, 0, -half - 4.4, 10)
				b:block(v3(0.45, 3.6, 0.14), sword * at(0, -0.9, 0), rgb(205, 210, 225))
				b:block(v3(0.12, 3.6, 0.2), sword * at(0.24, -0.9, 0), shine, { glow = true })
				b:pyramid(0.45, 0.8, sword * at(0, -2.7, 0, 180), rgb(205, 210, 225))
				b:block(v3(1, 0.18, 0.6), sword * at(0, 1, 0), GOLD)
				b:cylinder(1.5, 0.35, sword * at(0, 1.8, 0), black)
			end)
		end)
		-- Fogos-fátuos em dois anéis contrários
		both(function(side)
			b:spin(at(0, half + 2.5 + side * 1.5, 0, side * 20), side * -0.13, 0.4, function()
				b:around(7, function(turn, index)
					local flame = turn * at(0, 0, -half - 6)
					local color = if index % 2 == 0 then spirit else shine
					b:ball(v3(0.8, 0.8, 0.8), flame, color, { glow = true })
					b:pyramid(0.6, 1.4, flame * at(0, 0.2, 0), color, { glow = true })
				end)
				b:ring(half + 6, 30, v2(0.14, 0.14), if side > 0 then shine else spirit, { glow = true, clear = 0.3 })
			end)
		end)
		sigil(b, half + 5, 9, shine, 0.06)
		sigil(b, half + 2.6, 6, spirit, -0.09)
	end,
}

return looks
