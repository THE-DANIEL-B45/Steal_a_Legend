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
	recoverSeconds = 1.25, -- [TESTAR] ao alcançar um ladrão de longe, fica a este tempo de corrida atrás dele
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

	-- Pedras do Ciclope. [TESTAR], menos o que está marcado como decidido.
	rocks = table.freeze({
		regionId = 3,
		firstDelaySeconds = 2, -- do começo da perseguição até a primeira chuva
		intervalSeconds = 3.5, -- decidido: do começo de uma até a próxima
		warningSeconds = 1, -- decidido: círculo no chão antes de cair
		count = 4,
		width = 8, -- decidido: o dobro do jogador
		height = 10,
		hitMargin = 1, -- além da borda do círculo, para o corpo do jogador
		spread = 20, -- raio em que caem, em volta de um ponto à frente do jogador
		aheadDistance = 6, -- desse ponto até onde o jogador vai estar
		gap = 5, -- espaço mínimo entre duas, para sempre dar para passar
	}),

	-- Tentáculos do Kraken. [TESTAR], menos o que está marcado como decidido.
	tentacles = table.freeze({
		regionId = 4,
		firstDelaySeconds = 2, -- do começo da perseguição até os primeiros
		intervalSeconds = 5, -- do começo de um ataque até o próximo
		warningSeconds = 1, -- decidido: círculo no chão antes de brotar
		staySeconds = 3, -- decidido
		holdSeconds = 1.5, -- decidido: tempo preso; não conta como golpe
		minCount = 3, -- decidido
		maxCount = 5, -- decidido
		width = 5,
		height = 12,
		grabMargin = 1.2, -- além da borda, para o corpo do jogador
		depth = 30, -- até onde brotam, à frente do jogador
		sideSpread = 20, -- para cada lado dele
		gap = 6, -- espaço mínimo entre dois, para sempre dar para passar
	}),

	-- Linhas de veneno de Jörmungandr. [TESTAR]
	venom = table.freeze({
		regionId = 5,
		firstDelaySeconds = 2, -- do começo da perseguição até a primeira
		intervalSeconds = 4, -- do começo de uma linha até a próxima
		warningSeconds = 1, -- círculos no chão antes de o veneno cair
		staySeconds = 4,
		aheadSeconds = 0.5, -- quem corre reto chega à linha este tempo depois de ela cair
		minDistance = 12, -- da linha a quem está parado
		width = 4, -- de cada poça
		spacing = 3, -- entre os centros; menor que a largura, para não haver frestas
		jitter = 0.75, -- quanto cada poça sai da linha, para cada lado
		gap = 12, -- abertura
		gapReach = 40, -- do jogador à abertura, no máximo
		height = 1, -- pés acima disso passam por cima
	}),

	-- Portais da Esfinge: três, um deles seguro. [TESTAR], menos o que está marcado como decidido.
	portals = table.freeze({
		regionId = 6,
		firstDelaySeconds = 2, -- do começo da perseguição até os primeiros
		intervalSeconds = 5, -- decidido: do começo de um grupo até o próximo
		arriveSeconds = 2, -- quem corre reto chega aos portais neste tempo
		openSeconds = 4, -- quem não passou até aqui é pego
		width = 9, -- com as colunas
		height = 10,
		spacing = 11, -- entre os centros
		safeMargin = 1, -- folga do azul além da borda
		exitMargin = 6, -- não abrem mais perto da linha segura que isto
	}),

	-- Pancada do Oni: três rastros de terra em leque. [TESTAR]
	quake = table.freeze({
		regionId = 7,
		firstDelaySeconds = 2, -- do começo da perseguição até a primeira
		intervalSeconds = 4, -- do aviso de uma até o da próxima
		warningSeconds = 1, -- faixas vermelhas antes de os rastros partirem
		speedScale = 2.2, -- x o movimento do jogador
		sideDegrees = 35, -- dos rastros laterais em relação ao do meio
		width = 6,
		hitMargin = 0.5, -- além da borda
		depth = 4, -- da frente do rastro para trás, ainda acerta
		lengthScale = 2.6, -- x a distância até o jogador na hora da pancada
		minLength = 40,
		maxSeconds = 2.6, -- comprimento máximo, em segundos do rastro andando com o movimento do jogador
	}),
})
