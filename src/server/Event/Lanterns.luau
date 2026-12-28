--!strict
-- Óleo das lanternas durante o Eclipse. Fica no atributo `Oil` do jogador (0 a 1), que todos os clientes veem;
-- sem o atributo, não há lanterna. No tutorial ele não acaba.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local EventConfig = require(Shared.Config.EventConfig)
local VampireMath = require(Shared.VampireMath)
local Contracts = require(script.Parent.Parent.Contracts)
local getLiving = require(script.Parent.Parent.Chase.getLiving)

local config = EventConfig.eclipse
local FLAT = Vector3.new(1, 0, 1)
local STEPS = 50 -- o atributo só muda a cada 1/50, para mandar menos dados

local Lanterns = {}

local oil: { [Player]: number } = {}
local lamps = VampireMath.getLamps()

function Lanterns.isNearLamp(position: Vector3): boolean
	for _, spot in lamps do
		if ((position - spot) * FLAT).Magnitude <= config.lampDistance then
			return true
		end
	end
	return false
end

function Lanterns.isLit(player: Player): boolean
	return (oil[player] or 1) > 0
end

function Lanterns.update(services: Contracts.Services, dt: number)
	for _, player in Players:GetPlayers() do
		local value = oil[player] or 1
		local living = getLiving(player)
		if living then
			local position = living.root.Position
			local fills = services.WorldService.isInSafeZone(position)
				or services.TutorialService.isActive(player)
				or Lanterns.isNearLamp(position)
			value += if fills then dt / config.refillSeconds else -dt / config.oilSeconds
		end
		value = math.clamp(value, 0, 1)
		oil[player] = value
		-- Só mostra vazia quando está mesmo vazia.
		player:SetAttribute("Oil", math.ceil(value * STEPS) / STEPS)
	end
	for player in oil do
		if not player.Parent then
			oil[player] = nil
		end
	end
end

function Lanterns.stop()
	table.clear(oil)
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Oil", nil)
	end
end

return Lanterns
