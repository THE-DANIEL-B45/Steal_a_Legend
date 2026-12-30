--!strict
-- Bote do basilisco: gotas de veneno que saltam da boca na hora da mordida.
-- Outras mordidas usam as mesmas gotas, com outro `Look`.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))

export type Look = {
	at: number, -- segundos: a mordida
	seconds: number, -- as gotas no ar
	jaw: string, -- peça de onde elas saem
	colors: { Color3 },
	size: number, -- na unidade do Blender
	breath: number?, -- sopro: as gotas vão retas, sem cair, a esta velocidade
}

local BASILISCO: Look = {
	at = 0.33, -- a boca aberta no ponto mais à frente da animação da artista
	seconds = 0.45,
	jaw = "Jaw",
	colors = { Color3.fromRGB(45, 150, 15), Color3.fromRGB(80, 175, 20) },
	size = 0.5,
}
local DROPS = 9
-- Na unidade do Blender, por segundo quando é velocidade.
local SPEED = 7
local SPREAD = 3
local RISE = 2.5
local GRAVITY = 16

export type Effect = { folder: Folder, drops: { Part }, mouth: CFrame? }

local VenomBite = {}

function VenomBite.create(custom: Look?): Effect
	local colors = (custom or BASILISCO).colors
	local folder = Instance.new("Folder")
	folder.Name = "VenomBite"
	folder.Parent = Workspace
	local drops = table.create(DROPS)
	for index = 1, DROPS do
		local part = EffectParts.new(colors[index % #colors + 1], Enum.Material.Neon, folder)
		part.Shape = Enum.PartType.Ball
		part.CastShadow = false
		part.Transparency = 1
		drops[index] = part
	end
	return { folder = folder, drops = drops, mouth = nil }
end

function VenomBite.update(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number, custom: Look?)
	local look = custom or BASILISCO
	local flight = time - look.at
	local jaw = model:FindFirstChild(look.jaw)
	if flight < 0 or flight > look.seconds or not jaw then
		effect.mouth = nil
		for _, part in effect.drops do
			part.Transparency = 1
		end
		return
	end
	-- As gotas saem de onde a boca estava, sem acompanhar a cabeça.
	local mouth = effect.mouth or model:GetPivot().Rotation + (jaw :: BasePart).Position
	effect.mouth = mouth
	local unit = CreatureRig.getScale(rig, model)
	local left = 1 - flight / look.seconds
	for index, part in effect.drops do
		-- Um leque sempre igual: cada gota com lado, altura e alcance próprios.
		local side = (index - (DROPS + 1) / 2) / (DROPS / 2)
		local reach = (look.breath or SPEED) * (0.75 + 0.5 * (index * 0.618 % 1))
		local at = Vector3.new(
			side * SPREAD * flight,
			if look.breath
				then (index * 0.382 % 1 - 0.5) * SPREAD * flight
				else (RISE * (index * 0.382 % 1)) * flight - GRAVITY / 2 * flight * flight,
			-reach * flight
		)
		part.Transparency = 0
		part.Size = Vector3.one * math.max(0.05, look.size * (0.5 + 0.5 * left) * unit)
		part.CFrame = mouth * CFrame.new(at * unit)
	end
end

function VenomBite.destroy(effect: Effect)
	effect.folder:Destroy()
end

return VenomBite
