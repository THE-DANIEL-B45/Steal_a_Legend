--!strict
-- Aviso grande no começo da Fúria dos Deuses e do Eclipse: o que mudou nos ovos e do que fugir.
-- `effect` precisa dizer o mesmo que o EventService faz com os ovos dos ninhos. Tudo aqui é [TESTAR].
local rgb = Color3.fromRGB

export type Notice = {
	title: string,
	icon: string,
	colors: { Color3 }, -- da faixa, de cima para baixo
	flash: Color3, -- clarão na tela
	effect: string, -- curto: "+1 RARIDADE"
	eggs: { { Color3 } }, -- cor do quadro do ovo antes e depois
	sparkles: boolean, -- estrelas em volta do ovo de depois
	danger: string,
	dangerIcon: string,
	reminder: string, -- no topo da tela até o evento acabar
}

local notices: { [string]: Notice } = {
	fury = {
		title = "FÚRIA DOS DEUSES!",
		icon = "rbxassetid://103129368324258",
		colors = { rgb(90, 130, 255), rgb(60, 45, 170) },
		flash = rgb(215, 230, 255),
		effect = "+1 RARIDADE",
		eggs = { { rgb(175, 182, 200), rgb(110, 116, 138) }, { rgb(120, 230, 110), rgb(35, 160, 75) } },
		sparkles = false,
		danger = "Desvie dos raios!",
		dangerIcon = "rbxassetid://127328968787687",
		reminder = "Ovos com +1 raridade! Desvie dos raios",
	},
	eclipse = {
		title = "ECLIPSE!",
		icon = "rbxassetid://103037150363045",
		colors = { rgb(185, 45, 85), rgb(50, 15, 65) },
		flash = rgb(120, 10, 40),
		effect = "+1 MODIFICADOR",
		eggs = { { rgb(175, 182, 200), rgb(110, 116, 138) }, { rgb(255, 130, 240), rgb(165, 90, 255), rgb(90, 150, 255) } },
		sparkles = true,
		danger = "Fuja dos olhos vermelhos!",
		dangerIcon = "rbxassetid://72630628697267",
		reminder = "Ovos com +1 modificador! Fuja dos olhos vermelhos",
	},
}

return table.freeze({
	notices = notices,
	seconds = 7, -- na tela
	flashSeconds = 0.9,
	sound = { id = "rbxassetid://9116687128", volume = 0.7, speed = 0.7 },
})
