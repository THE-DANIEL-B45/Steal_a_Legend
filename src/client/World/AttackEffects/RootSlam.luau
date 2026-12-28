--!strict
-- Golpe do Ent Ancestral: o braço de árvore bate no chão, levanta um anel de terra e solta folhas,
-- no caminho da animação da artista.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))

local IMPACT = 0.54 -- segundos: a mão chega ao chão
local RING_SECONDS = 0.4
local RING_SEGMENTS = 14
local RING_COLOR = Color3.fromRGB(125, 90, 55)
-- Na unidade do Blender.
local RING_AT = Vector3.new(0.35, 0, -2)
local RING_FROM, RING_TO = 0.4, 1.9 -- raio
local RING_THICKNESS = 0.22
local LEAVES = 8 -- leaf1 a leaf8 no módulo de movimento
local LEAF_COLORS = { Color3.fromRGB(85, 135, 50), Color3.fromRGB(120, 160, 60) }
local LEAF_SIZE = Vector3.new(0.16, 0.03, 0.26)

export type Effect = { folder: Folder, ring: { Part }, leaves: { Part } }

local RootSlam = {}

function RootSlam.create(): Effect
	local folder = Instance.new("Folder")
	folder.Name = "RootSlam"
	folder.Parent = Workspace
	local function add(color: Color3): Part
		local part = EffectParts.new(color, Enum.Material.SmoothPlastic, folder)
		part.CastShadow = false
		part.Transparency = 1
		return part
	end
	local effect: Effect = { folder = folder, ring = {}, leaves = {} }
	for index = 1, RING_SEGMENTS do
		effect.ring[index] = add(RING_COLOR)
	end
	for index = 1, LEAVES do
		effect.leaves[index] = add(LEAF_COLORS[index % #LEAF_COLORS + 1])
	end
	return effect
end

function RootSlam.update(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number)
	local origin = model:GetPivot()
	local unit = CreatureRig.getScale(rig, model)

	local progress = (time - IMPACT) / RING_SECONDS
	local visible = progress >= 0 and progress < 1
	local open = if visible then 1 - (1 - progress) ^ 2 else 0
	local radius = RING_FROM + (RING_TO - RING_FROM) * open
	local step = 2 * math.pi / RING_SEGMENTS
	local thickness = RING_THICKNESS * (1 - open * 0.7) * unit
	local center = origin * CFrame.new(RING_AT * unit)
	for index, part in effect.ring do
		part.Transparency = if visible then progress ^ 2 else 1
		part.Size = Vector3.new(2 * math.tan(step / 2) * radius * unit, thickness, thickness)
		part.CFrame = center * CFrame.Angles(0, index * step, 0) * CFrame.new(0, thickness / 2, radius * unit)
	end

	-- Antes do golpe as folhas estão recolhidas dentro do corpo.
	for index, part in effect.leaves do
		local at = CreatureRig.effect(rig, `leaf{index}`, time)
		part.Transparency = if visible then progress ^ 3 else 1
		part.Size = LEAF_SIZE * unit
		part.CFrame = origin * CFrame.new(at * unit) * CFrame.Angles(time * 5 + index, index * 2, time * 7)
	end
end

function RootSlam.destroy(effect: Effect)
	effect.folder:Destroy()
end

return RootSlam
