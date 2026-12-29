--!strict
-- Pisão do sátiro: um anel de terra no chão, debaixo do casco, e terra que salta dele.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local SkyCharge = require(script.Parent:WaitForChild("SkyCharge"))

local LOOK: SkyCharge.Look = {
	ringColor = Color3.fromRGB(150, 105, 60),
	ringAt = Vector3.new(0.42, 0.3, -0.4),
	flat = true,
	ringTo = 1.9,
	feathers = {
		at = 0.375, -- o casco chega ao chão
		color = Color3.fromRGB(115, 70, 35),
		from = Vector3.new(0.42, 0.35, -0.4),
	},
}

local EarthStomp = {}

function EarthStomp.create(): SkyCharge.Effect
	return SkyCharge.create(LOOK)
end

function EarthStomp.update(effect: SkyCharge.Effect, rig: CreatureRig.Rig, model: Model, time: number)
	SkyCharge.update(effect, rig, model, time, LOOK)
end

EarthStomp.destroy = SkyCharge.destroy

return EarthStomp
