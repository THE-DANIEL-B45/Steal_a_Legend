--!strict
-- Medidas em studs. [TESTAR]
return table.freeze({
	baseCount = 8,
	plazaWidth = 264, -- lado a lado das bases
	plazaDepth = 90, -- do fundo das bases até a linha segura
	baseWidth = 26,
	baseDepth = 50,
	baseSpacing = 32, -- entre os centros de bases vizinhas
	corridorWidth = 80,
	regionLength = 90,
	guardianOffsetInRegion = 58, -- do começo da região até o guardião
	guardianSideOffset = 20, -- do meio do corredor até o guardião
	eggRadius = 14, -- do guardião até cada ovo
	eggArcDegrees = 200, -- arco dos ovos, centrado na frente do guardião
	reservedEggRadius = 20, -- ovos reservados do tutorial, por fora dos outros
	reservedEggArcDegrees = 120,
	wallHeight = 30,
})
