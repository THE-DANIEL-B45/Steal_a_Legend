--!strict
-- Patada da mantícora: três riscos de garra que descem na frente dela, junto com as patas.
-- TalonStrike usa os mesmos riscos, com outro `Look`.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))

-- Medidas na unidade do Blender.
export type Look = {
	at: number, -- segundos: as patas começam a descer na animação da artista
	color: Color3,
	center: Vector3,
	radius: number,
	gap: number, -- entre um risco e outro
	thickness: number,
	tilt: number?, -- graus
}

local MANTICORA: Look = {
	at = 0.27,
	color = Color3.fromRGB(225, 75, 15),
	center = Vector3.new(0, 1.9, -3.2),
	radius = 2.1,
	gap = 0.75,
	thickness = 0.2,
}
local DRAW_SECONDS = 0.13 -- o risco desce até o chão
local FADE_SECONDS = 0.22
local CLAWS = 3
local SEGMENTS = 7
local TRANSPARENCY = 0.15
local FROM, TO = math.rad(80), math.rad(-60) -- de cima para baixo, pela frente
local TILT = 18

export type Effect = { folder: Folder, segments: { Part } }

local ClawSlash = {}

function ClawSlash.create(look: Look?): Effect
	local folder = Instance.new("Folder")
	folder.Name = "ClawSlash"
	folder.Parent = Workspace
	local segments = table.create(CLAWS * SEGMENTS)
	for index = 1, CLAWS * SEGMENTS do
		local part = EffectParts.new((look or MANTICORA).color, Enum.Material.Neon, folder)
		part.CastShadow = false
		part.Transparency = 1
		segments[index] = part
	end
	return { folder = folder, segments = segments }
end

function ClawSlash.update(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number, custom: Look?)
	local look = custom or MANTICORA
	local elapsed = time - look.at
	local origin = model:GetPivot()
	local unit = CreatureRig.getScale(rig, model)
	local step = (TO - FROM) / SEGMENTS
	local length = math.abs(step) * look.radius * 1.1
	for index, part in effect.segments do
		local claw, segment = (index - 1) // SEGMENTS, (index - 1) % SEGMENTS
		-- Cada pedaço aparece quando a garra passa por ele, e todos somem juntos.
		local fade = math.clamp((elapsed - DRAW_SECONDS) / FADE_SECONDS, 0, 1)
		if elapsed < DRAW_SECONDS * segment / SEGMENTS or fade >= 1 then
			part.Transparency = 1
			continue
		end
		local angle = FROM + step * (segment + 0.5)
		-- Mais grosso no meio do risco.
		local thickness = look.thickness * math.sin(math.pi * (segment + 0.5) / SEGMENTS) * (1 - fade * 0.6)
		local place = CFrame.new(look.center * unit)
			* CFrame.Angles(0, 0, math.rad(look.tilt or TILT))
			* CFrame.new((claw - (CLAWS - 1) / 2) * look.gap * unit, 0, 0)
			* CFrame.Angles(angle, 0, 0)
			* CFrame.new(0, 0, -look.radius * unit)
		part.Transparency = TRANSPARENCY + (1 - TRANSPARENCY) * fade
		part.Size = Vector3.new(math.max(0.05, thickness * unit), length * unit, math.max(0.05, thickness * unit))
		part.CFrame = origin * place
	end
end

function ClawSlash.destroy(effect: Effect)
	effect.folder:Destroy()
end

return ClawSlash
