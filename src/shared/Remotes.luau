--!strict
-- Toda comunicação cliente <-> servidor passa por esta lista.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Cliente pede, servidor valida e responde com Types.Result. O serviço indicado é quem atende.
-- Pegar ovo e coletar não estão aqui: usam ProximityPrompt ou posição, só no servidor.
local FUNCTIONS = {
	"PlaceItem", -- TempleService (slot: number) usa o item equipado na mão
	"HatchEgg", -- TempleService (slot: number)
	"HurryEgg", -- TempleService (slot: number) gasta diamantes para o ovo ficar pronto agora
	"SetFollower", -- TempleService (itemId: string?) nil = nenhum
	"StoreCreature", -- TempleService (itemId: string) tira do slot e devolve à mochila
	"EquipBest", -- TempleService () maiores rendas nos slots
	"FollowBest", -- TempleService () Formulas.bestFollower; se ela está na mochila, vai para um slot
	"SellItem", -- TempleService (itemId: string) ovo ou criatura da mochila
	"SellItems", -- TempleService (itemIds: { string }) vários de uma vez: os que o jogador viu na lista
	"FuseCreatures", -- TempleService (firstId: string, secondId: string) da mochila ou dos slots
	"PolishCreature", -- TempleService (itemId: string) sobe a qualidade com diamantes; a criatura ganha outro id
	"BuySlots", -- TempleService ()
	"BuyTreadmill", -- SpeedService ()
	"Rebirth", -- RebirthService ()
	"BuyAmulet", -- AmuletService (id: string) AmuletConfig
	"EquipAmulet", -- AmuletService (id: string) o que já está equipado é tirado
	"BuyTrail", -- TrailService (id: string) TrailConfig
	"EquipTrail", -- TrailService (id: string) o que já está equipado é tirado
	"HitBeat", -- SpeedService (hit: RhythmMath.Hit) toque no jogo de ritmo da esteira; devolve também `meter`
	"SetTreadmillAuto", -- SpeedService (auto: boolean) modo automático da esteira, sem o jogo de ritmo
	"SwingBat", -- CombatService ()
	"HitWithBat", -- CombatService (userId: number) quem o arco do último golpe tocou na tela de quem bate
	"Parry", -- CombatService ()
	"ClaimDiscovery", -- IndexService (creatureId: string)
	"ClaimRegion", -- IndexService (regionId: number)
	"ClaimAllDiscoveries", -- IndexService ()
	"ClaimPlaytime", -- PlaytimeService (minutes: number)
	"ClaimDaily", -- DailyService ()
	"ClaimGift", -- GiftService () o ovo de presente dos novatos, um dia depois da primeira entrada
	"FinishBaihuTask", -- BaihuService (task: string) OfferSpotConfig.tasks
	"ClaimBaihu", -- BaihuService () a recompensa grátis do spawn
	"ClaimOffline", -- OfflineService ()
	"ClaimReplaced", -- OfflineService () viu as criaturas que mudaram; elas já estão com ele
	"RequestTrade", -- TradeService (userId: number)
	"AnswerTrade", -- TradeService (accepted: boolean)
	"OfferCreature", -- TradeService (itemId: string, offered: boolean)
	"ConfirmTrade", -- TradeService (revision: number, confirmed: boolean) a oferta que o jogador viu
	"CancelTrade", -- TradeService ()
	"FinishDeerScene", -- DeerService (finished: boolean) a cena do Cervo Celestial acabou, ou foi interrompida
	"JoinBoss", -- BossService (join: boolean)
	"SaveVolumes", -- SettingsService (volumes: Types.Volumes)
	"SaveQuality", -- SettingsService (quality: Types.Quality)
	"ShootSlingshot", -- BossService (target: Vector3) ponto mirado
}

