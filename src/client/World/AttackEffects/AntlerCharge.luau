--!strict
-- Chifrada do Cervo Celestial: um anel verde na galhada no impacto, e folhas que se soltam dela.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local SkyCharge = require(script.Parent:WaitForChild("SkyCharge"))

local LOOK: SkyCharge.Look = {
	ringColor = Color3.fromRGB(60, 190, 70),
	ringAt = Vector3.new(0, 1.35, -2.3),
	feathers = {
		at = 0.29, -- a cabeça chega embaixo e à frente
		color = Color3.fromRGB(90, 165, 70),
		from = Vector3.new(0, 1.5, -1.9),
	},
}

local AntlerCharge = {}

function AntlerCharge.create(): SkyCharge.Effect
	return SkyCharge.create(LOOK)
end

function AntlerCharge.update(effect: SkyCharge.Effect, rig: CreatureRig.Rig, model: Model, time: number)
	SkyCharge.update(effect, rig, model, time, LOOK)
end

AntlerCharge.destroy = SkyCharge.destroy

return AntlerCharge
