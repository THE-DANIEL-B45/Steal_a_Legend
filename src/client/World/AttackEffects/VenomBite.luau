--!strict
-- Bote do basilisco: gotas de veneno que saltam da boca na hora da mordida.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))

local BITE_AT = 0.33 -- segundos: a boca aberta no ponto mais à frente da animação da artista
local FLIGHT_SECONDS = 0.45
local DROPS = 9
local COLORS = { Color3.fromRGB(45, 150, 15), Color3.fromRGB(80, 175, 20) }
-- Na unidade do Blender, por segundo quando é velocidade.
local DROP_SIZE = 0.5
local SPEED = 7
local SPREAD = 3
local RISE = 2.5
local GRAVITY = 16

export type Effect = { folder: Folder, drops: { Part }, mouth: CFrame? }

local VenomBite = {}

function VenomBite.create(): Effect
	local folder = Instance.new("Folder")
	folder.Name = "VenomBite"
	folder.Parent = Workspace
	local drops = table.create(DROPS)
	for index = 1, DROPS do
		local part = EffectParts.new(COLORS[index % #COLORS + 1], Enum.Material.Neon, folder)
		part.Shape = Enum.PartType.Ball
		part.CastShadow = false
		part.Transparency = 1
		drops[index] = part
	end
	return { folder = folder, drops = drops, mouth = nil }
end

function VenomBite.update(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number)
	local flight = time - BITE_AT
	local jaw = model:FindFirstChild("Jaw")
	if flight < 0 or flight > FLIGHT_SECONDS or not jaw then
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
	local left = 1 - flight / FLIGHT_SECONDS
	for index, part in effect.drops do
		-- Um leque sempre igual: cada gota com lado, altura e alcance próprios.
		local side = (index - (DROPS + 1) / 2) / (DROPS / 2)
		local reach = SPEED * (0.75 + 0.5 * (index * 0.618 % 1))
		local at = Vector3.new(
			side * SPREAD * flight,
			(RISE * (index * 0.382 % 1)) * flight - GRAVITY / 2 * flight * flight,
			-reach * flight
		)
		part.Transparency = 0
		part.Size = Vector3.one * math.max(0.05, DROP_SIZE * (0.5 + 0.5 * left) * unit)
		part.CFrame = mouth * CFrame.new(at * unit)
	end
end

function VenomBite.destroy(effect: Effect)
	effect.folder:Destroy()
end

return VenomBite
