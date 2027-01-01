--!strict
-- Geometria dos portais da Esfinge e do muro entre eles, para os dois lados: o servidor decide, o cliente desenha.
local GuardianConfig = require("./Config/GuardianConfig")
local WorldConfig = require("./Config/WorldConfig")

local config = GuardianConfig.portals

type Point = { X: number, Z: number }

local PortalMath = {}

-- Por onde alguém atravessou a fila neste passo, correndo para a saída: nil se ainda não atravessou. Só o azul é
-- seguro; o vermelho e o muro são "wrong".
function PortalMath.cross(from: Point, to: Point, spots: { Point }, safeIndex: number): ("safe" | "wrong")?
	local lineZ = spots[1].Z
	if from.Z >= lineZ or to.Z < lineZ then
		return nil
	end
	local x = from.X + (to.X - from.X) * (lineZ - from.Z) / (to.Z - from.Z)
	return if math.abs(x - spots[safeIndex].X) <= config.width / 2 + config.safeMargin then "safe" else "wrong"
end

-- Os trechos de muro, do começo ao fim em X: das paredes do corredor aos portais e entre um portal e outro.
function PortalMath.walls(spots: { Point }): { { from: number, to: number } }
	local walls = {}
	local from = -WorldConfig.corridorWidth / 2
	for _, spot in spots do
		table.insert(walls, { from = from, to = spot.X - config.width / 2 })
		from = spot.X + config.width / 2
	end
	table.insert(walls, { from = from, to = WorldConfig.corridorWidth / 2 })
	return walls
end

return PortalMath
