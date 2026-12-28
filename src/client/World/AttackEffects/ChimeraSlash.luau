--!strict
-- Patada dupla da quimera: os riscos de garra da mantícora, verdes como as marcas dela.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local ClawSlash = require(script.Parent:WaitForChild("ClawSlash"))

-- Na unidade do Blender.
local SLASH: ClawSlash.Look = {
	at = 0.38, -- as patas chegam ao chão aos 0,46 s, junto com a mordida da cobra
	color = Color3.fromRGB(40, 210, 130),
	center = Vector3.new(0, 1.9, -1.9),
	radius = 1.9,
	gap = 0.65,
	thickness = 0.18,
}

local ChimeraSlash = {}

function ChimeraSlash.create(): ClawSlash.Effect
	return ClawSlash.create(SLASH)
end

function ChimeraSlash.update(effect: ClawSlash.Effect, rig: CreatureRig.Rig, model: Model, time: number)
	ClawSlash.update(effect, rig, model, time, SLASH)
end

ChimeraSlash.destroy = ClawSlash.destroy

return ChimeraSlash
