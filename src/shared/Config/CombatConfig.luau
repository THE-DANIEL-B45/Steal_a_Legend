--!strict
-- Um bastão por rebirth: o primeiro é o de quem ainda não fez nenhum. A aparência fica em server/Chase/createBat.
export type Bat = { name: string, short: string, cooldownSeconds: number }

local bats: { Bat } = {
	{ name = "Bastão de Madeira", short = "Madeira", cooldownSeconds = 3 },
	{ name = "Bastão de Prata", short = "Prata", cooldownSeconds = 2.5 }, -- [TESTAR]
	{ name = "Bastão de Ouro", short = "Ouro", cooldownSeconds = 2 }, -- [TESTAR]
	{ name = "Bastão Divino", short = "Divino", cooldownSeconds = 1.5 }, -- [TESTAR]
}

return table.freeze({
	bats = bats,
	-- Um pouco maior que o arco de luz do golpe (5,4 studs, mais o corpo do alvo). [TESTAR]
	batRange = 9, -- na horizontal, entre os centros dos corpos
	batHeight = 7, -- diferença de altura, para acertar quem está pulando
	batBackDegrees = 60, -- parte de trás que o golpe não alcança, para cada lado
	batCloseRange = 4, -- encostado, acerta em qualquer direção
	batHitSeconds = 0.4, -- enquanto o arco está na tela
	batTolerance = 5, -- a mais, quando o servidor confere: ele vê os dois em posições um pouco diferentes
	knockdownSeconds = 1.5, -- [TESTAR] vale para bastão e guardião

	standUpProtectionSeconds = 2, -- [TESTAR] sem poder levar bastão depois de se levantar

	parrySeconds = 0.5, -- [TESTAR] quanto dura a defesa
	parryCooldownSeconds = 3, -- [TESTAR] separada da do golpe
	parryClickSeconds = 0.25, -- [TESTAR] clique direito mais longo que isso é para girar a câmera

	-- Empurrão de quem é derrubado. [TESTAR]
	knockbackSpeed = 18, -- studs/s, na horizontal
	knockbackUpSpeed = 14, -- studs/s
	knockbackSpin = 5, -- rad/s, tomba o corpo na direção do golpe
	knockbackSeconds = 0.2,
	knockbackAcceleration = 2000, -- studs/s²; limitada para o empurrão não vencer uma parede
})
