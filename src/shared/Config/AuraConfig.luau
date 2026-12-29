--!strict
-- Aura de quem está na esteira, vista por todos: uma por nível do jogo de ritmo (RhythmConfig.levels), na mesma ordem,
-- cada uma maior que a anterior. client/World/PerfectionAura a desenha. Tudo aqui é [TESTAR].
local rgb = Color3.fromRGB

export type Aura = {
	flames: { Color3 }, -- da base à ponta da chama
	flameSize: number, -- studs
	flameRate: number, -- por segundo
	core: Color3, -- miolo claro do fogo
	sparks: Color3,
	sparkRate: number,
	light: { brightness: number, range: number },
	ring: number?, -- raio do círculo no chão, em studs
	orbits: number?, -- rastros de energia girando em volta do corpo
	bolts: number?, -- raios pequenos que estalam em volta
	rays: number?, -- feixes de luz que sobem do chão
	halo: boolean?,
}

local levels: { Aura } = {
	-- BOM: começa a pegar fogo.
	{
		flames = { rgb(255, 190, 70), rgb(255, 110, 30), rgb(190, 40, 15) },
		flameSize = 2,
		flameRate = 34,
		core = rgb(255, 235, 150),
		sparks = rgb(255, 190, 80),
		sparkRate = 5,
		light = { brightness = 0.3, range = 8 },
	},
	-- CRAQUE: fogo no corpo todo.
	{
		flames = { rgb(255, 215, 80), rgb(255, 95, 20), rgb(205, 25, 15) },
		flameSize = 2.7,
		flameRate = 45,
		core = rgb(255, 240, 160),
		sparks = rgb(255, 170, 60),
		sparkRate = 14,
		light = { brightness = 0.45, range = 10 },
		ring = 2.6,
	},
	-- PERFEITO: o fogo fica roxo.
	{
		flames = { rgb(185, 70, 255), rgb(120, 25, 245), rgb(55, 10, 175) },
		flameSize = 3,
		flameRate = 50,
		core = rgb(215, 130, 255),
		sparks = rgb(215, 130, 255),
		sparkRate = 20,
		light = { brightness = 0.5, range = 11 },
		ring = 3,
		orbits = 2,
	},
	-- PERFEITÍSSIMO: roxo e rosa, com raios.
	{
		flames = { rgb(255, 160, 235), rgb(255, 45, 160), rgb(110, 25, 235) },
		flameSize = 3.3,
		flameRate = 55,
		core = rgb(255, 215, 245),
		sparks = rgb(255, 120, 215),
		sparkRate = 30,
		light = { brightness = 0.6, range = 12 },
		ring = 3.5,
		orbits = 3,
		bolts = 2,
	},
	-- DIVINO: ouro e branco, com feixes de luz e auréola.
	{
		flames = { rgb(255, 240, 150), rgb(255, 195, 35), rgb(255, 130, 10) },
		flameSize = 3.6,
		flameRate = 60,
		core = rgb(255, 255, 235),
		sparks = rgb(255, 235, 130),
		sparkRate = 45,
		light = { brightness = 0.6, range = 14 },
		ring = 4.2,
		orbits = 5,
		bolts = 3,
		rays = 8,
		halo = true,
	},
}

return table.freeze({
	levels = levels,
	-- A aura é um contorno: o jogador precisa ver a própria skin (pedido do dono).
	behind = 3, -- studs para trás do corpo, vistos da câmera; menos que isso, o fogo cobre o personagem
	flameTransparency = 0.45, -- no ponto mais forte
	flameBrightness = 1.4,
	maxDistance = 170, -- studs da câmera; mais longe, a aura some
	spinSpeed = 1.1, -- voltas dos feixes e do círculo, em radianos por segundo
	orbitSpeed = 5.5,
	rayHeight = 6, -- studs
})
