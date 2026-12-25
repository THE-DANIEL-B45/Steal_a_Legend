--!strict
-- A posição na lista é o dia. Depois do último, volta ao primeiro.
local Types = require("../Types")

local prizes: { Types.Prize } = {
	{ moneySeconds = 10 * 60 }, -- [TESTAR]
	{ egg = "Raro" },
	{ egg = "Épico" },
	{ velocidadeSeconds = 15 * 60 }, -- [TESTAR]
	{ egg = "Lendário" },
	{ moneySeconds = 30 * 60 }, -- [TESTAR]
	{ egg = "Mítico", moneySeconds = 60 * 60, velocidadeSeconds = 30 * 60 }, -- [TESTAR]
}

return table.freeze({ prizes = prizes })
