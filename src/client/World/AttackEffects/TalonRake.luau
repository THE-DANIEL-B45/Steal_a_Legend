--!strict
-- Chutes da harpia: três riscos claros para cada pé, primeiro o direito e depois o esquerdo.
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

function TalonRake.create(): Effect
	return { ClawSlash.create(LOOKS[1]), ClawSlash.create(LOOKS[2]) }
end

function TalonRake.update(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number)
	for index, slash in effect do
		ClawSlash.update(slash, rig, model, time, LOOKS[index])
	end
end

function TalonRake.destroy(effect: Effect)
	for _, slash in effect do
		ClawSlash.destroy(slash)
	end
end

return TalonRake
