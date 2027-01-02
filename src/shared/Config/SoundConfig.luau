--!strict
-- Sons do jogo, escolhidos pelo dono. Todos da biblioteca oficial (Roblox e Pro Sound Effects), menos `hatchResult`.
-- Outro som da lista, `delay` segundos depois. `speed` troca o tom dele.
export type Layer = { sound: string, delay: number, speed: number? }
export type Settings = {
	id: string,
	volume: number,
	speed: number?, -- tom; 1 = normal
	endSpeed: number?, -- tom no fim, nos que sobem ou variam
	skip: number?, -- segundos pulados no começo do arquivo
	interval: number?, -- tempo mínimo entre dois toques, em segundos
	voices: number?, -- quantos toques podem soar ao mesmo tempo
	also: { Layer }?, -- tocam junto
}

-- Som no guardião. `delay`: segundos depois do começo.
export type Note = { id: string, volume: number, speed: number?, skip: number?, delay: number?, seconds: number? } -- `seconds`: corta depois disto
export type Repeated = { everySeconds: number, notes: { Note } }
export type Guardian = {
	asleep: Repeated?,
	wake: { Note }?,
	run: Repeated?, -- um passo por vez, só enquanto persegue
	attack: { Note }?,
	throw: { Note }?, -- o Ciclope arranca as pedras do chão e arremessa
	music: { id: string, volume: number, from: number }?, -- só para quem é perseguido; `from`: segundo em que começa
}

-- Toca sem parar, só para o jogador local. `from`: segundo em que começa na primeira vez.
export type Track = { id: string, volume: number, speed: number?, from: number? }
export type Place = {
	music: Track?,
	background: Track?, -- fundo do ambiente
	loose: { Note }?, -- sons soltos, um sorteado de cada vez
}

local BELL = "rbxassetid://17208361335"
local COINS = "rbxassetid://9113849651"
local FANFARE = "rbxassetid://15675043410"

