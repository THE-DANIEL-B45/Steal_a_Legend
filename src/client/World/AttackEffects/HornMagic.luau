--!strict
-- Magia do unicórnio: a bola que se forma na ponta do chifre, com estilhaços nas cores do arco-íris.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local MagicOrb = require(script.Parent:WaitForChild("MagicOrb"))

local LOOK: MagicOrb.Look = {
	balls = {
		{ size = 0.15, color = Color3.fromRGB(255, 240, 190), transparency = 0 },
		{ size = 0.26, color = Color3.fromRGB(150, 70, 235), transparency = 0.45 },
		{ size = 0.4, color = Color3.fromRGB(235, 80, 210), transparency = 0.7 },
		{ size = 0.54, color = Color3.fromRGB(125, 45, 235), transparency = 0.85 },
	},
	sparks = {
		colors = {
			Color3.fromRGB(230, 50, 50),
			Color3.fromRGB(245, 140, 20),
			Color3.fromRGB(240, 205, 30),
			Color3.fromRGB(60, 185, 75),
			Color3.fromRGB(45, 130, 235),
			Color3.fromRGB(140, 60, 215),
		},
		count = 12,
		size = 0.07,
		radius = 0.36,
		turns = 1.5,
	},
}

local HornMagic = {}

function HornMagic.create(): MagicOrb.Effect
	return MagicOrb.create(LOOK)
end

function HornMagic.update(orb: MagicOrb.Effect, rig: CreatureRig.Rig, model: Model, time: number)
	MagicOrb.update(orb, rig, model, time, LOOK)
end

HornMagic.destroy = MagicOrb.destroy

return HornMagic
