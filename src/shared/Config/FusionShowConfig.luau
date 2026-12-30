--!strict
-- Cena da fusão, dentro da janela: as duas fotos tremem, se batem e viram a criatura nova. Tudo aqui é [TESTAR].
export type Result = { cheer: string, confetti: number, rings: number }

return table.freeze({
	appearSeconds = 0.35, -- as duas fotos entram

	-- Tremor: começa fraco e lento, termina forte e rápido.
	shakeSeconds = 1.9,
	shakePixels = 13, -- no fim
	shakeDegrees = 9,
	firstTickSeconds = 0.24, -- entre os primeiros "tim"
	lastTickSeconds = 0.07, -- entre os últimos

	-- Batida: recuam um pouco e se chocam.
	pullSeconds = 0.16,
	pullPixels = 46,
	slamSeconds = 0.1,

	-- A chance sobe de 1 até a da criatura; mais zeros, mais tempo.
	countDelaySeconds = 0.35,
	countBaseSeconds = 0.9,
	countSecondsPerDigit = 0.15,
	countMaxSeconds = 2.2,

	holdSeconds = 2, -- resultado parado na tela
	closeSeconds = 0.22,

	-- Pelo modificador que a criatura nova ganhou.
	results = {
		["Secreto"] = { cheer = "So cool!", confetti = 24, rings = 1 },
		["Diamante"] = { cheer = "Great!", confetti = 36, rings = 2 },
		["Cósmico"] = { cheer = "Congratulations!", confetti = 55, rings = 3 },
		["Divino"] = { cheer = "Unbelievable!", confetti = 85, rings = 4 },
	} :: { [string]: Result },
})
