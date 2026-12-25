--!strict
-- Prêmios por tempo jogado no dia. `minutes` vai para o save: não repetir.
local Types = require("../Types")

export type PlaytimePrize = Types.Prize & { minutes: number }

local prizes: { PlaytimePrize } = {
	{ minutes = 1, moneySeconds = 1 * 60 }, -- [TESTAR]
	{ minutes = 3, velocidadeSeconds = 2 * 60 }, -- [TESTAR]
	{ minutes = 5, moneySeconds = 4 * 60 }, -- [TESTAR]
	{ minutes = 10, creature = "Épico" },
	{ minutes = 20, moneySeconds = 8 * 60 }, -- [TESTAR]
	{ minutes = 30, boostSeconds = 10 * 60 },
}

return table.freeze({ prizes = prizes })
