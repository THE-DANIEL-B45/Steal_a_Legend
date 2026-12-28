--!strict
-- Bote do grifo: os riscos das garras da frente e as penas que se soltam no golpe.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local ClawSlash = require(script.Parent:WaitForChild("ClawSlash"))
local FeatherBurst = require(script.Parent:WaitForChild("FeatherBurst"))

-- Na unidade do Blender.
local SLASH: ClawSlash.Look = {
	at = 0.36,
	color = Color3.fromRGB(215, 140, 20),
	center = Vector3.new(0, 1.35, -1.2),
	radius = 0.85,
	gap = 0.31,
	thickness = 0.085,
}
local FEATHERS: FeatherBurst.Look = {
	at = 0.42, -- as garras chegam embaixo
	color = Color3.fromRGB(240, 238, 230),
	from = Vector3.new(0, 1.5, -0.8),
}

export type Effect = { slash: ClawSlash.Effect, feathers: { Part } }

local TalonStrike = {}

function TalonStrike.create(): Effect
	local slash = ClawSlash.create(SLASH)
	return { slash = slash, feathers = FeatherBurst.create(FEATHERS, slash.folder) }
end

function TalonStrike.update(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number)
	ClawSlash.update(effect.slash, rig, model, time, SLASH)
	FeatherBurst.update(effect.feathers, FEATHERS, model:GetPivot(), CreatureRig.getScale(rig, model), time)
end

function TalonStrike.destroy(effect: Effect)
	ClawSlash.destroy(effect.slash) -- a pasta leva as penas junto
end

return TalonStrike
