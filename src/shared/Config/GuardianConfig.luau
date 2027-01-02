--!strict
return table.freeze({
	height = 30, -- 6x o jogador; só dos de blocos: o tamanho dos da artista está em CreatureMeshConfig
	wakeSeconds = 1, -- [TESTAR]
	-- Região -> modelo da artista em CreatureMeshConfig. Se um não carregar, aparece o de blocos.
	models = table.freeze({
		[1] = "ent_ancestral",
		[2] = "minotauro",
		[3] = "ciclope",
		[4] = "kraken",
		[5] = "jormungandr",
		[6] = "esfinge",
		[7] = "oni",
	}) :: { [number]: string },
	attackSeconds = 0.6, -- [TESTAR] só os da artista: ficam parados até o golpe terminar
	hitsToReturnEgg = 2,

	-- Jogador atingiu o requisito: um pouco mais lento que ele. Só alcança quem para ou perde tempo.
	reachedSpeedScale = 0.95, -- [TESTAR]

	-- Jogador abaixo do requisito: velocidade extra sobre o movimento dele. [TESTAR]
	maxExtraSpeed = 1.2,
	minExtraSpeed = 0.05,

	-- Por região, do centro do guardião ao jogador: acompanha o tamanho do corpo; a cobra dá um bote longo. [TESTAR]
	hitDistances = table.freeze({ 7, 7, 7.5, 10, 15, 10, 10 }) :: { number },
	recoverSeconds = 1.25, -- [TESTAR] ao alcançar um ladrão de longe, fica a este tempo de corrida atrás dele, além do alcance do golpe
	rushSpeed = 150, -- [TESTAR] studs/s ao voltar ao ninho ou se aproximar de um ladrão distante
	-- Do centro do guardião às bordas do corredor. Precisa ser menor que hitDistances, senão quem
	-- corre encostado na parede nunca é atingido. [TESTAR]
	corridorMargin = 5,

	-- Investida do Minotauro. [TESTAR]
	charge = table.freeze({
		regionId = 2,
		firstDelaySeconds = 2, -- do começo da perseguição até a primeira
		cooldownSeconds = 6, -- do fim de uma até a próxima
		warningSeconds = 1,
		speedScale = 2.8,
		durationSeconds = 1.2,
		restSeconds = 0.5, -- parado depois de correr, sem golpear
		hitWidth = 8, -- da faixa no chão
	}),

	-- Pedras do Ciclope. [TESTAR], menos o que está marcado como decidido.
	rocks = table.freeze({
		regionId = 3,
		firstDelaySeconds = 2, -- do começo da perseguição até o primeiro arremesso
		intervalSeconds = 3.5, -- decidido: do começo de um até o próximo
		releaseSeconds = 0.88, -- do começo da animação até as pedras saírem da mão (marca RockRelease no .blend)
		warningSeconds = 1, -- decidido: voo das pedras, com o círculo no chão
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
		height = 14.6, -- do modelo da artista, "tentaculo" em CreatureMeshConfig
		holdOffset = 1.8, -- do centro do tentáculo ao meio da volta que ele dá no jogador
		holdHeight = 6.9, -- altura dessa volta: ele tira o jogador do chão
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
		width = 6.4, -- de cada poça
		spacing = 4.8, -- entre os centros; menor que a largura, para não haver frestas
		jitter = 1, -- quanto cada poça sai da linha, para cada lado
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
		wallHeight = 9, -- [TESTAR] do muro entre eles, um pouco mais baixo para os portais se destacarem
		spacing = 11, -- entre os centros
		safeMargin = 1, -- folga do azul além da borda
		exitMargin = 6, -- não abrem mais perto da linha segura que isto
	}),

	-- Desfile dos Cem Demônios, do Oni: o círculo e a emboscada se revezam até o fim da perseguição.
	-- De propósito, o ataque mais difícil do jogo, mas com tempo de reagir a 5x. [TESTAR]
	parade = table.freeze({
		regionId = 7,
		firstDelaySeconds = 0.5, -- do começo da perseguição até o primeiro círculo
		intervalSeconds = math.huge, -- um só por perseguição: o próprio desfile se repete
		restSeconds = 1, -- entre um ataque e o outro

		ring = table.freeze({
			warningSeconds = 1.5, -- corre junto com o jogador, sem acertar
			closeSeconds = 2, -- até fechar
			driftScale = 0.5, -- enquanto fecha, avança para a saída a esta parte do movimento do jogador
			radiusSeconds = 0.55, -- raio, em segundos de corrida
			maxRadius = 44,
			endRadius = 5,
			gapDegrees = 64, -- abertura
			minGapDegrees = 45, -- da saída até o meio da abertura, na hora em que ele trava
			maxGapDegrees = 65,
			spinDegrees = 10, -- por segundo; a abertura desliza para longe da saída
			centerWidth = 12, -- mais longe que isso do meio do corredor, a abertura fica do lado do meio
			sideRoom = 4, -- além do raio, o chão livre que a abertura pede até a parede; sem isso, ela troca de lado
			turnSeconds = 0.7, -- depois de trocar de lado, o círculo só trava com pelo menos este tempo
			count = 22, -- yokais
		}),

		ambush = table.freeze({
			waves = 4,
			intervalSeconds = 0.8, -- de uma onda até a próxima
			warningSeconds = 1.1, -- círculos no chão antes de brotarem
			grabSeconds = 0.25, -- quanto tempo cada um acerta
			count = 3, -- por onda; um deles sempre onde o jogador vai estar
			width = 9,
			hitMargin = 0.5, -- além da borda
			gap = 10, -- espaço mínimo entre dois, para sempre dar para passar
			spread = 28, -- raio em que brotam
		}),
	}),
})
