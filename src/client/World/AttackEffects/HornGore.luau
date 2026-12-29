--!strict
-- Chifrada do Minotauro: um anel se abre na ponta dos chifres e a poeira salta para a frente.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local SkyCharge = require(script.Parent:WaitForChild("SkyCharge"))

local LOOK: SkyCharge.Look = {
	ringColor = Color3.fromRGB(255, 175, 80),
	ringAt = Vector3.new(0, 1.4, -2),
	ringTo = 1.5,
	feathers = {
		at = 0.38, -- os chifres chegam à frente
		color = Color3.fromRGB(190, 160, 115),
		from = Vector3.new(0, 0.9, -1.6),
	},
}

local HornGore = {}

function HornGore.create(): SkyCharge.Effect
	return SkyCharge.create(LOOK)
end

function HornGore.update(effect: SkyCharge.Effect, rig: CreatureRig.Rig, model: Model, time: number)
	SkyCharge.update(effect, rig, model, time, LOOK)
end

HornGore.destroy = SkyCharge.destroy

return HornGore
