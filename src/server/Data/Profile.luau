--!strict
-- Formato do save: perfil inicial, migração de versões antigas e conferência dos campos.
-- Sem yield: roda dentro do UpdateAsync.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local AmuletConfig = require(Shared.Config.AmuletConfig)
local CreatureConfig = require(Shared.Config.CreatureConfig)
local DailyConfig = require(Shared.Config.DailyConfig)
local DataConfig = require(Shared.Config.DataConfig)
local DeerConfig = require(Shared.Config.DeerConfig)
local EconomyConfig = require(Shared.Config.EconomyConfig)
local EggConfig = require(Shared.Config.EggConfig)
local Formulas = require(Shared.Formulas)
local PlayerConfig = require(Shared.Config.PlayerConfig)
local RebirthConfig = require(Shared.Config.RebirthConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local RetiredCreatureConfig = require(Shared.Config.RetiredCreatureConfig)
local SpeedConfig = require(Shared.Config.SpeedConfig)
local StoreConfig = require(Shared.Config.StoreConfig)
local TutorialConfig = require(Shared.Config.TutorialConfig)
local Types = require(Shared.Types)
local readQuality = require(script.Parent.readQuality)
local readVolumes = require(script.Parent.readVolumes)

local FIRST_TUTORIAL_STEP = "steal"
local MAX_SLOTS = EconomyConfig.slotUpgrades[#EconomyConfig.slotUpgrades].slots

-- [versão] leva os dados dessa versão para a seguinte.
-- Ao aumentar DataConfig.version, adicionar aqui a função da versão anterior.
local MIGRATIONS: { [number]: (data: any) -> () } = {
	-- 2: tutorial, criaturas descobertas e última visita. Quem já progrediu não refaz o tutorial.
	[1] = function(data)
		local items = if type(data.items) == "table" then data.items else {}
		data.discovered = {}
		for _, item in items do
			if type(item) == "table" and type(item.creatureId) == "string" then
				data.discovered[item.creatureId] = true
			end
		end
		local progressed = next(items) ~= nil
			or data.money ~= PlayerConfig.startMoney
			or data.velocidade ~= PlayerConfig.startVelocidade
			or data.slotCount ~= EconomyConfig.startSlots
		data.tutorialStep = if progressed then "done" else FIRST_TUTORIAL_STEP
	end,
	-- 3: prêmios do Índice. As criaturas já descobertas ficam todas para resgatar.
	[2] = function(data)
		data.indexClaimed = {}
	end,
	-- 4: prêmios por tempo, Diário e bônus temporário.
	[3] = function(data)
		data.playtime = { day = 0, seconds = 0, claimed = {} }
		data.daily = { nextStep = 1, claimedOn = 0 }
		data.boostSeconds = 0
	end,
	-- 5: ganho com o jogador fora.
	[4] = function(data)
		data.offlineMoney = 0
	end,
	-- 6: rebirth.
	[5] = function(data)
		data.rebirths = 0
	end,
	-- 7: compras com Robux.
	[6] = function(data)
		data.receipts = {}
		data.starterPack = false
	end,
	-- 8: diamantes e amuletos.
	[7] = function(data)
		data.diamonds = 0
		data.pendingDiamonds = 0
		data.amulets = {}
		data.equippedAmulets = {}
	end,
	-- 9: trocas. A região alcançada sai das criaturas e ovos que o jogador tem e do que já chocou.
	[8] = function(data)
		data.regionReached = Formulas.guessRegionReached(
			if type(data.items) == "table" then data.items else {},
			if type(data.discovered) == "table" then data.discovered else {}
		)
	end,
	-- 10: configurações de som.
	[9] = function(data)
		data.volumes = readVolumes(nil)
	end,
	-- 11: garantia de sorte.
	[10] = function(data)
		data.luck = 0
	end,
	-- 12: criaturas trocadas porque mudaram no jogo.
	[11] = function(data)
		data.replaced = {}
	end,
	-- 13: Cervo Celestial.
	[12] = function(data)
		data.deer = { stage = "waiting", seconds = 0 }
	end,
	-- 14: pacotes das regiões e rastros.
	[13] = function(data)
		data.regionPacks = {}
		data.trails = {}
	end,
	-- 15: ovo de presente dos novatos. Não há registro de quando cada um começou: só conta como novato, a partir
	-- de agora, quem ainda está no tutorial.
	[14] = function(data)
		data.giftStartedAt = if data.tutorialStep ~= "done" then os.time() else nil
	end,
	-- 16: níveis de qualidade gráfica.
	[15] = function(data)
		data.quality = readQuality(nil)
	end,
	-- 17: Baihu, a recompensa grátis.
	[16] = function(data)
		data.baihu = { tasks = {}, claimed = false }
	end,
	-- 18: tempo total jogado, para as estatísticas. De quem já jogava não há registro: fica nil e fora delas.
	[17] = function(data)
		data.playSeconds = nil
	end,
}

local function idSet(list: { any }): { [any]: boolean }
	local set = {}
	for _, entry in list do
		set[entry.id] = true
	end
	return set
end

local CREATURES = idSet(CreatureConfig)
local RARITIES = idSet(EggConfig.rarities)
local MODIFIERS = idSet(EggConfig.modifiers)
local QUALITIES = idSet(EggConfig.qualities)

local DEER_STAGES = { waiting = true, trial = true, ended = true, gone = true, kept = true }

local Profile = {}

function Profile.new(): Types.PlayerData
	return {
		version = DataConfig.version,
		money = PlayerConfig.startMoney,
		pendingMoney = 0,
		velocidade = PlayerConfig.startVelocidade,
		slotCount = EconomyConfig.startSlots,
		treadmillLevel = 1,
		rebirths = 0,
		followerId = nil,
		tutorialStep = FIRST_TUTORIAL_STEP,
		discovered = {},
		indexClaimed = {},
		playtime = { day = 0, seconds = 0, claimed = {} },
		daily = { nextStep = 1, claimedOn = 0 },
		boostSeconds = 0,
		offlineMoney = 0,
		lastSeenAt = nil,
		receipts = {},
		starterPack = false,
		regionPacks = {},
		trails = {},
		equippedTrail = nil,
		diamonds = 0,
		pendingDiamonds = 0,
		amulets = {},
		equippedAmulets = {},
		items = {},
		regionReached = 1,
		volumes = readVolumes(nil),
		quality = readQuality(nil),
		luck = 0,
		replaced = {},
		deer = { stage = "waiting", seconds = 0 },
		baihu = { tasks = {}, claimed = false },
		giftStartedAt = os.time(),
		playSeconds = 0,
		pendingTrade = nil,
	}
end

local function amountOr(value: any, default: number): number
	if type(value) == "number" and value >= 0 and value < math.huge then
		return value
	end
	return default
end

local function integerOr(value: any, min: number, max: number, default: number): number
	if type(value) == "number" and value % 1 == 0 then
		return math.clamp(value, min, max)
	end
	return default
end

local function readSet(raw: any): { [string]: boolean }
	local set = {}
	for id in if type(raw) == "table" then raw else {} do
		set[tostring(id)] = true
	end
	return set
end

local function readItem(id: any, raw: any): Types.Item?
	if type(id) ~= "string" or type(raw) ~= "table" or raw.id ~= id then
		return nil
	end
	if type(raw.regionId) ~= "number" or not RegionConfig[raw.regionId] then
		return nil
	end
	if not RARITIES[raw.rarity] or not MODIFIERS[raw.modifier] then
		return nil
	end
	if raw.kind == "egg" then
		return {
			kind = "egg" :: "egg",
			id = id,
			regionId = raw.regionId,
			rarity = raw.rarity,
			modifier = raw.modifier,
			slot = raw.slot,
			hatchAt = raw.hatchAt,
			sure = if raw.sure == true then true else nil,
			sped = if type(raw.sped) == "number" then raw.sped else nil,
		}
	end
	-- As que saíram do jogo também são lidas: addItem as troca por outra.
	local known = CREATURES[raw.creatureId] or RetiredCreatureConfig[raw.creatureId]
	if raw.kind == "creature" and known and QUALITIES[raw.quality] then
		return {
			kind = "creature" :: "creature",
			id = id,
			creatureId = raw.creatureId,
			regionId = raw.regionId,
			rarity = raw.rarity,
			modifier = raw.modifier,
			quality = raw.quality,
			slot = raw.slot,
			polished = if raw.polished == true then true else nil,
		}
	end
	return nil
end

-- Guarda o item; no lugar de uma criatura que mudou no jogo, entra uma melhor.
local function addItem(data: Types.PlayerData, item: Types.Item)
	local new = if item.kind == "creature" then Formulas.replaceCreature(item) else nil
	if new then
		table.insert(data.replaced, { old = item :: Types.Creature, new = new })
		data.discovered[new.creatureId] = true
	end
	data.items[item.id] = new or item
end

-- Devolve os dados prontos para uso e os itens que esta versão do jogo não reconhece.
-- Esses itens continuam no save, fora do jogo, para nada ser apagado por engano.
function Profile.read(raw: any, rawUnknown: any): (Types.PlayerData, { [string]: any })
	for version = raw.version, DataConfig.version - 1 do
		local migrate = MIGRATIONS[version]
		assert(migrate, `falta a migração da versão {version}`)
		migrate(raw)
	end

	local data = Profile.new()
	data.money = amountOr(raw.money, data.money)
	data.pendingMoney = amountOr(raw.pendingMoney, data.pendingMoney)
	data.velocidade = amountOr(raw.velocidade, data.velocidade)
	data.slotCount = integerOr(raw.slotCount, EconomyConfig.startSlots, MAX_SLOTS, data.slotCount)
	data.treadmillLevel = integerOr(raw.treadmillLevel, 1, #SpeedConfig.treadmillLevels, data.treadmillLevel)
	data.rebirths = integerOr(raw.rebirths, 0, #RebirthConfig.rebirths, 0)

	-- Um passo desconhecido não pode prender um jogador antigo no tutorial.
	data.tutorialStep = if TutorialConfig.texts[raw.tutorialStep] then raw.tutorialStep else "done"
	data.lastSeenAt = if type(raw.lastSeenAt) == "number" then raw.lastSeenAt else nil
	data.discovered = readSet(raw.discovered)
	data.indexClaimed = readSet(raw.indexClaimed)
	if type(raw.playtime) == "table" then
		data.playtime.day = amountOr(raw.playtime.day, 0)
		data.playtime.seconds = amountOr(raw.playtime.seconds, 0)
		data.playtime.claimed = readSet(raw.playtime.claimed)
	end
	if type(raw.daily) == "table" then
		data.daily.nextStep = integerOr(raw.daily.nextStep, 1, #DailyConfig.prizes, 1)
		data.daily.claimedOn = amountOr(raw.daily.claimedOn, 0)
	end
	data.boostSeconds = amountOr(raw.boostSeconds, 0)
	data.offlineMoney = amountOr(raw.offlineMoney, 0)

	for _, id in if type(raw.receipts) == "table" then raw.receipts else {} do
		table.insert(data.receipts, tostring(id))
	end
	data.starterPack = raw.starterPack == true
	data.regionPacks = readSet(raw.regionPacks)
	data.trails = readSet(raw.trails)
	if type(raw.equippedTrail) == "string" and data.trails[raw.equippedTrail] then
		data.equippedTrail = raw.equippedTrail
	end
	data.diamonds = amountOr(raw.diamonds, 0)
	data.pendingDiamonds = amountOr(raw.pendingDiamonds, 0)
	data.amulets = readSet(raw.amulets)
	local equipped = if type(raw.equippedAmulets) == "table" then raw.equippedAmulets else {}
	for _, amulet in AmuletConfig.amulets do
		if equipped[amulet.kind] == amulet.id and data.amulets[amulet.id] then
			data.equippedAmulets[amulet.kind] = amulet.id
		end
	end

	data.regionReached = integerOr(raw.regionReached, 1, #RegionConfig, 1)
	data.volumes = readVolumes(raw.volumes)
	data.quality = readQuality(raw.quality)
	data.luck = integerOr(raw.luck, 0, EggConfig.luck.eggs - 1, 0)
	for _, entry in if type(raw.replaced) == "table" then raw.replaced else {} do
		local old = type(entry) == "table" and type(entry.old) == "table" and readItem(entry.old.id, entry.old)
		local new = type(entry) == "table" and type(entry.new) == "table" and readItem(entry.new.id, entry.new)
		if old and new and old.kind == "creature" and new.kind == "creature" then
			table.insert(data.replaced, { old = old, new = new })
		end
	end
	if type(raw.deer) == "table" and DEER_STAGES[raw.deer.stage] then
		data.deer.stage = raw.deer.stage
		data.deer.seconds = math.min(amountOr(raw.deer.seconds, 0), DeerConfig.trialSeconds)
	end
	if type(raw.baihu) == "table" then
		data.baihu.tasks = readSet(raw.baihu.tasks)
		data.baihu.claimed = raw.baihu.claimed == true
	end
	-- nil também vale: o perfil novo traz a hora de agora, que não pode devolver o ovo a quem já o pegou.
	data.giftStartedAt = if type(raw.giftStartedAt) == "number" then math.min(raw.giftStartedAt, os.time()) else nil
	-- Aqui também: o perfil novo traz 0, e nil é de quem jogava antes de o tempo ser contado.
	data.playSeconds = if type(raw.playSeconds) == "number" then amountOr(raw.playSeconds, 0) else nil
	local pending = raw.pendingTrade
	if
		type(pending) == "table"
		and type(pending.id) == "string"
		and type(pending.give) == "table"
		and type(pending.receive) == "table"
	then
		data.pendingTrade = { id = pending.id, give = pending.give, receive = pending.receive }
	end

	-- Com os slots extras; se o jogador não tiver mais o passe, o TempleService esvazia os que sobrarem.
	local maxSlot = data.slotCount + StoreConfig.extraSlots
	local unknown: { [string]: any } = {}
	local usedSlots: { [number]: boolean } = {}
	for _, source in { raw.items, rawUnknown } :: { any } do
		if type(source) ~= "table" then
			continue
		end
		for id, rawItem in source do
			local item = readItem(id, rawItem)
			if not item then
				unknown[tostring(id)] = rawItem
				continue
			end
			local slot = item.slot
			if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > maxSlot or usedSlots[slot] then
				item.slot = nil
			else
				usedSlots[slot] = true
			end
			if item.kind == "egg" then
				if not item.slot then
					item.hatchAt = nil
				else
					-- Nunca falta mais que o tempo atual: se ele diminuir na configuração, vale para quem já esperava.
					local latest = os.time() + Formulas.hatchSeconds(item.regionId, item.rarity, item.modifier)
					item.hatchAt = if type(item.hatchAt) == "number" then math.min(item.hatchAt, latest) else latest
				end
			end
			addItem(data, item)
		end
	end

	local follower = if type(raw.followerId) == "string" then data.items[raw.followerId] else nil
	if follower and follower.kind == "creature" and follower.slot then
		data.followerId = follower.id
	end
	return data, unknown
end

-- Encerra uma troca que ficou pela metade no save. `committed` = o que o registro dela decidiu.
function Profile.finishTrade(data: Types.PlayerData, unknown: { [string]: any }, committed: boolean)
	local pending = data.pendingTrade
	data.pendingTrade = nil
	if not pending or not committed then
		return
	end
	for _, id in pending.give do
		data.items[id] = nil
		if data.followerId == id then
			data.followerId = nil
		end
	end
	for _, raw in pending.receive :: { any } do
		local item = readItem(raw.id, raw)
		if item then
			item.slot = nil
			addItem(data, item)
		else
			unknown[tostring(raw.id)] = raw
		end
	end
end

return Profile
