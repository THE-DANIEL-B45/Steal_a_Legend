--!strict
-- Confere a qualidade gráfica vinda do save ou do cliente: um nível para cada tipo de aparelho; 0 é o automático.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QualityConfig = require(ReplicatedStorage.Shared.Config.QualityConfig)

local function read(value: any): number
	return if type(value) == "number" and QualityConfig.levels[value] then value else 0
end

return function(raw: any): { computer: number, mobile: number }
	local source = if type(raw) == "table" then raw else {}
	return { computer = read(source.computer), mobile = read(source.mobile) }
end
