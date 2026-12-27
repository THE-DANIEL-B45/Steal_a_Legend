--!strict
-- Cor de cada modificador: a faixa do ovo e o filtro sobre as cores da criatura. "Nenhum" não tem.
local STRENGTH = 0.5 -- [TESTAR] de 0 (cor original) a 1 (só a cor do modificador)

local ModifierTint = {
	colors = table.freeze({
		["Secreto"] = Color3.fromRGB(25, 25, 30),
		["Diamante"] = Color3.fromRGB(130, 240, 255),
		["Cósmico"] = Color3.fromRGB(85, 40, 200),
		["Divino"] = Color3.fromRGB(255, 245, 170),
	}) :: { [string]: Color3 },
}

function ModifierTint.apply(color: Color3, modifier: string?): Color3
	local tint = modifier and ModifierTint.colors[modifier]
	return if tint then color:Lerp(tint, STRENGTH) else color
end

return ModifierTint
