--!strict
-- Ovo de presente dos novatos, no pedestal à esquerda de quem sai do templo: dá para ver desde o começo, mas só
-- para pegar um dia depois. Uma vez só. Tudo aqui é [TESTAR].
-- A região do ovo é a que o jogador já alcançou (regionReached) na hora de pegar.
return table.freeze({
	waitSeconds = 24 * 60 * 60, -- desde a primeira entrada; correm também com o jogador fora do jogo
	rarity = "Mítico",
	modifier = "Divino",
	eggScale = 1.15, -- em relação ao ovo no slot do templo
	distance = 10, -- studs do jogador ao pedestal
	distanceTolerance = 4, -- a mais no servidor, que vê o jogador com atraso

	-- Texto acima do ovo, só para o dono da base.
	waitingText = "Come back tomorrow",
	readyText = "Grab your egg!",
	textWidth = 9, -- studs
	textDistance = 90,
})
