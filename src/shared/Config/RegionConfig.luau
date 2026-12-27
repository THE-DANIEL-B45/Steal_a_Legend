--!strict
-- A posição na lista é o número da região (regionId).
export type Region = {
	name: string,
	guardian: string,
	requirement: number, -- Velocidade exigida, já com o multiplicador da criatura seguidora
	velocidadeMultiplier: number, -- da criatura seguidora Comum desta região; as raridades de EggConfig aumentam
	baseIncome: number, -- dinheiro por segundo
	eggCount: number,
	eggSide: "Left" | "Right",
}

-- Os requisitos contam com uma criatura Incomum da região anterior: ao mudar `velocidadeMultiplier`,
-- confira o ritmo de novo.
local regions: { Region } = {
	{
		name = "Floresta Encantada",
		guardian = "Ent Ancestral",
		requirement = 5, -- [TESTAR]
		velocidadeMultiplier = 1.2, -- [TESTAR]
		baseIncome = 10, -- [TESTAR]
		eggCount = 6,
		eggSide = "Left",
	},
	{
		name = "Labirinto de Creta",
		guardian = "Minotauro",
		requirement = 300, -- [TESTAR]
		velocidadeMultiplier = 1.5, -- [TESTAR]
		baseIncome = 50, -- [TESTAR]
		eggCount = 6,
		eggSide = "Right",
	},
	{
		name = "Forja Vulcânica",
		guardian = "Ciclope",
		requirement = 1_800, -- [TESTAR]
		velocidadeMultiplier = 2, -- [TESTAR]
		baseIncome = 250, -- [TESTAR] cada região rende 5x a anterior
		eggCount = 6,
		eggSide = "Left",
	},
	{
		name = "Atlantis",
		guardian = "Kraken",
		requirement = 12_500, -- [TESTAR]
		velocidadeMultiplier = 2.6, -- [TESTAR]
		baseIncome = 1250, -- [TESTAR]
		eggCount = 6,
		eggSide = "Right",
	},
	{
		name = "Reinos Nórdicos",
		guardian = "Jörmungandr",
		requirement = 90_000, -- [TESTAR]
		velocidadeMultiplier = 3.4, -- [TESTAR]
		baseIncome = 6250, -- [TESTAR]
		eggCount = 6,
		eggSide = "Left",
	},
	{
		name = "Deserto Egípcio",
		guardian = "Esfinge",
		requirement = 550_000, -- [TESTAR]
		velocidadeMultiplier = 4.5, -- [TESTAR]
		baseIncome = 31250, -- [TESTAR]
		eggCount = 6,
		eggSide = "Right",
	},
	{
		name = "Floresta dos Yokais",
		guardian = "Oni",
		requirement = 3_500_000, -- [TESTAR]
		velocidadeMultiplier = 6, -- [TESTAR]
		baseIncome = 156250, -- [TESTAR]
		eggCount = 6,
		eggSide = "Left",
	},
}

return regions
