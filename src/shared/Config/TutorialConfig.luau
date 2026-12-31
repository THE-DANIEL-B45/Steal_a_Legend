--!strict
-- `id` vai para o save: não renomear depois que houver jogadores.
-- A ordem e as condições de cada passo ficam em Formulas.nextTutorialStep.
return table.freeze({
	regionId = 1, -- onde fica o ovo do tutorial
	hatchSeconds = 5, -- [TESTAR] tempo máximo de choque durante o tutorial
	trainGain = 5, -- [TESTAR] Velocidade a ganhar na esteira para terminar
	eggRarity = "Comum", -- cada novato tem o próprio ovo, que só ele vê
	-- Só para o número mostrado ao jogador, como "2/8". Quem perde o ovo na fuga ("recover") continua no passo dela.
	order = table.freeze({ "steal", "escape", "place", "hatch", "follow", "collect", "upgrade", "train" }) :: { string },
	-- Dizem a ação, nunca o botão nem as setas. O ícone de cada um está em client/UI/Tutorial.
	texts = table.freeze({
		steal = "Go to the egg and grab it",
		escape = "Run from the guardian to the green line!",
		recover = "You dropped the egg! Grab it before it returns to the nest",
		place = "Place the egg in a slot in your temple",
		hatch = "Wait for the egg to crack!",
		follow = "Make your creature follow you!",
		collect = "Collect your creature's money",
		upgrade = "Buy more slots for your temple",
		train = "Train on the treadmill to gain Speed",
	}) :: { [string]: string },
	-- Letras grandes em cima da criatura no passo "follow" (client/World/FollowHint), que não é comum em jogos assim.
	followTitle = "MAKE IT FOLLOW YOU!",
	followReason = "It boosts your Speed!",
	followDone = "Your creature follows you now and boosts your Speed!",
})
