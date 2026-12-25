--!strict
-- Números e tempos no formato mostrado ao jogador. Sem serviços do Roblox, para rodar nos testes.
local UNITS = { " mi", " bi", " tri", " quatri", " quinti" }

local Format = {}

-- Sempre inteiro até 999.999; a partir daí, abreviado: 3450000 -> "3,4 mi".
function Format.number(value: number): string
	local rounded = math.round(value)
	if rounded < 1_000_000 then
		local text = string.format("%.0f", rounded)
		return if rounded >= 1000 then `{string.sub(text, 1, -4)}.{string.sub(text, -3)}` else text
	end
	local unit = 1
	value /= 1_000_000
	while value >= 1000 and unit < #UNITS do
		value /= 1000
		unit += 1
	end
	-- Para baixo, para nunca mostrar mais do que existe.
	local tenths = math.floor(value * 10 + 1e-6) / 10
	local text = string.format(if tenths % 1 == 0 then "%.0f" else "%.1f", tenths)
	return string.gsub(text, "%.", ",") .. UNITS[unit]
end

-- 0.025 -> "2,5%"
function Format.percent(chance: number): string
	local text = string.gsub(string.format("%.2f", chance * 100), "%.?0+$", "")
	return string.gsub(text, "%.", ",") .. "%"
end

-- 125 -> "2:05"; 3725 -> "1:02:05"
function Format.duration(seconds: number): string
	local total = math.max(0, math.ceil(seconds))
	if total >= 3600 then
		return string.format("%d:%02d:%02d", total // 3600, total // 60 % 60, total % 60)
	end
	return string.format("%d:%02d", total // 60, total % 60)
end

return Format
