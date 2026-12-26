--!strict
export type TreadmillLevel = { gainPerSecond: number, price: number }

-- A posição na lista é o nível da esteira. [TESTAR]
-- Do nível 3 em diante, cada um serve para treinar até o requisito da região de mesmo número.
local treadmillLevels: { TreadmillLevel } = {
	{ gainPerSecond = 1, price = 0 },
	{ gainPerSecond = 2, price = 500 },
	{ gainPerSecond = 4, price = 2_500 },
	{ gainPerSecond = 8, price = 250_000 },
	{ gainPerSecond = 15, price = 2_500_000 },
	{ gainPerSecond = 35, price = 60_000_000 },
	{ gainPerSecond = 100, price = 1_200_000_000 },
}

return table.freeze({
	treadmillLevels = treadmillLevels,
	bubbleMultiplier = 2,
	bubbleBonusSeconds = 10,
	bubbleMinInterval = 20, -- [TESTAR]
	bubbleMaxInterval = 35, -- [TESTAR]
	bubbleVisibleSeconds = 6, -- [TESTAR]
})
