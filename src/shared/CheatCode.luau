--!strict
-- Lê um código do playtest: "dinheiro 1M", "velocidade 5000", "diamantes 100", "rachar 2" ou "rachar 2 Nome".
-- Sem serviços do Roblox, para rodar nos testes.
export type Kind = "money" | "velocidade" | "diamonds" | "hatch"
export type Code = { kind: Kind, value: number, playerName: string? }

local KINDS: { [string]: Kind } = {
	dinheiro = "money",
	velocidade = "velocidade",
	diamante = "diamonds",
	diamantes = "diamonds",
	rachar = "hatch",
}
-- As abreviações de Format.
local UNITS = { [""] = 1, k = 1e3, m = 1e6, b = 1e9, t = 1e12, qa = 1e15, qi = 1e18 }

local CheatCode = {}

-- "1000000", "1.000.000", "1,000,000", "1.5M" e "1,5M".
local function readNumber(text: string): number?
	local digits, unit = string.match(text, "^([%d%.,]+)(%a*)$")
	local scale = if unit then UNITS[unit] else nil
	if not digits or not scale then
		return nil
	end
	-- Com abreviação, ponto e vírgula são de decimais; sem ela, separam os milhares.
	local plain = if unit == "" then string.gsub(digits, "[%.,]", "") else string.gsub(digits, ",", ".")
	local value = tonumber(plain)
	return if value then math.floor(value * scale + 1e-6) else nil
end

function CheatCode.parse(text: string): Code?
	local name, amount, rest = string.match(text, "^%s*(%a+)%s+(%S+)%s*(.-)%s*$")
	local kind = if name then KINDS[string.lower(name)] else nil
	local value = if amount then readNumber(string.lower(amount)) else nil
	if not kind or not value or value < 1 or (rest ~= "" and kind ~= "hatch") then
		return nil
	end
	return { kind = kind, value = value, playerName = if rest ~= "" then rest else nil }
end

return CheatCode
