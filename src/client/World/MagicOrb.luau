--!strict
-- Bola de magia do ataque da fada, com o tamanho e o caminho da animação da artista.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

-- Diâmetros na unidade do Blender, como no arquivo da artista.
local BALLS = {
	{ size = 0.08, color = Color3.fromRGB(255, 240, 190), transparency = 0 },
	{ size = 0.15, color = Color3.fromRGB(190, 110, 255), transparency = 0.5 },
	{ size = 0.24, color = Color3.fromRGB(255, 120, 235), transparency = 0.8 },
}
local SPARKS = 6
local SPARK_SIZE = 0.03
local SPARK_COLOR = Color3.fromRGB(255, 215, 255)
local SPARK_RADIUS = 0.2
local SPARK_TURNS = 2 -- por segundo
local WAVE_SIZE = 0.336
local WAVE_THICKNESS = 0.01
local WAVE_COLOR = Color3.fromRGB(255, 120, 235)
local HIDDEN = 0.01 -- escala abaixo da qual o efeito some

export type Orb = { folder: Folder, balls: { Part }, sparks: { Part }, wave: Part }

local MagicOrb = {}

function MagicOrb.create(): Orb
	local folder = Instance.new("Folder")
	folder.Name = "MagicOrb"
	folder.Parent = Workspace
	local function add(color: Color3): Part
		local part = EffectParts.new(color, Enum.Material.Neon, folder)
		part.CastShadow = false
		part.Transparency = 1
		return part
	end
	local orb: Orb = { folder = folder, balls = {}, sparks = {}, wave = add(WAVE_COLOR) }
	orb.wave.Shape = Enum.PartType.Cylinder
	for index, ball in BALLS do
		orb.balls[index] = add(ball.color)
		orb.balls[index].Shape = Enum.PartType.Ball
	end
	for index = 1, SPARKS do
		orb.sparks[index] = add(SPARK_COLOR)
	end
	return orb
end

-- Posição e escala no instante `time`.
local function sample(rig: CreatureRig.Rig, name: string, time: number): (Vector3, number)
	local samples = rig.effects[name]
	local position = time * rig.sampleRate
	local index = math.min(math.floor(position) + 1, #samples)
	local from, to = samples[index], samples[math.min(index + 1, #samples)]
	local alpha = position % 1
	return Vector3.new(from[1], from[2], from[3]):Lerp(Vector3.new(to[1], to[2], to[3]), alpha),
		from[4] + (to[4] - from[4]) * alpha
end

function MagicOrb.update(orb: Orb, rig: CreatureRig.Rig, model: Model, time: number)
	local origin = model:GetPivot()
	local unit = CreatureRig.getScale(rig, model)

	local at, size = sample(rig, "orb", time)
	local center = origin * CFrame.new(at * unit)
	local visible = size > HIDDEN
	for index, ball in BALLS do
		local part = orb.balls[index]
		part.Transparency = if visible then ball.transparency else 1
		part.Size = Vector3.one * math.max(0.05, ball.size * size * unit)
		part.CFrame = center
	end
	for index, part in orb.sparks do
		local turn = (time * SPARK_TURNS + index / SPARKS) * 2 * math.pi
		part.Transparency = if visible then 0 else 1
		part.Size = Vector3.one * math.max(0.05, SPARK_SIZE * size * unit)
		part.CFrame = center
			* CFrame.Angles(0, 0, turn)
			* CFrame.new(SPARK_RADIUS * size * unit, 0, 0)
			* CFrame.Angles(turn, turn, 0)
	end

	local waveAt, waveSize = sample(rig, "wave", time)
	local diameter = math.max(0.05, WAVE_SIZE * waveSize * unit)
	-- Some conforme cresce. O cilindro do Roblox tem o eixo em X; aqui ele aponta para a frente.
	orb.wave.Transparency = if waveSize > HIDDEN then math.min(1, 0.6 + waveSize * 0.1) else 1
	orb.wave.Size = Vector3.new(math.max(0.05, WAVE_THICKNESS * unit), diameter, diameter)
	orb.wave.CFrame = origin * CFrame.new(waveAt * unit) * CFrame.Angles(0, math.pi / 2, 0)
end

function MagicOrb.destroy(orb: Orb)
	orb.folder:Destroy()
end

return MagicOrb
