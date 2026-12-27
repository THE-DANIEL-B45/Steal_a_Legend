--!strict
-- Pisão do ataque do centauro: um anel e pedaços de terra no chão, no caminho da animação da artista.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))

local DUST = 12 -- dust1 a dust12 no módulo de movimento
local DUST_COLOR = Color3.fromRGB(205, 180, 148)
local DUST_SIZE = 1.8 -- na unidade do Blender, como o anel
local RING_SEGMENTS = 14
local RING_COLOR = Color3.fromRGB(249, 220, 166)
local RING_THICKNESS = 0.12
local HIDDEN = 0.01 -- escala abaixo da qual o efeito some

export type Effect = { folder: Folder, dust: { Part }, ring: { Part } }

local HoofStomp = {}

function HoofStomp.create(): Effect
	local folder = Instance.new("Folder")
	folder.Name = "HoofStomp"
	folder.Parent = Workspace
	local function add(count: number, color: Color3): { Part }
		local parts = table.create(count)
		for index = 1, count do
			local part = EffectParts.new(color, Enum.Material.SmoothPlastic, folder)
			part.CastShadow = false
			part.Transparency = 1
			parts[index] = part
		end
		return parts
	end
	return { folder = folder, dust = add(DUST, DUST_COLOR), ring = add(RING_SEGMENTS, RING_COLOR) }
end

function HoofStomp.update(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number)
	local origin = model:GetPivot()
	local unit = CreatureRig.getScale(rig, model)

	for index, part in effect.dust do
		local at, size = CreatureRig.effect(rig, `dust{index}`, time)
		part.Transparency = if size > HIDDEN then 0 else 1
		part.Size = Vector3.one * math.max(0.05, DUST_SIZE * size * unit)
		part.CFrame = origin * CFrame.new(at * unit) * CFrame.Angles(index, index * 2, time * 6)
	end

	local at, radius = CreatureRig.effect(rig, "wave", time)
	local step = 2 * math.pi / RING_SEGMENTS
	local thickness = math.max(0.05, RING_THICKNESS * unit)
	local center = origin * CFrame.new(at * unit)
	for index, part in effect.ring do
		part.Transparency = if radius > HIDDEN then 0 else 1
		part.Size = Vector3.new(math.max(0.05, 2 * math.tan(step / 2) * radius * unit), thickness, thickness)
		part.CFrame = center * CFrame.Angles(0, index * step, 0) * CFrame.new(0, thickness / 2, radius * unit)
	end
end

function HoofStomp.destroy(effect: Effect)
	effect.folder:Destroy()
end

return HoofStomp
