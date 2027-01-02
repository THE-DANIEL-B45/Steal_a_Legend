--!strict
-- Formatos compartilhados. Alterar só pelo agente mestre.

-- Um item existe uma única vez em PlayerData.items. `slot` nil = está no inventário.
export type Egg = {
	kind: "egg",
	id: string,
	regionId: number,
	rarity: string,
	modifier: string,
	slot: number?,
	hatchAt: number?, -- os.time() em que fica pronto; nil fora de um slot
	sure: boolean?, -- a criatura sai com a raridade do ovo: o do tutorial e o de presente
	sped: number?, -- multiplicador do amuleto que já encurtou esse tempo; só para mostrar
}

export type Creature = {
	kind: "creature",
	id: string,
	creatureId: string,
	regionId: number,
	rarity: string,
	modifier: string,
	quality: string,
	slot: number?,
	polished: boolean?, -- a qualidade subiu com diamantes: há países em que não pode ser trocada (TradeRules)
}

export type Item = Egg | Creature

-- Criatura que mudou no jogo e a que o jogador recebeu no lugar (Formulas.replaceCreature).
export type Replacement = { old: Creature, new: Creature }

-- Conteúdo de um prêmio; pode juntar vários. Segundos = quantos segundos do ganho do jogador ele vale.
export type Prize = {
	moneySeconds: number?,
	velocidadeSeconds: number?,
	egg: string?, -- raridade; da região mais distante das criaturas do jogador
	creature: string?, -- raridade; já chocada, da mesma região
	diamonds: number?, -- quantidade exata
	boostSeconds: number?, -- duração do bônus de dinheiro e Velocidade
	exclusive: string?, -- creatureId de uma criatura exclusiva da loja
	partySeconds: number?, -- duração da Festa do Servidor: o bônus vale para todos os jogadores dele
}

-- Festa do Servidor (BoostService). `giver`: quem deu a mais recente; o tempo de todas se soma.
export type Party = { endsAt: number, giverId: number, giverName: string }

-- Pacote da região mais distante que o jogador alcançou e ainda não comprou, já em quantidades.
export type RegionPack = { regionId: number, money: number, velocidade: number, diamonds: number }

-- Ovo em um ninho, como o servidor o anuncia.
export type NestEgg = { regionId: number, rarity: string, modifier: string }

-- `day` e `claimedOn` são Formulas.dayNumber. As chaves de `claimed` são os minutos, como texto.
export type Playtime = { day: number, seconds: number, claimed: { [string]: boolean } }
export type Daily = { nextStep: number, claimedOn: number }

-- Uma troca do ponto de vista de um dos jogadores.
export type PendingTrade = { id: string, give: { string }, receive: { Creature } }

-- Configurações de som, de 0 a 1.
-- Nível de qualidade gráfica em cada tipo de aparelho (QualityConfig.levels); 0 = automático.
export type Quality = { computer: number, mobile: number }
export type Volumes = { music: number, effects: number, ambience: number }

-- História do Cervo Celestial (DeerService). `seconds`: quanto resta do teste, em "trial".
export type Deer = { stage: string, seconds: number }

-- Tarefas do Baihu já feitas (OfferSpotConfig.tasks), e se já o recebeu.
export type Baihu = { tasks: { [string]: boolean }, claimed: boolean }

