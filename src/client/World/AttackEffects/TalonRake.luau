--!strict
-- Chutes da harpia: três riscos claros para cada pé, primeiro o direito e depois o esquerdo.
-- As patadas do cérbero usam os mesmos riscos, com outros `Look`.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local ClawSlash = require(script.Parent:WaitForChild("ClawSlash"))

-- Na unidade do Blender. Tempo e lugar são os dos riscos do arquivo da artista.
local function look(at: number, side: number): ClawSlash.Look
	return {
		at = at,
		color = Color3.fromRGB(235, 220, 255),
		center = Vector3.new(0.07 * side, 0.65, -0.3),
		radius = 0.3,
		gap = 0.055,
		thickness = 0.034,
		tilt = 12 * side,
	}
end

local LOOKS = { look(0.27, 1), look(0.4, -1) }

export type Effect = { ClawSlash.Effect }

local TalonRake = {}

function TalonRake.create(custom: { ClawSlash.Look }?): Effect
	local looks = custom or LOOKS
	return { ClawSlash.create(looks[1]), ClawSlash.create(looks[2]) }
end

function TalonRake.update(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number, custom: { ClawSlash.Look }?)
	local looks = custom or LOOKS
	for index, slash in effect do
		ClawSlash.update(slash, rig, model, time, looks[index])
	end
end

function TalonRake.destroy(effect: Effect)
	for _, slash in effect do
		ClawSlash.destroy(slash)
	end
end

return TalonRake
