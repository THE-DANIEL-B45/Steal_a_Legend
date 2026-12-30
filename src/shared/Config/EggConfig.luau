--!strict
-- Chances entre 0 e 1. Em cada lista a soma precisa ser 1 (conferido em tests/run.luau).
-- `velocidadeScale` multiplica o `velocidadeMultiplier` da região, quando a criatura segue o jogador.
export type Rarity = { id: string, multiplier: number, chance: number, velocidadeScale: number }
-- `hatchScale` multiplica o tempo de choque, sem passar do máximo da região.
export type Modifier = { id: string, multiplier: number, chance: number, hatchScale: number }
export type Quality = { id: string, multiplier: number, chance: number }

-- [TESTAR]
local rarities: { Rarity } = {
	{ id = "Comum", multiplier = 1, chance = 0.48, velocidadeScale = 1 },
	{ id = "Incomum", multiplier = 1.5, chance = 0.25, velocidadeScale = 1.1 },
	{ id = "Raro", multiplier = 2, chance = 0.15, velocidadeScale = 1.2 },
	{ id = "Épico", multiplier = 3.5, chance = 0.07, velocidadeScale = 1.3 },
	{ id = "Lendário", multiplier = 5, chance = 0.04, velocidadeScale = 1.45 },
	{ id = "Mítico", multiplier = 8, chance = 0.01, velocidadeScale = 5 / 3 },
}

-- [TESTAR] "Nenhum" fica com o que sobra das outras chances.
local modifiers: { Modifier } = {
	{ id = "Nenhum", multiplier = 1, chance = 1 - (0.1 + 0.05 + 0.02 + 0.005), hatchScale = 1 },
	{ id = "Secreto", multiplier = 2, chance = 0.1, hatchScale = 1.25 },
	{ id = "Diamante", multiplier = 3, chance = 0.05, hatchScale = 1.5 },
	{ id = "Cósmico", multiplier = 5, chance = 0.02, hatchScale = 2 },
	{ id = "Divino", multiplier = 10, chance = 0.005, hatchScale = 3 },
}

-- [TESTAR]
local qualities: { Quality } = {
	{ id = "Normal", multiplier = 1, chance = 0.5 },
	{ id = "Bom", multiplier = 1.25, chance = 0.3 },
	{ id = "Ótimo", multiplier = 1.5, chance = 0.13 },
	{ id = "Perfeito", multiplier = 2, chance = 0.05 },
	{ id = "Imaculado", multiplier = 4, chance = 0.02 },
}

-- O que sai de um ovo de cada raridade (linha), em %, na ordem de `rarities`: pode vir melhor ou pior que o ovo.
-- Cada linha soma 100. Pedido do dono em 29/12/2026: mais generoso no começo, e a última fase é o teto. [TESTAR]
type Contents = { [string]: { number } }
local START: Contents = {
	Comum = { 55, 30, 12, 2.9, 0.1, 0 },
	Incomum = { 25, 50, 20, 4.8, 0.2, 0 },
	Raro = { 8, 30, 45, 16.5, 0.5, 0 },
	["Épico"] = { 0, 6, 30, 60, 3.9, 0.1 },
	["Lendário"] = { 0, 0, 6, 30, 60, 4 },
	["Mítico"] = { 0, 0, 0, 10, 30, 60 },
}
local MIDDLE: Contents = {
	Comum = { 62, 26, 10, 1.92, 0.08, 0 },
	Incomum = { 35, 45, 16, 3.85, 0.15, 0 },
	Raro = { 14, 36, 37, 12.6, 0.4, 0 },
	["Épico"] = { 0, 13, 39, 45, 2.93, 0.07 },
	["Lendário"] = { 0, 0, 13, 39, 45, 3 },
	["Mítico"] = { 0, 0, 0, 17, 38, 45 },
}
local END: Contents = {
	Comum = { 70, 22, 7, 0.95, 0.05, 0 },
	Incomum = { 45, 38, 14, 2.9, 0.1, 0 },
	Raro = { 20, 40, 30, 9.7, 0.3, 0 },
	["Épico"] = { 0, 20, 47, 30, 2.95, 0.05 },
	["Lendário"] = { 0, 0, 20, 48, 30, 2 },
	["Mítico"] = { 0, 0, 0, 25, 45, 30 },
}
local contents: { Contents } = { START, START, MIDDLE, MIDDLE, END, END, END } -- uma por região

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
	contents = contents,
	rarities = rarities,
	modifiers = modifiers,
	qualities = qualities,
	-- Garantia de sorte: a cada `eggs` ovos abertos, o último sai com esta qualidade ou melhor. Decidido.
	luck = table.freeze({ eggs = 10, quality = "Ótimo" }),
	maxDrops = 5, -- quedas que um ovo aguenta, somando todos os jogadores; na seguinte ele racha e some
	droppedSeconds = 10, -- ovo no chão antes de voltar ao ninho
	pickupHoldSeconds = 1.5, -- segurar o botão para pegar
	pickupDistance = 10, -- [TESTAR]
	pickupTolerance = 4, -- [TESTAR] folga na conferência do servidor, por causa da latência
	dropMargin = 4, -- [TESTAR] do ovo no chão até as bordas do corredor
})
