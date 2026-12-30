--!strict
-- Números e tempos no formato mostrado ao jogador. Sem serviços do Roblox, para rodar nos testes.
local UNITS = { "K", "M", "B", "T", "Qa", "Qi" }

local Format = {}

-- Inteiro até 999; a partir daí, abreviado com até 3 algarismos: 3450000 -> "3.45M".
function Format.number(value: number): string
	local rounded = math.round(value)
	if rounded < 1000 then
		return string.format("%.0f", rounded)
	end
	local unit = 1
	local short = rounded / 1000
	while short >= 1000 and unit < #UNITS do
		short /= 1000
		unit += 1
	end
	local decimals = if short < 10 then 2 elseif short < 100 then 1 else 0
	-- Para baixo, para nunca mostrar mais do que existe.
	local scale = 10 ^ decimals
	local text = string.format("%." .. decimals .. "f", math.floor(short * scale + 1e-6) / scale)
	if decimals > 0 then
		text = string.gsub(text, "%.?0+$", "")
	end
	return text .. UNITS[unit]
end

-- Ganho por segundo: como number, mas abaixo de 100 mostra uma casa, para os bônus pequenos aparecerem: 2.4 -> "2.4".
function Format.gain(value: number): string
	if value >= 99.95 then
		return Format.number(value)
	end
	local text = string.gsub(string.format("%.1f", value), "%.0$", "")
	return text
end

-- Por extenso: 26000000 -> "26,000,000".
function Format.full(value: number): string
	local digits = string.format("%.0f", math.round(value))
	local text = string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")
	text = string.gsub(string.reverse(text), "^,", "")
	return text
end

-- O X de "1 em X": exato até 9,999; a partir daí, só os dois primeiros algarismos, para baixo: 31606811 -> "31,000,000".
function Format.odds(value: number): string
	local rounded = math.round(value)
	if rounded < 10_000 then
		return Format.full(rounded)
	end
	local digits = string.format("%.0f", rounded)
	return Format.full(tonumber(string.sub(digits, 1, 2) .. string.rep("0", #digits - 2)) :: number)
end

-- 0.025 -> "2.5%"
function Format.percent(chance: number): string
	return string.gsub(string.format("%.2f", chance * 100), "%.?0+$", "") .. "%"
end

-- 125 -> "2:05"; 3725 -> "1:02:05"
function Format.duration(seconds: number): string
	local total = math.max(0, math.ceil(seconds))
	if total >= 3600 then
		return string.format("%d:%02d:%02d", total // 3600, total // 60 % 60, total % 60)
	end
	return string.format("%d:%02d", total // 60, total % 60)
end

local function count(value: number, unit: string): string
	return if value == 1 then `1 {unit}` else `{value} {unit}s`
end

-- 204 -> "3 minutos 24 segundos"; 60 -> "1 minuto"
function Format.longDuration(seconds: number): string
	local total = math.max(0, math.ceil(seconds))
	local minutes, rest = total // 60, total % 60
	if minutes == 0 then
		return count(rest, "segundo")
	elseif rest == 0 then
		return count(minutes, "minuto")
	end
	return `{count(minutes, "minuto")} {count(rest, "segundo")}`
end

return Format
