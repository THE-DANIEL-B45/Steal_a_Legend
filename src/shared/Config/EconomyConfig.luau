--!strict
export type SlotUpgrade = { slots: number, price: number }

-- Comprados em ordem, 2 slots por vez. Preços [TESTAR]
-- Do segundo em diante, cada um custa alguns minutos da renda da região 1, 3, 4 e 6, já com os rebirths.
local slotUpgrades: { SlotUpgrade } = {
	{ slots = 4, price = 300 },
	{ slots = 6, price = 25_000 },
	{ slots = 8, price = 1_000_000 },
	{ slots = 10, price = 40_000_000 },
	{ slots = 12, price = 3_000_000_000 },
}

return table.freeze({
	startSlots = 2,
	slotUpgrades = slotUpgrades,
	sellIncomeSeconds = 5, -- venda = renda por segundo x 5
	shopRingRadius = 5.5, -- [TESTAR] aro no chão de cada loja do spawn: pisar nele abre a loja, sair fecha
	shopTolerance = 8, -- [TESTAR] folga na conferência do servidor: a altura do corpo e o atraso de quem corre
	slotHoldSeconds = 1.5, -- [TESTAR] segurar o botão para substituir ou guardar; colocar em slot vazio é um toque
	slotDistance = 12, -- [TESTAR] para usar um slot do templo; do meio do celeiro alcança os dois lados
	slotTolerance = 4, -- [TESTAR] folga na conferência do servidor, por causa da latência
})
