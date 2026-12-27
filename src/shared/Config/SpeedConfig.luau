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

return table.freeze({
	treadmillLevels = treadmillLevels,
	bubbleMultiplier = 2,
	bubbleBonusSeconds = 10,
	bubbleMinInterval = 20, -- [TESTAR]
	bubbleMaxInterval = 35, -- [TESTAR]
	bubbleVisibleSeconds = 6, -- [TESTAR]
})
