--!strict
-- Enfeites que se repetem em vários lugares, com as cores de cada um. Devolvem peças para Kit.build.
-- A frente é Z negativo e a base fica em y = 0.
local Kit = require(script.Parent:WaitForChild("Kit"))

local piece = Kit.piece

local Props = {}

-- Poste com a lanterna pendurada para a frente (o corredor). O vidro é a última peça: use em kit:nightGlow.
function Props.lamp(post: Color3, trim: Color3, glass: Color3): { Kit.Piece }
	return {
		piece(1.6, 0.6, 1.6, 0, 0.3, 0, trim),
		piece(0.7, 8, 0.7, 0, 4.5, 0, post),
		piece(0.6, 0.6, 3.4, 0, 7.9, -1.3, post),
		piece(1.5, 0.3, 1.5, 0, 5.4, -2.5, trim),
		piece(1.8, 0.35, 1.8, 0, 7, -2.5, trim),
		piece(1.1, 1.4, 1.1, 0, 6.2, -2.5, glass, { neon = true }),
	}
end

-- Porta em relevo encostada na parede. O emblema é a última peça.
function Props.door(frame: Color3, emblem: Color3, glows: boolean?): { Kit.Piece }
	return {
		piece(4, 6.5, 0.6, 0, 3.25, 0.4, Color3.fromRGB(22, 18, 28)),
		piece(1.1, 6.5, 2.6, -2.5, 3.25, 0.6, frame),
		piece(1.1, 6.5, 2.6, 2.5, 3.25, 0.6, frame),
		piece(6.6, 1.4, 2.8, 0, 7.1, 0.6, frame),
		piece(5, 0.4, 2, 0, 0.2, -1, frame),
		piece(0.9, 0.9, 0.3, 0, 7.1, -0.9, emblem, { turn = Vector3.new(0, 0, 45), neon = glows }),
	}
end

-- Tufo de capim, de até `height` studs.
function Props.tuft(color: Color3, height: number): { Kit.Piece }
	return {
		piece(0.18, height, 0.18, 0, height / 2, 0, color),
		piece(0.18, height * 0.8, 0.18, 0.25, height * 0.38, 0.05, color:Lerp(Color3.new(1, 1, 1), 0.12), { turn = Vector3.new(0, 0, -20) }),
		piece(0.18, height * 0.75, 0.18, -0.22, height * 0.36, 0.08, color:Lerp(Color3.new(), 0.12), { turn = Vector3.new(12, 0, 20) }),
	}
end

-- Pedras chatas no chão.
function Props.pebbles(color: Color3): { Kit.Piece }
	local upright = Vector3.new(0, 0, 90)
	return {
		piece(0.3, 2.6, 2.6, 0, 0.15, 0, color, { shape = "Cylinder", turn = upright }),
		piece(0.24, 1.9, 1.9, 2.1, 0.12, 0.7, color:Lerp(Color3.new(1, 1, 1), 0.1), { shape = "Cylinder", turn = upright }),
		piece(0.2, 1.4, 1.4, 0.9, 0.1, -1.8, color:Lerp(Color3.new(), 0.1), { shape = "Cylinder", turn = upright }),
	}
end

-- Cristais abertos em leque; o do meio pode ser neon.
function Props.crystal(color: Color3, core: Color3, height: number, glows: boolean?): { Kit.Piece }
	local width = height * 0.22
	local function shard(share: number, tiltX: number, tiltZ: number, x: number, z: number, tint: Color3, neon: boolean?): Kit.Piece
		local size = height * share
		return piece(width * (0.6 + share * 0.4), size, width * (0.6 + share * 0.4), x * height, size * 0.45, z * height, tint, {
			turn = Vector3.new(tiltX, share * 90, tiltZ),
			neon = neon,
		})
	end
	return {
		shard(1, 0, 4, 0, 0, core, glows),
		shard(0.8, 0, -20, 0.17, 0, color),
		shard(0.65, 0, 22, -0.17, 0.03, color:Lerp(Color3.new(1, 1, 1), 0.15)),
		shard(0.5, -24, 6, 0.05, -0.16, color:Lerp(Color3.new(), 0.12)),
		shard(0.4, 24, -8, -0.05, 0.16, color),
	}
end

-- Trepadeira ou neve pendurada: desce de y = 0. Ponha na beira de um degrau.
function Props.hanging(color: Color3, length: number): { Kit.Piece }
	local pieces = {}
	for index = 1, 4 do
		local width = 1.6 - index * 0.27
		table.insert(
			pieces,
			piece(width, length / 4 + 0.15, 0.5, if index % 2 == 0 then 0.18 else -0.12, -(index - 0.5) * length / 4, 0, color:Lerp(Color3.new(), (index % 3) * 0.07))
		)
	end
	return pieces
end

return Props
