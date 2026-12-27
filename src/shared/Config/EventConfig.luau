--!strict
-- Eventos sorteados. A luta da Medusa fica no BossConfig.
export type Event = { id: string, name: string, emoji: string, waitSeconds: number }

-- `waitSeconds`: do sorteio, no fim do evento anterior, até ele começar. Decidido.
local events: { Event } = {
	{ id = "medusa", name = "Medusa Colossal", emoji = "🐍", waitSeconds = 15 * 60 },
	{ id = "fury", name = "Fúria dos Deuses", emoji = "⚡", waitSeconds = 4 * 60 },
	{ id = "eclipse", name = "Eclipse", emoji = "🌑", waitSeconds = 6 * 60 },
}

return table.freeze({
	events = events,
	warningSeconds = 30, -- [TESTAR] o contador fica em destaque

	fury = table.freeze({
		seconds = 60, -- decidido
		-- Entre um raio e o próximo, em cada região; sorteado a cada raio. [TESTAR]
		minIntervalSeconds = 0.5,
		maxIntervalSeconds = 1.8,
		markSeconds = 1.5, -- [TESTAR] do círculo no chão até o raio cair
		width = 10, -- [TESTAR] diâmetro do círculo
		gap = 8, -- [TESTAR] chão livre entre dois círculos: sempre há por onde passar
	}),

	eclipse = table.freeze({
		seconds = 60, -- decidido
		fadeSeconds = 2, -- [TESTAR] para escurecer e para clarear
		vision = 28, -- [TESTAR] studs que se enxerga em volta do personagem
		batsPerRegion = 2, -- decidido
		batSpeed = 8, -- [TESTAR] o jogador sem seguidor anda a 16
		batSight = 24, -- [TESTAR] a esta distância, o morcego vai atrás do jogador
		batHitDistance = 3, -- [TESTAR]
		batSpawnDistance = 40, -- [TESTAR] do jogador mais próximo
		batSteerSeconds = 0.5, -- [TESTAR] entre uma correção de rota e a próxima
	}),
})
