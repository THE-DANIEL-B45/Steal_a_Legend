--!strict
-- Regras puras: sem serviços do Roblox, para rodar em tests/run.luau.
local AmuletConfig = require("./Config/AmuletConfig")
local BossConfig = require("./Config/BossConfig")
local CrateConfig = require("./Config/CrateConfig")
local CreatureConfig = require("./Config/CreatureConfig")
local DiamondConfig = require("./Config/DiamondConfig")
local EconomyConfig = require("./Config/EconomyConfig")
local EggConfig = require("./Config/EggConfig")
local EventConfig = require("./Config/EventConfig")
local FollowerConfig = require("./Config/FollowerConfig")
local FriendConfig = require("./Config/FriendConfig")
local GiftConfig = require("./Config/GiftConfig")
local GuardianConfig = require("./Config/GuardianConfig")
local NightConfig = require("./Config/NightConfig")
local OfflineConfig = require("./Config/OfflineConfig")
local PlayerConfig = require("./Config/PlayerConfig")
local RebirthConfig = require("./Config/RebirthConfig")
local RegionConfig = require("./Config/RegionConfig")
local RetiredCreatureConfig = require("./Config/RetiredCreatureConfig")
local RewardConfig = require("./Config/RewardConfig")
local SpeedConfig = require("./Config/SpeedConfig")
local StoreConfig = require("./Config/StoreConfig")
local TutorialConfig = require("./Config/TutorialConfig")
local Types = require("./Types")
local WorldConfig = require("./Config/WorldConfig")

local Formulas = {}

local exclusives: { [string]: boolean } = {}
for _, creature in CreatureConfig do
	if creature.exclusiveQuality then
		exclusives[creature.id] = true
	end
end

-- Vem da loja de Robux: fora dos sorteios, da venda e da região dos prêmios.
function Formulas.isExclusive(creatureId: string): boolean
	return exclusives[creatureId] == true
end

local function find<T>(list: { T & { id: string } }, id: string): T
	for _, entry in list do
		if entry.id == id then
			return entry
		end
	end
	error(`id desconhecido: {id}`)
end

-- `roll` em [0, 1). Devolve o id sorteado.
function Formulas.pick(list: { { id: string, chance: number } }, roll: number): string
	local total = 0
	for _, entry in list do
		total += entry.chance
		if roll < total then
			return entry.id
		end
	end
	-- Só chega aqui por arredondamento: usa a primeira, que é a mais comum.
	return list[1].id
end

function Formulas.rollRarity(roll: number): string
	return Formulas.pick(EggConfig.rarities :: any, roll)
end

function Formulas.rollModifier(roll: number): string
	return Formulas.pick(EggConfig.modifiers :: any, roll)
end

-- As qualidades que podem sair. Com a sorte garantida, só de EggConfig.luck.quality para cima, na mesma proporção.
function Formulas.qualityChances(lucky: boolean): { { id: string, chance: number } }
	local options, total = {}, 0
	for _, quality in EggConfig.qualities do
		if not lucky or #options > 0 or quality.id == EggConfig.luck.quality then
			table.insert(options, { id = quality.id, chance = quality.chance })
			total += quality.chance
		end
	end
	for _, option in options do
		option.chance /= total
	end
	return options
end

function Formulas.rollQuality(roll: number, lucky: boolean): string
	return Formulas.pick(Formulas.qualityChances(lucky), roll)
end

-- Este é o ovo da sorte garantida? `opened`: a posição dele na barra, de 1 a EggConfig.luck.eggs.
function Formulas.isLucky(opened: number?): boolean
	return opened ~= nil and opened >= EggConfig.luck.eggs
end

