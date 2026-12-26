--!strict
-- A posição na lista é o número da região (regionId).
export type Region = {
	name: string,
	guardian: string,
	requirement: number, -- Velocidade exigida
	moveMultiplier: number, -- dado pela criatura seguidora desta região
	baseIncome: number, -- dinheiro por segundo
	eggCount: number,
	eggSide: "Left" | "Right",
}

local regions: { Region } = {
	{
		name = "Floresta Encantada",
		guardian = "Ent Ancestral",
		requirement = 5, -- [TESTAR]
		moveMultiplier = 1, -- [TESTAR]
		baseIncome = 10, -- [TESTAR]
		eggCount = 6,
		eggSide = "Left",
	},
	{
		name = "Labirinto de Creta",
		guardian = "Minotauro",
		requirement = 200, -- [TESTAR]
		moveMultiplier = 1.2, -- [TESTAR]
		baseIncome = 50, -- [TESTAR]
		eggCount = 6,
		eggSide = "Right",
	},
	{
		name = "Forja Vulcânica",
		guardian = "Ciclope",
		requirement = 1000, -- [TESTAR]
		moveMultiplier = 1.4, -- [TESTAR]
		baseIncome = 250, -- [TESTAR] cada região rende 5x a anterior
		eggCount = 6,
		eggSide = "Left",
	},
	{
		name = "Atlantis",
		guardian = "Kraken",
		requirement = 5000, -- [TESTAR]
		moveMultiplier = 1.6, -- [TESTAR]
		baseIncome = 1250, -- [TESTAR]
		eggCount = 6,
		eggSide = "Right",
	},
	{
		name = "Reinos Nórdicos",
		guardian = "Jörmungandr",
		requirement = 25000, -- [TESTAR]
		moveMultiplier = 1.8, -- [TESTAR]
		baseIncome = 6250, -- [TESTAR]
		eggCount = 6,
		eggSide = "Left",
	},
	{
		name = "Deserto Egípcio",
		guardian = "Esfinge",
		requirement = 120000, -- [TESTAR]
		moveMultiplier = 2, -- [TESTAR]
		baseIncome = 31250, -- [TESTAR]
		eggCount = 6,
		eggSide = "Right",
	},
	{
		name = "Floresta dos Yokais",
		guardian = "Oni",
		requirement = 600000, -- [TESTAR]
		moveMultiplier = 2.2, -- [TESTAR]
		baseIncome = 156250, -- [TESTAR]
		eggCount = 6,
		eggSide = "Left",
	},
}

return regions
