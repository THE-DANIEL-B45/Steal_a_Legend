--!strict
return table.freeze({
	-- Renda considerada para quem ainda ganha menos que isso, para nenhum prêmio valer 0. [TESTAR]
	minIncomePerSecond = 10,
	discoverySeconds = 15, -- [TESTAR] prêmio do Índice por criatura nova, em segundos de renda
	-- Diamantes por descobrir todas as criaturas de uma região, na ordem de RegionConfig. Uma vez cada. [TESTAR]
	regionDiamonds = table.freeze({ 25, 50, 90, 150, 220, 300, 400 }),
	boostMultiplier = 2, -- dinheiro e Velocidade durante o bônus
	dayStartsAtUtcHour = 3, -- meia-noite em Brasília: vira o dia dos prêmios
})
