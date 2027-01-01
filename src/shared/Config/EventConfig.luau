--!strict
-- Eventos sorteados. A luta da Medusa fica no BossConfig.
export type Event = { id: string, name: string, emoji: string, waitSeconds: number, enabled: boolean }

-- `waitSeconds`: do sorteio, no fim do evento anterior, até ele começar. Decidido.
-- `enabled`: false = nunca é sorteado; só acontece pelos comandos de teste. Um ou mais precisam ficar ligados.
local events: { Event } = {
	{ id = "medusa", name = "Colossal Medusa", emoji = "🐍", waitSeconds = 15 * 60, enabled = false }, -- ainda não está pronta
	{ id = "fury", name = "Wrath of the Gods", emoji = "⚡", waitSeconds = 20 * 60, enabled = true },
	{ id = "eclipse", name = "Eclipse", emoji = "🌑", waitSeconds = 20 * 60, enabled = false }, -- desligado pelo dono em 30/12/2026, pela classificação indicativa; para voltar: true
}

return table.freeze({
	events = events,
	warningSeconds = 30, -- [TESTAR] o contador fica em destaque
	-- [TESTAR] cena de abertura: todos na base e o paredão fechado. As partes de cada uma ficam no EventSceneConfig.
	sceneSeconds = table.freeze({ fury = 14, eclipse = 14 }) :: { [string]: number },
	nightGapSeconds = 30, -- decidido: o mínimo entre o fim do evento e a próxima noite, que conta a partir da reabertura do corredor
	renewedSeconds = 5.5, -- [TESTAR] do começo até o aviso dos ovos novos: depois de a câmera voltar e do EventNotice sair
	fadeSeconds = 1, -- [TESTAR] a luz do evento chega e vai embora

	fury = table.freeze({
		seconds = 90, -- decidido
		-- Entre um raio e o próximo, em cada região; sorteado a cada raio. [TESTAR]
		minIntervalSeconds = 0.5,
		maxIntervalSeconds = 1.8,
		markSeconds = 1.5, -- [TESTAR] do círculo no chão até o raio cair
		width = 10, -- [TESTAR] diâmetro do círculo
		gap = 8, -- [TESTAR] chão livre entre dois círculos: sempre há por onde passar
	}),

	eclipse = table.freeze({
		seconds = 90, -- decidido
		-- Óleo e postes saem de uma conta: com a Velocidade esperada em cada região (SpeedConfig.walkPoints), quem joga
		-- perfeito busca o ovo mais distante e volta à luz com 2 s ou mais de sobra. Na região 1, sem usar poste.
		-- Ao mudar velocidades, ninhos ou postes, rode os testes (tests/run.luau). [TESTAR]
		oilSeconds = 15.5,
		refillSeconds = 0.8, -- [TESTAR] para encher, na zona segura ou em um poste
		-- Perto do meio do corredor, na 2ª e na 4ª região, um de cada lado. Pedido do dono.
		lamps = { { x = 17, z = -202 }, { x = -22, z = -486 } },
		lampDistance = 10, -- [TESTAR] do poste até onde ele enche a lanterna e assusta os vampiros

		vampiresPerRegion = 2, -- [TESTAR]
		maxChasers = 3, -- [TESTAR] vampiros atrás do mesmo jogador
		sight = 75, -- [TESTAR]
		wanderSpeed = 7, -- [TESTAR] studs/s
		-- [TESTAR] em relação ao jogador que perseguem: sempre mais rápidos, mas quem corre tem alguns segundos.
		chaseScale = 1.15,
		minChaseSpeed = 18.5,
		lanternDistance = 12, -- [TESTAR] a esta distância, a luz os assusta
		scaredSeconds = 1.5, -- [TESTAR]
		scaredDistance = 16, -- [TESTAR] quanto recuam
		hitDistance = 3.5, -- [TESTAR]
		hitDelay = 0.3, -- [TESTAR] do braço erguido até o golpe
		hitSeconds = 1, -- [TESTAR] até o vampiro voltar a andar
		respawnSeconds = 2, -- [TESTAR] da morte até voltar à base
		steerSeconds = 0.1, -- entre uma correção de rota e a próxima
	}),
})