return table.freeze({
	stepSeconds = 0.3, -- entre os passos de quem corre na esteira

	countdownSeconds = 10, -- antes da noite, da Fúria e do Eclipse

	sounds = {
		button = { id = "rbxassetid://10066931761", volume = 1, interval = 0.05, voices = 4 }, -- qualquer botão da interface
		offline = { id = BELL, volume = 0.5, also = { { sound = "coins", delay = 0 } } }, -- resgate ao voltar ao jogo
		coins = { id = COINS, volume = 0.4 },
		claim = { id = BELL, volume = 0.6 }, -- Índice, Diário e Recompensas
		purchase = { id = "rbxassetid://10066947742", volume = 1.2 }, -- loja de Robux e amuletos
		collect = { id = COINS, volume = 0.5 }, -- subiu no botão de coletar
		step = { id = "rbxassetid://9114523345", volume = 0.8, speed = 0.97, endSpeed = 1.1, interval = 0.1, voices = 4 }, -- esteira
		-- Jogo de ritmo da esteira: o bumbo no tempo certo, uma nota da melodia por acerto e o acorde de cada nível.
		beat = { id = "rbxassetid://9113535176", volume = 0.45, speed = 1.3, voices = 2 },
		beatHit = { id = BELL, volume = 0.45, speed = 1, endSpeed = 2, voices = 6 }, -- Rhythm escolhe o tom
		beatMiss = { id = BELL, volume = 0.2, speed = 0.667, interval = 0.2 }, -- a nota dos acertos, grave e curta; mais baixa com erros seguidos (Rhythm)
		rhythmLevel = { id = FANFARE, volume = 0.4, speed = 0.9, endSpeed = 1.5, voices = 2, also = { { sound = "fanfareBell", delay = 0.05, speed = 1 } } },
		rhythmDivine = {
			id = FANFARE,
			volume = 0.45,
			also = {
				{ sound = "fanfare", delay = 0.14, speed = 1.26 },
				{ sound = "fanfare", delay = 0.28, speed = 1.498 },
				{ sound = "fanfare", delay = 0.44, speed = 2 },
				{ sound = "fanfareBell", delay = 0.46 },
			},
		},
		upgrade = { id = "rbxassetid://9120798134", volume = 0.35, also = { { sound = "upgradeBell", delay = 0.12 } } }, -- templo e esteira
		upgradeBell = { id = BELL, volume = 0.5, speed = 1.2 },
		sell = { id = "rbxassetid://9113849445", volume = 2.4, speed = 1.2 },
		-- Fusão: as fotos tremem ("tim, tim, tim", cada vez mais agudo) e se batem ("pum").
		fuseShake = { id = BELL, volume = 0.35, speed = 0.8, endSpeed = 2.2, voices = 6 },
		fuse = { id = "rbxassetid://9125640290", volume = 1.1, also = { { sound = "fuseBoom", delay = 0 } } },
		tooWeak = { id = "rbxassetid://9113085764", volume = 0.8, speed = 0.6 }, -- campainha de "não dá": não dá para atacar o caixote (client/UI/CrateRefusal)
		cratePrize = { id = BELL, volume = 0.5, voices = 3, also = { { sound = "coins", delay = 0 } } }, -- o prêmio salta do caixote
		fuseBoom = { id = "rbxassetid://9113535176", volume = 1.6, speed = 0.6 },

		-- Rebirth: três notas iguais e um acorde mais agudo, com um sino por cima.
		rebirth = {
			id = FANFARE,
			volume = 0.5,
			also = {
				{ sound = "fanfare", delay = 0.16 },
				{ sound = "fanfare", delay = 0.32 },
				{ sound = "fanfare", delay = 0.52, speed = 1.335 },
				{ sound = "fanfare", delay = 0.52, speed = 1.682 },
				{ sound = "fanfare", delay = 0.52, speed = 2 },
				{ sound = "fanfareBell", delay = 0.55 },
			},
		},
		fanfare = { id = FANFARE, volume = 0.5, voices = 5 },
		fanfareBell = { id = "rbxassetid://9126073318", volume = 1.2, speed = 0.75, skip = 0.12 },

		-- Três tons: a primeira metade, a segunda e o último segundo.
		countdown = { id = BELL, volume = 0.55, speed = 0.667, endSpeed = 1.335, interval = 0.3, voices = 3 },
		party = { id = FANFARE, volume = 0.5, also = { { sound = "fanfareBell", delay = 0.1 } } }, -- Festa do Servidor
		event = { id = "rbxassetid://1846902219", volume = 0.6, skip = 0.02 }, -- aviso de que a Fúria ou o Eclipse começou
		nightfall = { id = "rbxassetid://125706237686412", volume = 0.6 },

		-- Cena de entrada, e também a da Fúria. Os picos ficam no nível dos sons normais do jogo: os testadores acharam alto.
		entranceCrack = { id = "rbxassetid://9125611312", volume = 0.3, speed = 0.8 }, -- o céu racha
		entranceOpen = { id = "rbxassetid://9120801590", volume = 0.32, speed = 0.6, also = { { sound = "entranceRumble", delay = 0 } } }, -- o rasgo abre
		entranceRumble = { id = "rbxassetid://9120017350", volume = 0.7, speed = 0.7, voices = 2 }, -- trovão
		entranceAnger = { id = "rbxassetid://9125628981", volume = 0.7, speed = 0.7, skip = 0.2, also = { { sound = "entranceRumble", delay = 0.1 } } }, -- Zeus rosna
		entranceThrow = { id = "rbxassetid://9120417632", volume = 1, speed = 0.55, also = { { sound = "entranceWind", delay = 0.15 } } }, -- Zeus lança o raio
		entranceWind = { id = "rbxassetid://9120729973", volume = 0.55, speed = 0.8, skip = 0.05 }, -- o raio corta o ar
		entranceStrike = { -- o raio e o jogador batem no chão
			id = "rbxassetid://9120729973",
			volume = 0.7,
			speed = 0.85,
			skip = 0.33,
			voices = 2,
			also = { { sound = "entranceBoom", delay = 0.02 }, { sound = "entranceRumble", delay = 0.1, speed = 0.9 } },
		},
		entranceBoom = { id = "rbxassetid://9113535176", volume = 0.55, speed = 0.45, voices = 2 },

		-- Cenas de abertura da Fúria e do Eclipse
		eventBolt = { id = "rbxassetid://9120729973", volume = 0.4, speed = 0.8, endSpeed = 1.15, skip = 0.33, interval = 0.12, voices = 6 }, -- um raio cai longe

		oilOut = { id = "rbxassetid://9113085764", volume = 0.9, speed = 0.8 }, -- o óleo da lanterna acabou
		oilFull = { id = BELL, volume = 0.45, speed = 1.5 }, -- encheu de novo

		-- Barra da sorte: uma nota por ovo, cada vez mais aguda, e o acorde quando enche.
		luck = { id = BELL, volume = 0.4, speed = 0.9, endSpeed = 1.7 },
		luckFull = { id = FANFARE, volume = 0.4, speed = 1.2, also = { { sound = "fanfareBell", delay = 0.05, speed = 1 } } },

		deerChime = { id = BELL, volume = 0.35, speed = 0.9, endSpeed = 1.8, voices = 6 }, -- Cervo Celestial: uma nota por volta da espiral, no carinho e no fim
		deerBite = { id = "rbxassetid://9114523345", volume = 0.8, speed = 1.5, voices = 3 }, -- come a fruta

		-- O ovo rachando (EggOpenConfig). Os nomes começam com "hatch" para pararem juntos se a cena for interrompida.
		hatchCrack = { id = "rbxassetid://9113959343", volume = 1.2, speed = 0.9, endSpeed = 1.2, skip = 0.13, voices = 5 }, -- uma rachadura
		hatchShell = { id = "rbxassetid://9113959343", volume = 1.45, speed = 0.85, skip = 0.13, voices = 3 }, -- a casca se quebra
		hatchHop = { id = "rbxassetid://9113535176", volume = 0.5, speed = 1.3, endSpeed = 1.7, voices = 2 }, -- quica
		hatchCharge = { id = "rbxassetid://9125648149", volume = 0.6, speed = 0.7 }, -- a força aumenta
		hatchCork = { id = "rbxassetid://9117019900", volume = 2.6, speed = 0.7 }, -- a tampa estoura
		hatchSpin = { id = "rbxassetid://9125806758", volume = 1.1, speed = 1.05 }, -- gira cada vez mais depressa
		hatchSwirl = { id = "rbxassetid://9125647212", volume = 2.4, skip = 0.95 }, -- os pedaços voam em volta
		hatchShatter = { id = "rbxassetid://9125610574", volume = 0.28, skip = 0.43, voices = 2 }, -- tudo se estilhaça
		hatchZap = { id = "rbxassetid://9120729973", volume = 0.3, speed = 1.5, endSpeed = 1.9, skip = 0.33, voices = 5 }, -- raio pequeno
		hatchSuck = { id = "rbxassetid://9125806758", volume = 1.3, skip = 0.45 }, -- tudo é sugado
		hatchBoom = { id = "rbxassetid://9113535176", volume = 0.8, speed = 0.5 }, -- a explosão
		hatchGold = { id = "rbxassetid://9119447936", volume = 2.4, skip = 0.3 }, -- vira ouro
		hatchRay = { id = BELL, volume = 0.35, speed = 0.9, endSpeed = 1.8, voices = 6 }, -- um feixe de luz
		hatchThunder = { id = "rbxassetid://9120729973", volume = 0.6, speed = 0.8, endSpeed = 1, skip = 0.33, voices = 3 }, -- raio grande
		hatchFirework = { id = "rbxassetid://9117019900", volume = 2.2, speed = 0.6, endSpeed = 0.9, voices = 5, also = { { sound = "hatchRay", delay = 0.02, speed = 1.8 } } },
		hatchHeart = { id = "rbxassetid://9113042060", volume = 1.3, speed = 0.9, endSpeed = 1.1, voices = 2 }, -- uma batida
		hatchFreeze = { id = "rbxassetid://9126072698", volume = 1.4, speed = 0.7, skip = 0.25 }, -- o tempo para
		hatchFlame = { id = "rbxassetid://9125647212", volume = 2.4, speed = 0.8, skip = 0.95 }, -- os pedaços pegam fogo
		hatchWings = { id = "rbxassetid://9120769674", volume = 0.8, skip = 0.4, voices = 2 }, -- uma batida de asas
		-- O "plim" de quando ele abre: um por raridade, cada vez mais cheio.
		hatchOpen1 = { id = "rbxassetid://9126073001", volume = 1.8 },
		hatchOpen2 = { id = "rbxassetid://9126073001", volume = 1.8, speed = 1.12, also = { { sound = "hatchPlim", delay = 0.1, speed = 1.4 } } },
		hatchOpen3 = { id = "rbxassetid://9126073001", volume = 1.8, speed = 1.12, also = { { sound = "hatchPlim", delay = 0.08, speed = 1.4 }, { sound = "hatchPlim", delay = 0.16, speed = 1.68 } } },
		hatchOpen4 = { id = "rbxassetid://9126073302", volume = 1.7, also = { { sound = "hatchPlim", delay = 0.07, speed = 1.12 }, { sound = "hatchPlim", delay = 0.14, speed = 1.4 }, { sound = "hatchPlim", delay = 0.21, speed = 1.68 } } },
		hatchOpen5 = { id = "rbxassetid://9126073302", volume = 1.7, also = { { sound = "hatchFanfare", delay = 0 }, { sound = "hatchPlim", delay = 0.1, speed = 1.4 }, { sound = "hatchPlim", delay = 0.2, speed = 1.68 }, { sound = "hatchPlim", delay = 0.3, speed = 2.24 } } },
		hatchOpen6 = { id = "rbxassetid://9126073302", volume = 1.7, also = { { sound = "hatchFanfare", delay = 0 }, { sound = "hatchFanfare", delay = 0.14, speed = 1.26 }, { sound = "hatchFanfare", delay = 0.28, speed = 1.498 }, { sound = "hatchGold", delay = 0.1, speed = 1.2 }, { sound = "hatchPlim", delay = 0.36, speed = 2.24 } } },
		hatchPlim = { id = "rbxassetid://9126073001", volume = 1.2, voices = 5 },
		hatchFanfare = { id = FANFARE, volume = 0.4, voices = 3 },

		-- Revelação da criatura
		hatchAppear = { id = "rbxassetid://9125635426", volume = 0.7, skip = 0.15 }, -- a criatura salta
		hatchCount = { id = "rbxassetid://15675032796", volume = 1.2, endSpeed = 1.6, interval = 0.085, voices = 4 }, -- a chance sobe
		hatchRarity = { id = "rbxassetid://9117019900", volume = 2, speed = 1.2 }, -- a cor muda de raridade
		hatchCountEnd = { id = "rbxassetid://9114302017", volume = 1.2, skip = 0.15 }, -- número final
		hatchReel = { id = "rbxassetid://9117029050", volume = 1, speed = 0.95, endSpeed = 1.15, skip = 0.01, interval = 0.045, voices = 4 }, -- cada faixa
		hatchResult = { id = "rbxassetid://96659579913194", volume = 0.5 }, -- a moldura fecha. De outro usuário (Agrur1i): pode sair do ar
	} :: { [string]: Settings },

	-- Pelo número da região.
	guardians = {
		-- Ent Ancestral
		{
			asleep = { everySeconds = 3.6, notes = { { id = "rbxassetid://9114628818", volume = 1, speed = 0.6 } } },
			wake = {
				{ id = "rbxassetid://9114628818", volume = 1.4, speed = 0.85 },
				{ id = "rbxassetid://9114630281", volume = 1.2, speed = 0.75, delay = 0.9 },
			},
			run = {
				everySeconds = 0.45,
				notes = {
					{ id = "rbxassetid://9113535176", volume = 0.65, speed = 0.7 },
					{ id = "rbxassetid://9120258724", volume = 0.15, speed = 1.1, delay = 0.05, seconds = 0.3 },
				},
			},
			attack = {
				{ id = "rbxassetid://9113225986", volume = 0.8, speed = 0.7, skip = 0.05 },
				{ id = "rbxassetid://9120259393", volume = 0.6, speed = 0.85, skip = 0.5, delay = 0.05 },
			},
			music = { id = "rbxassetid://1842956488", volume = 0.5, from = 0 },
		},
		-- Minotauro
		{
			asleep = { everySeconds = 9.5, notes = { { id = "rbxassetid://9113635613", volume = 3.5, speed = 0.8, skip = 0.25 } } },
			wake = { { id = "rbxassetid://9113628951", volume = 0.8, speed = 0.75, skip = 1.05 } },
			run = {
				everySeconds = 0.42,
				notes = {
					{ id = "rbxassetid://9113535176", volume = 0.8, speed = 1.1 },
					{ id = "rbxassetid://9113535176", volume = 0.6, speed = 0.9, delay = 0.14 },
				},
			},
			attack = {
				{ id = "rbxassetid://9113225986", volume = 0.8, speed = 0.9, skip = 0.05 },
				{ id = "rbxassetid://9113636194", volume = 1, speed = 1.1, skip = 1.1, delay = 0.05 },
			},
			music = { id = "rbxassetid://1845149698", volume = 0.4, from = 7 },
		},
		-- Ciclope
		{
			asleep = { everySeconds = 9.5, notes = { { id = "rbxassetid://9114663727", volume = 0.8, speed = 0.6, skip = 0.2 } } },
			wake = { { id = "rbxassetid://9125628981", volume = 1.2, speed = 0.6, skip = 0.2 } },
			run = {
				everySeconds = 0.55,
				notes = {
					{ id = "rbxassetid://9118612665", volume = 0.3, speed = 0.65, skip = 0.1 },
					{ id = "rbxassetid://9113535176", volume = 0.42, speed = 0.7 },
				},
			},
			attack = {
				{ id = "rbxassetid://9125869814", volume = 1, speed = 0.8 },
				{ id = "rbxassetid://9114629771", volume = 1.2, speed = 0.9, skip = 0.05, delay = 0.05 },
			},
			throw = {
				{ id = "rbxassetid://9113535176", volume = 0.9, speed = 0.8, delay = 0.24 }, -- a pedra sai do chão
				{ id = "rbxassetid://9125628981", volume = 1, speed = 0.8, skip = 0.2, delay = 0.62 }, -- o urro do arremesso
			},
			music = { id = "rbxassetid://1847008221", volume = 1.1, from = 0 },
		},
		-- Kraken
		{
			asleep = {
				everySeconds = 6.5,
				notes = {
					{ id = "rbxassetid://9125409816", volume = 1, speed = 0.7 },
					{ id = "rbxassetid://9114628620", volume = 0.9, speed = 0.55, delay = 0.8 },
				},
			},
			wake = {
				{ id = "rbxassetid://9119476512", volume = 0.9, speed = 0.7, skip = 0.15 },
				{ id = "rbxassetid://9114628598", volume = 1.2, speed = 0.5, delay = 0.2 },
			},
			run = {
				everySeconds = 0.5,
				notes = {
					{ id = "rbxassetid://9113535176", volume = 0.6, speed = 0.65 },
					{ id = "rbxassetid://9113663473", volume = 0.3, speed = 0.9, skip = 0.22, seconds = 0.35 },
				},
			},
			attack = {
				{ id = "rbxassetid://9120585252", volume = 1, skip = 0.1 },
				{ id = "rbxassetid://9126267420", volume = 0.9, speed = 0.5 },
			},
			music = { id = "rbxassetid://1835322563", volume = 0.8, from = 40 },
		},
		-- Jörmungandr
		{
			asleep = { everySeconds = 5, notes = { { id = "rbxassetid://9114808927", volume = 1.1, speed = 0.6, skip = 1.8 } } },
			wake = { { id = "rbxassetid://9116301007", volume = 0.9, speed = 0.6, skip = 0.4 } },
			run = { everySeconds = 1.1, notes = { { id = "rbxassetid://9125878625", volume = 0.5, speed = 0.7, skip = 0.3 } } },
			attack = {
				{ id = "rbxassetid://9119302862", volume = 0.6, speed = 1.2, skip = 3.4 },
				{ id = "rbxassetid://9113535217", volume = 0.9, speed = 0.8, delay = 0.1 },
			},
			music = { id = "rbxassetid://9038842025", volume = 0.65, from = 4 },
		},
		-- Esfinge
		{
			asleep = { everySeconds = 4.5, notes = { { id = "rbxassetid://9125470377", volume = 1.1, speed = 0.5 } } },
			wake = {
				{ id = "rbxassetid://9118655385", volume = 0.3, speed = 0.9, skip = 2 },
				{ id = "rbxassetid://9125629454", volume = 0.8, speed = 0.6, skip = 0.3, delay = 0.2 },
			},
			run = {
				everySeconds = 0.42,
				notes = {
					{ id = "rbxassetid://9113535176", volume = 0.65, speed = 1.25 },
					{ id = "rbxassetid://9113535176", volume = 0.5, speed = 1.05, delay = 0.12 },
				},
			},
			attack = {
				{ id = "rbxassetid://9126014020", volume = 0.6, speed = 0.8, skip = 0.03 },
				{ id = "rbxassetid://9120040654", volume = 0.6, speed = 0.8, skip = 0.2, delay = 0.05, seconds = 1.6 },
			},
			music = { id = "rbxassetid://1836594385", volume = 0.5, from = 0 },
		},
		-- Oni
		{
			asleep = { everySeconds = 4.8, notes = { { id = "rbxassetid://9114628113", volume = 0.9, speed = 0.5 } } },
			wake = { { id = "rbxassetid://9116239333", volume = 0.8, speed = 0.7, skip = 0.3 } },
			run = { everySeconds = 0.5, notes = { { id = "rbxassetid://9125404769", volume = 0.6, speed = 0.9, seconds = 0.45 } } },
			attack = {
				{ id = "rbxassetid://9113225734", volume = 0.8, speed = 0.6, skip = 0.05 },
				{ id = "rbxassetid://9125514674", volume = 0.7, speed = 0.5 },
			},
			music = { id = "rbxassetid://81644581161031", volume = 0.85, from = 4 },
		},
	} :: { [number]: Guardian },
	-- Até onde se ouve, em studs. [TESTAR]
	guardianHearing = { asleep = 70, awake = 180 },
	guardianMusic = { fadeInSeconds = 0.4, fadeOutSeconds = 1.5, resumeSeconds = 12 }, -- volta de onde parou se a perseguição recomeçar neste tempo

	-- Música e ambiente de cada lugar: a zona segura, as regiões pelo número e a luta com a Medusa ("boss").
	-- Os fundos são de outros usuários: podem sair do ar.
	places = {
		safe = {
			music = { id = "rbxassetid://9046598930", volume = 0.35 },
		},
		["1"] = {
			music = { id = "rbxassetid://111123041439399", volume = 0.5, from = 8 },
			background = { id = "rbxassetid://9056670230", volume = 0.45 },
			loose = { { id = "rbxassetid://9119447936", volume = 1.3 } }, -- brilho mágico
		},
		["2"] = {
			music = { id = "rbxassetid://92392514560467", volume = 0.35 },
			background = { id = "rbxassetid://91607717418883", volume = 0.6 },
			loose = { { id = "rbxassetid://9113807062", volume = 0.2, speed = 0.6, skip = 0.4 } }, -- pedra arrastando
		},
		["3"] = {
			music = { id = "rbxassetid://1843349274", volume = 0.33 },
			background = { id = "rbxassetid://86649987668458", volume = 0.2 },
			loose = { { id = "rbxassetid://9120017350", volume = 1.1, speed = 0.8 } }, -- trovão
		},
		["4"] = {
			music = { id = "rbxassetid://123150573629544", volume = 0.4, from = 16 },
			background = { id = "rbxassetid://83938810594130", volume = 1.3 },
			loose = { { id = "rbxassetid://9113605885", volume = 0.33, skip = 0.7 } }, -- bolhas passando
		},
		["5"] = {
			music = { id = "rbxassetid://87811127181639", volume = 0.33, from = 4 },
			background = { id = "rbxassetid://92743692809299", volume = 0.2 },
			loose = { -- lobos
				{ id = "rbxassetid://9120790529", volume = 0.18, speed = 0.9 },
				{ id = "rbxassetid://9120790308", volume = 0.85, skip = 2.5 },
			},
		},
		["6"] = {
			music = { id = "rbxassetid://1841821367", volume = 0.43, from = 6 },
			background = { id = "rbxassetid://92743692809299", volume = 0.2, speed = 1.25 },
		},
		["7"] = { -- só música: ninguém gostou dos grilos
			music = { id = "rbxassetid://137172521077350", volume = 0.5, from = 16 },
		},
		boss = { music = { id = "rbxassetid://118687095739479", volume = 0.4, from = 28 } },
	} :: { [string]: Place },
	entranceMusic = { id = "rbxassetid://9039607561", volume = 0.7, from = 0 } :: Track, -- harpa do paraíso, na cena de entrada
	-- Música da Fúria e do Eclipse: começa na cena de abertura e toca em qualquer lugar até o evento acabar.
	events = {
		fury = { id = "rbxassetid://1846428560", volume = 0.6 }, -- Forces Of Nature B
		eclipse = { id = "rbxassetid://1836763583", volume = 0.85 }, -- Possessed Souls
	} :: { [string]: Track },
	groupVolume = { music = 0.75, effects = 1, ambience = 0.75 }, -- volume de cada tipo com a barra em 100%
	volumeCurve = 2, -- barra das configurações: o volume é a posição elevada a isto
	-- `looseSeconds`: espera entre dois sons soltos; `margin`: studs para dentro do lugar antes de trocar. [TESTAR]
	ambience = { fadeSeconds = 1.5, looseSeconds = { 12, 28 }, margin = 4 },

	-- No mundo: quem está perto também ouve, mais baixo com a distância.
	lightningLeadSeconds = 0.23, -- o vento do som vem antes: o impacto cai junto com o raio
	world = {
		crateHit = { id = "rbxassetid://9126267639", volume = 1.1, speed = 0.95, endSpeed = 1.08 },
		lightning = { id = "rbxassetid://9120729973", volume = 0.9, speed = 0.92, endSpeed = 1.08, skip = 0.1 }, -- raio da Fúria
		rockLand = { id = "rbxassetid://9113535176", volume = 1.1, speed = 0.55, endSpeed = 0.65 }, -- pedras do Ciclope no chão
		portalWall = { id = "rbxassetid://9113535176", volume = 1.1, speed = 0.45 }, -- o muro da Esfinge sobe do chão
		portalWrong = { id = "rbxassetid://9120801590", volume = 0.8, speed = 0.9 }, -- bateu no muro ou no portal vermelho
		-- Vampiros do Eclipse
		vampireHiss = { id = "rbxassetid://9113991080", volume = 0.7, speed = 0.8, endSpeed = 0.95 }, -- viu um jogador
		vampireScared = { id = "rbxassetid://9125474229", volume = 0.6, speed = 0.95, endSpeed = 1.15 }, -- a luz o assusta
		vampireHit = { id = "rbxassetid://9126267639", volume = 1.1, speed = 1.15, endSpeed = 1.3 }, -- a pancada
		crateBreak = { id = "rbxassetid://9120801590", volume = 0.8 },
		crateCrack = { id = "rbxassetid://9120801590", volume = 0.35, speed = 1.5, endSpeed = 1.8 }, -- um pedaço se solta
		eggCrack = { id = "rbxassetid://9120801590", volume = 0.7, speed = 1.7, endSpeed = 1.9 }, -- o ovo caiu vezes demais
		crateLand = { id = "rbxassetid://9113535176", volume = 1.2, speed = 0.6 }, -- chega do céu
	} :: { [string]: Settings },
})
