--!strict
-- Textos em cima das criaturas (modificador, nome, renda, qualidade com a chance) e dos ovos (modificador, nome). Tudo aqui é [TESTAR].
-- Cada lista de cores é um degradê, de cima para baixo.
local rgb = Color3.fromRGB

return {
	font = Enum.Font.FredokaOne,
	maxDistance = 60, -- studs
	width = 6.6, -- studs; os slots ficam a 6,8 um do outro
	followerScale = 0.65, -- a que segue o jogador é menor, e o nome dela também
	gap = 0.5, -- studs acima do modelo
	outline = rgb(25, 18, 35),
	outlineThickness = 0.09, -- parte da altura da letra
	-- Altura de cada linha, em studs.
	nameHeight = 1.05,
	incomeHeight = 0.8,
	oddsHeight = 0.65,
	modifierHeight = 0.75,
	timerHeight = 0.8,
	titleHeight = 1.15, -- "MELHOR CRIATURA", no destaque da frente do templo
	readyHeight = 1.4, -- "Pronto!", maior que o nome
	guardianHeight = 2.6,
	guardianWidth = 18,
	guardianMaxDistance = 150,

	rarities = {
		["Comum"] = { rgb(255, 255, 255), rgb(190, 200, 215) },
		["Incomum"] = { rgb(190, 255, 120), rgb(40, 205, 90) },
		["Raro"] = { rgb(110, 235, 255), rgb(45, 115, 255) },
		["Épico"] = { rgb(255, 135, 245), rgb(140, 70, 255) },
		["Lendário"] = { rgb(255, 245, 110), rgb(255, 135, 20) },
		["Mítico"] = { rgb(255, 150, 90), rgb(255, 45, 85), rgb(205, 30, 170) },
		["Exclusiva"] = { rgb(120, 255, 240), rgb(170, 140, 255), rgb(255, 120, 200) },
	} :: { [string]: { Color3 } },
	-- Por região, nas cores de cada um.
	guardians = {
		{ rgb(200, 245, 90), rgb(65, 165, 50) }, -- Ent Ancestral: folhas
		{ rgb(255, 170, 110), rgb(195, 55, 35) }, -- Minotauro: pele e pano vermelho
		{ rgb(255, 225, 90), rgb(255, 95, 20) }, -- Ciclope: fogo da forja
		{ rgb(255, 170, 225), rgb(180, 60, 150) }, -- Kraken: ventosas e pele
		{ rgb(150, 240, 235), rgb(35, 150, 130) }, -- Jörmungandr: espinhos e escamas
		{ rgb(255, 235, 130), rgb(225, 160, 40) }, -- Esfinge: ouro
		{ rgb(255, 120, 95), rgb(205, 25, 40) }, -- Oni: pele vermelha
	} :: { { Color3 } },
	title = { rgb(255, 250, 150), rgb(255, 170, 20) },
	income = { rgb(165, 255, 130), rgb(45, 205, 80) },
	ready = { rgb(215, 255, 120), rgb(60, 215, 70) },
	timer = { rgb(255, 255, 255), rgb(215, 220, 235) }, -- tempo que falta para o ovo chocar
	-- Acima do nome, nos ovos e nas criaturas do templo.
	modifiers = {
		["Secreto"] = { text = "SECRETO", colors = { rgb(190, 200, 255), rgb(95, 105, 190) } },
		["Diamante"] = { text = "DIAMANTE", colors = { rgb(235, 255, 255), rgb(90, 205, 255) } },
		["Cósmico"] = { text = "CÓSMICO", colors = { rgb(255, 130, 240), rgb(165, 90, 255), rgb(90, 150, 255) } },
		["Divino"] = { text = "DIVINO", colors = { rgb(255, 255, 215), rgb(255, 205, 50) } },
	} :: { [string]: { text: string, colors: { Color3 } } },
	qualities = {
		["Normal"] = { rgb(235, 235, 240), rgb(185, 190, 205) },
		["Bom"] = { rgb(255, 205, 120), rgb(245, 145, 50) },
		["Ótimo"] = { rgb(130, 255, 225), rgb(35, 195, 175) },
		["Perfeito"] = { rgb(255, 250, 140), rgb(255, 205, 30) },
		["Imaculado"] = { rgb(255, 190, 240), rgb(255, 75, 170) },
	} :: { [string]: { Color3 } },
}
