--!strict
return table.freeze({
	height = 15, -- 3x o jogador
	wakeSeconds = 1, -- [TESTAR]
	hitsToReturnEgg = 2,

	-- Jogador atingiu o requisito: um pouco mais lento que ele. Só alcança quem para ou perde tempo.
	reachedSpeedScale = 0.95, -- [TESTAR]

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
		firstDelaySeconds = 2, -- do começo da perseguição até a primeira
		cooldownSeconds = 6, -- do fim de uma até a próxima
		warningSeconds = 1,
		speedScale = 2.8,
		durationSeconds = 1.2,
		restSeconds = 0.5, -- parado depois de correr, sem golpear
		hitWidth = 6,
	}),
})
