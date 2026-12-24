--!strict
return table.freeze({
	height = 15, -- 3x o jogador
	nestDistance = 20, -- [TESTAR] distância até os ovos
	wakeSeconds = 1, -- [TESTAR]
	hitsToReturnEgg = 2,

	-- Jogador atingiu o requisito: pressiona, mas não alcança. [TESTAR]
	pressureDistance = 8,
	pressureSpeedScale = 1.15, -- enquanto estiver mais longe que pressureDistance

	-- Jogador abaixo do requisito: velocidade extra sobre o movimento dele. [TESTAR]
	maxExtraSpeed = 0.6,
	minExtraSpeed = 0.05,

	hitDistance = 5, -- [TESTAR]
	recoverDistance = 20, -- [TESTAR] distância atrás do jogador após recuperar o ovo

	-- Investida do Minotauro. [TESTAR]
	charge = table.freeze({
		regionId = 2,
		cooldownSeconds = 6,
		warningSeconds = 1,
		speedScale = 2.5,
		durationSeconds = 1.2,
		hitWidth = 6,
		hitsPlayersAtRequirement = true,
	}),
})
