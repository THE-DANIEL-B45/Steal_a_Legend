--!strict
-- Medidas em studs. [TESTAR]
return table.freeze({
	baseCount = 8,
	plazaWidth = 328, -- lado a lado das bases
	plazaDepth = 135, -- da linha segura até a parede do fundo; o maior templo termina uns 3 studs antes
	templeScale = 1.25, -- templo e pátio em relação ao modelo da artista; slots e esteira não mudam de tamanho
	baseCenterZ = 78.25, -- mantém a frente do pátio em Z = 40
	baseWidth = 32.5, -- 26 do modelo x templeScale
	baseSpacing = 40, -- entre os centros de bases vizinhas; as fontes do último templo passam da largura da base
	corridorWidth = 120, -- ao mudar, confira as lojas, o placar (WorldService) e as cascatas (CliffConfig), que ficam ao lado da entrada
	regionLength = 90,
	guardianOffsetInRegion = 58, -- do começo da região até o guardião
	guardianSideOffset = 30, -- do meio do corredor até o guardião
	signSideOffset = 30, -- do meio do corredor até a placa da região, no meio do lado oposto ao guardião
	signForward = 12, -- do guardião até a placa, para a saída
	eggRadius = 14, -- do guardião até cada ovo
	eggArcDegrees = 200, -- arco dos ovos, centrado na frente do guardião
	tutorialEggRadius = 20, -- do guardião ao ovo do tutorial, na frente dos outros
	wallHeight = 30,
})
