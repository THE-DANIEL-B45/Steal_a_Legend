--!strict
-- Vida do mapa (client/Life): enfeites, bichos e céu, só visuais. Aqui ficam as distâncias e o ritmo de
-- desenho; o que há em cada lugar fica em Config/Places. Tudo [TESTAR].
return table.freeze({
	activeDistance = 130, -- studs além da divisa do lugar em que bichos, chamas e partículas funcionam
	detailDistance = 190, -- studs além da divisa em que os enfeites pequenos aparecem
	-- Distância da câmera e intervalo entre as poses: longe, o bicho se mexe menos vezes por segundo.
	rates = {
		{ distance = 90, seconds = 0 },
		{ distance = 170, seconds = 1 / 30 },
		{ distance = 320, seconds = 1 / 15 },
	},
	-- Aparelho lento: abaixo destes quadros por segundo, os bichos se mexem no máximo a cada `seconds`.
	slow = {
		{ fps = 24, seconds = 1 / 12 },
		{ fps = 40, seconds = 1 / 24 },
	},
	slowHold = 15, -- segundos assim antes de tentar de novo o movimento completo
	behindSeconds = 1 / 8, -- atrás da câmera
	buildSeconds = 0.004, -- tempo de cada quadro gasto montando o mapa, para o jogo não engasgar ao abrir
	shadowSize = 3, -- enfeites com um lado maior que isto fazem sombra
})
