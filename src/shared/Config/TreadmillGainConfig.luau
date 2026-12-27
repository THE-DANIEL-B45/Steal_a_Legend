--!strict
-- Como o jogador vê o ganho da esteira: números que saltam do corpo, a placa em cima dela e a bolha. Tudo aqui é [TESTAR].
-- Cada lista de cores é um degradê, de cima para baixo.
local rgb = Color3.fromRGB

export type Tier = {
	from: number, -- ganho por segundo, já com todos os bônus
	colors: { Color3 },
	scale: number, -- tamanho do texto
	shine: boolean?, -- as cores correm pelo texto
}

local tiers: { Tier } = {
	{ from = 0, colors = { rgb(255, 255, 255), rgb(190, 200, 215) }, scale = 1 },
	{ from = 4, colors = { rgb(190, 255, 120), rgb(40, 205, 90) }, scale = 1.05 },
	{ from = 12, colors = { rgb(110, 235, 255), rgb(45, 115, 255) }, scale = 1.1 },
	{ from = 30, colors = { rgb(255, 135, 245), rgb(140, 70, 255) }, scale = 1.15 },
	{ from = 70, colors = { rgb(255, 245, 110), rgb(255, 135, 20) }, scale = 1.2 },
	{ from = 150, colors = { rgb(255, 150, 90), rgb(255, 45, 85), rgb(205, 30, 170) }, scale = 1.25 },
	{ from = 300, colors = { rgb(120, 255, 240), rgb(170, 140, 255), rgb(255, 120, 200) }, scale = 1.3, shine = true },
}

local TreadmillGainConfig = {
	tiers = tiers,
	shineSeconds = 1.6, -- uma passada das cores

	-- Números que saltam. Juntos, somam exatamente o ganho do segundo.
	popsPerSecond = 4,
	bonusPopsPerSecond = 7, -- com a bolha ou o bônus de 2x
	popSeconds = 1.1,
	popHeight = 0.75, -- altura da letra, em studs
	popRise = 2, -- studs para cima
	popSpread = { 1.3, 3.2 }, -- studs para o lado

	-- Placa em cima da esteira.
	boardHeight = 1.15, -- altura da letra, em studs
	boardDistance = 70, -- studs

	-- Bolha: parte da tela em que o centro dela pode cair, longe dos botões dos lados.
	bubbleMin = Vector2.new(0.28, 0.3),
	bubbleMax = Vector2.new(0.72, 0.68),
	bubbleMinDistance = 0.18, -- parte da tela entre uma e a seguinte
}

function TreadmillGainConfig.tierFor(gainPerSecond: number): Tier
	local found = tiers[1]
	for _, tier in tiers do
		if gainPerSecond >= tier.from then
			found = tier
		end
	end
	return found
end

return table.freeze(TreadmillGainConfig)
