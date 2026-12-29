--!strict
return table.freeze({
	chancePerMinute = 0.1, -- [TESTAR] de cada criatura em um slot dar 1 diamante, só com o jogador no jogo
	crateChance = 0.2, -- [TESTAR] de um caixote dar também diamantes
	crateDiamonds = 2, -- [TESTAR]
	shopDistance = 14, -- [TESTAR] para usar a loja de amuletos
	shopTolerance = 4, -- [TESTAR] folga na conferência do servidor
	-- Polir: sobe a criatura para a qualidade seguinte, sempre com sucesso. Preço por qualidade atual. [TESTAR]
	polishPrices = table.freeze({ Normal = 40, Bom = 100, ["Ótimo"] = 250, Perfeito = 600 }) :: { [string]: number },
	-- Acelerar um ovo: `price` x minutos que faltam ^ `curve`; quanto mais falta, mais barato sai cada minuto. [TESTAR]
	hurry = table.freeze({ price = 1.6, curve = 0.85, minimum = 2, holdSeconds = 1 }),
})
