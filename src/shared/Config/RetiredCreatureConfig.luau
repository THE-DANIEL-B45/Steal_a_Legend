--!strict
-- Criaturas que saíram do jogo: id do save -> nome. Quem tem uma recebe outra melhor, da mesma região, ao entrar
-- (Formulas.replaceCreature), e a janela da troca ainda mostra o nome da antiga. Nunca apagar daqui.
return {
	peixe_abissal = "Abyssal Fish",
	serpente_marinha = "Sea Serpent",
	kitsune = "Kitsune",
	salamandra = "Salamander",
	cao_infernal = "Hellhound",
	ratatoskr = "Ratatoskr",
	troll = "Troll",
	fenix_celestial = "Celestial Phoenix", -- virou o Thunderbird (`replaces`, em CreatureConfig)
} :: { [string]: string }
