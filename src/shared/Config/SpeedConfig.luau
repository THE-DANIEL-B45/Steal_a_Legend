--!strict
export type TreadmillLevel = { gainPerSecond: number, price: number }

-- A posição na lista é o nível da esteira. [TESTAR]
local treadmillLevels: { TreadmillLevel } = {
	{ gainPerSecond = 1, price = 0 },
	{ gainPerSecond = 2, price = 500 },
	{ gainPerSecond = 4, price = 2_500 },
	{ gainPerSecond = 8, price = 10_000 },
	{ gainPerSecond = 15, price = 40_000 },
}

return table.freeze({
	treadmillLevels = treadmillLevels,
	bubbleMultiplier = 2,
	bubbleBonusSeconds = 10,
	bubbleMinInterval = 20, -- [TESTAR]
	bubbleMaxInterval = 35, -- [TESTAR]
	bubbleVisibleSeconds = 6, -- [TESTAR]
})
