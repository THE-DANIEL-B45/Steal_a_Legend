--!strict
-- Tamanho da criatura que segue o jogador; 1 = o modelo como a artista fez.
local scale = 0.8 -- era 0.6: os testadores acharam pequena. [TESTAR]

return table.freeze({
	scale = scale,
	maxMultiplier = 10, -- [TESTAR] da Velocidade: o de uma Mítica da última região, e o teto para quem rende mais que ela
	-- As distâncias de ataque (CreatureMeshConfig.attackGap e a do caixote) foram medidas com 0.6 e crescem junto.
	gapScale = scale / 0.6,
})
