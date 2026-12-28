--!strict
-- A moldura da placa de cada guardião, no estilo da região dele. Medida em studs a partir do chão, com a frente em -Z.
-- O quadro com o número é igual em todas: quem o desenha é GuardianSigns.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PieceBuilder = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PieceBuilder"))

type Builder = PieceBuilder.Builder

local rgb = Color3.fromRGB
local block, crystal, curve, cylinder, pyramid =
	PieceBuilder.block, PieceBuilder.crystal, PieceBuilder.curve, PieceBuilder.cylinder, PieceBuilder.pyramid
local SIDES = { -1, 1 }
local GLOW = { glow = true }

local BOARD = Vector2.new(10.4, 4)
local BOTTOM = 3.6 -- do chão à borda de baixo do quadro
local MIDDLE = BOTTOM + BOARD.Y / 2
local TOP = BOTTOM + BOARD.Y
local POST_X = BOARD.X / 2 + 0.75

local function at(x: number, y: number, z: number?): CFrame
	return CFrame.new(x, y, z or 0)
end

local function tilt(degrees: number): CFrame
	return CFrame.Angles(0, 0, math.rad(degrees))
end

-- Duas barras deitadas, em cima e embaixo do quadro.
local function rails(b: Builder, thick: number, color: Color3, extra: number?)
	for _, y in { BOTTOM - thick / 2 + 0.1, TOP + thick / 2 - 0.1 } do
		block(b, Vector3.new(BOARD.X + 0.6 + (extra or 0), thick, 1), at(0, y), color)
	end
end

local function forest(b: Builder)
	local bark, barkLight = rgb(122, 74, 42), rgb(158, 100, 56)
	local leaves = { rgb(84, 176, 60), rgb(112, 204, 74), rgb(62, 148, 58) }
	rails(b, 0.7, barkLight, 1.8)
	for _, side in SIDES do
		block(b, Vector3.new(1.3, TOP + 0.6, 1.3), at(side * POST_X, (TOP + 0.6) / 2), bark)
		block(b, Vector3.new(2.1, 0.9, 2), at(side * POST_X, 0.45), bark) -- raiz
		block(b, Vector3.new(3.4, 1.5, 2.4), at(side * (POST_X - 0.3), TOP + 1), leaves[1])
		block(b, Vector3.new(2.2, 1.2, 2), at(side * (POST_X - 0.8), TOP + 2), leaves[2])
		block(b, Vector3.new(1.2, 1.4, 0.5), at(side * (POST_X + 0.2), TOP - 0.3, -0.8), leaves[3])
		block(b, Vector3.new(0.6, 0.6, 0.4), at(side * (POST_X - 0.9), TOP + 1.1, -1.3) * tilt(45), rgb(255, 130, 190))
		block(b, Vector3.new(0.45, 0.45, 0.4), at(side * (POST_X + 0.5), TOP + 0.9, -1.3) * tilt(45), rgb(255, 225, 90))
	end
	block(b, Vector3.new(2.6, 1, 1.6), at(0, TOP + 0.9), leaves[2])
	block(b, Vector3.new(1.4, 0.8, 1.2), at(-0.6, TOP + 1.6), leaves[1])
	-- Cogumelos no pé
	for _, spot in { { x = -POST_X + 1.6, size = 1 }, { x = POST_X - 1.4, size = 0.75 } } do
		block(b, Vector3.new(0.5, 1.1, 0.5) * spot.size, at(spot.x, 0.55 * spot.size, -0.4), rgb(245, 232, 205))
		block(b, Vector3.new(1.5, 0.7, 1.5) * spot.size, at(spot.x, 1.3 * spot.size, -0.4), rgb(230, 56, 52))
		block(b, Vector3.new(0.35, 0.3, 0.1) * spot.size, at(spot.x + 0.2, 1.3 * spot.size, -0.4 - 0.78 * spot.size), rgb(255, 255, 255))
	end
end

