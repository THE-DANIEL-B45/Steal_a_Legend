--!strict
-- O que o jogo conta ao painel de estatísticas do Creator Hub. Os jogadores nunca veem estes nomes, por isso estão
-- em português e sem acento. Trocar um nome separa os dados novos dos antigos no painel.
-- `transaction` é um valor de Enum.AnalyticsEconomyTransactionType.

export type Flow = { name: string, transaction: string, batched: boolean? }

-- De onde vêm o dinheiro e os diamantes. `batched`: acontece muito, então vai somado, uma vez por flushSeconds.
local sources: { [string]: Flow } = {
	creatures = { name = "Criaturas", transaction = "Gameplay", batched = true },
	sale = { name = "Venda de itens", transaction = "Shop", batched = true },
	crate = { name = "Caixote", transaction = "Gameplay", batched = true },
	boss = { name = "Chefe", transaction = "Gameplay" },
	index = { name = "Indice", transaction = "Gameplay" },
	offline = { name = "Ganho offline", transaction = "TimedReward" },
	daily = { name = "Diario dia", transaction = "TimedReward" },
	playtime = { name = "Tempo jogado min", transaction = "TimedReward" },
	tutorial = { name = "Tutorial", transaction = "Onboarding" },
	store = { name = "Robux", transaction = "IAP" },
	test = { name = "Teste", transaction = "Gameplay" },
}

-- Em que são gastos.
local sinks: { [string]: Flow } = {
	slots = { name = "Slots", transaction = "Shop" },
	treadmill = { name = "Esteira", transaction = "Shop" },
	amulet = { name = "Amuleto", transaction = "Shop" },
	trail = { name = "Rastro", transaction = "Shop" },
	polish = { name = "Polir criatura", transaction = "Shop" },
	hurry = { name = "Acelerar ovo", transaction = "ContextualPurchase" },
	rebirth = { name = "Zerado no rebirth", transaction = "Gameplay" }, -- o dinheiro que o rebirth tira
}

return table.freeze({
	flushSeconds = 60,
	currencies = table.freeze({ money = "Dinheiro", diamonds = "Diamantes" }) :: { [string]: string },
	sources = sources,
	sinks = sinks,
	-- Funil do tutorial: o que o jogador acabou de fazer ao chegar a cada passo de TutorialConfig.order, e ao fim.
	tutorialSteps = table.freeze({
		"Entrou no jogo",
		"Pegou o ovo",
		"Escapou do guardiao",
		"Colocou o ovo no slot",
		"Chocou o ovo",
		"Criatura seguindo",
		"Coletou dinheiro",
		"Comprou slots",
		"Terminou o tutorial",
	}) :: { string },
	regionFunnel = "Regioes", -- o passo 1 é o fim do tutorial; os outros, o primeiro ovo de cada região levado à base
	timeEvent = "Minutos jogados ate chegar", -- o valor é o tempo; o campo 1 diz aonde chegou
})
