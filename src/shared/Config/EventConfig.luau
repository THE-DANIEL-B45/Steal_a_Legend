--!strict
-- Eventos sorteados. A luta da Medusa fica no BossConfig.
export type Event = { id: string, name: string, waitSeconds: number }

-- `waitSeconds`: do sorteio, no fim do evento anterior, até ele começar. Decidido.
local events: { Event } = {
	{ id = "medusa", name = "Medusa Colossal", waitSeconds = 15 * 60 },
	{ id = "fury", name = "Fúria dos Deuses", waitSeconds = 4 * 60 },
	{ id = "eclipse", name = "Eclipse", waitSeconds = 6 * 60 },
}

return table.freeze({
	events = events,
	warningSeconds = 30, -- [TESTAR] o contador fica em destaque

	fury = table.freeze({
		seconds = 60, -- decidido
		intervalSeconds = 1, -- [TESTAR] entre um grupo de raios e o próximo
		perRegion = 4, -- [TESTAR] raios de cada grupo, por região
		markSeconds = 1.5, -- [TESTAR] do círculo no chão até o raio cair
		width = 10, -- [TESTAR] diâmetro do círculo
		gap = 8, -- [TESTAR] chão livre entre dois círculos: sempre há por onde passar
		hitMargin = 0, -- além do círculo
	}),

	eclipse = table.freeze({
		seconds = 60, -- decidido
		fadeSeconds = 2, -- [TESTAR] para escurecer e para clarear
	}),
})
