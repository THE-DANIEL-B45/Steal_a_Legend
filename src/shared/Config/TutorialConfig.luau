--!strict
-- `id` vai para o save: não renomear depois que houver jogadores.
-- A ordem e as condições de cada passo ficam em Formulas.nextTutorialStep.
return table.freeze({
	regionId = 1, -- única região em que o novato pode pegar ovos
	hatchSeconds = 5, -- [TESTAR] tempo máximo de choque, para ovos raros não travarem o tutorial
	trainGain = 5, -- [TESTAR] Velocidade a ganhar na esteira para terminar
	reservedRarity = "Comum", -- [TESTAR] ovo reservado, quando os outros já foram levados
	texts = table.freeze({
		steal = "Siga a seta e segure o botão para pegar um ovo",
		escape = "Fuja do guardião até a linha verde!",
		place = "Equipe o ovo e coloque em um slot do seu templo",
		hatch = "Espere: o ovo vai rachar!",
		collect = "Sua criatura gera dinheiro. Pise no botão verde",
		upgrade = "Compre mais slots na placa do templo",
		train = "Suba na esteira para ganhar Velocidade",
	}) :: { [string]: string },
})
