--!strict
-- O que cada serviço oferece aos outros. Alterar só pelo agente mestre.
--
-- Um serviço recebe os demais em init(services) e nunca dá require em outro serviço.
-- Só o dono altera o próprio dado; os outros chamam as funções abaixo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Shared.Types)

-- Ciclo de vida, todos opcionais. Main chama na ordem da lista de serviços.
export type Service = {
	init: ((services: Services) -> ())?, -- guardar referências; não chamar outros serviços
	start: (() -> ())?, -- ligar loops e remotes
	playerReady: ((player: Player) -> ())?, -- dados já carregados
	playerRemoving: ((player: Player) -> ())?, -- dados ainda disponíveis; ordem inversa
}

-- Mapa em blocos. Posições vêm daqui, nunca fixas em outros serviços.
export type WorldService = Service & {
	getBase: (player: Player) -> Model?,
	getSlotCFrame: (player: Player, slot: number) -> CFrame?,
	getShowcaseCFrame: (player: Player) -> CFrame?, -- slot de destaque, na frente do templo
	setGift: (player: Player, egg: Model?) -> (), -- pedestal do ovo de presente, com esse ovo em cima; nil = sem pedestal
	getGiftPosition: (player: Player) -> Vector3?, -- nil sem pedestal
	setTemple: (player: Player, slotCount: number, openSlots: number) -> (), -- estágio pelos slots comprados; os do passe só entram no segundo. Muda os slots de lugar
	setTreadmillLevel: (player: Player, level: number) -> (), -- só o visual
	getTreadmill: (player: Player) -> BasePart?,
	getCollectButton: (player: Player) -> BasePart?,
	setAutoCollect: (player: Player, on: boolean) -> (), -- só o visual: o botão de coletar fica azul
	isAtShop: (player: Player, name: string) -> boolean, -- "Shop", "Amulet" ou "Fusion": no aro dela, ou quase
	getBoard: () -> BasePart, -- placar de Velocidade; a face Back é a frente
	getPodium: () -> { BasePart }, -- degraus do 1º, do 2º e do 3º
	getEggCFrames: (regionId: number) -> { CFrame },
	getTutorialEggCFrame: (regionId: number) -> CFrame,
	getGuardianCFrame: (regionId: number) -> CFrame,
	getRandomPoint: (regionId: number, margin: number) -> Vector3, -- no chão, longe das bordas
	isInSafeZone: (position: Vector3) -> boolean,
	isInBase: (player: Player, position: Vector3) -> boolean, -- a dele, do pátio para dentro
	setWallClosed: (closed: boolean) -> (),
	sendToBase: (player: Player) -> (),
}

-- Modelos simples de teste. Todos: PrimaryPart definido, ancorados, sem colisão, sem Parent,
-- pivô no centro da base e frente em -Z.
export type ModelService = Service & {
	createEgg: (regionId: number, rarity: string, modifier: string, wild: boolean) -> Model, -- não revela a criatura; `wild` = no ninho ou no chão
	createCreature: (creatureId: string, modifier: string?) -> Model, -- cabe em 5 x 5 studs; o modificador tinge as cores
	createBoss: () -> Model, -- altura de BossConfig.bossHeight; o filho Head tem o pivô na mesma base
	createGuardian: (regionId: number) -> Model, -- altura de GuardianConfig.height
}

export type DataService = Service & {
	load: (player: Player) -> boolean, -- false = não entrar com dados vazios
	release: (player: Player) -> (), -- salva e solta a trava
	get: (player: Player) -> Types.PlayerData?,
	isPersistent: () -> boolean, -- false = dados de teste, só na memória
	save: (player: Player) -> boolean, -- grava agora; true só com a gravação confirmada
	decideTrade: (id: string, committed: boolean) -> boolean?, -- grava a decisão, se ainda não houver; devolve a que vale, ou nil se não deu para saber
	forgetTrade: (id: string) -> (), -- só quando nenhum save depende mais dela
	markChanged: (player: Player) -> (), -- reenvia StateChanged, juntando chamadas próximas
}

