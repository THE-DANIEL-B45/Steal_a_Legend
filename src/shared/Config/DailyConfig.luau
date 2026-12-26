--!strict
-- A posição na lista é o dia. Depois do último, volta ao primeiro.
local Types = require("../Types")

local prizes: { Types.Prize } = {
	{ moneySeconds = 3 * 60 }, -- [TESTAR]
	{ egg = "Raro" },
	{ egg = "Épico" },
	{ velocidadeSeconds = 5 * 60 }, -- [TESTAR]
	{ egg = "Lendário" },
	{ moneySeconds = 10 * 60 }, -- [TESTAR]
	{ egg = "Mítico", moneySeconds = 20 * 60, velocidadeSeconds = 10 * 60 }, -- [TESTAR]
}

return table.freeze({ prizes = prizes })
