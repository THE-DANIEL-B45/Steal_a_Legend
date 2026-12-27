--!strict
return table.freeze({
	batCooldownSeconds = 3,
	batRange = 7, -- [TESTAR]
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
