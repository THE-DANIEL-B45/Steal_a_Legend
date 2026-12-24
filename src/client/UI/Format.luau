--!strict
-- Números e tempos no formato mostrado ao jogador.
local UNITS = { "", " mil", " mi", " bi", " tri", " quatri", " quinti" }

local Format = {}

-- 1234 -> "1,2 mil". Arredonda para baixo, para nunca mostrar mais do que existe.
function Format.number(value: number): string
	local unit = 1
	while value >= 1000 and unit < #UNITS do
		value /= 1000
		unit += 1
	end
	local rounded = math.floor(value * 10 + 1e-6) / 10
	local text = string.format(if rounded % 1 == 0 then "%.0f" else "%.1f", rounded)
	return string.gsub(text, "%.", ",") .. UNITS[unit]
end

-- 0.025 -> "2,5%"
function Format.percent(chance: number): string
	local text = string.gsub(string.format("%.2f", chance * 100), "%.?0+$", "")
	return string.gsub(text, "%.", ",") .. "%"
end

-- 125 -> "2:05"
function Format.duration(seconds: number): string
	local total = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", total // 60, total % 60)
end

return Format