-- As criaturas que um ovo da região com aquela raridade pode dar.
local function eggCreatures(regionId: number, rarity: string): { string }
	local options = {}
	for _, creature in CreatureConfig do
		if creature.regionId == regionId and creature.rarity == rarity and not exclusives[creature.id] then
			table.insert(options, creature.id)
		end
	end
	assert(#options > 0, `nenhuma criatura {rarity} na região {regionId}`)
	return options
end

-- Qualquer criatura da região com aquela raridade, com chances iguais.
function Formulas.rollCreature(regionId: number, rarity: string, roll: number): string
	local options = eggCreatures(regionId, rarity)
	return options[math.min(math.floor(roll * #options) + 1, #options)]
end

-- O que pode sair do ovo, da raridade mais baixa para a mais alta. Só as possíveis; a soma é 1.
function Formulas.eggOdds(egg: { regionId: number, rarity: string, sure: boolean? }): { { id: string, chance: number } }
	if egg.sure then
		return { { id = egg.rarity, chance = 1 } }
	end
	local odds = {}
	for index, percent in EggConfig.contents[egg.regionId][egg.rarity] do
		if percent > 0 then
			table.insert(odds, { id = EggConfig.rarities[index].id, chance = percent / 100 })
		end
	end
	return odds
end

-- A raridade da criatura que sai do ovo.
function Formulas.rollContents(egg: { regionId: number, rarity: string, sure: boolean? }, roll: number): string
	return Formulas.pick(Formulas.eggOdds(egg), roll)
end

-- Um ovo qualquer da região dar uma criatura desta raridade.
local function contentsChance(regionId: number, rarity: string): number
	local total, index = 0, table.find(EggConfig.rarities, find(EggConfig.rarities :: any, rarity)) :: number
	for _, egg in EggConfig.rarities do
		total += egg.chance * EggConfig.contents[regionId][egg.id][index] / 100
	end
	return total
end

function Formulas.incomePerSecond(regionId: number, rarity: string, modifier: string, quality: string): number
	return RegionConfig[regionId].baseIncome
		* find(EggConfig.rarities :: any, rarity).multiplier
		* find(EggConfig.modifiers :: any, modifier).multiplier
		* find(EggConfig.qualities :: any, quality).multiplier
end

-- Chance de um ovo qualquer da região dar exatamente esta criatura, com o modificador e a qualidade dela, dividida pelo
-- peso da região (oddsScale). É o "1 em X" mostrado, por decisão do dono; as chances reais do ovo são as de eggOdds.
-- São sorteios separados, então as chances se multiplicam. nil = não sai de ovos.
function Formulas.creatureChance(creature: Types.Creature): number?
	if exclusives[creature.creatureId] then
		return nil
	end
	return contentsChance(creature.regionId, creature.rarity)
		* find(EggConfig.modifiers :: any, creature.modifier).chance
		* find(EggConfig.qualities :: any, creature.quality).chance
		/ #eggCreatures(creature.regionId, creature.rarity)
		/ RegionConfig[creature.regionId].oddsScale
end

-- A mesma chance, sem a qualidade: a do que se sabe antes da roleta.
function Formulas.chanceBeforeQuality(creature: Types.Creature): number?
	local chance = Formulas.creatureChance(creature)
	return if chance then chance / find(EggConfig.qualities :: any, creature.quality).chance else nil
end

-- O número que sobe de 1 até `goal` na tela: começa de 1 em 1 e dispara. `progress`: de 0 a 1.
function Formulas.countUp(goal: number, progress: number): number
	return if progress >= 1 then goal else math.floor(goal ^ (1 - (1 - progress) ^ 1.5) + 1e-6)
end

local function indexOf(list: { { id: string } }, id: string): number
	for index, entry in list do
		if entry.id == id then
			return index
		end
	end
	error(`id desconhecido: {id}`)
end

-- O id seguinte da lista, ou o mesmo se já for o último.
local function nextId(list: { { id: string } }, id: string): string
	local following = list[indexOf(list, id) + 1]
	return if following then following.id else id
end

function Formulas.raiseRarity(rarity: string): string
	return nextId(EggConfig.rarities :: any, rarity)
end

function Formulas.raiseModifier(modifier: string): string
	return nextId(EggConfig.modifiers :: any, modifier)
end

-- A criatura melhor que substitui uma que saiu do jogo ou cuja raridade ou região mudou, ou nil se está igual.
-- Fica com o modificador, a qualidade e o slot da antiga, uma raridade acima da que ela tinha. As Míticas
-- já estão no topo: sobem a qualidade ou, se ela for a melhor, o modificador.
function Formulas.replaceCreature(old: Types.Creature): Types.Creature?
	for _, entry in CreatureConfig do
		if entry.exclusiveQuality and entry.replaces == old.creatureId then
			local new = table.clone(old)
			new.creatureId, new.regionId, new.rarity = entry.id, entry.regionId, entry.rarity
			new.quality = entry.exclusiveQuality
			return new
		end
	end
	if not RetiredCreatureConfig[old.creatureId] then
		local entry = find(CreatureConfig :: any, old.creatureId) :: CreatureConfig.Creature
		if entry.exclusiveQuality or (entry.rarity == old.rarity and entry.regionId == old.regionId) then
			return nil
		end
	end
	local new = table.clone(old)
	new.rarity = Formulas.raiseRarity(old.rarity)
	if new.rarity == old.rarity then
		new.quality = nextId(EggConfig.qualities :: any, old.quality)
		if new.quality == old.quality then
			new.modifier = Formulas.raiseModifier(old.modifier)
		end
	end
	new.creatureId = Formulas.rollCreature(new.regionId, new.rarity, 0)
	return new
end

-- Os `limit` ovos mais especiais: por modificador, depois raridade, depois região.
function Formulas.rarestEggs(eggs: { Types.NestEgg }, limit: number): { Types.NestEgg }
	local sorted = table.clone(eggs)
	table.sort(sorted, function(a, b)
		local modifierA = indexOf(EggConfig.modifiers :: any, a.modifier)
		local modifierB = indexOf(EggConfig.modifiers :: any, b.modifier)
		if modifierA ~= modifierB then
			return modifierA > modifierB
		end
		local rarityA = indexOf(EggConfig.rarities :: any, a.rarity)
		local rarityB = indexOf(EggConfig.rarities :: any, b.rarity)
		if rarityA ~= rarityB then
			return rarityA > rarityB
		end
		return a.regionId > b.regionId
	end)
	return table.move(sorted, 1, math.min(limit, #sorted), 1, {})
end

-- Região a `depth` studs da linha segura, corredor adentro. nil = fora do corredor.
function Formulas.regionAt(depth: number): number?
	local regionId = math.floor(depth / WorldConfig.regionLength) + 1
	return if RegionConfig[regionId] then regionId else nil
end

-- Próximo evento, entre os ligados, com chances iguais. Nunca igual ao anterior, a não ser que só haja um. `roll` em [0, 1).
function Formulas.pickEvent(previous: string?, roll: number): EventConfig.Event
	local enabled, options = {}, {}
	for _, event in EventConfig.events do
		if event.enabled then
			table.insert(enabled, event)
			if event.id ~= previous then
				table.insert(options, event)
			end
		end
	end
	if #options == 0 then
		options = enabled
	end
	return options[math.floor(roll * #options) + 1]
end

-- A criatura que sai da máquina de fusão, ou nil se as duas não podem ser fundidas.
-- Traz o id da primeira. Nunca está em um slot: vai para a mão do jogador.
function Formulas.fuse(a: Types.Item, b: Types.Item): Types.Creature?
	if a.kind ~= "creature" or b.kind ~= "creature" or a.id == b.id then
		return nil
	elseif a.creatureId ~= b.creatureId or a.modifier ~= b.modifier or exclusives[a.creatureId] then
		return nil
	end
	local nextModifier = EggConfig.modifiers[indexOf(EggConfig.modifiers :: any, a.modifier) + 1]
	if not nextModifier then
		return nil
	end
	local qualities = EggConfig.qualities :: any
	return {
		kind = "creature",
		id = a.id,
		creatureId = a.creatureId,
		regionId = a.regionId,
		rarity = a.rarity,
		modifier = nextModifier.id,
		quality = if indexOf(qualities, a.quality) >= indexOf(qualities, b.quality) then a.quality else b.quality,
		polished = if a.polished or b.polished then true else nil,
	}
end

-- A mesma criatura com a qualidade seguinte e o preço em diamantes; nil se ela não pode ser polida.
function Formulas.polish(creature: Types.Creature): (Types.Creature?, number)
	local price = DiamondConfig.polishPrices[creature.quality]
	if not price or exclusives[creature.creatureId] then
		return nil, 0
	end
	local result = table.clone(creature)
	result.quality = nextId(EggConfig.qualities :: any, creature.quality)
	result.polished = true
	return result, price
end

-- Diamantes para um ovo ficar pronto agora.
function Formulas.hurryPrice(secondsLeft: number): number
	local hurry = DiamondConfig.hurry
	return math.max(hurry.minimum, math.ceil(hurry.price * (math.max(secondsLeft, 0) / 60) ^ hurry.curve))
end

-- A região do próximo pacote: a mais distante já alcançada e ainda não comprada.
function Formulas.nextRegionPack(bought: { [string]: boolean }, regionReached: number): number?
	for regionId = regionReached, 1, -1 do
		if not bought[tostring(regionId)] then
			return regionId
		end
	end
	return nil
end

-- Vale o ganho típico da região, com os multiplicadores do jogador, ou o ganho dele, se já for maior.
function Formulas.regionPack(
	regionId: number,
	income: number,
	gain: number,
	incomeMultiplier: number,
	gainMultiplier: number
): Types.RegionPack
	local pack = StoreConfig.regionPack
	local typicalIncome, typicalGain = Formulas.crateGains(regionId)
	return {
		regionId = regionId,
		money = Formulas.moneyReward(math.max(income, typicalIncome * incomeMultiplier), pack.moneySeconds),
		velocidade = Formulas.velocidadeReward(math.max(gain, typicalGain * gainMultiplier), pack.velocidadeSeconds),
		diamonds = pack.diamonds[regionId],
	}
end

-- Só o que está na mochila, e nunca as exclusivas da loja.
function Formulas.canSell(item: Types.Item): boolean
	return not item.slot and not (item.kind == "creature" and Formulas.isExclusive(item.creatureId))
end

-- Um ovo vale como se a criatura dele saísse com a qualidade mais comum.
function Formulas.itemSellValue(item: Types.Item): number
	local quality = if item.kind == "creature" then item.quality else EggConfig.qualities[1].id
	return Formulas.sellValue(Formulas.incomePerSecond(item.regionId, item.rarity, item.modifier, quality))
end

function Formulas.sellValue(incomePerSecond: number): number
	return math.round(incomePerSecond * EconomyConfig.sellIncomeSeconds)
end

-- O 2x do jogador e o da Festa do Servidor se somam: os dois juntos dão 3x.
function Formulas.boostMultiplier(boostEndsAt: number?, party: Types.Party?, now: number): number
	local extra = RewardConfig.boostMultiplier - 1
	return 1 + (if boostEndsAt and boostEndsAt > now then extra else 0) + (if party and party.endsAt > now then extra else 0)
end

-- O amuleto em uso de um tipo; nil sem nenhum.
function Formulas.equippedAmulet(equipped: { [string]: string }, kind: AmuletConfig.Kind): AmuletConfig.Amulet?
	for _, amulet in AmuletConfig.amulets do
		if amulet.kind == kind and equipped[kind] == amulet.id then
			return amulet
		end
	end
	return nil
end

-- O maior multiplicador de dinheiro que um jogador pode juntar. O Cervo emprestado não entra: quem tem o passe já tem o dele.
function Formulas.maxMoneyMultiplier(): number
	local amulet = 1
	for _, entry in AmuletConfig.amulets do
		if entry.kind == "money" then
			amulet = math.max(amulet, entry.multiplier)
		end
	end
	local rebirth = RebirthConfig.rebirths[#RebirthConfig.rebirths].money
	local timed = 1 + 2 * (RewardConfig.boostMultiplier - 1) -- o bônus do jogador e a festa
	return rebirth * FriendConfig.multiplier * amulet * StoreConfig.moneyMultiplier * timed
end

-- Prêmios valem alguns segundos do ganho do jogador, nunca uma parte do saldo.
function Formulas.moneyReward(incomePerSecond: number, seconds: number): number
	return math.round(math.max(incomePerSecond, RewardConfig.minIncomePerSecond) * seconds)
end

function Formulas.velocidadeReward(gainPerSecond: number, seconds: number): number
	return math.round(gainPerSecond * seconds)
end

-- O prêmio do Índice é pago uma vez por criatura descoberta.
function Formulas.canClaimDiscovery(data: Types.PlayerData, creatureId: string): boolean
	return data.discovered[creatureId] == true and not data.indexClaimed[creatureId]
end

-- Onde `indexClaimed` guarda o prêmio de uma região completa, junto com os das criaturas.
function Formulas.regionPrizeKey(regionId: number): string
	return `region{regionId}`
end

-- Prêmio por descobrir todas as criaturas de uma região; as exclusivas da loja não contam.
function Formulas.canClaimRegion(data: Types.PlayerData, regionId: number): boolean
	if not RewardConfig.regionDiamonds[regionId] or data.indexClaimed[Formulas.regionPrizeKey(regionId)] then
		return false
	end
	for _, creature in CreatureConfig do
		if creature.regionId == regionId and not creature.exclusiveQuality and not data.discovered[creature.id] then
			return false
		end
	end
	return true
end

-- Dia dos prêmios, contado em dias corridos. `time` em segundos unix.
function Formulas.dayNumber(time: number): number
	return math.floor((time - RewardConfig.dayStartsAtUtcHour * 3600) / 86400)
end

function Formulas.secondsToNextDay(time: number): number
	return 86400 - (time - RewardConfig.dayStartsAtUtcHour * 3600) % 86400
end

function Formulas.canClaimPlaytime(playtime: Types.Playtime, minutes: number, playedSeconds: number): boolean
	return playedSeconds >= minutes * 60 and not playtime.claimed[tostring(minutes)]
end

function Formulas.canClaimDaily(daily: Types.Daily, today: number): boolean
	return today > daily.claimedOn
end

-- Quanto falta para o ovo de presente dos novatos; 0 = já dá para pegar.
function Formulas.giftSecondsLeft(startedAt: number, now: number): number
	return math.max(0, startedAt + GiftConfig.waitSeconds - now)
end

-- Região dos ovos e criaturas dados como prêmio: a mais distante entre as criaturas do jogador.
function Formulas.farthestRegion(items: { [string]: Types.Item }): number
	local farthest = 1
	for _, item in items do
		if item.kind == "creature" and not exclusives[item.creatureId] then
			farthest = math.max(farthest, item.regionId)
		end
	end
	return farthest
end

-- Para saves de antes das trocas: a região mais distante de tudo o que o jogador tem ou já chocou.
function Formulas.guessRegionReached(items: { [string]: any }, discovered: { [string]: boolean }): number
	local farthest = 1
	for _, item in items do
		if type(item) == "table" and type(item.regionId) == "number" and not exclusives[item.creatureId] then
			farthest = math.max(farthest, item.regionId)
		end
	end
	for _, creature in CreatureConfig do
		if discovered[creature.id] and not creature.exclusiveQuality then
			farthest = math.max(farthest, creature.regionId)
		end
	end
	return farthest
end

-- Dano por segundo de um seguidor em um caixote.
function Formulas.crateDamage(incomePerSecond: number): number
	return incomePerSecond * CrateConfig.damagePerIncome
end

-- Dano por segundo de uma criatura, no caixote e no chefe: o número mostrado nas janelas.
function Formulas.creatureDamage(creature: Types.Creature): number
	return Formulas.crateDamage(
		Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
	)
end

-- Só quebra quem bate pelo menos como uma Comum da região do caixote, sem bônus. Vale a força, e não a região, para
-- a melhor criatura servir também aqui.
function Formulas.canAttackCrate(creature: Types.Creature, crateRegion: number): boolean
	return Formulas.creatureDamage(creature) >= Formulas.crateDamage(RegionConfig[crateRegion].baseIncome)
end

-- O que uma criatura Comum da região, sem bônus, tira em `breakSeconds`.
function Formulas.crateHealth(regionId: number): number
	return Formulas.crateDamage(RegionConfig[regionId].baseIncome) * CrateConfig.breakSeconds
end

-- Renda e ganho da esteira de um jogador típico da região, sem multiplicadores: a base do prêmio.
function Formulas.crateGains(regionId: number): (number, number)
	local levels = SpeedConfig.treadmillLevels
	return RegionConfig[regionId].baseIncome * CrateConfig.typicalCommons,
		levels[math.min(regionId, #levels)].gainPerSecond
end

-- Diamantes que as criaturas nos slots encontram em um minuto. `random` devolve [0, 1).
-- `multiplier`: do anel de diamantes.
function Formulas.rollDiamonds(creatures: number, random: () -> number, multiplier: number): number
	local found = 0
	for _ = 1, creatures do
		if random() < DiamondConfig.chancePerMinute * multiplier then
			found += 1
		end
	end
	return found
end

-- Quem causou dano suficiente para o prêmio. Se ninguém chegou ao mínimo (muita gente no mesmo
-- caixote), todos os que ajudaram ganham.
function Formulas.crateWinners<T>(damage: { [T]: number }, maxHealth: number): { [T]: boolean }
	local winners, helpers = {}, {}
	for helper, amount in damage do
		helpers[helper] = true
		-- Folga para a soma de frações.
		if amount >= maxHealth * CrateConfig.minDamageShare - 1e-6 then
			winners[helper] = true
		end
	end
	return if next(winners) then winners else helpers
end

-- Dano por segundo na luta com o chefe, do pet e do estilingue sem parar de atirar.
function Formulas.bossDamage(incomePerSecond: number): (number, number)
	local pet = Formulas.crateDamage(incomePerSecond)
	return pet, pet * (1 - BossConfig.petShare) / BossConfig.petShare
end

-- O que o grupo tira em `parSeconds` sem parar. `incomes` = renda da criatura de cada um.
function Formulas.bossHealth(incomes: { number }): number
	local total = 0
	for _, income in incomes do
		local pet, slingshot = Formulas.bossDamage(income)
		total += (pet + slingshot) * BossConfig.parSeconds
	end
	return total
end

-- Parte do prêmio máximo, em degraus.
function Formulas.bossPrizeShare(damage: number, maxHealth: number): number
	-- Folga para a soma de frações.
	local steps = math.floor(damage / maxHealth * BossConfig.prizeSteps + 1e-6)
	return math.clamp(steps, 0, BossConfig.prizeSteps) / BossConfig.prizeSteps
end

-- nil = nada a receber.
function Formulas.bossPrize(damage: number, maxHealth: number): Types.Prize?
	local share = Formulas.bossPrizeShare(damage, maxHealth)
	if share == 0 then
		return nil
	end
	return {
		moneySeconds = BossConfig.prizeMoneySeconds * share,
		velocidadeSeconds = BossConfig.prizeVelocidadeSeconds * share,
		egg = if share == 1 then BossConfig.prizeEgg else nil,
	}
end

-- Parte da renda e tempo máximo.
function Formulas.offlineTerms(isVip: boolean): (number, number)
	if isVip then
		return OfflineConfig.vipIncomeShare, OfflineConfig.vipMaxSeconds
	end
	return OfflineConfig.incomeShare, OfflineConfig.maxSeconds
end

-- Dinheiro gerado com o jogador fora, sempre inteiro.
function Formulas.offlineMoney(incomePerSecond: number, awaySeconds: number, isVip: boolean): number
	if awaySeconds < OfflineConfig.minAwaySeconds then
		return 0
	end
	local share, maxSeconds = Formulas.offlineTerms(isVip)
	return math.floor(incomePerSecond * share * math.min(awaySeconds, maxSeconds))
end

-- Passe Coleta Automática. No tutorial, só depois do passo de coletar, que ele pularia.
function Formulas.collectsAlone(ownsPass: boolean, tutorialStep: string): boolean
	return ownsPass and (tutorialStep == "upgrade" or tutorialStep == "train" or tutorialStep == "done")
end

-- `eggState` é o do ovo roubado por ele: "carried", "dropped" ou nil.
-- Passo do tutorial conforme o que o jogador já tem. Volta atrás se ele perder o ovo ou guardar a criatura.
function Formulas.nextTutorialStep(data: Types.PlayerData, eggState: string?, trained: number): string
	local step = data.tutorialStep
	if step == "done" then
		return step
	elseif step == "train" then
		return if trained >= TutorialConfig.trainGain then "done" else step
	end
	-- Ninguém chega à compra sem ter feito uma criatura segui-lo.
	if data.followerId or step == "upgrade" then
		if data.slotCount > EconomyConfig.startSlots then
			return "train"
		end
		return if step == "upgrade" or data.money >= 1 then "upgrade" else "collect"
	end
	local hasItem, hasEggInSlot, hasCreatureInSlot = false, false, false
	for _, item in data.items do
		hasItem = true
		if item.slot then
			hasEggInSlot = hasEggInSlot or item.kind == "egg"
			hasCreatureInSlot = hasCreatureInSlot or item.kind == "creature"
		end
	end
	if hasCreatureInSlot then
		return "follow"
	elseif hasEggInSlot then
		return "hatch"
	elseif hasItem then
		return "place"
	end
	return if eggState == "carried" then "escape" elseif eggState == "dropped" then "recover" else "steal"
end

-- Dinheiro e esteira, conforme quantos rebirths o jogador fez.
function Formulas.rebirthMultipliers(rebirths: number): (number, number)
	local rebirth = RebirthConfig.rebirths[rebirths]
	if not rebirth then
		return 1, 1
	end
	return rebirth.money, rebirth.treadmill
end

-- Próxima compra de slots; nil quando o templo está completo.
function Formulas.nextSlotUpgrade(slotCount: number): EconomyConfig.SlotUpgrade?
	for _, upgrade in EconomyConfig.slotUpgrades do
		if upgrade.slots > slotCount then
			return upgrade
		end
	end
	return nil
end

function Formulas.hatchSeconds(regionId: number, rarity: string, modifier: string): number
	local times = EggConfig.hatchSeconds[regionId]
	local seconds = times[rarity] * find(EggConfig.modifiers :: any, modifier).hatchScale
	return math.ceil(math.min(seconds, times["Mítico"]))
end

-- O tempo para este jogador: `amulet` é o multiplicador do anel de incubar; `fast`, o passe Choco Rápido.
function Formulas.playerHatchSeconds(egg: { regionId: number, rarity: string, modifier: string }, amulet: number, fast: boolean): number
	local seconds = Formulas.hatchSeconds(egg.regionId, egg.rarity, egg.modifier) / amulet
	return math.ceil(if fast then seconds * StoreConfig.hatchScale else seconds)
end

-- Escuridão do céu, de 0 (dia) a 1 (noite), e se está amanhecendo. `left`: segundos até a próxima troca.
function Formulas.nightDarkness(isNight: boolean, left: number): (number, boolean)
	if isNight then
		return 1, false
	end
	local dusk = math.clamp(1 - left / NightConfig.warningSeconds, 0, 1)
	local dawn = math.clamp(1 - (NightConfig.intervalSeconds - left) / NightConfig.dawnSeconds, 0, 1)
	return math.max(dusk, dawn), dawn > dusk
end

-- Os pontos da curva de renda → multiplicador, em logaritmo: a Comum de cada região e, no fim, a Mítica da última.
local speedPoints: { { income: number, multiplier: number } } = {}
for _, region in RegionConfig do
	table.insert(speedPoints, { income = math.log(region.baseIncome), multiplier = math.log(region.velocidadeMultiplier) })
end
table.insert(speedPoints, {
	income = math.log(RegionConfig[#RegionConfig].baseIncome * find(EggConfig.rarities :: any, "Mítico").multiplier),
	multiplier = math.log(FollowerConfig.maxMultiplier),
})

-- Quanto uma criatura com esta renda multiplica a Velocidade, com uma casa decimal. Vem só da renda, como o dano: a que
-- mais rende é a melhor em tudo.
function Formulas.speedMultiplier(incomePerSecond: number): number
	local income = math.log(incomePerSecond)
	local result = speedPoints[1].multiplier
	for index = 2, #speedPoints do
		local from, to = speedPoints[index - 1], speedPoints[index]
		local progress = math.clamp((income - from.income) / (to.income - from.income), 0, 1)
		result += (to.multiplier - from.multiplier) * progress
	end
	return math.round(math.exp(result) * 10) / 10
end

-- Quanto a criatura seguidora multiplica a Velocidade. Só vale contra os guardiões.
function Formulas.followerMultiplier(follower: Types.Creature?): number
	if not follower then
		return 1
	end
	return Formulas.speedMultiplier(
		Formulas.incomePerSecond(follower.regionId, follower.rarity, follower.modifier, follower.quality)
	)
end

-- A de maior dano, que também é a que mais rende e a que mais multiplica a Velocidade. No empate, fica quem já segue
-- e depois quem já está em um slot.
function Formulas.bestFollower(items: { [string]: Types.Item }, followerId: string?): Types.Creature?
	local best: Types.Creature? = nil
	local bestScore: { number } = {}
	for _, item in items do
		if item.kind ~= "creature" then
			continue
		end
		local score = {
			Formulas.creatureDamage(item),
			if item.id == followerId then 1 else 0,
			if item.slot then 1 else 0,
		}
		local wins = best == nil
		for index, value in score do
			if best and value ~= bestScore[index] then
				wins = value > bestScore[index]
				break
			end
		end
		if wins then
			best, bestScore = item, score
		end
	end
	return best
end

-- A de maior sorte: a de menor chance ("1 em X"), de qualquer região; no empate, a de maior renda. As exclusivas não
-- saem de ovos, então nunca contam.
function Formulas.luckiest(items: { [string]: Types.Item }): Types.Creature?
	local best: Types.Creature? = nil
	local bestChance, bestIncome = math.huge, 0
	for _, item in items do
		local chance = if item.kind == "creature" then Formulas.creatureChance(item) else nil
		if item.kind == "creature" and chance then
			local income = Formulas.incomePerSecond(item.regionId, item.rarity, item.modifier, item.quality)
			if chance < bestChance or (chance == bestChance and income > bestIncome) then
				best, bestChance, bestIncome = item, chance, income
			end
		end
	end
	return best
end

-- Movimento em relação ao inicial. `velocidade` é a do jogador, sem a criatura seguidora.
function Formulas.walkMultiplier(velocidade: number): number
	local points = SpeedConfig.walkPoints
	local previous = points[1]
	if velocidade <= previous.velocidade then
		return previous.multiplier
	end
	for index = 2, #points do
		local point = points[index]
		if velocidade < point.velocidade then
			-- Em escala logarítmica, porque a Velocidade cresce em múltiplos.
			local progress = math.log(velocidade / previous.velocidade) / math.log(point.velocidade / previous.velocidade)
			return previous.multiplier + (point.multiplier - previous.multiplier) * progress
		end
		previous = point
	end
	return previous.multiplier
end

-- Movimento real do personagem, em studs/s.
function Formulas.walkSpeed(velocidade: number): number
	return PlayerConfig.baseWalkSpeed * Formulas.walkMultiplier(velocidade)
end

-- Velocidade do guardião em studs/s. `walkSpeed` é a do perseguido correndo, mesmo que ele esteja parado:
-- assim quem para é alcançado. `velocidade` já vem com o multiplicador da criatura seguidora.
function Formulas.guardianSpeed(walkSpeed: number, velocidade: number, requirement: number): number
	if velocidade >= requirement then
		return walkSpeed * GuardianConfig.reachedSpeedScale
	end
	local missing = 1 - velocidade / requirement
	local extra = math.max(GuardianConfig.minExtraSpeed, GuardianConfig.maxExtraSpeed * missing)
	return walkSpeed * (1 + extra)
end

return Formulas