-- Servidor avisa o cliente. Horários em workspace:GetServerTimeNow().
local EVENTS = {
	"StateChanged", -- (state: Types.PlayerState)
	"NightChanged", -- (isNight: boolean, changesAt: number)
	"EggsRenewed", -- (eggs: { Types.NestEgg }) o corredor reabriu; só os ovos com modificador
	"EggCracked", -- (position: Vector3) um ovo caiu vezes demais e sumiu
	"ChaseChanged", -- (regionId: number?) nil = ninguém perseguindo
	"RocksFalling", -- (landsAt: number, spots: { Vector3 }) as pedras saíram da mão do Ciclope
	"TentaclesRising", -- (risesAt: number, spots: { Vector3 }) tentáculos do Kraken
	"TentacleGrabbed", -- (risesAt: number, index: number, player: Player, direction: Vector3) um deles prendeu o jogador
	"VenomSpat", -- (targetId: number, from: Vector3, landsAt: number, spots: { Vector3 }) veneno de Jörmungandr
	"PortalsOpened", -- (targetId: number, closesAt: number, spots: { Vector3 }, safeIndex: number) portais e muro da Esfinge
	"SpiritRing", -- (targetId: number, ring: ParadeMath.Ring, guardianPosition: Vector3) círculo de yokais do Oni
	"SpiritRingTurned", -- (targetId: number, ring: ParadeMath.Ring) antes de travar, a abertura trocou de lado
	"SpiritRingLocked", -- (targetId: number, center: Vector3) soltou-se do jogador e começou a fechar
	"SpiritRingOver", -- (targetId: number) ele saiu ou foi atingido
	"SpiritsRising", -- (targetId: number, risesAt: number, spots: { Vector3 }) yokais que brotam do chão
	"Parried", -- (userId: number, blocked: boolean) levantou a defesa, ou defendeu um golpe
	"EggHatched", -- (creature: Types.Creature, isNew: boolean, opened: number?, eggRarity: string?) opened: posição na barra da sorte; nil = prêmio, não conta. eggRarity: do ovo, que pode ser outra
	"Notify", -- (message: string, look: string?) look: o que o jogador ganhou, de client/UI/Toast; nil = aviso comum
	"CratePrize", -- (position: Vector3, regionId: number, gains: Types.Gains) o caixote quebrou e o jogador ganhou
	"CrateRefused", -- (reason: string, creatureId: string?, modifier: string?) por que não dá para atacar o caixote; motivos em client/UI/CrateRefusal
	"PartyStarted", -- (giverId: number, giverName: string, seconds: number) Festa do Servidor
	"Purchased", -- () compra com Robux entregue; só para o som
	"DeerScene", -- (kind: "arrive" | "leave") começa a cena do Cervo Celestial; o cliente responde com FinishDeerScene
	"EventChanged", -- (status: Types.EventStatus)
	"LightningFalling", -- (landsAt: number, spot: Vector3) um raio da Fúria dos Deuses
	"VampiresMoved", -- (vampires: { VampireMath.Vampire }) os do Eclipse que mudaram; vazia = acabou
	"BossChanged", -- (status: Types.BossStatus)
	"BossFight", -- (fight: Types.BossFight?) nil = acabou; só para quem luta, como os de baixo
	"BossAttack", -- (attack: Types.BossAttack)
	"BossShot", -- (from: Vector3, to: Vector3) tiro de outro jogador
	"BossEnded", -- (result: Types.BossResult)
	"TradeRequested", -- (userId: number?, name: string?) nil = o pedido acabou
	"TradeChanged", -- (status: Types.TradeStatus?) nil = a troca acabou
	"TutorialChanged", -- (step: string, target: Vector3?) TutorialConfig; "done" = terminou
}

local Remotes = {}
local FOLDER_NAME = "RemoteInstances"

-- Chamado uma vez pelo servidor, antes de qualquer serviço.
function Remotes.create()
	assert(RunService:IsServer(), "Remotes.create só no servidor")
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	for _, name in FUNCTIONS do
		local remote = Instance.new("RemoteFunction")
		remote.Name = name
		remote.Parent = folder
	end
	for _, name in EVENTS do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	folder.Parent = ReplicatedStorage
end

function Remotes.func(name: string): RemoteFunction
	return ReplicatedStorage:WaitForChild(FOLDER_NAME):WaitForChild(name) :: RemoteFunction
end

function Remotes.event(name: string): RemoteEvent
	return ReplicatedStorage:WaitForChild(FOLDER_NAME):WaitForChild(name) :: RemoteEvent
end

return Remotes
