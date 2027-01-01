--!strict
-- A posição na lista é o número da região (regionId).
export type Region = {
	name: string,
	guardian: string,
	requirement: number, -- Velocidade exigida, já com o multiplicador da criatura seguidora
	velocidadeMultiplier: number, -- da criatura seguidora Comum desta região; entre uma e outra, vem da renda (Formulas.speedMultiplier)
	baseIncome: number, -- dinheiro por segundo
	oddsScale: number, -- multiplica o "1 em X" das criaturas daqui; só o número mostrado, nunca o sorteio
	eggCount: number,
	eggSide: "Left" | "Right",
}

-- Os requisitos contam com uma criatura Incomum da região anterior: ao mudar `velocidadeMultiplier`,
-- confira o ritmo de novo.
local regions: { Region } = {
	{
		name = "Enchanted Forest",
		guardian = "Ancient Ent",
		requirement = 5, -- [TESTAR]
		velocidadeMultiplier = 1.2, -- [TESTAR]
		baseIncome = 10, -- [TESTAR]
		oddsScale = 1, -- [TESTAR]
		eggCount = 6,
		eggSide = "Left",
	},
	{
		name = "Labyrinth of Crete",
		guardian = "Minotaur",
		requirement = 300, -- [TESTAR]
		velocidadeMultiplier = 1.5, -- [TESTAR]
		baseIncome = 50, -- [TESTAR]
		oddsScale = 5, -- [TESTAR]
		eggCount = 6,
		eggSide = "Right",
	},
	{
		name = "Volcanic Forge",
		guardian = "Cyclops",
		requirement = 1_800, -- [TESTAR]
		velocidadeMultiplier = 2, -- [TESTAR]
		baseIncome = 250, -- [TESTAR] cada região rende 5x a anterior
		oddsScale = 25, -- [TESTAR]
		eggCount = 6,
		eggSide = "Left",
	},
	{
		name = "Atlantis",
		guardian = "Kraken",
		requirement = 12_500, -- [TESTAR]
		velocidadeMultiplier = 2.6, -- [TESTAR]
		baseIncome = 1250, -- [TESTAR]
		oddsScale = 150, -- [TESTAR]
		eggCount = 6,
		eggSide = "Right",
	},
	{
		name = "Norse Realms",
		guardian = "Jörmungandr",
		requirement = 90_000, -- [TESTAR]
		velocidadeMultiplier = 3.4, -- [TESTAR]
		baseIncome = 6250, -- [TESTAR]
		oddsScale = 1_000, -- [TESTAR]
		eggCount = 6,
		eggSide = "Left",
	},
	{
		name = "Egyptian Desert",
		guardian = "Sphinx",
		requirement = 550_000, -- [TESTAR]
		velocidadeMultiplier = 4.5, -- [TESTAR]
		baseIncome = 31250, -- [TESTAR]
		oddsScale = 7_500, -- [TESTAR]
		eggCount = 6,
		eggSide = "Right",
	},
	{
		name = "Yokai Forest",
		guardian = "Oni",
		requirement = 3_500_000, -- [TESTAR]
		velocidadeMultiplier = 6, -- [TESTAR]
		baseIncome = 156250, -- [TESTAR]
		oddsScale = 50_000, -- [TESTAR]
		eggCount = 6,
		eggSide = "Left",
	},
}

return regions