export type EconomyService = Service & {
	-- `source` e `sink` são chaves de StatsConfig; `detail` diz qual item, dia ou nível.
	addMoney: (player: Player, amount: number, source: string, detail: string?) -> (),
	trySpend: (player: Player, amount: number, sink: string, detail: string?) -> boolean,
	getIncome: (player: Player) -> number, -- com o rebirth e os passes, sem o bônus temporário
	getMultiplier: (player: Player) -> number, -- só a parte do rebirth e dos passes
	reset: (player: Player) -> (), -- só para o rebirth, como os outros `reset`
}

export type TempleService = Service & {
	-- `ignoreLimit`: prêmios que o jogador não escolhe quando receber entram mesmo com a mochila cheia.
	addEgg: (player: Player, regionId: number, rarity: string, modifier: string, ignoreLimit: boolean?, sure: boolean?) -> boolean,
	hasInventorySpace: (player: Player) -> boolean,
	getFollower: (player: Player) -> Types.Creature?,
	sendFollower: (player: Player, target: CFrame) -> (), -- deixa o jogador e vai até lá
	recallFollower: (player: Player) -> (), -- volta para trás do jogador
	getBestCreature: (player: Player) -> Types.Creature?, -- maior renda, no templo ou na mochila
	setFighter: (player: Player, creature: Types.Creature?) -> (), -- aparece no lugar da seguidora; nil = volta a ela
	addCreature: (player: Player, regionId: number, rarity: string) -> boolean, -- sorteada, já chocada, na mochila
	addExclusive: (player: Player, creatureId: string) -> (), -- comprada na loja; entra mesmo com a mochila cheia
	lendExclusive: (player: Player, creatureId: string) -> (), -- vai para a mochila sem janela nem Índice; addExclusive depois a torna dele
	takeCreature: (player: Player, creatureId: string) -> (), -- some da mochila ou do slot
	finishTrade: (player: Player, committed: boolean) -> (), -- encerra pendingTrade; true = entrega e recebe as criaturas
	shortenEggs: (player: Player, scale: number, amulet: number?) -> (), -- comprou o Choco Rápido ou um anel de incubação: corta o que falta aos ovos dos slots
	refreshSlots: (player: Player) -> (), -- após mudar o passe de slots; o que não cabe vai para a mochila
	hatchReady: (player: Player, slot: number?) -> (), -- choca os ovos prontos, ou só o do slot, sem o jogador interagir
}

export type SpeedService = Service & {
	getVelocidade: (player: Player) -> number, -- sem a criatura seguidora
	getChaseVelocidade: (player: Player) -> number, -- com ela; é a que os guardiões comparam
	addVelocidade: (player: Player, amount: number) -> (),
	getGainPerSecond: (player: Player) -> number, -- com o rebirth e os passes, sem os bônus temporários
	getMultiplier: (player: Player) -> number, -- só a parte do rebirth e dos passes
	reset: (player: Player) -> (), -- Velocidade e nível da esteira
	getWalkSpeed: (player: Player) -> number,
	refreshWalkSpeed: (player: Player) -> (), -- após nascer, cair ou levantar
	setFixedWalkSpeed: (player: Player, speed: number?) -> (), -- ignora a Velocidade; nil = volta ao normal
}

export type EggService = Service & {
	isCarrying: (player: Player) -> boolean,
	dropEgg: (player: Player) -> (), -- cai no chão com contador
	returnEgg: (player: Player) -> (), -- volta ao ninho
	renewAll: () -> (), -- só a noite chama
	setRaise: (kind: "rarity" | "modifier" | nil) -> (), -- sobe os ovos dos ninhos; nil = voltam ao que eram, e os que estão fora voltam ao chegar ao ninho
	getModifiedEggs: () -> { Types.NestEgg }, -- os dos ninhos que têm modificador
	getEggState: (player: Player) -> string?, -- "carried", "dropped" ou nil
	getTutorialEgg: (player: Player) -> Vector3, -- ovo que só esse jogador vê; cria se faltar
}

export type GuardianService = Service & {
	eggStolen: (player: Player, regionId: number) -> (), -- roubo ou troca de dono; recuperar o próprio ovo não avisa
	eggGone: (player: Player, regionId: number) -> (), -- ninho, zona segura ou saída
	strike: (player: Player, direction: Vector3) -> (), -- raio: vale como golpe de guardião
	resetAll: () -> (),
}

