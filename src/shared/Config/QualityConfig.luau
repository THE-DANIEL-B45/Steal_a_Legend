--!strict
-- Níveis de qualidade gráfica (client/World/Quality), do mais leve ao mais bonito. Só mudam enfeites: ovos, criaturas,
-- guardiões, ataques e avisos são iguais em todos. Tudo [TESTAR].
export type Level = {
	name: string, -- no botão das configurações
	animals: number, -- parte dos bichos do cenário, de 0 a 1
	particles: number, -- parte das partículas do cenário e do clima (neve, areia, pétalas)
	shadows: boolean, -- é o que mais pesa, junto com os bichos
	details: boolean, -- tufos, pedrinhas e flores do chão
	glow: boolean, -- brilho em volta do que é Neon e raios de sol
}

local levels: { Level } = {
	{ name = "Leve", animals = 0, particles = 0.3, shadows = false, details = false, glow = false },
	{ name = "Média", animals = 0.3, particles = 0.6, shadows = false, details = true, glow = true },
	{ name = "Alta", animals = 0.6, particles = 1, shadows = true, details = true, glow = true },
	{ name = "Máxima", animals = 1, particles = 1, shadows = true, details = true, glow = true },
}

return table.freeze({
	levels = levels,
	-- No automático: o nível em que o jogo abre e o mais alto a que chega sozinho. O Roblox não diz qual é o aparelho,
	-- então o celular começa no mais leve e sobe só se mostrar que aguenta.
	devices = {
		computer = { start = 4, highest = 4 },
		mobile = { start = 1, highest = 3 },
	},
	-- Quadros por segundo, medidos em janelas de `windowSeconds`.
	windowSeconds = 5,
	settleSeconds = 6, -- depois de abrir o jogo, de uma cena ou de uma troca de nível, antes de medir
	raiseFps = 55, -- sobe um nível depois de `raiseWindows` janelas seguidas assim
	raiseWindows = 3,
	lowerFps = 45, -- desce um nível depois de `lowerWindows` janelas seguidas abaixo disto
	lowerWindows = 2,
	retrySeconds = 180, -- depois de descer, espera isto para tentar subir de novo; dobra a cada descida
})
