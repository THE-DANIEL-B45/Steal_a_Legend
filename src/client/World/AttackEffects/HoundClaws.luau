--!strict
-- Patadas do cérbero: três riscos vermelhos para cada pata, primeiro a direita e depois a esquerda.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local ClawSlash = require(script.Parent:WaitForChild("ClawSlash"))
local TalonRake = require(script.Parent:WaitForChild("TalonRake"))

-- Na unidade do Blender.
local function look(at: number, side: number): ClawSlash.Look
	return {
		at = at,
		color = Color3.fromRGB(235, 45, 30),
		center = Vector3.new(0.45 * side, 1.7, -1.8),
		radius = 1.6,
		gap = 0.45,
		thickness = 0.15,
		tilt = 24 * side,
	}
end

-- As patas descem nesses instantes da animação da artista.
local LOOKS = { look(0.31, 1), look(0.45, -1) }

local HoundClaws = {}

function HoundClaws.create(): TalonRake.Effect
	return TalonRake.create(LOOKS)
end

function HoundClaws.update(effect: TalonRake.Effect, rig: CreatureRig.Rig, model: Model, time: number)
	TalonRake.update(effect, rig, model, time, LOOKS)
end

HoundClaws.destroy = TalonRake.destroy

return HoundClaws