local function crete(b: Builder)
	local gold, blue, white, red = rgb(246, 190, 66), rgb(36, 92, 206), rgb(244, 236, 220), rgb(204, 44, 44)
	rails(b, 0.7, gold)
	for _, side in SIDES do
		local x = side * POST_X
		cylinder(b, TOP + 0.4, 1.3, at(x, (TOP + 0.4) / 2), red)
		block(b, Vector3.new(2, 0.7, 2), at(x, 0.35), white)
		block(b, Vector3.new(1.6, 0.4, 1.6), at(x, 0.9), gold)
		block(b, Vector3.new(1.6, 0.4, 1.6), at(x, TOP + 0.2), gold)
	end
	block(b, Vector3.new(BOARD.X + 4, 0.9, 1.8), at(0, TOP + 0.85), blue)
	block(b, Vector3.new(BOARD.X + 4.5, 0.35, 2.1), at(0, TOP + 1.45), gold)
	for index = -4, 4 do
		block(b, Vector3.new(0.5, 0.5, 0.2), at(index * 1.4, TOP + 0.85, -0.95) * tilt(45), if index % 2 == 0 then gold else white)
	end
	-- Cabeça de touro
	block(b, Vector3.new(1.8, 1.6, 1.2), at(0, TOP + 2.4), rgb(120, 72, 46))
	block(b, Vector3.new(1.2, 0.7, 0.5), at(0, TOP + 2, -0.75), rgb(226, 180, 140))
	for _, side in SIDES do
		curve(b, at(side * 0.8, TOP + 2.9), {
			Vector3.zero,
			Vector3.new(side * 1.1, 0.1, 0),
			Vector3.new(side * 1.7, 0.8, 0),
			Vector3.new(side * 1.6, 1.7, 0),
		}, 0.65, 0.25, white, nil, gold)
		block(b, Vector3.new(0.3, 0.3, 0.1), at(side * 0.45, TOP + 2.65, -0.62), rgb(255, 60, 40), GLOW)
	end
end

local function forge(b: Builder)
	local basalt, iron, ironLight, lava = rgb(66, 50, 62), rgb(80, 88, 112), rgb(130, 142, 170), rgb(255, 110, 10)
	rails(b, 0.8, iron, 0.8)
	for _, side in SIDES do
		local x = side * POST_X
		block(b, Vector3.new(1.7, 3.2, 1.7), at(x, 1.6), basalt)
		block(b, Vector3.new(1.4, 3, 1.4), at(x, 4.5) * CFrame.Angles(0, 0.3, 0), basalt)
		block(b, Vector3.new(1.7, 2.6, 1.7), at(x, 7), basalt)
		block(b, Vector3.new(1.2, 0.3, 1.2), at(x, 3.2), lava, GLOW)
		block(b, Vector3.new(0.3, 1.6, 0.2), at(x, 1.7, -0.86) * tilt(side * 18), lava, GLOW)
		block(b, Vector3.new(0.3, 1.3, 0.2), at(x, 7, -0.86) * tilt(-side * 22), lava, GLOW)
		-- Chama
		crystal(b, 1.1, 2.2, at(x, TOP + 0.7) * tilt(-side * 6), rgb(255, 84, 14), GLOW)
		crystal(b, 0.6, 1.4, at(x - side * 0.6, TOP + 0.7, -0.5) * tilt(side * 12), rgb(255, 190, 50), GLOW)
		for _, y in { BOTTOM - 0.3, TOP + 0.3 } do
			block(b, Vector3.new(0.45, 0.45, 0.2), at(side * 4.2, y, -0.55), ironLight) -- rebites
			block(b, Vector3.new(0.45, 0.45, 0.2), at(side * 1.6, y, -0.55), ironLight)
		end
	end
	-- Martelo sobre a bigorna
	block(b, Vector3.new(2.4, 0.5, 1.4), at(0, TOP + 0.95), iron)
	block(b, Vector3.new(3.6, 0.8, 1.5), at(0, TOP + 1.6), ironLight)
	block(b, Vector3.new(0.45, 2.6, 0.45), at(0.7, TOP + 3) * tilt(-38), rgb(140, 84, 48))
	block(b, Vector3.new(1.9, 1.1, 1.2), at(1.5, TOP + 4) * tilt(-38), rgb(206, 132, 52))
end