export type PlayerData = {
	version: number,
	money: number,
	pendingMoney: number, -- gerado e ainda não coletado
	velocidade: number,
	slotCount: number,
	treadmillLevel: number,
	rebirths: number, -- quantos já fez; RebirthConfig
	followerId: string?, -- id de uma criatura que está em um slot
	tutorialStep: string, -- TutorialConfig; "done" = terminado
	discovered: { [string]: boolean }, -- creatureId já chocado alguma vez, para o Índice
	indexClaimed: { [string]: boolean }, -- creatureId, ou Formulas.regionPrizeKey, cujo prêmio já foi resgatado
	playtime: Playtime, -- tempo jogado hoje e prêmios já resgatados
	daily: Daily,
	boostSeconds: number, -- quanto resta do bônus de dinheiro e Velocidade
	offlineMoney: number, -- gerado com o jogador fora e ainda não resgatado
	lastSeenAt: number?, -- os.time() do último salvamento da visita anterior; nil na primeira
	receipts: { string }, -- compras com Robux já entregues, da mais antiga para a mais nova
	starterPack: boolean, -- já comprou o Pacote Inicial
	regionPacks: { [string]: boolean }, -- regiões cujo pacote já comprou
	trails: { [string]: boolean }, -- ids de TrailConfig já comprados
	equippedTrail: string?,
	diamonds: number,
	pendingDiamonds: number, -- encontrados pelas criaturas e ainda não coletados
	amulets: { [string]: boolean }, -- ids de AmuletConfig já comprados
	equippedAmulets: { [string]: string }, -- tipo -> id
	items: { [string]: Item },
	regionReached: number, -- a mais distante de onde já levou um ovo até a base; o rebirth não mexe
	volumes: Volumes,
	quality: Quality,
	luck: number, -- ovos abertos desde a última sorte garantida (EggConfig.luck)
	replaced: { Replacement }, -- trocas de criaturas que o jogador ainda não viu; `items` já tem as novas
	deer: Deer,
	baihu: Baihu,
	giftStartedAt: number?, -- os.time() em que começou a espera pelo ovo de presente; nil = já pegou, ou jogava antes de ele existir
	playSeconds: number?, -- tempo total jogado, para as estatísticas; nil = jogava antes de ele ser contado
	pendingTrade: PendingTrade?, -- troca sendo gravada; ainda não mudou `items`
}

-- O que o cliente recebe para desenhar a UI.
export type PlayerState = PlayerData & {
	incomePerSecond: number, -- com o rebirth e os passes, sem bônus temporários, como o de baixo
	velocidadePerSecond: number,
	moneyMultiplier: number, -- já incluído em incomePerSecond
	boostEndsAt: number?, -- workspace:GetServerTimeNow(); nil = sem bônus
	deerEndsAt: number?, -- fim do teste do Cervo Celestial, que dobra o dinheiro; nil = sem ele
	playtimeStartedAt: number?, -- como se todo o tempo de hoje fosse seguido
	passes: { [string]: boolean }, -- StoreConfig.passes que o jogador tem
	extraSlots: number, -- somados a slotCount
	hasFriend: boolean, -- há um amigo no servidor: FriendConfig
	party: Party?, -- nil = sem festa
	regionPack: RegionPack?, -- nil = já comprou o de todas as regiões que alcançou
}

-- Evento do chefe. Horários em workspace:GetServerTimeNow().
-- Próximo evento sorteado, ou o que está acontecendo. Horários em workspace:GetServerTimeNow().
export type EventStatus = {
	id: string, -- EventConfig
	active: boolean,
	startsAt: number, -- durante a cena de abertura, quando ela acaba e o paredão abre
	sceneAt: number?, -- só durante a cena de abertura (Fúria e Eclipse): quando ela começou
	endsAt: number?, -- só durante o evento; a luta da Medusa não tem
}

export type BossStatus = {
	phase: "idle" | "waiting" | "signup" | "fight",
	startsAt: number, -- começo da próxima luta; em "fight", da atual; em "idle", outro evento foi sorteado
	joined: boolean, -- este jogador está inscrito
	count: number, -- inscritos
}
export type BossFight = {
	endsAt: number,
	health: number,
	maxHealth: number,
	alive: { number }, -- UserIds de quem ainda luta
}
export type BossAttack = {
	kind: "tail" | "gaze" | "snakes",
	startsAt: number, -- começo do aviso
	angle: number?, -- "tail": de onde a cauda parte
	rocks: { Vector3 }?, -- "gaze": onde caem, no chão
}
export type BossResult = { won: boolean, share: number, prize: string? }

-- Troca aberta, vista por um dos jogadores.
export type TradeStatus = {
	partnerId: number,
	partnerName: string,
	partnerLimit: number, -- região mais distante que o outro pode receber
	paidAllowed: boolean, -- os dois estão em países que deixam trocar o que foi melhorado com diamantes
	mine: { Creature },
	theirs: { Creature },
	myConfirmed: boolean,
	theirConfirmed: boolean,
	finishAt: number?, -- workspace:GetServerTimeNow(); nil = sem contagem
	settling: boolean, -- gravando: não dá mais para mudar
	revision: number, -- muda com as ofertas; vai junto na confirmação
}

-- O que faltou para uma compra: a tela mostra quanto e oferece a loja.
export type Missing = { kind: "money" | "diamonds", amount: number }

export type Result = { ok: boolean, message: string?, missing: Missing? }

-- O que saiu de um caixote para um jogador, já em quantidades.
export type Gains = { money: number?, velocidade: number?, diamonds: number? }

return nil
