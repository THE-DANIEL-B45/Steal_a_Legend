--!strict
-- Evento da Medusa Colossal. Medidas em studs, tempos em segundos. Tudo [TESTAR], menos o que está
-- marcado como decidido.
return table.freeze({
	name = "Medusa Colossal",

	-- Agenda
	signupSeconds = 180, -- decidido: inscrições abertas antes do começo
	inviteSeconds = 20, -- o convite fica na tela; depois vira o botão pequeno
	warningSeconds = 30, -- decidido: aviso para os inscritos
	endPauseSeconds = 3, -- do fim da luta até voltar à base

	-- Arena quadrada, com a Medusa no centro
	arenaHalf = 98, -- do centro à parede; do spawn até encostar nela são uns 5 s andando
	spawnInset = 6, -- da parede ao spawn
	spawnSideOffset = 30, -- do meio da borda até cada um dos 2 spawns dela
	bossHeight = 50, -- decidido: 10 personagens
	bossRadius = 18,

	-- Luta
	fightSeconds = 180, -- decidido: duração máxima
	parSeconds = 60, -- decidido: define a vida dela. Tempo para vencer com pets e estilingue sem parar
	petShare = 0.25, -- parte do dano que vem do pet; o resto é do estilingue
	petHitSeconds = 1,
	petLeaveDistance = 8, -- do spawn: ao passar disto, o pet vai atacar
	petTravelSeconds = 2, -- até o primeiro golpe
	petRadius = 21, -- do centro ao pet que ataca
	shotSeconds = 0.5, -- entre tiros
	shotRange = 400,

	-- Jogador
	hitDamage = 15, -- decidido: todo golpe
	firstAttackSeconds = 4,

	-- Ataque 1: cauda, uma volta em sentido anti-horário. Dá para pular.
	tailWarningSeconds = 1.5, -- desenrolando
	tailSeconds = 6, -- uma volta
	tailHeight = 3,
	tailRestSeconds = 4,

	-- Ataque 2: olhar de pedra. Rochas caem e a sombra delas protege.
	rockWidth = 8, -- decidido: esconde 2 personagens
	rockHeight = 5.5, -- decidido: 1 personagem
	rockDepth = 4,
	rockMinCount = 5,
	rockMaxCount = 8,
	-- Caem em qualquer ponto da arena que respeite isto.
	rockMinDistance = 32, -- do centro
	rockWallMargin = 12, -- da parede, para caber gente atrás
	rockMinGap = 20, -- entre duas rochas
	rockMaxWalk = 90, -- de qualquer lugar, menos os cantos, até a mais próxima: 5,6 s andando
	rockLandSeconds = 2, -- do aviso até bater no chão
	rockFallSeconds = 0.8,
	rockFallHeight = 70,
	gazeSeconds = 6.5, -- do aviso até o raio
	petrifySeconds = 4, -- decidido
	rockFadeSeconds = 1.5, -- as rochas somem uma a uma
	gazeRestSeconds = 3,

	-- Ataque 3: serpentes
	snakesPerPlayer = 4, -- decidido
	snakeHealth = 2, -- decidido: tiros
	snakeSpeed = 11,
	snakeBiteDistance = 4,
	snakeBiteSeconds = 1.5, -- entre mordidas no mesmo jogador
	snakesRestSeconds = 12,

	-- Prêmio, para quem ficou até o fim
	prizeSteps = 5, -- decidido: sobe a cada 20% da vida tirada
	prizeMoneySeconds = 240, -- decidido: máximo, em renda
	prizeVelocidadeSeconds = 240, -- decidido: máximo, em esteira
	prizeEgg = "Épico", -- decidido: só derrotando a Medusa
})
