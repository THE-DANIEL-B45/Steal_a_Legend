--!strict
-- Três mordidas da hidra: a cabeça esquerda, a direita e a do meio, cada uma com um jato de energia azul.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureRig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureRig"))

local VenomBite = require(script.Parent:WaitForChild("VenomBite"))

local function look(at: number, jaw: string, size: number): VenomBite.Look
	return {
		at = at,
		seconds = 0.23, -- a última termina antes de o golpe recomeçar
		jaw = jaw,
		colors = { Color3.fromRGB(35, 150, 235), Color3.fromRGB(90, 215, 255) },
		size = size,
	}
end

-- As bocas se fecham nesses instantes: os da artista, no ritmo de 1 s do jogo.
local LOOKS = { look(0.23, "JawLeft", 0.36), look(0.48, "JawRight", 0.36), look(0.75, "JawCenter", 0.5) }

export type Effect = { VenomBite.Effect }

local TripleBite = {}

function TripleBite.create(): Effect
	local bites = {}
	for index, bite in LOOKS do
		bites[index] = VenomBite.create(bite)
	end
	return bites
end

function TripleBite.update(effect: Effect, rig: CreatureRig.Rig, model: Model, time: number)
	for index, bite in effect do
		VenomBite.update(bite, rig, model, time, LOOKS[index])
	end
end

function TripleBite.destroy(effect: Effect)
	for _, bite in effect do
		VenomBite.destroy(bite)
	end
end

return TripleBite
