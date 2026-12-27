--!strict
export type TreadmillLevel = { gainPerSecond: number, price: number }

-- A posição na lista é o nível da esteira. [TESTAR]
-- Do nível 3 em diante, cada um serve para treinar até o requisito da região de mesmo número.
-- Os ganhos contam com os multiplicadores de RebirthConfig.
local treadmillLevels: { TreadmillLevel } = {
	{ gainPerSecond = 1, price = 0 },
	{ gainPerSecond = 2, price = 500 },
	{ gainPerSecond = 3, price = 5_000 },
	{ gainPerSecond = 5, price = 2_000_000 },
	{ gainPerSecond = 8, price = 60_000_000 },
	{ gainPerSecond = 14, price = 2_000_000_000 },
	{ gainPerSecond = 30, price = 50_000_000_000 },
}

-- Movimento conforme a Velocidade do jogador, sem a criatura; entre dois pontos, sobe aos poucos.
-- Cada ponto é a Velocidade que ele costuma ter ao chegar a uma região. O último é o máximo. [TESTAR]
export type WalkPoint = { velocidade: number, multiplier: number }
local walkPoints: { WalkPoint } = {
	{ velocidade = 5, multiplier = 1 },
	{ velocidade = 200, multiplier = 1.5 },
	{ velocidade = 1_000, multiplier = 2 },
	{ velocidade = 5_000, multiplier = 2.7 },
	{ velocidade = 25_000, multiplier = 3.4 },
	{ velocidade = 120_000, multiplier = 4.2 },
	{ velocidade = 600_000, multiplier = 5 },
}

return table.freeze({
	walkPoints = walkPoints,
	templeWalkMultiplier = 1, -- movimento máximo dentro dos templos, decidido
	treadmillLevels = treadmillLevels,
	bubbleMultiplier = 2,
	bubbleBonusSeconds = 10,
	bubbleMinInterval = 20, -- [TESTAR]
	bubbleMaxInterval = 35, -- [TESTAR]
	bubbleVisibleSeconds = 6, -- [TESTAR]
})
