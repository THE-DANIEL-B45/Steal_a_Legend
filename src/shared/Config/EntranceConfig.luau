--!strict
-- Cena de entrada: o céu se rasga, aparece o paraíso, e Zeus lança o jogador como um raio no chão da base. Tudo [TESTAR].
-- Posições em studs, a partir do chão onde o jogador nasce: X para a direita dele, Z negativo para a frente (corredor).
-- No rasgo: X para a direita de quem olha, Y para cima, Z na direção de quem olha.
local rgb = Color3.fromRGB

return table.freeze({
	-- Duração de cada parte, em segundos.
	seconds = {
		horizon = 0.3, -- a câmera olha o templo
		lookUp = 0.9, -- sobe para o céu
		crack = 0.6, -- a rachadura corre pelo céu
		open = 0.7, -- o rasgo abre
		paradise = 2.8, -- a câmera chega um pouco mais perto do paraíso, em paz
		reach = 0.7, -- a mão de Zeus aparece
		rage = 0.9, -- ergue o raio, tremendo de raiva
		throw = 0.3, -- o braço desce
		leave = 0.22, -- o raio sai da mão
		chase = 0.75, -- a câmera cai ao lado do jogador
		strike = 0.13, -- os últimos metros, vistos do chão
		hold = 2, -- pose de herói, com a energia saindo do corpo
		rise = 1.5, -- levanta, e a câmera vai para trás dele
	},

	camera = {
		wide = Vector3.new(7, 4, -31), -- de onde se vê o céu
		wideFieldOfView = 70,
		horizonPitch = 8, -- para cima, em graus
		-- Nos eixos do rasgo: de onde a câmera vê o paraíso, para onde olha, e o recuo quando Zeus ergue o raio.
		-- Ela começa a 107 studs. Mais perto que uns 80, ou com menos campo de visão, a tela corta o rasgo.
		inside = Vector3.new(-6, 0, 86),
		insideTarget = Vector3.zero,
		rage = Vector3.new(-2, 0, 90),
		rageTarget = Vector3.zero,
		insideFieldOfView = 70,
		throwFieldOfView = 70,
		chase = Vector3.new(5, -5, -17), -- ao lado do jogador que cai
		chaseFieldOfView = 68,
		front = Vector3.new(2.6, 1.2, -13), -- na frente do jogador, quase no chão
		frontEnd = Vector3.new(1.6, 1.3, -10.2), -- chega mais perto durante a pose
		frontTarget = 2, -- altura para onde ela olha
		frontFieldOfView = 52,
		minAspect = 1.25, -- em telas mais estreitas, ela se afasta
		-- A do Roblox, para o jogo assumir sem pulo.
		playDistance = 12.5,
		playPitch = 15,
		playFocus = 1.5, -- acima do centro do corpo
		orbitHeight = 2.5, -- sobe isto no meio da volta
	},

	rift = {
		center = Vector3.new(0, 92, 30),
		width = 120,
		height = 62,
		columns = 16, -- pontas de cada lado do rasgo
		slope = 0.12, -- inclinação
		-- O céu do paraíso fica a esta distância atrás do rasgo. Cores de baixo para cima; `skyLevels` é onde cada uma acaba.
		depth = 300,
		sky = {
			rgb(190, 178, 160),
			rgb(180, 176, 168),
			rgb(152, 168, 182),
			rgb(130, 156, 184),
			rgb(110, 142, 182),
			rgb(92, 128, 178),
			rgb(76, 114, 172),
		},
		skyLevels = { -4, 10, 26, 46, 70, 100 },
		rim = rgb(255, 250, 255),
		glow = rgb(190, 120, 255),
		cracks = 13, -- rachaduras que saem da borda
		shards = 26, -- pedaços de céu que se soltam
	},

	paradise = {
		sea = -16, -- altura do mar de nuvens
		farAway = 300, -- distância em que tudo quase some no ar
		air = rgb(214, 224, 236),
		sun = rgb(214, 190, 140),
		lampColor = rgb(255, 214, 160),
		lampBrightness = 0.5,
		lamps = { Vector3.new(-52, 12, -8), Vector3.new(-16, 8, -26), Vector3.new(36, -6, 6), Vector3.new(-8, 18, -98) },
		marble = rgb(236, 226, 212),
		marbleLight = rgb(255, 250, 236),
		marbleShade = rgb(184, 172, 190),
		inside = rgb(92, 84, 120),
		gold = rgb(214, 152, 40),
		goldLight = rgb(248, 204, 92),
		cloudLight = rgb(255, 253, 246),
		cloud = rgb(250, 244, 242),
		cloudShade = rgb(214, 206, 230),
		storm = rgb(150, 142, 176),
		stormShade = rgb(98, 90, 130),
		stormCenter = Vector3.new(68, 2, -78),
		leaf = rgb(96, 168, 70),
		leafShade = rgb(48, 112, 62),
		wood = rgb(120, 84, 58),
		rock = rgb(164, 140, 128),
		rockShade = rgb(118, 100, 112),
		water = rgb(150, 210, 240),
		mountain = rgb(150, 164, 200),
		mountainShade = rgb(104, 116, 168),
		grape = { rgb(88, 32, 128), rgb(122, 48, 160), rgb(164, 88, 200) }, -- da sombra para a luz
	},

	zeus = {
		skin = rgb(226, 168, 124),
		cloth = rgb(250, 248, 242),
		gold = rgb(245, 185, 50),
		-- Cotovelo e direção do braço em cada momento. Ele sai da nuvem escura e não passa por dentro de nada.
		hidden = { elbow = Vector3.new(108, -6, -108), direction = Vector3.new(-0.84, 0.12, 0.53) },
		reach = { elbow = Vector3.new(40, 6, -58), direction = Vector3.new(-0.84, 0.12, 0.53) },
		raise = { elbow = Vector3.new(42, 0, -56), direction = Vector3.new(-32, 16, 29) },
		throw = { elbow = Vector3.new(30, 6, -22), direction = Vector3.new(-28, -18, 39) },
		scale = 1.4,
		tremble = 0.45, -- studs
	},

	bolt = {
		core = rgb(255, 252, 235),
		glow = rgb(255, 190, 50),
		width = 1.5,
		sway = 9, -- studs para cada lado
		branches = 7,
		strokes = 4, -- quantas vezes ele pisca, cada uma com um desenho novo
		strokeSeconds = 0.09,
		fadeSeconds = 0.3,
	},

	-- Energia em volta do jogador.
	aura = { fill = rgb(255, 214, 90), outline = rgb(255, 255, 240) },

	impact = {
		width = 34, -- da onda no chão
		rocks = 26,
		sparks = 190,
		light = rgb(255, 226, 160),
		ember = rgb(255, 150, 50),
	},

	-- Marca preta no chão.
	scorch = {
		width = 9.5, -- em cima do círculo de pedra
		floorWidth = 17, -- no chão em volta dele
		cracks = 11,
		crackSeconds = 4, -- as rachaduras esfriam
		holdSeconds = 9, -- depois do raio
		fadeSeconds = 4,
	},

	shake = { crack = 0.55, rage = 0.35, strike = 1.15, seconds = 0.7 },
})
