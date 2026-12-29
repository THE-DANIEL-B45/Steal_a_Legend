--!strict
-- `id` vai para o save: não renomear depois que houver jogadores.
-- A ordem e as condições de cada passo ficam em Formulas.nextTutorialStep.
return table.freeze({
	regionId = 1, -- onde fica o ovo do tutorial
	hatchSeconds = 5, -- [TESTAR] tempo máximo de choque durante o tutorial
	trainGain = 5, -- [TESTAR] Velocidade a ganhar na esteira para terminar
	eggRarity = "Comum", -- cada novato tem o próprio ovo, que só ele vê
	-- Só para o número mostrado ao jogador, como "2/7". Quem perde o ovo na fuga ("recover") continua no passo dela.
	order = table.freeze({ "steal", "escape", "place", "hatch", "collect", "upgrade", "train" }) :: { string },
	-- Dizem a ação, nunca o botão nem as setas. O ícone de cada um está em client/UI/Tutorial.
	texts = table.freeze({
		steal = "Vá até o ovo e pegue-o",
		escape = "Fuja do guardião até a linha verde!",
		recover = "O ovo caiu! Pegue-o antes que volte ao ninho",
		place = "Coloque o ovo em um slot do seu templo",
		hatch = "Espere o ovo rachar!",
		collect = "Colete o dinheiro da sua criatura",
		upgrade = "Compre mais slots para o seu templo",
		train = "Treine na esteira para ganhar Velocidade",
	}) :: { [string]: string },
})
