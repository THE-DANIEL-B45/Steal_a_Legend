--!strict
-- Jogo de ritmo da esteira: os tênis caem e o jogador aperta quando eles entram na moldura.
-- Cada acerto enche a barra de perfeição, de 0 a 1, e cada nível dela multiplica o ganho da esteira. Tudo aqui é [TESTAR].
export type Level = {
	name: string,
	from: number, -- parte da barra
	multiplier: number,
	colors: { { number } }, -- degradê em RGB, de cima para baixo
}

local levels: { Level } = {
	{ name = "GOOD", from = 0.12, multiplier = 1.2, colors = { { 190, 255, 120 }, { 50, 190, 75 } } },
	{ name = "ACE", from = 0.32, multiplier = 1.5, colors = { { 120, 225, 255 }, { 40, 120, 245 } } },
	{ name = "PERFECT", from = 0.53, multiplier = 2, colors = { { 235, 160, 255 }, { 140, 65, 240 } } },
	{ name = "SUPER PERFECT", from = 0.74, multiplier = 3, colors = { { 255, 175, 120 }, { 245, 55, 95 } } },
	{ name = "DIVINE", from = 0.95, multiplier = 5, colors = { { 255, 250, 150 }, { 255, 170, 20 } } },
}

return table.freeze({
	levels = levels,
	autoMultiplier = 1, -- [TESTAR] ganho no modo automático, sempre o mesmo e sem jogar
	secondsToFull = 30, -- acertando tudo na mosca

	-- Do começo ao fim da barra: quanto mais cheia, mais rápido. No fim, para de acelerar.
	interval = { slow = 1, fast = 0.55 }, -- segundos entre um tênis e o seguinte
	fallSeconds = { slow = 1.9, fast = 1.25 }, -- do alto da tela até a moldura

	-- Segundos de diferença entre o toque e o momento certo.
	perfectSeconds = 0.075,
	goodSeconds = 0.17,
	earlySeconds = 0.36, -- antes disso, o toque é ignorado; daqui até goodSeconds, errou por cedo

	goodShare = 0.75, -- quanto um "BOA!" enche, em relação a um "NA MOSCA!"
	missLoss = 0.07, -- parte da barra que cada erro tira

	-- Sem notícias do jogador (uma janela aberta, por exemplo), a barra esvazia.
	silenceSeconds = 3,
	drainPerSecond = 0.1,

	-- O servidor não aceita acertos mais rápidos que o ritmo; a folga é para a internet.
	paceTolerance = 0.85,
	maxCreditSeconds = 3,
	leaveSeconds = 1, -- fora da esteira por mais que isso, a barra zera

	quietMisses = 4, -- seguidos e sem apertar nada: o jogador só quer treinar parado, então os avisos de erro somem
	walkOffSeconds = 0.3, -- andando por esse tempo, o jogador sai da esteira
})
