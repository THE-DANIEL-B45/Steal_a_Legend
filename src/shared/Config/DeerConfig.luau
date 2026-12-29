--!strict
-- Cervo Celestial: o bônus do passe 2x Dinheiro. Quem leva à base um ovo da segunda região o doma por alguns minutos,
-- em uma cena (client/World/DeerScene); depois ele se despede, e o jogador pode ficar com ele comprando o passe. Tudo [TESTAR].
-- Posições das cenas em studs, a partir dos pés do jogador: X para a direita dele, Z negativo para a frente (corredor).
return table.freeze({
	creatureId = "cervo_celestial",
	pass = "doubleMoney", -- StoreConfig.passes
	regionReached = 2, -- a primeira cena é liberada por um ovo desta região ou de uma mais distante
	trialSeconds = 600, -- só contam com o jogador no jogo
	eventGapSeconds = 60, -- nenhuma cena começa tão perto de um evento, nem durante ele
	retrySeconds = 10, -- depois de uma cena interrompida
	maxInterruptions = 3, -- depois disto vale como vista, para ninguém segurar o cervo para sempre
	sceneLimitSeconds = 300, -- sem resposta do cliente até aqui, a cena acaba no servidor
	decideSeconds = 120, -- a tela da despedida espera isto pela resposta do jogador

	-- Quanto o lugar da cena fica à frente do ponto onde o jogador nasce.
	stageForward = 5,
	scale = 1.75, -- em relação ao modelo do templo
	distance = 5.9, -- do jogador ao meio do cervo, no carinho: a mão alcança o focinho
	eatDistance = 2.7, -- do meio do cervo à fruta, para o focinho chegar nela

	-- Duração de cada parte, em segundos.
	seconds = {
		fly = 3.4, -- vem galopando pelo céu
		spiral = 5, -- desce em espiral
		walk = 1.6, -- dá os últimos passos até o jogador
		enter = 4, -- na despedida, do templo até o jogador
		pet = 3.6,
		vanish = 0.9, -- vira luz e vai para a mochila
		back = 1.2, -- a câmera volta para trás do jogador
		turn = 1, -- vira de costas
		steps = 1.8, -- cada trecho de passos para ir embora
		leave = 5.5, -- sobe de volta para as nuvens
		throw = 0.9,
		bite = 1.8,
		thumbsUp = 3,
	},

	-- Na despedida ele já mora na base: vem do templo, passa à direita da câmera e para diante do jogador.
	-- Curva de Bézier; o último ponto é o lugar do carinho. Cabe entre o jogador e o pedestal.
	enter = { Vector3.new(7, 0, 17), Vector3.new(5.5, 0, -2), Vector3.new(4.5, 0, -16) },
	spiral = { center = Vector3.new(6, 0, -20), startRadius = 13, endRadius = 6, height = 26, turns = 2 },
	-- De onde ele vem e por onde passa até a espiral.
	sky = { Vector3.new(-60, 95, -230), Vector3.new(-40, 85, -120), Vector3.new(-9, 48, -58) },
	-- Na saída: para onde vai e por onde passa, à direita para o jogador não o esconder.
	skyBack = { Vector3.new(70, 105, -230), Vector3.new(34, 62, -105) },
	leaveSteps = { 4, 7.5 }, -- quanto se afasta em cada trecho
	fruitSpot = Vector3.new(0.5, 0, -8),

	-- Do passo e do galope, na unidade do Blender. `reach`: metade do passo, devagar e depressa.
	gait = { reach = { 0.24, 0.38 }, reachPerSpeed = 0.07, minSpeed = 0.55, maxSpeed = 6, gallopSpeed = 1 },
	leaves = { everySeconds = 0.035, seconds = 2.6, limit = 110 },
	colors = {
		trail = Color3.fromRGB(45, 235, 60),
		glow = Color3.fromRGB(150, 255, 130),
		leaves = {
			Color3.fromRGB(70, 200, 90),
			Color3.fromRGB(120, 235, 110),
			Color3.fromRGB(35, 150, 80),
			Color3.fromRGB(190, 250, 130),
		},
	},
})
