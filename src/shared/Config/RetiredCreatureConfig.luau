--!strict
-- Criaturas que saíram do jogo: id do save -> nome. Quem tem uma recebe outra melhor, da mesma região, ao entrar
-- (Formulas.replaceCreature), e a janela da troca ainda mostra o nome da antiga. Nunca apagar daqui.
return {
	peixe_abissal = "Peixe Abissal",
	serpente_marinha = "Serpente Marinha",
	kitsune = "Kitsune",
	salamandra = "Salamandra",
	cao_infernal = "Cão Infernal",
	ratatoskr = "Ratatoskr",
	troll = "Troll",
	fenix_celestial = "Fênix Celestial", -- virou o Thunderbird (`replaces`, em CreatureConfig)
} :: { [string]: string }