export type CombatService = Service & {
	hold: (player: Player, position: Vector3, seconds: number) -> (), -- preso no lugar, sem cair
	isHeld: (player: Player) -> boolean,
	releaseHold: (player: Player) -> (),
	knockDown: (player: Player, direction: Vector3, seconds: number?) -> (),
	isDown: (player: Player) -> boolean,
	isProtected: (player: Player) -> boolean, -- acabou de se levantar, ou protect
	protect: (player: Player, seconds: number) -> (), -- contra o bastão, os raios e os vampiros
	equipBat: (player: Player) -> (), -- troca o que estiver na mão pelo bastão
	giveBat: (player: Player) -> (), -- o do rebirth atual, no lugar do antigo
}

-- Caixotes nas regiões. Só avisa os outros serviços.
export type CrateService = Service & {
	spawn: (regionId: number) -> Vector3?,
}

-- Evento do chefe: inscrição, luta e prêmio. Só avisa os outros serviços.
export type BossService = Service & {
	isFighting: (player: Player) -> boolean, -- inclui quem morreu e está assistindo
	schedule: (at: number?) -> (), -- nil = o próximo evento é outro
	run: () -> (), -- espera a luta acabar
}

export type EventService = Service & {
	startIn: (id: string, seconds: number) -> (), -- só para testes
	isNear: (seconds: number) -> boolean, -- acontecendo, ou começa em menos de `seconds`
}

export type NightService = Service & {
	isNight: () -> boolean,
	holdCorridor: (reopensAt: number, eventEndsAt: number) -> (), -- abertura de um evento, que vale como uma noite: renova os ovos, manda para a base quem não está na esteira, fecha o corredor e recomeça a contagem
	releaseCorridor: () -> (),
}

-- `source` e `detail`: de onde veio, para as estatísticas (StatsConfig).
-- `seconds` = quantos segundos de ganho o prêmio vale. Os give devolvem o valor entregue.
export type RewardService = Service & {
	getMoney: (player: Player, seconds: number) -> number,
	getVelocidade: (player: Player, seconds: number) -> number,
	giveMoney: (player: Player, seconds: number, source: string) -> number,
	giveVelocidade: (player: Player, seconds: number) -> number,
	-- Entrega e avisa, sem conferir nada; devolve o texto.
	givePrize: (player: Player, prize: Types.Prize, source: string, detail: string?) -> string,
	getRegionPack: (player: Player, regionId: number) -> Types.RegionPack,
	giveRegionPack: (player: Player, regionId: number) -> (),
	-- Os segundos são do ganho típico da região do caixote. Não avisa: devolve as quantidades, que saltam do caixote na tela.
	giveCratePrize: (player: Player, prize: Types.Prize, regionId: number) -> Types.Gains,
	-- Resgate pelo jogador: confere tutorial e espaço, e entrega tudo ou nada. `markClaimed` roda antes da entrega, para nunca pagar duas vezes.
	claimPrize: (player: Player, prize: Types.Prize, source: string, detail: string?, markClaimed: () -> ()) -> Types.Result,
}

-- Bônus temporário de dinheiro e Velocidade. Não aumenta os prêmios.
export type BoostService = Service & {
	add: (player: Player, seconds: number) -> (),
	addParty: (player: Player, seconds: number) -> (), -- Festa do Servidor, dada por esse jogador
	getParty: () -> Types.Party?,
	getEndsAt: (player: Player) -> number?,
	getMultiplier: (player: Player) -> number, -- 1 sem bônus
}

-- Reinício em troca de multiplicadores permanentes, pedido pelo jogador.
export type RebirthService = Service & {
	getMultipliers: (player: Player) -> (number, number), -- dinheiro, esteira
}

-- Compras com Robux: passes e produtos.
export type StoreService = Service & {
	ownsPass: (player: Player, key: string) -> boolean, -- StoreConfig.passes
	getPasses: (player: Player) -> { [string]: boolean },
	getExtraSlots: (player: Player) -> number,
	waitForPasses: (player: Player) -> (), -- espera a resposta do Roblox, por até alguns segundos
	setPassForTest: (player: Player, key: string, owned: boolean) -> (),
	buyForTest: (player: Player, key: string, purchaseId: string) -> string,
}

