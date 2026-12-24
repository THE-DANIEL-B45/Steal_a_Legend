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
})
