--!strict
-- Bote da cobra que a medusa leva nos braços: gotas de veneno verde quando ela morde.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local VenomBite = require(script.Parent:WaitForChild("VenomBite"))

local LOOK: VenomBite.Look = {
	at = 0.33, -- a boca da cobra se fecha
	seconds = 0.4,
	jaw = "CompanionJaw",
	colors = { Color3.fromRGB(60, 190, 70), Color3.fromRGB(150, 225, 70) },
	size = 0.34,
}

local CompanionBite = {}

function CompanionBite.create(): VenomBite.Effect
	return VenomBite.create(LOOK)
end

function CompanionBite.update(effect: VenomBite.Effect, rig: CreatureRig.Rig, model: Model, time: number)
	VenomBite.update(effect, rig, model, time, LOOK)
end

CompanionBite.destroy = VenomBite.destroy

return CompanionBite
