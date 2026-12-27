--!strict
-- `id` vai para o save: não renomear depois que houver jogadores.
export type Kind = "money" | "treadmill"
export type Amulet = { id: string, kind: Kind, multiplier: number, price: number }

-- Do mais fraco para o mais forte. Preço em diamantes. [TESTAR]
local LEVELS = {
	{ multiplier = 1.2, price = 75 },
	{ multiplier = 1.4, price = 190 },
	{ multiplier = 1.6, price = 450 },
	{ multiplier = 1.8, price = 950 },
	{ multiplier = 2, price = 1900 },
}
local KINDS: { Kind } = { "money", "treadmill" }

local amulets: { Amulet } = {}
for _, kind in KINDS do
	for level, entry in LEVELS do
		table.insert(amulets, {
			id = `{kind}{level}`,
			kind = kind,
			multiplier = entry.multiplier,
			price = entry.price,
		})
	end
end

return table.freeze({
	kinds = KINDS,
	names = table.freeze({ money = "Amuleto de Dinheiro", treadmill = "Amuleto de Velocidade" }),
	amulets = amulets,
})
