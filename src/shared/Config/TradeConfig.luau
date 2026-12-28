--!strict
return table.freeze({
	maxOffer = 6, -- decidido; criaturas de cada lado
	regionsAhead = 1, -- decidido; além da mais distante que o jogador já alcançou
	countdownSeconds = 5, -- decidido pelo dono; era 10
	distance = 10, -- [TESTAR] studs para fazer o pedido
	distanceTolerance = 6, -- [TESTAR] o servidor vê os dois atrasados
	holdSeconds = 0.5, -- [TESTAR] segurar o E, para não pedir sem querer
	answerSeconds = 15, -- [TESTAR] para responder ao pedido
	refusedSeconds = 30, -- [TESTAR] até poder pedir de novo a quem recusou
})
