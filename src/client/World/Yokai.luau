--!strict
-- Os fantasmas do exército do Oni, feitos de peças: alma penada, lanterna e guarda-chuva assombrados.
-- De frente para -Z, com a origem no meio do corpo.
local Workspace = game:GetService("Workspace")

local EffectParts = require(script.Parent.EffectParts)

local rgb = Color3.fromRGB
local BLACK, WHITE, TONGUE, EYE = rgb(25, 18, 35), rgb(255, 250, 240), rgb(225, 60, 90), rgb(255, 45, 45)

type Piece = { size: Vector3, offset: CFrame, color: Color3, neon: boolean?, round: boolean? }
export type Yokai = { parts: { Part }, offsets: { CFrame }, opacity: number }

local function piece(size: Vector3, x: number, y: number, z: number, color: Color3, extra: { turn: CFrame?, neon: boolean?, round: boolean? }?): Piece
	local options = extra or {} :: any
	return {
		size = size,
		offset = CFrame.new(x, y, z) * (options.turn or CFrame.identity),
		color = color,
		neon = options.neon,
		round = options.round,
	}
end

local DIAMOND = CFrame.Angles(0, math.rad(45), 0)
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90))

local KINDS: { { Piece } } = {
	-- Alma penada (yūrei): braços estendidos e cauda no lugar das pernas.
	{
		piece(Vector3.new(3.8, 3.6, 3.4), 0, 1, 0, rgb(205, 215, 255)),
		piece(Vector3.new(2.8, 1.8, 2.6), 0, -1.4, 0.4, rgb(170, 180, 245), { turn = DIAMOND }),
		piece(Vector3.new(1.5, 1.8, 1.4), 0, -2.8, 0.9, rgb(135, 135, 230), { turn = DIAMOND }),
		piece(Vector3.new(4.2, 1.2, 3.8), 0, 2.9, 0.1, BLACK),
		piece(Vector3.new(0.7, 1, 0.3), -0.9, 1.4, -1.75, EYE, { neon = true }),
		piece(Vector3.new(0.7, 1, 0.3), 0.9, 1.4, -1.75, EYE, { neon = true }),
		piece(Vector3.new(1.5, 1.1, 0.3), 0, -0.1, -1.75, BLACK),
		piece(Vector3.new(0.9, 0.9, 2.6), -2.2, 0.3, -1.7, rgb(170, 180, 245)),
		piece(Vector3.new(0.9, 0.9, 2.6), 2.2, 0.3, -1.7, rgb(170, 180, 245)),
	},
	-- Lanterna (chōchin-obake): um olho e a língua de fora.
	{
		piece(Vector3.new(4.4, 4.2, 4.2), 0, 0.2, 0, rgb(255, 120, 50), { turn = UPRIGHT, round = true }),
		piece(Vector3.new(0.7, 3.2, 3.2), 0, 2.7, 0, BLACK, { turn = UPRIGHT, round = true }),
		piece(Vector3.new(0.7, 3.2, 3.2), 0, -2.3, 0, BLACK, { turn = UPRIGHT, round = true }),
		piece(Vector3.new(1.9, 1.9, 0.4), 0, 1.1, -2.05, WHITE),
		piece(Vector3.new(0.8, 1.1, 0.3), 0, 1.1, -2.3, EYE, { neon = true }),
		piece(Vector3.new(2.4, 0.9, 0.4), 0, -0.7, -2.05, BLACK),
		piece(Vector3.new(1, 2.2, 0.4), 0, -1.7, -2.3, TONGUE, { turn = CFrame.Angles(math.rad(20), 0, 0) }),
	},
	-- Guarda-chuva (karakasa): um olho e uma perna só.
	{
		piece(Vector3.new(1.4, 1.4, 1.4), 0, 3, 0, rgb(120, 50, 170), { turn = DIAMOND }),
		piece(Vector3.new(2.8, 1.4, 2.8), 0, 1.9, 0, rgb(145, 60, 200), { turn = DIAMOND }),
		piece(Vector3.new(4, 1.8, 4), 0, 0.4, 0, rgb(120, 50, 170), { turn = DIAMOND }),
		piece(Vector3.new(1.8, 1.8, 0.4), 0, 0.6, -2.7, WHITE),
		piece(Vector3.new(0.8, 1, 0.3), 0, 0.6, -2.95, EYE, { neon = true }),
		piece(Vector3.new(0.9, 1.9, 0.4), 0, -1, -2.6, TONGUE, { turn = CFrame.Angles(math.rad(20), 0, 0) }),
		piece(Vector3.new(0.8, 2.6, 0.8), 0, -1.8, 0, rgb(225, 180, 140)),
	},
}

local Yokai = {}

function Yokai.create(index: number, scale: number, parent: Instance): Yokai
	local yokai: Yokai = { parts = {}, offsets = {}, opacity = 1 }
	for _, entry in KINDS[(index - 1) % #KINDS + 1] do
		local part = EffectParts.new(
			entry.color,
			if entry.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			parent
		)
		if entry.round then
			part.Shape = Enum.PartType.Cylinder
		end
		part.CastShadow = false
		part.Size = entry.size * scale
		table.insert(yokai.parts, part)
		table.insert(yokai.offsets, entry.offset.Rotation + entry.offset.Position * scale)
	end
	return yokai
end

-- Move todos de uma vez: `poses` na mesma ordem.
function Yokai.move(yokais: { Yokai }, poses: { CFrame })
	local parts, cframes = {}, {}
	for index, yokai in yokais do
		for piece, part in yokai.parts do
			table.insert(parts, part)
			table.insert(cframes, poses[index] * yokai.offsets[piece])
		end
	end
	Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

function Yokai.setOpacity(yokai: Yokai, opacity: number)
	if yokai.opacity ~= opacity then
		yokai.opacity = opacity
		for _, part in yokai.parts do
			part.Transparency = 1 - opacity
		end
	end
end

return Yokai
