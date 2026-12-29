--!strict
-- Avisos grandes no meio da tela: ovos especiais depois da noite e nome da região ao entrar nela.
-- Tudo aqui é [TESTAR]. Cada lista de cores é um degradê, de cima para baixo.
export type RegionLook = {
	emoji: string,
	place: string, -- "surgiu na Floresta Encantada!"
	colors: { Color3 },
}

local rgb = Color3.fromRGB

return {
	maxEggs = 5, -- linhas de ovos; os outros viram "E mais N..."
	eggSeconds = 7, -- na tela, antes de sumir
	shortEggSeconds = 1.8, -- no celular deitado, os ovos passam um de cada vez: tempo de cada um
	regionSeconds = 3,
	regionMargin = 4, -- studs para dentro da região, para não piscar na divisa

	white = { rgb(255, 255, 255), rgb(225, 230, 240) },
	-- Na ordem de RegionConfig.
	regions = {
		{ emoji = "🌳", place = "na", colors = { rgb(165, 255, 130), rgb(45, 190, 85) } },
		{ emoji = "🐂", place = "no", colors = { rgb(255, 225, 160), rgb(215, 145, 75) } },
		{ emoji = "🌋", place = "na", colors = { rgb(255, 170, 80), rgb(240, 60, 35) } },
		{ emoji = "🔱", place = "em", colors = { rgb(120, 245, 255), rgb(30, 140, 240) } },
		{ emoji = "❄️", place = "nos", colors = { rgb(235, 250, 255), rgb(120, 180, 255) } },
		{ emoji = "🐫", place = "no", colors = { rgb(255, 240, 130), rgb(240, 165, 40) } },
		{ emoji = "👹", place = "na", colors = { rgb(255, 165, 215), rgb(225, 55, 120) } },
	} :: { RegionLook },
	modifierEmojis = {
		["Secreto"] = "🌙",
		["Diamante"] = "💎",
		["Cósmico"] = "🌌",
		["Divino"] = "👑",
	} :: { [string]: string },
}
