--!strict
-- Cor de cada modificador: a faixa do ovo e o filtro sobre as cores da criatura. "Nenhum" não tem.
local STRENGTH = 0.5 -- [TESTAR] de 0 (cor original) a 1 (só a cor do modificador)
-- Nos modelos com textura a cor multiplica em vez de misturar, e a mesma força quase não aparece.
local TEXTURE_STRENGTH = 0.75 -- [TESTAR]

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

-- Tinge um modelo já montado, de blocos ou da artista.
function ModifierTint.paint(model: Model, modifier: string?)
	for _, object in model:GetDescendants() do
		if object:IsA("SurfaceAppearance") then
			local tint = modifier and ModifierTint.colors[modifier]
			object.Color = if tint then Color3.new(1, 1, 1):Lerp(tint, TEXTURE_STRENGTH) else object.Color
		elseif object:IsA("BasePart") then
			object.Color = ModifierTint.apply(object.Color, modifier)
		end
	end
end

return ModifierTint
