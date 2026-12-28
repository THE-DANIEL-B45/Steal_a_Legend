--!strict
-- Bola de magia do ataque, com o tamanho e o caminho da animação da artista. A da fada é a padrão;
-- outros efeitos a usam com o próprio visual (Look).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))

-- Diâmetros, raios e espessuras na unidade do Blender, como no arquivo da artista.
export type Look = {
	balls: { { size: number, color: Color3, transparency: number, matte: boolean? } },
	sparks: { colors: { Color3 }, count: number, size: number, radius: number, turns: number }, -- voltas por segundo
	wave: { size: number, thickness: number, color: Color3 }?, -- só para quem tem o efeito "wave"
}

local FAIRY: Look = {
	balls = {
		{ size = 0.08, color = Color3.fromRGB(255, 240, 190), transparency = 0 },
		{ size = 0.15, color = Color3.fromRGB(190, 110, 255), transparency = 0.5 },
		{ size = 0.24, color = Color3.fromRGB(255, 120, 235), transparency = 0.8 },
	},
	sparks = { colors = { Color3.fromRGB(255, 215, 255) }, count = 6, size = 0.03, radius = 0.2, turns = 2 },
	wave = { size = 0.336, thickness = 0.01, color = Color3.fromRGB(255, 120, 235) },
}
local HIDDEN = 0.01 -- escala abaixo da qual o efeito some

export type Effect = { folder: Folder, balls: { Part }, sparks: { Part }, wave: Part? }

local MagicOrb = {}

function MagicOrb.create(custom: Look?): Effect
	local look = custom or FAIRY
	local folder = Instance.new("Folder")
	folder.Name = "MagicOrb"
	folder.Parent = Workspace
	local function add(color: Color3, matte: boolean?): Part
		local part = EffectParts.new(color, if matte then Enum.Material.SmoothPlastic else Enum.Material.Neon, folder)
		part.CastShadow = false
		part.Transparency = 1
		return part
	end
	local orb: Effect = { folder = folder, balls = {}, sparks = {}, wave = nil }
	if look.wave then
		local wave = add(look.wave.color)
		wave.Shape = Enum.PartType.Cylinder
		orb.wave = wave
	end
	for index, ball in look.balls do
		orb.balls[index] = add(ball.color, ball.matte)
		orb.balls[index].Shape = Enum.PartType.Ball
	end
	for index = 1, look.sparks.count do
		orb.sparks[index] = add(look.sparks.colors[(index - 1) % #look.sparks.colors + 1])
	end
	return orb
end

function MagicOrb.update(orb: Effect, rig: CreatureRig.Rig, model: Model, time: number, custom: Look?)
	local look = custom or FAIRY
	local origin = model:GetPivot()
	local unit = CreatureRig.getScale(rig, model)

	local at, size = CreatureRig.effect(rig, "orb", time)
	local center = origin * CFrame.new(at * unit)
	local visible = size > HIDDEN
	for index, ball in look.balls do
		local part = orb.balls[index]
		part.Transparency = if visible then ball.transparency else 1
		part.Size = Vector3.one * math.max(0.05, ball.size * size * unit)
		part.CFrame = center
	end
	local sparks = look.sparks
	for index, part in orb.sparks do
		local turn = (time * sparks.turns + index / sparks.count) * 2 * math.pi
		part.Transparency = if visible then 0 else 1
		part.Size = Vector3.one * math.max(0.05, sparks.size * size * unit)
		part.CFrame = center
			* CFrame.Angles(0, 0, turn)
			* CFrame.new(sparks.radius * size * unit, 0, 0)
			* CFrame.Angles(turn, turn, 0)
	end

	if orb.wave and look.wave then
		local waveAt, waveSize = CreatureRig.effect(rig, "wave", time)
		local diameter = math.max(0.05, look.wave.size * waveSize * unit)
		-- Some conforme cresce. O cilindro do Roblox tem o eixo em X; aqui ele aponta para a frente.
		orb.wave.Transparency = if waveSize > HIDDEN then math.min(1, 0.6 + waveSize * 0.1) else 1
		orb.wave.Size = Vector3.new(math.max(0.05, look.wave.thickness * unit), diameter, diameter)
		orb.wave.CFrame = origin * CFrame.new(waveAt * unit) * CFrame.Angles(0, math.pi / 2, 0)
	end
end

function MagicOrb.destroy(orb: Effect)
	orb.folder:Destroy()
end

return MagicOrb
