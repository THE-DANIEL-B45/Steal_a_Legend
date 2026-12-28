--!strict
-- Lugar da placa de cada região, para o cliente, que a desenha, e o servidor, que não deixa caixotes na frente dela.
local WorldConfig = require("./Config/WorldConfig")

local SignMath = {}

-- Do lado do corredor oposto ao do guardião, para não tapar os ovos.
function SignMath.getPosition(guardian: Vector3): Vector3
	local side = -math.sign(guardian.X)
	return Vector3.new(side * WorldConfig.signSideOffset, 0, guardian.Z + WorldConfig.signForward)
end

-- Distância, no chão, de um ponto até a linha entre a placa e quem entra na região pelo meio.
function SignMath.getViewDistance(guardian: Vector3, point: Vector3): number
	local sign = SignMath.getPosition(guardian)
	local entrance = Vector3.new(0, 0, guardian.Z + WorldConfig.guardianOffsetInRegion)
	local line = entrance - sign
	local flat = Vector3.new(point.X, 0, point.Z)
	local along = math.clamp((flat - sign):Dot(line) / line:Dot(line), 0, 1)
	return (flat - (sign + line * along)).Magnitude
end

return SignMath
