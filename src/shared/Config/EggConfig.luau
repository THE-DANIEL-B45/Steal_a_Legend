--!strict
-- Chances entre 0 e 1. Em cada lista a soma precisa ser 1 (conferido em tests/run.luau).
-- `velocidadeScale` multiplica o `velocidadeMultiplier` da região, quando a criatura segue o jogador.
export type Rarity = { id: string, multiplier: number, chance: number, velocidadeScale: number }
-- `hatchScale` multiplica o tempo de choque, sem passar do máximo da região.
export type Modifier = { id: string, multiplier: number, chance: number, hatchScale: number }
export type Quality = { id: string, multiplier: number, chance: number }

-- [TESTAR]
local rarities: { Rarity } = {
	{ id = "Comum", multiplier = 1, chance = 0.55, velocidadeScale = 1 },
	{ id = "Incomum", multiplier = 1.5, chance = 0.25, velocidadeScale = 1.1 },
	{ id = "Raro", multiplier = 2, chance = 0.12, velocidadeScale = 1.2 },
	{ id = "Épico", multiplier = 3.5, chance = 0.05, velocidadeScale = 1.3 },
	{ id = "Lendário", multiplier = 5, chance = 0.025, velocidadeScale = 1.45 },
	{ id = "Mítico", multiplier = 8, chance = 0.005, velocidadeScale = 5 / 3 },
}

-- [TESTAR] "Nenhum" fica com o que sobra das outras chances.
local modifiers: { Modifier } = {
	{ id = "Nenhum", multiplier = 1, chance = 1 - (1 / 25 + 1 / 75 + 1 / 250 + 1 / 1000), hatchScale = 1 },
	{ id = "Secreto", multiplier = 2, chance = 1 / 25, hatchScale = 1.25 },
	{ id = "Diamante", multiplier = 3, chance = 1 / 75, hatchScale = 1.5 },
	{ id = "Cósmico", multiplier = 5, chance = 1 / 250, hatchScale = 2 },
	{ id = "Divino", multiplier = 10, chance = 1 / 1000, hatchScale = 3 },
}

-- [TESTAR]
local qualities: { Quality } = {
	{ id = "Normal", multiplier = 1, chance = 0.6 },
	{ id = "Bom", multiplier = 1.25, chance = 0.25 },
	{ id = "Ótimo", multiplier = 1.5, chance = 0.1 },
	{ id = "Perfeito", multiplier = 2, chance = 0.04 },
	{ id = "Imaculado", multiplier = 4, chance = 0.01 },
}

local MINUTE, HOUR = 60, 3600

-- Tempo de choque em segundos: uma linha por região. O do Mítico é o máximo dela, mesmo com modificador. [TESTAR]
local hatchSeconds: { { [string]: number } } = {
	{ Comum = 10, Incomum = 15, Raro = 20, ["Épico"] = 30, ["Lendário"] = 45, ["Mítico"] = MINUTE },
	{ Comum = 15, Incomum = 30, Raro = 45, ["Épico"] = 90, ["Lendário"] = 2 * MINUTE, ["Mítico"] = 3 * MINUTE },
	{ Comum = 30, Incomum = MINUTE, Raro = 2 * MINUTE, ["Épico"] = 4 * MINUTE, ["Lendário"] = 5 * MINUTE, ["Mítico"] = 8 * MINUTE },
	{ Comum = MINUTE, Incomum = 2 * MINUTE, Raro = 4 * MINUTE, ["Épico"] = 8 * MINUTE, ["Lendário"] = 12 * MINUTE, ["Mítico"] = 20 * MINUTE },
	{ Comum = 2 * MINUTE, Incomum = 4 * MINUTE, Raro = 8 * MINUTE, ["Épico"] = 15 * MINUTE, ["Lendário"] = 30 * MINUTE, ["Mítico"] = 45 * MINUTE },
	{ Comum = 3 * MINUTE, Incomum = 6 * MINUTE, Raro = 15 * MINUTE, ["Épico"] = 30 * MINUTE, ["Lendário"] = HOUR, ["Mítico"] = 90 * MINUTE },
	{ Comum = 5 * MINUTE, Incomum = 10 * MINUTE, Raro = 30 * MINUTE, ["Épico"] = HOUR, ["Lendário"] = 2 * HOUR, ["Mítico"] = 3 * HOUR },
}

return table.freeze({
	hatchSeconds = hatchSeconds,
	rarities = rarities,
	modifiers = modifiers,
	qualities = qualities,
	maxDrops = 5, -- quedas que um ovo aguenta, somando todos os jogadores; na seguinte ele racha e some
	droppedSeconds = 10, -- ovo no chão antes de voltar ao ninho
	pickupHoldSeconds = 1.5, -- segurar o botão para pegar
	pickupDistance = 10, -- [TESTAR]
	pickupTolerance = 4, -- [TESTAR] folga na conferência do servidor, por causa da latência
	dropMargin = 4, -- [TESTAR] do ovo no chão até as bordas do corredor
})
