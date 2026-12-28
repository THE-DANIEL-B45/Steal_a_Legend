--!strict
-- Bote do grifo: os riscos das garras da frente e as penas que se soltam no golpe.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))
local ClawSlash = require(script.Parent:WaitForChild("ClawSlash"))

-- Na unidade do Blender.
local SLASH: ClawSlash.Look = {
	at = 0.36,
	color = Color3.fromRGB(215, 140, 20),
	center = Vector3.new(0, 1.35, -1.2),
	radius = 0.85,
	gap = 0.31,
	thickness = 0.085,
}
local FEATHERS = 8
local FEATHER_AT = 0.42 -- segundos: as garras chegam embaixo
local FEATHER_SECONDS = 0.5
local FEATHER_COLOR = Color3.fromRGB(240, 238, 230)
local FEATHER_SIZE = Vector3.new(0.09, 0.02, 0.26)
local FEATHER_FROM = Vector3.new(0, 1.5, -0.8)
local FEATHER_SPEED = 2.2
local FEATHER_FALL = 2.4 -- por segundo ao quadrado

export type Effect = { slash: ClawSlash.Effect, feathers: { Part } }

local TalonStrike = {}

function TalonStrike.create(): Effect
	local slash = ClawSlash.create(SLASH)
	local feathers = table.create(FEATHERS)
	for index = 1, FEATHERS do
		local part = EffectParts.new(FEATHER_COLOR, Enum.Material.SmoothPlastic, slash.folder)
		part.CastShadow = false
		part.Transparency = 1
		feathers[index] = part
	end
	return { slash = slash, feathers = feathers }
end

function TalonStrike.update(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number)
	ClawSlash.update(effect.slash, rig, model, time, SLASH)
	local elapsed = time - FEATHER_AT
	local origin = model:GetPivot()
	local unit = CreatureRig.getScale(rig, model)
	for index, part in effect.feathers do
		if elapsed < 0 or elapsed >= FEATHER_SECONDS then
			part.Transparency = 1
			continue
		end
		-- Em leque para os dois lados, umas mais altas que as outras.
		local angle = math.rad(-80 + 160 * (index - 1) / (FEATHERS - 1))
		local rise = 0.5 + 0.5 * (index % 3)
		local direction = Vector3.new(math.sin(angle), rise, -math.cos(angle) * 0.6)
		local at = FEATHER_FROM
			+ direction * FEATHER_SPEED * elapsed
			- Vector3.yAxis * FEATHER_FALL * elapsed * elapsed
		part.Transparency = math.max(0, elapsed / FEATHER_SECONDS * 2 - 1)
		part.Size = FEATHER_SIZE * unit
		part.CFrame = origin
			* CFrame.new(at * unit)
			* CFrame.Angles(elapsed * 6 + index, angle, elapsed * 4 + index * 2)
	end
end

function TalonStrike.destroy(effect: Effect)
	ClawSlash.destroy(effect.slash) -- a pasta leva as penas junto
end

return TalonStrike
