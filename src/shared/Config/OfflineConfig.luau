--!strict
return table.freeze({
	incomeShare = 0.1, -- parte da renda normal gerada com o jogador fora
	maxSeconds = 8 * 3600,
	vipIncomeShare = 0.2,
	vipMaxSeconds = 12 * 3600,
	minAwaySeconds = 5 * 60, -- menos que isso não conta
})
