--!strict
-- Os dois círculos perto da linha segura: à esquerda de quem olha para o corredor, o Baihu, de graça para quem cumpre
-- as três tarefas; à direita, o Thunderbird do Pacote Inicial. Cada um some para quem já tem o que ele dá. Tudo [TESTAR].
local rgb = Color3.fromRGB

export type Spot = {
	id: string, -- também é o nome da janela em ShopRings
	creatureId: string,
	position: Vector3, -- centro do círculo, no chão
	color: Color3,
	scale: number, -- em relação ao tamanho da criatura no templo
	titles: { string }, -- em onda, acima do nome
	flow: { Color3 }, -- cores que correm pelas letras
	aura: { Color3 }, -- da fumaça e das estrelas que saem do círculo
}

local RAINBOW = {
	rgb(255, 90, 90),
	rgb(255, 180, 50),
	rgb(255, 245, 90),
	rgb(110, 255, 110),
	rgb(90, 220, 255),
	rgb(190, 130, 255),
	rgb(255, 120, 210),
}

local spots: { [string]: Spot } = {
	baihu = {
		id = "Baihu",
		creatureId = "baihu",
		position = Vector3.new(-62, 0, 17),
		color = rgb(150, 65, 255),
		scale = 1.35,
		titles = { "RECOMPENSA GRÁTIS!" },
		flow = { rgb(255, 255, 255), rgb(215, 160, 255), rgb(120, 225, 255), rgb(255, 150, 240) },
		aura = { rgb(200, 120, 255), rgb(90, 60, 255) },
	},
	starter = {
		id = "Starter",
		creatureId = "thunderbird",
		position = Vector3.new(62, 0, 17),
		color = rgb(35, 135, 255),
		scale = 1.35,
		titles = { "ÓTIMA OFERTA!", "PACOTE INICIAL" },
		flow = RAINBOW,
		aura = { rgb(130, 220, 255), rgb(25, 90, 255) },
	},
}

return table.freeze({
	spots = spots,
	radius = 7.5, -- studs
	claimTolerance = 6, -- a mais no servidor, que vê o jogador com atraso
	textWidth = 17, -- studs
	textDistance = 170,
	starterProduct = "starter", -- StoreConfig.products

	-- Baihu. O Roblox não deixa um jogo saber se alguém deu like: o primeiro toque só avisa, e o seguinte,
	-- depois da espera, vale. O favorito é a resposta da tela do Roblox; a comunidade, o servidor confere.
	tasks = { "like", "favorite", "community" },
	likeWaitSeconds = 30,
	communityId = 565714699,
})
