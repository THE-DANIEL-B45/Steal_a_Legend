--!strict
export type SlotUpgrade = { slots: number, price: number }

-- Comprados em ordem. O primeiro é o upgrade do templo (2 -> 4). Preços [TESTAR]
local slotUpgrades: { SlotUpgrade } = {
	{ slots = 4, price = 300 },
	{ slots = 5, price = 2_000 },
	{ slots = 6, price = 6_000 },
	{ slots = 7, price = 15_000 },
	{ slots = 8, price = 40_000 },
}

return table.freeze({
	startSlots = 2,
	slotUpgrades = slotUpgrades,
	sellIncomeSeconds = 5, -- venda = renda por segundo x 5
	shopDistance = 14, -- [TESTAR] para vender na loja do spawn
	shopTolerance = 4, -- [TESTAR] folga na conferência do servidor
	slotReplaceHoldSeconds = 1.5, -- [TESTAR] segurar o botão para substituir; colocar em slot vazio é um toque
	slotDistance = 12, -- [TESTAR] para usar um slot do templo; do meio do celeiro alcança os dois lados
	slotTolerance = 4, -- [TESTAR] folga na conferência do servidor, por causa da latência
})
