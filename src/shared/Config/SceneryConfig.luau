--!strict
-- Cenário da artista: modelos enviados ao Roblox por tools/exportar_cenario.py e como eles se encaixam no mapa.
return table.freeze({
	assets = {
		loja = 136292436575731,
		amuletos = 97507992079698,
		fusao = 109847781821020,
		slots = 113995029064434,
		pedras = 116860396759383,
		-- Um templo por compra de slots (EconomyConfig.slotUpgrades), começando pelo inicial.
		templo1 = 74117497875728,
		templo2 = 132758438048939,
		templo3 = 99074741489780,
		templo4 = 103080685894338,
		templo5 = 136148154461597,
		templo6 = 126364064243079,
		-- Uma esteira por nível de SpeedConfig.treadmillLevels.
		esteira1 = 124010489996559,
		esteira2 = 78500115382172,
		esteira3 = 103426858339072,
		esteira4 = 139966130150328,
		esteira5 = 108815195872448,
		esteira6 = 93538934998905,
		esteira7 = 106192479375761,
	} :: { [string]: number },
	-- Zona segura, pelo molde da artista (Blender/map).
	grassTexture = "rbxassetid://105130767125228",
	grassTile = 40, -- [TESTAR] studs de cada repetição
	grassTint = { 200, 211, 210 }, -- [TESTAR] escurece a imagem: a luz do jogo a deixava quase neon
	wallTexture = "rbxassetid://115267007556518", -- 16 x 8 azulejos; os 8 ocupam a altura da parede
	grassCap = { height = 1.2, overhang = 0.6 }, -- borda de grama em cima da parede
	rockScale = 5, -- [TESTAR] as pedras do molde têm menos de 1 stud
	rockGroups = 36, -- [TESTAR]
	glow = 1, -- [TESTAR] força do brilho de chamas, cristais e luzes
	minSlotSpacing = 6.2, -- entre os centros de dois slots de 6 studs, quando os do passe apertam o templo
	beltSpeed = 14, -- [TESTAR] studs por segundo da lona da esteira
	runMargin = 1.2, -- [TESTAR] distância da lona em que o jogador sobe na esteira
	runAnimationSpeed = 1.1, -- [TESTAR]
})
