--!strict
-- Rastros: enfeite que segue quem corre, comprado com diamantes na loja do spawn. Não mudam nada no jogo.
-- `id` vai para o save: não renomear depois que houver jogadores.
-- Imagens de tools/desenhar_rastros.mjs. Cada folha tem 4 desenhos: com `fps` são uma animação; sem, cada partícula é um deles.
export type Particles = {
	sheet: string, -- em `sheets`
	rate: number, -- por segundo, andando; quem corre mais rápido solta mais
	size: number, -- studs
	seconds: number,
	rise: number, -- studs por segundo² para cima; negativo cai
	spread: number, -- studs por segundo para os lados
	spin: number?, -- graus por segundo; nil = fica em pé
	fps: number?,
	colors: { Color3 }?, -- pinta a imagem; nil = as cores dela
}
export type Trail = {
	id: string,
	name: string,
	price: number, -- diamantes
	image: string, -- cartão da loja
	colors: { Color3 }, -- 2 a 6, de perto do corpo até a ponta
	seconds: number, -- quanto a cauda dura: define o comprimento
	cycles: boolean?, -- as cores correm pela cauda e pela bola de luz
	particles: { Particles },
}

local rgb = Color3.fromRGB
local WHITE = rgb(255, 255, 255)

local sheets: { [string]: string } = {
	pena = "rbxassetid://115537937715811",
	folha = "rbxassetid://79612786468271",
	bolha = "rbxassetid://106403684376852",
	chama = "rbxassetid://71493454341239",
	coracao = "rbxassetid://121212999295323",
	deserto = "rbxassetid://105835901002246",
	floco = "rbxassetid://96376252585387",
	veneno = "rbxassetid://113594914907375",
	raio = "rbxassetid://89208713576713",
	morcego = "rbxassetid://94596215734839",
	estrela = "rbxassetid://73393095651531",
	noite = "rbxassetid://138441030775914",
	fenix = "rbxassetid://105448497850437",
	aurora = "rbxassetid://101219204929959",
	moeda = "rbxassetid://84608705937823",
	tesouro = "rbxassetid://76551942084718",
}

