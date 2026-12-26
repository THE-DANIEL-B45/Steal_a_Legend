--!strict
-- A posição na lista é o número do rebirth. Os multiplicadores valem no lugar do anterior, sem somar.
-- Os preços dos slots e da esteira contam com eles: sem rebirth, as últimas regiões levam horas demais.
export type Rebirth = { price: number, money: number, treadmill: number }

local rebirths: { Rebirth } = {
	{ price = 500_000, money = 2, treadmill = 2 }, -- [TESTAR]
	{ price = 15_000_000, money = 4, treadmill = 4 }, -- [TESTAR]
	{ price = 400_000_000, money = 8, treadmill = 8 }, -- [TESTAR]
}

return table.freeze({ rebirths = rebirths })