local function atlantis(b: Builder)
	local gold, shell, coral = rgb(250, 200, 80), rgb(255, 232, 220), { rgb(255, 104, 150), rgb(255, 140, 90), rgb(190, 90, 230) }
	local teal = rgb(40, 170, 200)
	rails(b, 0.7, gold, 0.4)
	for index, side in SIDES do
		local x = side * POST_X
		block(b, Vector3.new(1.2, TOP + 0.4, 1.2), at(x, (TOP + 0.4) / 2), teal)
		for step = 0, 2 do
			block(b, Vector3.new(1.5, 0.4, 1.5), at(x, 1.2 + step * 2.9), gold)
		end
		block(b, Vector3.new(1.2, 1.2, 1.2), at(x, TOP + 1) * CFrame.Angles(math.rad(45), 0, math.rad(35)), rgb(120, 245, 255), GLOW) -- pérola
		-- Corais no pé
		curve(b, at(x - side * 0.9, 0, -0.5), { Vector3.zero, Vector3.new(-side * 0.5, 1.3, 0), Vector3.new(-side * 0.2, 2.5, 0) }, 0.7, 0.4, coral[index])
		curve(b, at(x - side * 1.4, 1.1, -0.5), { Vector3.zero, Vector3.new(-side * 0.8, 0.5, 0), Vector3.new(-side * 1, 1.3, 0) }, 0.5, 0.3, coral[index])
		block(b, Vector3.new(1, 0.7, 1), at(x + side * 0.9, 0.35, -0.4), coral[3])
	end
	-- Concha em leque com uma pérola
	for index = -3, 3 do
		local ray = at(0, TOP + 0.5) * tilt(-index * 24)
		block(b, Vector3.new(1, 2.6 - math.abs(index) * 0.2, 0.7), ray * at(0, 1.4), if index % 2 == 0 then shell else rgb(255, 176, 196))
	end
	block(b, Vector3.new(1.8, 0.7, 1), at(0, TOP + 0.6), gold)
	PieceBuilder.ball(b, Vector3.one * 1.1, at(0, TOP + 1.3, -0.6), rgb(225, 250, 255))
end

local function nordic(b: Builder)
	local wood, woodLight, snow, iron = rgb(98, 62, 42), rgb(140, 92, 58), rgb(244, 250, 255), rgb(120, 134, 160)
	local red, ice = rgb(200, 48, 52), rgb(130, 220, 255)
	rails(b, 0.7, woodLight, 0.6)
	for _, side in SIDES do
		local x = side * POST_X
		block(b, Vector3.new(1.3, TOP + 0.6, 1.3), at(x, (TOP + 0.6) / 2), wood)
		block(b, Vector3.new(1.6, 0.5, 1.6), at(x, 2.2), iron)
		block(b, Vector3.new(1.6, 0.5, 1.6), at(x, TOP - 0.4), iron)
		block(b, Vector3.new(2.4, 0.8, 2.2), at(x, 0.4), snow)
		crystal(b, 0.8, 2.3, at(x - side * 1.5, 0, -0.3) * tilt(side * 10), ice)
		crystal(b, 0.55, 1.5, at(x - side * 2.3, 0, -0.5) * tilt(side * 18), ice)
		-- Proa de dragão, virada para fora
		curve(b, at(x, TOP + 0.4), {
			Vector3.zero,
			Vector3.new(-side * 0.3, 1.2, 0),
			Vector3.new(side * 0.2, 2.3, 0),
			Vector3.new(side * 1.3, 2.7, 0),
		}, 1, 0.75, woodLight)
		block(b, Vector3.new(1.3, 0.5, 0.7), at(x + side * 1.5, TOP + 2.7), woodLight)
		block(b, Vector3.new(0.3, 0.3, 0.9), at(x + side * 1, TOP + 3.25), rgb(255, 200, 60), GLOW)
	end
	block(b, Vector3.new(BOARD.X - 0.6, 0.45, 1.3), at(0, TOP + 0.75), snow)
	-- Escudo redondo
	local face = at(0, TOP + 1.5, -0.4) * CFrame.Angles(math.pi / 2, 0, 0)
	cylinder(b, 0.5, 3, face, iron)
	cylinder(b, 0.6, 2.5, face, red)
	for turn = 0, 1 do
		block(b, Vector3.new(0.5, 2.5, 0.2), at(0, TOP + 1.5, -0.72) * tilt(turn * 90 + 45), snow)
	end
	cylinder(b, 1, 0.9, face, rgb(250, 200, 80))
end

