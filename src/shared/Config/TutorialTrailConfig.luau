--!strict
-- Caminho do tutorial até o destino (client/World/TutorialTrail). Medidas em studs. Tudo aqui é [TESTAR].
return table.freeze({
	gap = 4.5, -- de uma setinha à próxima
	range = 75, -- até onde a trilha aparece, a partir do jogador
	startDistance = 5.5, -- do jogador à primeira
	compassDistance = 3, -- da seta que fica aos pés dele, sempre virada para o destino
	compassScale = 1.25,
	stopDistance = 3.5, -- da última ao destino
	hop = 0.35, -- altura do pulinho que corre pela trilha
	markerHeight = 7, -- da seta que pula em cima do destino
	ringWidth = 6, -- do círculo que pulsa embaixo dele
	ringSeconds = 1.2,
	-- As letras do passo de seguir (World/FollowHint). As frações são da tela.
	hint = table.freeze({
		height = 14, -- da ponta da seta ao slot, em studs: acima do texto da criatura
		maxWidth = 460, -- pixels
		screenShare = 0.36, -- largura máxima
		fullDistance = 40, -- studs da câmera: a partir daqui, encolhem
		minScale = 0.55,
		right = 0.74, -- nunca passam daqui: depois vêm o placar e os botões
		top = 0.15, -- não sobem mais que isto...
		bottom = 0.6, -- nem descem mais que isto
	}),
	-- `speed`: studs por segundo. A fuga é verde, como a linha segura, e mais rápida.
	normal = table.freeze({ color = Color3.fromRGB(255, 185, 0), speed = 7 }),
	urgent = table.freeze({ color = Color3.fromRGB(40, 230, 70), speed = 14 }),
})
