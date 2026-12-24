--!strict
-- As raridades são provisórias: o GDD ainda não as define. [TESTAR]
-- `id` vai para o save: não renomear depois que houver jogadores.
export type Creature = { id: string, name: string, regionId: number, rarity: string }

local creatures: { Creature } = {
	{ id = "fada", name = "Fada", regionId = 1, rarity = "Comum" },
	{ id = "centauro", name = "Centauro", regionId = 1, rarity = "Incomum" },
	{ id = "basilisco", name = "Basilisco", regionId = 1, rarity = "Raro" },
	{ id = "grifo", name = "Grifo", regionId = 1, rarity = "Épico" },
	{ id = "pegaso", name = "Pégaso", regionId = 1, rarity = "Lendário" },
	{ id = "unicornio", name = "Unicórnio", regionId = 1, rarity = "Mítico" },

	{ id = "satiro", name = "Sátiro", regionId = 2, rarity = "Comum" },
	{ id = "harpia", name = "Harpia", regionId = 2, rarity = "Incomum" },
	{ id = "cerbero", name = "Cérbero", regionId = 2, rarity = "Raro" },
	{ id = "quimera", name = "Quimera", regionId = 2, rarity = "Épico" },
	{ id = "medusa", name = "Medusa", regionId = 2, rarity = "Lendário" },
	{ id = "hidra", name = "Hidra", regionId = 2, rarity = "Mítico" },
}

return creatures