-- Do mais barato para o mais caro, cada um mais bonito que o anterior. [TESTAR] os preços
local trails: { Trail } = {
	{
		id = "zefiro", name = "Brisa de Zéfiro", price = 50, image = "rbxassetid://117178332887930", colors = { WHITE, rgb(165, 215, 245) }, seconds = 0.45,
		particles = { { sheet = "pena", rate = 7, size = 1.3, seconds = 1.5, rise = -1.5, spread = 1.6, spin = 90 } },
	},
	{
		id = "driade", name = "Folhas da Dríade", price = 90, image = "rbxassetid://92956745017814", colors = { rgb(190, 255, 100), rgb(40, 150, 60) }, seconds = 0.45,
		particles = { { sheet = "folha", rate = 9, size = 1.2, seconds = 1.5, rise = -2.5, spread = 2, spin = 160 } },
	},
	{
		id = "poseidon", name = "Onda de Poseidon", price = 140, image = "rbxassetid://104818816468886", colors = { rgb(120, 235, 255), rgb(20, 105, 230) }, seconds = 0.5,
		particles = { { sheet = "bolha", rate = 11, size = 1.3, seconds = 1.5, rise = 3, spread = 1.6 } },
	},
	{
		id = "hefesto", name = "Brasa de Hefesto", price = 200, image = "rbxassetid://78112602418227", colors = { rgb(255, 205, 70), rgb(255, 90, 25), rgb(150, 25, 10) }, seconds = 0.5,
		particles = { { sheet = "chama", rate = 14, size = 1.7, seconds = 0.9, rise = 5, spread = 1.2, fps = 10 } },
	},
	{
		id = "afrodite", name = "Rosa de Afrodite", price = 280, image = "rbxassetid://138366667697880", colors = { rgb(255, 195, 225), rgb(255, 70, 150) }, seconds = 0.5,
		particles = { { sheet = "coracao", rate = 12, size = 1.3, seconds = 1.5, rise = 1.5, spread = 2, spin = 40 } },
	},
	{
		id = "egito", name = "Areia do Egito", price = 370, image = "rbxassetid://124469609172063", colors = { rgb(255, 235, 160), rgb(225, 160, 60) }, seconds = 0.5,
		particles = {
			{ sheet = "deserto", rate = 8, size = 1.5, seconds = 1.4, rise = 0.5, spread = 1.8 },
			{ sheet = "poeira", rate = 26, size = 3.4, seconds = 1.1, rise = 1.5, spread = 1.5, spin = 60, colors = { rgb(245, 215, 140), rgb(210, 155, 75) } },
		},
	},
	{
		id = "niflheim", name = "Neve de Niflheim", price = 470, image = "rbxassetid://136868538540708", colors = { WHITE, rgb(150, 220, 255), rgb(90, 140, 255) }, seconds = 0.55,
		particles = { { sheet = "floco", rate = 18, size = 1.1, seconds = 1.7, rise = -3, spread = 2.4, spin = 100 } },
	},
	{
		id = "hidra", name = "Veneno da Hidra", price = 580, image = "rbxassetid://100687727774976", colors = { rgb(205, 255, 60), rgb(70, 200, 40), rgb(80, 25, 125) }, seconds = 0.55,
		particles = {
			{ sheet = "veneno", rate = 12, size = 1.4, seconds = 1.3, rise = 2.5, spread = 1.8 },
			{ sheet = "poeira", rate = 18, size = 3, seconds = 1.1, rise = 2.5, spread = 1.2, spin = 60, colors = { rgb(150, 235, 50), rgb(80, 30, 130) } },
		},
	},
	{
		id = "zeus", name = "Raio de Zeus", price = 720, image = "rbxassetid://116898973070477", colors = { rgb(255, 245, 130), rgb(80, 150, 255) }, seconds = 0.5,
		particles = { { sheet = "raio", rate = 18, size = 1.9, seconds = 0.6, rise = 0, spread = 4 } },
	},
	{
		id = "hades", name = "Sombra de Hades", price = 900, image = "rbxassetid://129880289303115", colors = { rgb(190, 80, 255), rgb(70, 15, 130), rgb(20, 8, 45) }, seconds = 0.6,
		particles = {
			{ sheet = "morcego", rate = 11, size = 1.8, seconds = 1.8, rise = 3, spread = 3.5, fps = 12 },
			{ sheet = "poeira", rate = 20, size = 3.4, seconds = 1.1, rise = 1.5, spread = 1.2, spin = 60, colors = { rgb(110, 45, 180), rgb(25, 12, 45) } },
		},
	},
	{
		id = "iris", name = "Arco de Íris", price = 1100, image = "rbxassetid://132000496380592",
		colors = { rgb(255, 70, 80), rgb(255, 170, 40), rgb(255, 240, 70), rgb(80, 225, 90), rgb(60, 150, 255), rgb(185, 85, 255) },
		seconds = 0.8, cycles = true,
		particles = { { sheet = "estrela", rate = 16, size = 1.3, seconds = 1.5, rise = -1, spread = 3, spin = 180 } },
	},
	{
		id = "nix", name = "Céu de Nix", price = 1350, image = "rbxassetid://119905270083868", colors = { rgb(130, 120, 255), rgb(60, 25, 150), rgb(200, 70, 220) }, seconds = 0.8, cycles = true,
		particles = { { sheet = "noite", rate = 16, size = 1.6, seconds = 1.8, rise = 0.5, spread = 2.4, spin = 30 } },
	},
	{
		id = "fenix", name = "Voo da Fênix", price = 1650, image = "rbxassetid://88152459456475", colors = { rgb(255, 245, 140), rgb(255, 150, 30), rgb(255, 50, 60) }, seconds = 0.8,
		particles = {
			{ sheet = "fenix", rate = 14, size = 1.7, seconds = 1.5, rise = 1, spread = 2.4, spin = 50 },
			{ sheet = "chama", rate = 12, size = 1.6, seconds = 0.8, rise = 6, spread = 1.4, fps = 12 },
		},
	},
	{
		id = "aurora", name = "Aurora de Asgard", price = 2000, image = "rbxassetid://115328850250652", colors = { rgb(30, 240, 150), rgb(30, 160, 255), rgb(150, 60, 255), rgb(255, 70, 190) }, seconds = 1, cycles = true,
		particles = { { sheet = "aurora", rate = 17, size = 1.7, seconds = 1.7, rise = 1.5, spread = 2.6, spin = 40 } },
	},
	{
		id = "olimpo", name = "Ouro do Olimpo", price = 2450, image = "rbxassetid://127152176928398", colors = { rgb(255, 235, 120), rgb(255, 195, 30), rgb(255, 130, 10) }, seconds = 1,
		particles = {
			{ sheet = "moeda", rate = 18, size = 1.4, seconds = 1.2, rise = -3, spread = 3.5, fps = 12 },
			{ sheet = "brilho", rate = 18, size = 1, seconds = 1.1, rise = 1.5, spread = 2, colors = { WHITE, rgb(255, 215, 80) } },
		},
	},
	{
		id = "deuses", name = "Glória dos Deuses", price = 3000, image = "rbxassetid://103961188278834",
		colors = { rgb(255, 200, 30), rgb(255, 60, 150), rgb(140, 50, 255), rgb(20, 170, 255), rgb(40, 235, 150) },
		seconds = 1.2, cycles = true,
		particles = {
			{ sheet = "tesouro", rate = 20, size = 1.8, seconds = 1.8, rise = 0.5, spread = 3.4 },
			{ sheet = "brilho", rate = 24, size = 1.1, seconds = 1.2, rise = 2, spread = 2.4, colors = { WHITE, rgb(255, 220, 120) } },
		},
	},
}

return table.freeze({
	trails = trails,
	sheets = sheets,
	ball = "rbxassetid://115534176388374", -- bola de luz, branca
	minSpeed = 4, -- studs por segundo: parado, o rastro apaga
	fullSpeed = 16, -- velocidade do `rate`; dali para cima, as partículas aumentam
	maxRate = 2.5, -- vezes o `rate`
	maxDistance = 220, -- da câmera; mais longe que isso, não é desenhado
	cycleSeconds = 1.6, -- uma volta das cores, nos que têm `cycles`
})