local function egypt(b: Builder)
	local sand, sandLight, gold, lapis, turquoise =
		rgb(222, 178, 108), rgb(242, 208, 144), rgb(255, 200, 50), rgb(34, 74, 180), rgb(40, 190, 180)
	rails(b, 0.8, gold)
	for _, side in SIDES do
		local x = side * POST_X
		block(b, Vector3.new(2.2, 0.9, 2.2), at(x, 0.45), sandLight)
		block(b, Vector3.new(1.5, TOP + 0.4, 1.5), at(x, (TOP + 0.4) / 2), sand)
		pyramid(b, 1.7, 1.8, at(x, TOP + 0.4), gold) -- obelisco
		for step = 0, 3 do
			block(b, Vector3.new(1.65, 0.45, 1.65), at(x, 1.7 + step * 1.7), if step % 2 == 0 then lapis else turquoise)
		end
		-- Asas do sol
		for feather = 0, 3 do
			local color = if feather % 2 == 0 then lapis else turquoise
			block(b, Vector3.new(2.9 - feather * 0.5, 0.5, 0.6), at(side * (2.6 - feather * 0.25), TOP + 2.5 - feather * 0.5) * tilt(side * 12), color)
		end
		block(b, Vector3.new(3.1, 0.3, 0.8), at(side * 2.7, TOP + 2.95) * tilt(side * 12), gold)
	end
	local face = at(0, TOP + 2, -0.1) * CFrame.Angles(math.pi / 2, 0, 0)
	cylinder(b, 0.8, 2.6, face, gold)
	cylinder(b, 1, 1.8, face, rgb(255, 120, 30), GLOW)
end

local function yokai(b: Builder)
	local red, black, rope, paper = rgb(222, 48, 44), rgb(44, 38, 54), rgb(240, 214, 150), rgb(255, 252, 244)
	rails(b, 0.6, black)
	for _, side in SIDES do
		local x = side * POST_X
		cylinder(b, TOP + 1.8, 1.2, at(x, (TOP + 1.8) / 2), red)
		cylinder(b, 1, 1.6, at(x, 0.5), black)
		-- Lanterna de papel pendurada na ponta da viga
		local lantern = side * (POST_X + 2)
		block(b, Vector3.new(0.12, 0.8, 0.12), at(lantern, TOP + 1.2), black)
		block(b, Vector3.new(0.9, 0.25, 0.9), at(lantern, TOP + 0.75), black)
		block(b, Vector3.new(1.3, 1.6, 1.3), at(lantern, TOP - 0.1), rgb(255, 120, 60), GLOW)
		block(b, Vector3.new(0.9, 0.25, 0.9), at(lantern, TOP - 1), black)
		-- Viga de cima, que sobe nas pontas
		block(b, Vector3.new(POST_X + 1.2, 0.8, 1.5), at(side * (POST_X + 1.2) / 2, TOP + 2), red)
		block(b, Vector3.new(2.4, 0.8, 1.5), at(side * (POST_X + 2), TOP + 2.35) * tilt(side * 16), red)
		block(b, Vector3.new(POST_X + 1.3, 0.5, 1.9), at(side * (POST_X + 1.3) / 2, TOP + 2.65), black)
		block(b, Vector3.new(2.8, 0.5, 1.9), at(side * (POST_X + 2.2), TOP + 3.05) * tilt(side * 16), black)
	end
	-- Corda com papéis dobrados
	block(b, Vector3.new(BOARD.X + 0.6, 0.45, 0.45), at(0, TOP + 1.2, -0.3), rope)
	for index = -2, 2 do
		block(b, Vector3.new(0.6, 0.6, 0.12), at(index * 2.1, TOP + 0.8, -0.65) * tilt(12), paper)
		block(b, Vector3.new(0.6, 0.5, 0.12), at(index * 2.1 + 0.25, TOP + 0.35, -0.7) * tilt(-12), paper)
	end
	-- Flores de cerejeira no pé
	for _, side in SIDES do
		block(b, Vector3.new(1.6, 0.8, 1.4), at(side * (POST_X - 1.3), 0.4, -0.3), rgb(255, 160, 205))
		block(b, Vector3.new(0.9, 0.6, 0.9), at(side * (POST_X - 1.6), 1, -0.4), rgb(255, 196, 224))
	end
end

return table.freeze({
	board = BOARD,
	middle = MIDDLE,
	-- Na ordem de RegionConfig.
	frames = { forest, crete, forge, atlantis, nordic, egypt, yokai } :: { (Builder) -> () },
})
