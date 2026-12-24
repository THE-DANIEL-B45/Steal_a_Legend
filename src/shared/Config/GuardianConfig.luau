--!strict
return table.freeze({
	height = 15, -- 3x o jogador
	wakeSeconds = 1, -- [TESTAR]
	hitsToReturnEgg = 2,

	-- Jogador atingiu o requisito: pressiona, mas não alcança. [TESTAR]
	pressureDistance = 8,
	pressureSpeedScale = 1.15, -- enquanto estiver mais longe que pressureDistance

	-- Jogador abaixo do requisito: velocidade extra sobre o movimento dele. [TESTAR]
	maxExtraSpeed = 1.2,
	minExtraSpeed = 0.05,

	hitDistance = 5, -- [TESTAR]
	recoverDistance = 20, -- [TESTAR] distância atrás do ladrão ao alcançá-lo de longe
	rushSpeed = 150, -- [TESTAR] studs/s ao voltar ao ninho ou se aproximar de um ladrão distante
	-- Do centro do guardião às bordas do corredor. Precisa ser menor que hitDistance, senão quem
	-- corre encostado na parede nunca é atingido. [TESTAR]
	corridorMargin = 3,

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
