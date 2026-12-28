--!strict
-- Magia da fada das trevas: uma bola preta com aura roxa, cacos em volta e uma onda no disparo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local MagicOrb = require(script.Parent:WaitForChild("MagicOrb"))

local BLACK = Color3.fromRGB(18, 10, 28)
local PURPLE = Color3.fromRGB(120, 35, 235)

-- A bola cresce pela escala da animação, que vai só até 0,21: por isso os tamanhos são maiores que os das outras.
local LOOK: MagicOrb.Look = {
	balls = {
		{ size = 2.05, color = BLACK, transparency = 0, matte = true },
		{ size = 3, color = PURPLE, transparency = 0.6 },
		{ size = 4.3, color = Color3.fromRGB(85, 15, 190), transparency = 0.8 },
	},
	sparks = { colors = { BLACK, PURPLE, PURPLE }, count = 9, size = 0.5, radius = 2.5, turns = 1.5 },
	wave = { size = 2.236, thickness = 0.03, color = Color3.fromRGB(110, 30, 220) },
}

local DarkOrb = {}

function DarkOrb.create(): MagicOrb.Effect
	return MagicOrb.create(LOOK)
end

function DarkOrb.update(orb: MagicOrb.Effect, rig: CreatureRig.Rig, model: Model, time: number)
	MagicOrb.update(orb, rig, model, time, LOOK)
end

DarkOrb.destroy = MagicOrb.destroy

return DarkOrb
