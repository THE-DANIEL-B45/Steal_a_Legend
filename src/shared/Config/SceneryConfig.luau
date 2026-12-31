--!strict
-- Cenário da artista: modelos enviados ao Roblox por tools/exportar_cenario.py e como eles se encaixam no mapa.
return table.freeze({
	assets = {
		loja = 136292436575731,
		amuletos = 97507992079698,
		fusao = 109847781821020,
		slots = 85824517299892,
		pedras = 116860396759383,
		-- Um templo por compra de slots (EconomyConfig.slotUpgrades), começando pelo inicial.
		templo1 = 120274319421813,
		templo2 = 102166694484788,
		templo3 = 123288363995842,
		templo4 = 80078263481195,
		templo5 = 129408012316236,
		templo6 = 121748923133285,
		-- Uma esteira por nível de SpeedConfig.treadmillLevels.
		esteira1 = 77900337745472,
		esteira2 = 113685907592508,
		esteira3 = 70758210120271,
		esteira4 = 97602601957005,
		esteira5 = 125272158903666,
		esteira6 = 113097757598519,
		esteira7 = 99088715078813,
	} :: { [string]: number },
	-- Zona segura, pelo molde da artista (Blender/map).
	grassTexture = "rbxassetid://105130767125228",
	grassTile = 40, -- [TESTAR] studs de cada repetição
	grassTint = { 150, 182, 255 }, -- [TESTAR] tira o amarelo da imagem, que ficava quase neon
	rockScale = 5, -- [TESTAR] as pedras do molde têm menos de 1 stud
	rockGroups = 20, -- [TESTAR]
	glow = 1, -- [TESTAR] força do brilho de chamas, cristais e luzes
	slotScale = 1.4, -- [TESTAR] vezes o slot da artista, que tem 6 studs: a moldura, a criatura e o ovo crescem juntos. Com mais que isto, o templo inicial não cabe com o passe
	slotSideOffset = 10.8, -- [TESTAR] do meio do templo ao centro de cada slot, perto das colunas: sobram 13 studs de tapete
	minSlotSpacing = 8.6, -- entre os centros de dois slots, quando os do passe apertam o templo
	pedestalScale = 1.25, -- [TESTAR] os pedestais do pátio (melhor criatura e ovo de presente), vezes o slot da artista
	fadeTransparency = 0.8, -- [TESTAR] do lado do templo que tapa a câmera
	fadeSeconds = 0.2, -- [TESTAR]
	beltSpeed = 14, -- [TESTAR] studs por segundo da lona com alguém correndo
	beltIdleSpeed = 3, -- [TESTAR] sem ninguém correndo
	runMargin = 1.2, -- [TESTAR] distância da lona em que o jogador sobe na esteira
	runAnimationSpeed = 1.1, -- [TESTAR]
})
