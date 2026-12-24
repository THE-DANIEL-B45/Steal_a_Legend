--!strict
-- Chances entre 0 e 1. Em cada lista a soma precisa ser 1 (conferido em tests/run.luau).
export type Rarity = { id: string, multiplier: number, chance: number, hatchSeconds: number }
export type Modifier = { id: string, bonus: number, chance: number, hatchScale: number }
export type Quality = { id: string, bonus: number, chance: number }

-- [TESTAR]
local rarities: { Rarity } = {
	{ id = "Comum", multiplier = 1, chance = 0.55, hatchSeconds = 30 },
	{ id = "Incomum", multiplier = 1.5, chance = 0.25, hatchSeconds = 60 },
	{ id = "Raro", multiplier = 2, chance = 0.12, hatchSeconds = 180 },
	{ id = "Épico", multiplier = 3.5, chance = 0.05, hatchSeconds = 480 },
	{ id = "Lendário", multiplier = 5, chance = 0.025, hatchSeconds = 1200 },
	{ id = "Mítico", multiplier = 8, chance = 0.005, hatchSeconds = 2700 },
}

-- [TESTAR] "Nenhum" fica com o que sobra das outras chances.
local modifiers: { Modifier } = {
	{ id = "Nenhum", bonus = 0, chance = 1 - (1 / 25 + 1 / 75 + 1 / 250 + 1 / 1000), hatchScale = 1 },
	{ id = "Secreto", bonus = 0.5, chance = 1 / 25, hatchScale = 1.25 },
	{ id = "Diamante", bonus = 1, chance = 1 / 75, hatchScale = 1.5 },
	{ id = "Cósmico", bonus = 3, chance = 1 / 250, hatchScale = 2 },
	{ id = "Divino", bonus = 4, chance = 1 / 1000, hatchScale = 3 },
}

-- [TESTAR]
local qualities: { Quality } = {
	{ id = "Normal", bonus = 0, chance = 0.6 },
	{ id = "Bom", bonus = 0.25, chance = 0.25 },
	{ id = "Ótimo", bonus = 0.5, chance = 0.1 },
	{ id = "Perfeito", bonus = 1, chance = 0.04 },
	{ id = "Imaculado", bonus = 2, chance = 0.01 },
}

return table.freeze({
	rarities = rarities,
	modifiers = modifiers,
	qualities = qualities,
	droppedSeconds = 10, -- ovo no chão antes de voltar ao ninho
	pickupHoldSeconds = 1.5, -- segurar o botão para pegar
	pickupDistance = 10, -- [TESTAR]
	pickupTolerance = 4, -- [TESTAR] folga na conferência do servidor, por causa da latência
	dropMargin = 4, -- [TESTAR] do ovo no chão até as bordas do corredor
})
