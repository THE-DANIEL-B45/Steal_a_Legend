--!strict
-- Medidas em studs. [TESTAR]
return table.freeze({
	baseCount = 7, -- decidido: um templo no meio e três de cada lado. O limite do servidor, no Creator Hub, precisa ser o mesmo
	plazaWidth = 430, -- lado a lado das bases
	plazaDepth = 184, -- da linha segura até a parede do fundo; o maior templo termina uns 3 studs antes
	-- Templo e pátio em relação ao modelo da artista; slots e esteira não mudam de tamanho. A largura cresce mais,
	-- para sobrar espaço no tapete do meio (com SceneryConfig.slotSideOffset).
	templeScale = 1.5, -- altura e comprimento
	templeWidthScale = 1.75,
	baseCenterZ = 114.5, -- a frente do pátio fica em Z = 70: o espaço livre da zona segura
	baseWidth = 45.5, -- 26 do modelo x templeWidthScale
	baseSpacing = 61, -- entre os centros de bases vizinhas; as fontes do último templo passam da largura da base
	corridorWidth = 168, -- ao mudar, confira as lojas, o placar (WorldService) e as cascatas (CliffConfig), que ficam ao lado da entrada
	regionLength = 144,
	decorLength = 90, -- comprimento de um trecho de enfeites, que se repete até o fim da região (shared/Stretches)
	guardianOffsetInRegion = 90, -- do começo da região até o guardião
	guardianSideOffset = 36, -- do meio do corredor até o guardião
	guardianTurnDegrees = 20, -- virado para o meio, para quem chega ver o arco dos ovos de frente
	signSideOffset = 42, -- do meio do corredor até a placa da região, no meio do lado oposto ao guardião
	signForward = 12, -- do guardião até a placa, para a saída
	eggRadius = 28, -- do guardião até cada ovo; precisa passar do corpo do maior deles dormindo (uns 22)
	eggArcDegrees = 120, -- arco dos ovos, centrado na frente do guardião; mais que isto, os das pontas escondem uns aos outros
	tutorialEggRadius = 34, -- do guardião ao ovo do tutorial, na frente dos outros
	wallHeight = 30,
})