-- Cervo Celestial: teste de alguns minutos, despedida e entrega a quem tem o passe 2x.
export type DeerService = Service & {
	getEndsAt: (player: Player) -> number?, -- nil fora do teste
	getMultiplier: (player: Player) -> number, -- de dinheiro; 1 fora do teste
	setForTest: (player: Player, stage: string, seconds: number?) -> (),
}

-- Ovo de presente dos novatos, um dia depois da primeira entrada.
export type GiftService = Service & {
	setForTest: (player: Player, secondsLeft: number) -> (), -- devolve o ovo, com esse tempo de espera
}

-- Baihu, de graça para quem cumpre as três tarefas do círculo do spawn.
export type BaihuService = Service & {
	resetForTest: (player: Player) -> (), -- tira o Baihu e devolve as tarefas
}

-- Bônus por ter um amigo no servidor. Já está nos multiplicadores de renda e de esteira.
export type FriendService = Service & {
	hasFriend: (player: Player) -> boolean,
	getMultiplier: (player: Player) -> number,
	setFriendsForTest: (a: Player, b: Player, value: boolean) -> (),
}

-- Moeda dos amuletos. O rebirth não mexe nela.
export type DiamondService = Service & {
	-- Como em EconomyService.
	add: (player: Player, amount: number, source: string, detail: string?) -> (),
	trySpend: (player: Player, amount: number, sink: string, detail: string?) -> boolean,
	collect: (player: Player) -> (), -- o que as criaturas encontraram; chamado no botão verde
}

export type AmuletService = Service & {
	getMultiplier: (player: Player, kind: "treadmill" | "money" | "diamonds" | "hatch") -> number, -- 1 sem amuleto
}

-- Rastros comprados com diamantes. Só atende o cliente.
export type TrailService = Service

export type PlaytimeService = Service & {
	getStartedAt: (player: Player) -> number?,
}

-- Só atende o cliente.
export type DailyService = Service

export type TutorialService = Service & {
	isActive: (player: Player) -> boolean, -- bastão desligado e só pega o próprio ovo
}

-- Trocas entre jogadores.
export type TradeService = Service & {
	isSettling: (player: Player) -> boolean, -- gravando: nenhuma criatura dele pode sumir
	regionReached: (player: Player, regionId: number) -> (), -- levou um ovo dessa região até a base
}

-- Prêmio por criatura descoberta, resgatado pelo jogador. Só atende o cliente.
export type IndexService = Service

-- Só atende o cliente.
export type OfflineService = Service

-- Só atende o cliente.
export type SettingsService = Service

-- Estatísticas do Creator Hub. Quem muda dinheiro e diamantes avisa por aqui.
export type StatsService = Service & {
	earned: (player: Player, currency: string, amount: number, source: string, detail: string?) -> (), -- depois de somar
	spent: (player: Player, currency: string, amount: number, sink: string, detail: string?) -> (), -- depois de descontar
	tutorialChanged: (player: Player, step: string) -> (),
	regionReached: (player: Player, regionId: number) -> (), -- só na primeira vez
	getLogForTest: () -> { any }, -- vazio fora do Studio
}

-- Só mostra dados dos outros serviços.
export type LeaderboardService = Service

export type Services = {
	WorldService: WorldService,
	ModelService: ModelService,
	DataService: DataService,
	StatsService: StatsService,
	EconomyService: EconomyService,
	TempleService: TempleService,
	SpeedService: SpeedService,
	EggService: EggService,
	GuardianService: GuardianService,
	CombatService: CombatService,
	NightService: NightService,
	CrateService: CrateService,
	BossService: BossService,
	EventService: EventService,
	RewardService: RewardService,
	TutorialService: TutorialService,
	TradeService: TradeService,
	IndexService: IndexService,
	BoostService: BoostService,
	RebirthService: RebirthService,
	DeerService: DeerService,
	GiftService: GiftService,
	BaihuService: BaihuService,
	FriendService: FriendService,
	DiamondService: DiamondService,
	AmuletService: AmuletService,
	StoreService: StoreService,
	TrailService: TrailService,
	PlaytimeService: PlaytimeService,
	DailyService: DailyService,
	OfflineService: OfflineService,
	SettingsService: SettingsService,
	LeaderboardService: LeaderboardService,
}

return nil
