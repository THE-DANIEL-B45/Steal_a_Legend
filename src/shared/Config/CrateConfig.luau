--!strict
return table.freeze({
	maxPerRegion = 2,
	minIntervalSeconds = 60, -- [TESTAR] entre uma queda e a próxima, em cada região
	maxIntervalSeconds = 90, -- [TESTAR]
	fallSeconds = 1.5, -- [TESTAR]
	fallHeight = 60, -- [TESTAR]

	sizes = { 4.4, 4.8, 5.2, 5.6, 6, 6.5, 7.2 }, -- [TESTAR] lado do caixote de cada região, em studs, sem os enfeites

	damagePerIncome = 0.1, -- [TESTAR] renda de 1.000/s causa 100 de dano por segundo
	breakSeconds = 15, -- [TESTAR] uma criatura Comum da região, sozinha, sem bônus
	hitSeconds = 1, -- entre golpes

	promptDistance = 14, -- [TESTAR]
	attackDistance = 25, -- [TESTAR] mais longe que isso, o ataque para

	minDamageShare = 0.15, -- [TESTAR] parte da vida do caixote que o jogador precisa tirar para ganhar o prêmio
	rewardSeconds = 78, -- [TESTAR] era 60; da renda ou da esteira de um jogador típico da região do caixote
	typicalCommons = 8, -- [TESTAR] a renda típica é a de tantas criaturas Comuns da região
	moneyChance = 0.5, -- o resto é Velocidade

	guardianDistance = 28, -- [TESTAR] do guardião ao caixote, para não cair sobre os ovos
	crateDistance = 24, -- [TESTAR] entre caixotes
	signDistance = 12, -- [TESTAR] da linha entre a entrada e a placa da região, para não tapar a placa
	wallMargin = 11, -- [TESTAR] das bordas da região
})
