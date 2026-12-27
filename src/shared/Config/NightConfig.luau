--!strict
return table.freeze({
	intervalSeconds = 300,
	wallSeconds = 10,
	warningSeconds = 30, -- também é quanto o céu leva para escurecer
	dawnSeconds = 6, -- [TESTAR] para clarear depois que o corredor reabre
})
