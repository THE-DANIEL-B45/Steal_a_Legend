--!strict
-- Medidas em studs. [TESTAR]
return table.freeze({
	baseCount = 8,
	plazaWidth = 376, -- lado a lado das bases
	plazaDepth = 165, -- da linha segura até a parede do fundo; o maior templo termina uns 3 studs antes
	templeScale = 1.25, -- templo e pátio em relação ao modelo da artista; slots e esteira não mudam de tamanho
	baseCenterZ = 108.25, -- a frente do pátio fica em Z = 70: o espaço livre da zona segura
	baseWidth = 32.5, -- 26 do modelo x templeScale
	baseSpacing = 46, -- entre os centros de bases vizinhas; as fontes do último templo passam da largura da base
	corridorWidth = 168, -- ao mudar, confira as lojas, o placar (WorldService) e as cascatas (CliffConfig), que ficam ao lado da entrada
	regionLength = 144,
	decorLength = 90, -- comprimento de um trecho de enfeites, que se repete até o fim da região (shared/Stretches)
	guardianOffsetInRegion = 90, -- do começo da região até o guardião
	guardianSideOffset = 42, -- do meio do corredor até o guardião
	signSideOffset = 42, -- do meio do corredor até a placa da região, no meio do lado oposto ao guardião
	signForward = 12, -- do guardião até a placa, para a saída
	eggRadius = 14, -- do guardião até cada ovo
	eggArcDegrees = 200, -- arco dos ovos, centrado na frente do guardião
	tutorialEggRadius = 20, -- do guardião ao ovo do tutorial, na frente dos outros
	wallHeight = 30,
})
