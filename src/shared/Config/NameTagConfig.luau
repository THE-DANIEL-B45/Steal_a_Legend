--!strict
-- Textos em cima das criaturas: nome, renda e qualidade com a chance. Tudo aqui é [TESTAR].
-- Cada lista de cores é um degradê, de cima para baixo.
local rgb = Color3.fromRGB

return {
	font = Enum.Font.FredokaOne,
	maxDistance = 60, -- studs
	width = 6.6, -- studs; os slots ficam a 6,8 um do outro
	followerScale = 0.65, -- a que segue o jogador é menor, e o nome dela também
	gap = 0.5, -- studs acima da criatura
	outline = rgb(25, 18, 35),
	outlineThickness = 0.09, -- parte da altura da letra
	-- Altura de cada linha, em studs.
	nameHeight = 1.05,
	incomeHeight = 0.8,
	oddsHeight = 0.65,

	rarities = {
		["Comum"] = { rgb(255, 255, 255), rgb(190, 200, 215) },
		["Incomum"] = { rgb(190, 255, 120), rgb(40, 205, 90) },
		["Raro"] = { rgb(110, 235, 255), rgb(45, 115, 255) },
		["Épico"] = { rgb(255, 135, 245), rgb(140, 70, 255) },
		["Lendário"] = { rgb(255, 245, 110), rgb(255, 135, 20) },
		["Mítico"] = { rgb(255, 150, 90), rgb(255, 45, 85), rgb(205, 30, 170) },
		["Exclusiva"] = { rgb(120, 255, 240), rgb(170, 140, 255), rgb(255, 120, 200) },
	} :: { [string]: { Color3 } },
	income = { rgb(165, 255, 130), rgb(45, 205, 80) },
	qualities = {
		["Normal"] = { rgb(235, 235, 240), rgb(185, 190, 205) },
		["Bom"] = { rgb(255, 205, 120), rgb(245, 145, 50) },
		["Ótimo"] = { rgb(130, 255, 225), rgb(35, 195, 175) },
		["Perfeito"] = { rgb(255, 250, 140), rgb(255, 205, 30) },
		["Imaculado"] = { rgb(255, 190, 240), rgb(255, 75, 170) },
	} :: { [string]: { Color3 } },
}
