--!strict
return table.freeze({
	-- Renda considerada para quem ainda ganha menos que isso, para nenhum prêmio valer 0. [TESTAR]
	minIncomePerSecond = 10,
	discoverySeconds = 60, -- [TESTAR] prêmio do Índice por criatura nova, em segundos de renda
})
