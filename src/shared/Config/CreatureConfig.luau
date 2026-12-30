--!strict
-- Pode haver mais de uma criatura por raridade: o ovo sorteia entre elas com chances iguais.
-- Ao mudar a raridade ou a região de uma, quem já a tem recebe outra melhor ao entrar (Formulas.replaceCreature).
-- `id` vai para o save: não renomear depois que houver jogadores. Ao tirar uma do jogo, passe-a para
-- RetiredCreatureConfig, senão quem a tem fica sem ela.
-- `flies`: voa quando segue o jogador; só visual.
-- `exclusiveQuality`: da loja de Robux ou de uma recompensa, sempre com esta qualidade; nunca sai de ovos.
-- `replaces`: a exclusiva que saiu do jogo e que esta substitui; ao entrar, quem tinha a antiga recebe esta.
export type Creature = {
	id: string,
	name: string,
	regionId: number,
	rarity: string,
	exclusiveQuality: string?,
	replaces: string?,
	flies: boolean?,
}

local creatures: { Creature } = {
	{ id = "fada", name = "Fada", regionId = 1, rarity = "Comum", flies = true },
	{ id = "centauro", name = "Centauro", regionId = 1, rarity = "Comum" },
	{ id = "basilisco", name = "Basilisco", regionId = 1, rarity = "Incomum" },
	{ id = "manticora", name = "Mantícora", regionId = 1, rarity = "Incomum" },
	{ id = "grifo", name = "Grifo", regionId = 1, rarity = "Raro", flies = true },
	{ id = "pegaso", name = "Pégaso", regionId = 1, rarity = "Épico", flies = true },
	{ id = "unicornio", name = "Unicórnio", regionId = 1, rarity = "Lendário" },
	{ id = "fada_das_trevas", name = "Fada das Trevas", regionId = 1, rarity = "Mítico", flies = true },

	{ id = "satiro", name = "Sátiro", regionId = 2, rarity = "Comum" },
	{ id = "quimera", name = "Quimera", regionId = 2, rarity = "Incomum" },
	{ id = "harpia", name = "Harpia", regionId = 2, rarity = "Raro", flies = true },
	{ id = "cerbero", name = "Cérbero", regionId = 2, rarity = "Épico" },
	{ id = "hidra", name = "Hidra", regionId = 2, rarity = "Lendário" },
	{ id = "medusa", name = "Medusa", regionId = 2, rarity = "Mítico" },

	{ id = "elemental_lava", name = "Elemental de Lava", regionId = 3, rarity = "Comum" },
	{ id = "pyrausta", name = "Inseto das Fornalhas", regionId = 3, rarity = "Incomum" },
	{ id = "touro_bronze", name = "Touro de Bronze", regionId = 3, rarity = "Raro" },
	{ id = "dragao_fogo", name = "Dragão de Fogo", regionId = 3, rarity = "Épico" },
	{ id = "fenix", name = "Fênix", regionId = 3, rarity = "Lendário" },
	{ id = "ifrit", name = "Ifrit", regionId = 3, rarity = "Mítico" },

	{ id = "hipocampo", name = "Hipocampo", regionId = 4, rarity = "Comum" },
	{ id = "sereia", name = "Sereia", regionId = 4, rarity = "Incomum" },
	{ id = "megalodon", name = "Megalodon", regionId = 4, rarity = "Raro" },
	{ id = "tritao", name = "Tritão", regionId = 4, rarity = "Épico" },
	{ id = "dragao_aquatico", name = "Dragão Aquático", regionId = 4, rarity = "Lendário" },
	{ id = "leviata", name = "Leviatã", regionId = 4, rarity = "Mítico" },

	{ id = "gigante_gelo", name = "Gigante de Gelo", regionId = 5, rarity = "Comum" },
	{ id = "fenrir", name = "Fenrir", regionId = 5, rarity = "Incomum" },
	{ id = "sleipnir", name = "Sleipnir", regionId = 5, rarity = "Raro" },
	{ id = "valquiria", name = "Valquíria", regionId = 5, rarity = "Épico" },
	{ id = "dragao_gelo", name = "Dragão de Gelo", regionId = 5, rarity = "Lendário" },
	{ id = "corvo_magico", name = "Corvo Mágico", regionId = 5, rarity = "Mítico" },

	{ id = "gato_sagrado", name = "Gato Sagrado", regionId = 6, rarity = "Comum" },
	{ id = "escaravelho_gigante", name = "Escaravelho Gigante", regionId = 6, rarity = "Incomum" },
	{ id = "ammit", name = "Ammit", regionId = 6, rarity = "Raro" },
	{ id = "djinn", name = "Djinn", regionId = 6, rarity = "Épico" },
	{ id = "anubis", name = "Anúbis", regionId = 6, rarity = "Lendário" },
	{ id = "serpente_apep", name = "Serpente Apep", regionId = 6, rarity = "Mítico" },

	{ id = "tanuki", name = "Tanuki", regionId = 7, rarity = "Comum" },
	{ id = "kappa", name = "Kappa", regionId = 7, rarity = "Incomum" },
	{ id = "tengu", name = "Tengu", regionId = 7, rarity = "Raro" },
	{ id = "yuki_onna", name = "Yuki-onna", regionId = 7, rarity = "Épico" },
	{ id = "kirin", name = "Kirin", regionId = 7, rarity = "Lendário" },
	{ id = "dragao_oriental", name = "Dragão Oriental", regionId = 7, rarity = "Mítico" },

	-- Exclusivas: região e raridade só definem a renda e a Velocidade; nas telas a raridade é "Exclusiva".
	-- Pacote Inicial: $500/s e x2.
	{
		id = "thunderbird",
		name = "Thunderbird",
		regionId = 3,
		rarity = "Comum",
		exclusiveQuality = "Perfeito",
		replaces = "fenix_celestial",
	},
	-- Recompensa grátis do spawn (OfferSpotConfig): vale uma Épica da segunda região, $350/s. [TESTAR]
	{
		id = "baihu",
		name = "Celestial Tiger Baihu",
		regionId = 2,
		rarity = "Épico",
		exclusiveQuality = "Perfeito",
	},
	-- Bônus do passe 2x Dinheiro (DeerConfig): $750/s e x2.2.
	{ id = "cervo_celestial", name = "Cervo Celestial", regionId = 3, rarity = "Incomum", exclusiveQuality = "Perfeito" },
}

return creatures
