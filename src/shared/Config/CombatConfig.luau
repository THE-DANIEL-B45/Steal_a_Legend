--!strict
return table.freeze({
	batCooldownSeconds = 3,
	batRange = 7, -- [TESTAR]
	knockdownSeconds = 1.5, -- [TESTAR] vale para bastão e guardião

	standUpProtectionSeconds = 2, -- [TESTAR] sem poder levar bastão depois de se levantar

	-- Empurrão de quem é derrubado. [TESTAR]
	knockbackSpeed = 18, -- studs/s, na horizontal
	knockbackUpSpeed = 14, -- studs/s
	knockbackSpin = 5, -- rad/s, tomba o corpo na direção do golpe
	knockbackSeconds = 0.2,
	knockbackAcceleration = 2000, -- studs/s²; limitada para o empurrão não vencer uma parede
})
