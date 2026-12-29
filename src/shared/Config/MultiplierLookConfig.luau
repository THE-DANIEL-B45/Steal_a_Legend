--!strict
-- Selo ao lado do dinheiro com tudo o que o multiplica junto (client/UI/MultiplierBadge). Tudo aqui é [TESTAR].
-- Quanto maior o multiplicador, mais forte a cor. O maior possível (Formulas.maxMoneyMultiplier) fica com o arco-íris.
local rgb = Color3.fromRGB

export type Level = { from: number, colors: { Color3 }, icon: string } -- `colors`: de cima para baixo

local GREEN = "rbxassetid://88694661500877"
local GOLD = "rbxassetid://89267825858001"
local PURPLE = "rbxassetid://107813190306329"

local levels: { Level } = {
	{ from = 1, colors = { rgb(255, 255, 255), rgb(225, 230, 240) }, icon = GREEN },
	{ from = 3, colors = { rgb(255, 250, 140), rgb(255, 215, 40) }, icon = GREEN },
	{ from = 6, colors = { rgb(255, 205, 100), rgb(255, 130, 25) }, icon = GOLD },
	{ from = 12, colors = { rgb(255, 135, 110), rgb(245, 35, 45) }, icon = GOLD },
	{ from = 24, colors = { rgb(255, 165, 225), rgb(255, 50, 155) }, icon = PURPLE },
	{ from = 48, colors = { rgb(225, 160, 255), rgb(150, 60, 255) }, icon = PURPLE },
}

return table.freeze({
	levels = levels,
	rainbow = table.freeze({
		rgb(255, 80, 80),
		rgb(255, 170, 40),
		rgb(255, 240, 70),
		rgb(90, 240, 100),
		rgb(70, 200, 255),
		rgb(200, 110, 255),
	}) :: { Color3 },
	rainbowIcon = GOLD,
})
