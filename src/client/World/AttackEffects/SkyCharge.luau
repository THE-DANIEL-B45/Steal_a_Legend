--!strict
-- Investida do pégaso: um anel de vento que se abre na cabeça dele no impacto, e as penas que se soltam.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))
local FeatherBurst = require(script.Parent:WaitForChild("FeatherBurst"))

local IMPACT = 0.36 -- segundos: a cabeça chega à frente
local RING_SECONDS = 0.35
local RING_SEGMENTS = 14
local RING_COLOR = Color3.fromRGB(70, 150, 235)
-- Na unidade do Blender.
local RING_AT = Vector3.new(0, 1.65, -2.1)
local RING_FROM, RING_TO = 0.25, 1.05 -- raio
local RING_THICKNESS = 0.12
local FEATHERS: FeatherBurst.Look = {
	at = IMPACT,
	color = Color3.fromRGB(175, 215, 240),
	from = Vector3.new(0, 1.8, -1.2),
}

export type Effect = { folder: Folder, ring: { Part }, feathers: { Part } }

local SkyCharge = {}

function SkyCharge.create(): Effect
	local folder = Instance.new("Folder")
	folder.Name = "SkyCharge"
	folder.Parent = Workspace
	local ring = table.create(RING_SEGMENTS)
	for index = 1, RING_SEGMENTS do
		local part = EffectParts.new(RING_COLOR, Enum.Material.Neon, folder)
		part.CastShadow = false
		part.Transparency = 1
		ring[index] = part
	end
	return { folder = folder, ring = ring, feathers = FeatherBurst.create(FEATHERS, folder) }
end

function SkyCharge.update(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number)
	local origin = model:GetPivot()
	local unit = CreatureRig.getScale(rig, model)

	local progress = (time - IMPACT) / RING_SECONDS
	local visible = progress >= 0 and progress < 1
	local open = if visible then 1 - (1 - progress) ^ 2 else 0
	local radius = RING_FROM + (RING_TO - RING_FROM) * open
	local step = 2 * math.pi / RING_SEGMENTS
	local thickness = RING_THICKNESS * (1 - open * 0.6) * unit
	local center = origin * CFrame.new(RING_AT * unit)
	for index, part in effect.ring do
		part.Transparency = if visible then math.max(0.1, progress) else 1
		part.Size = Vector3.new(2 * math.tan(step / 2) * radius * unit, thickness, thickness)
		part.CFrame = center * CFrame.Angles(0, 0, index * step) * CFrame.new(0, radius * unit, 0)
	end

	FeatherBurst.update(effect.feathers, FEATHERS, origin, unit, time)
end

function SkyCharge.destroy(effect: Effect)
	effect.folder:Destroy()
end

return SkyCharge
