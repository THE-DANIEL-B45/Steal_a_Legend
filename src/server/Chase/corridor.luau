--!strict
-- Posições no chão do corredor, para o que se move ou cai nele.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage.Shared.Config
local RegionConfig = require(Config.RegionConfig)
local WorldConfig = require(Config.WorldConfig)

local corridor = {}

function corridor.clamp(position: Vector3, margin: number): Vector3
	local halfWidth = WorldConfig.corridorWidth / 2 - margin
	local length = #RegionConfig * WorldConfig.regionLength
	return Vector3.new(
		math.clamp(position.X, -halfWidth, halfWidth),
		0,
		math.clamp(position.Z, -length + margin, -margin)
	)
end

-- `count` pontos a pelo menos `distance` uns dos outros, sorteados por `pick`. O primeiro é `first`.
-- Sem lugar livre, devolve menos.
function corridor.scatter(first: Vector3, count: number, distance: number, margin: number, pick: () -> Vector3): { Vector3 }
	local spots = { corridor.clamp(first, margin) }
	for _ = 1, count * 100 do
		if #spots == count then
			break
		end
		local spot = corridor.clamp(pick(), margin)
		local free = true
		for _, other in spots do
			free = free and (spot - other).Magnitude >= distance
		end
		if free then
			table.insert(spots, spot)
		end
	end
	return spots
end

return corridor
