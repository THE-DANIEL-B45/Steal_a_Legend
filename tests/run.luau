-- Testes das regras puras, fora do Studio. Uso: luau tests/run.luau
local AmuletConfig = require("../src/shared/Config/AmuletConfig")
local AnimationConfig = require("../src/shared/Config/AnimationConfig")
local BatMath = require("../src/shared/BatMath")
local BossConfig = require("../src/shared/Config/BossConfig")
local BossMath = require("../src/shared/BossMath")
local CreatureConfig = require("../src/shared/Config/CreatureConfig")
local EconomyConfig = require("../src/shared/Config/EconomyConfig")
local EggConfig = require("../src/shared/Config/EggConfig")
local EventConfig = require("../src/shared/Config/EventConfig")
local Format = require("../src/shared/Format")
local Formulas = require("../src/shared/Formulas")
local GiftConfig = require("../src/shared/Config/GiftConfig")
local GuardianConfig = require("../src/shared/Config/GuardianConfig")
local DailyConfig = require("../src/shared/Config/DailyConfig")
local ParadeMath = require("../src/shared/ParadeMath")
local PortalMath = require("../src/shared/PortalMath")
local PlayerConfig = require("../src/shared/Config/PlayerConfig")
local PlaytimeConfig = require("../src/shared/Config/PlaytimeConfig")
local StatsConfig = require("../src/shared/Config/StatsConfig")
local Label = require("../src/shared/Label")
local PrizeText = require("../src/shared/PrizeText")
local CombatConfig = require("../src/shared/Config/CombatConfig")
local RebirthConfig = require("../src/shared/Config/RebirthConfig")
local RegionConfig = require("../src/shared/Config/RegionConfig")
local RhythmConfig = require("../src/shared/Config/RhythmConfig")
local RhythmMath = require("../src/shared/RhythmMath")
local RewardConfig = require("../src/shared/Config/RewardConfig")
local SpeedConfig = require("../src/shared/Config/SpeedConfig")
local Settlement = require("../src/server/Data/Settlement")
local StoreConfig = require("../src/shared/Config/StoreConfig")
local TradeConfig = require("../src/shared/Config/TradeConfig")
local TradeRules = require("../src/shared/TradeRules")
local TutorialConfig = require("../src/shared/Config/TutorialConfig")
local WorldConfig = require("../src/shared/Config/WorldConfig")
local SceneryConfig = require("../src/shared/Config/SceneryConfig")
local slotLayout = require("../src/server/World/slotLayout")

local passed, failed = 0, 0
local function test(name, callback)
	local ok, message = pcall(callback)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FALHOU  {name}: {message}`)
	end
end
local function near(actual, expected, tolerance)
	assert(math.abs(actual - expected) <= (tolerance or 1e-9), `esperado {expected}, veio {actual}`)
end

test("Eclipse: em toda região dá para buscar qualquer ovo e voltar à luz com 2 s de óleo de sobra", function()
	local eclipse = EventConfig.eclipse
	for regionId, region in RegionConfig do
		local speed = Formulas.walkSpeed(SpeedConfig.walkPoints[regionId].velocidade)
		local reach = (eclipse.oilSeconds - 2) * speed
		local side = if region.eggSide == "Left" then -1 else 1
		local guardianZ = -((regionId - 1) * WorldConfig.regionLength + WorldConfig.guardianOffsetInRegion)
		for index = 1, region.eggCount do
			local angle = math.rad(((index - 1) / (region.eggCount - 1) - 0.5) * WorldConfig.eggArcDegrees - side * WorldConfig.guardianTurnDegrees)
			local x = side * WorldConfig.guardianSideOffset + math.sin(angle) * WorldConfig.eggRadius
			local z = guardianZ + math.cos(angle) * WorldConfig.eggRadius
			local nearest = -z -- a praça
			if regionId > 1 then
				for _, lamp in eclipse.lamps do
					local home = -lamp.z - eclipse.lampDistance
					if home <= reach then
						nearest = math.min(nearest, math.sqrt((lamp.x - x) ^ 2 + (lamp.z - z) ^ 2) - eclipse.lampDistance)
					end
				end
			end
			local left = eclipse.oilSeconds - EggConfig.pickupHoldSeconds - 2 * nearest / speed
			assert(left >= 2, `região {regionId}, ovo {index}: sobram {left} s`)
		end
	end
end)

test("cada compra de slots tem um templo, e os slots do passe cabem sem se sobrepor", function()
	for stage = 1, #EconomyConfig.slotUpgrades + 1 do
		local data = (require :: any)(`../src/server/World/Scenery/templo{stage}`)
		local bought = if stage == 1 then EconomyConfig.startSlots else EconomyConfig.slotUpgrades[stage - 1].slots
		assert(#data.slots == bought and SceneryConfig.assets[`templo{stage}`], `templo{stage}`)
		for _, count in { bought, bought + StoreConfig.extraSlots } do
			local scale = WorldConfig.templeScale
			local scales = { WorldConfig.templeWidthScale, scale, scale }
			local half = 6 * SceneryConfig.slotScale / 2
			local places = slotLayout(data.slots, count, SceneryConfig.minSlotSpacing, scale, SceneryConfig.slotSideOffset)
			assert(#places == count)
			for a, one in places do
				assert(one[3] - half > -9 * scale and one[3] + half < data.backZ * scale, `templo{stage}: slot {a} fora do chão`)
				for _, box in data.boxes do
					local apart = false
					for _, axis in { 1, 3 } do
						local distance = math.abs(one[axis] - box.center[axis] * scales[axis])
						apart = apart or distance >= half + box.size[axis] * scales[axis] / 2
					end
					assert(apart, `templo{stage} com {count}: slot {a} dentro de uma coluna ou parede`)
				end
				if a > bought then
					assert(one[3] >= places[bought][3], `templo{stage}: o slot {a}, do passe, não está no fundo`)
				end
				for b = a + 1, count do
					local two = places[b]
					assert(math.abs(one[1] - two[1]) >= half * 2 or math.abs(one[3] - two[3]) >= half * 2, `templo{stage}: {a} e {b}`)
				end
			end
		end
	end
end)

test("as bases cabem lado a lado, com uma no meio, e o maior templo cabe na praça", function()
	assert(WorldConfig.baseCount % 2 == 1, "sem base no meio")
	local widest = 31.8 * WorldConfig.templeWidthScale -- com as fontes do último templo
	assert(WorldConfig.baseSpacing > widest, "templos encostados")
	assert((WorldConfig.baseCount - 1) * WorldConfig.baseSpacing + widest < WorldConfig.plazaWidth, "fora da praça")
	local back = (require :: any)("../src/server/World/Scenery/templo6").backZ
	local center = WorldConfig.baseCenterZ - 7 -- TEMPLE_OFFSET, em WorldService
	near(center - 25 * WorldConfig.templeScale, 70)
	assert(center + back * WorldConfig.templeScale < WorldConfig.plazaDepth, "o fundo passa da parede")
end)

test("cada rebirth dá um bastão novo, mais rápido que o anterior", function()
	assert(#CombatConfig.bats == #RebirthConfig.rebirths + 1)
	for index = 2, #CombatConfig.bats do
		assert(CombatConfig.bats[index].cooldownSeconds < CombatConfig.bats[index - 1].cooldownSeconds)
	end
end)

test("cada nível de esteira tem um modelo", function()
	for level = 1, #SpeedConfig.treadmillLevels do
		assert(SceneryConfig.assets[`esteira{level}`], `esteira{level}`)
	end
end)

test("renda do exemplo do GDD", function()
	near(Formulas.incomePerSecond(1, "Raro", "Diamante", "Ótimo"), 90)
	near(Formulas.incomePerSecond(1, "Mítico", "Divino", "Perfeito"), 1600)
end)

test("multiplicar nunca rende menos do que a soma antiga", function()
	local modifiers = { Nenhum = 0, Secreto = 0.5, Diamante = 1, ["Cósmico"] = 3, Divino = 4 }
	local qualities = { Normal = 0, Bom = 0.25, ["Ótimo"] = 0.5, Perfeito = 1, Imaculado = 2 }
	for _, rarity in EggConfig.rarities do
		for modifier, a in modifiers do
			for quality, b in qualities do
				local old = 10 * (rarity.multiplier + a + b)
				assert(Formulas.incomePerSecond(1, rarity.id, modifier, quality) >= old, `{rarity.id} {modifier} {quality}`)
			end
		end
	end
end)

test("ovo é vendido como a criatura dele com qualidade Normal", function()
	near(Formulas.itemSellValue({ kind = "egg", id = "a", regionId = 1, rarity = "Raro", modifier = "Diamante" }), 300)
	near(Formulas.itemSellValue({ kind = "creature", id = "a", creatureId = "x", regionId = 1, rarity = "Raro", modifier = "Diamante", quality = "Ótimo" } :: any), 450)
end)

test("eventos: nunca repete, só saem os ligados, e todos têm a mesma chance", function()
	local enabled, count = 0, {}
	for _, event in EventConfig.events do
		enabled += if event.enabled then 1 else 0
	end
	local previous: string? = nil
	for _ = 1, 30000 do
		local event = Formulas.pickEvent(previous, math.random())
		assert(event.id ~= previous or enabled == 1)
		previous = event.id
		count[event.id] = (count[event.id] or 0) + 1
	end
	for _, event in EventConfig.events do
		near((count[event.id] or 0) / 30000, if event.enabled then 1 / enabled else 0, 0.02)
	end
	-- Pedido do dono em 30/12/2026: só a Fúria, sempre 20 minutos depois do fim da anterior.
	assert(enabled == 1 and Formulas.pickEvent("fury", 0.9999).id == "fury")
	assert(Formulas.pickEvent("fury", 0).waitSeconds == 20 * 60)
	-- Depois de uma Medusa chamada pelo comando de teste, o sorteio continua só com os ligados.
	assert(Formulas.pickEvent("medusa", 0).enabled and Formulas.pickEvent("medusa", 0.9999).enabled)
end)

test("multiplicador de dinheiro: o máximo junta tudo o que existe, e a festa soma com o 2x", function()
	near(Formulas.maxMoneyMultiplier(), 8 * 1.1 * 2.5 * 2 * 3, 1e-6)
	local party = { endsAt = 10, giverId = 1, giverName = "a" }
	near(Formulas.boostMultiplier(10, party, 0), 3)
	near(Formulas.boostMultiplier(10, party, 10), 1)
end)

test("eventos: ovos sobem um nível, sem passar do último", function()
	assert(Formulas.raiseRarity("Comum") == "Incomum" and Formulas.raiseRarity("Mítico") == "Mítico")
	assert(Formulas.raiseModifier("Nenhum") == "Secreto" and Formulas.raiseModifier("Divino") == "Divino")
end)

test("nomes na tela: toda raridade, modificador e qualidade tem o seu em inglês", function()
	for _, list in { EggConfig.rarities, EggConfig.modifiers, EggConfig.qualities } :: { any } do
		for _, entry in list do
			assert(Label.of(entry.id) ~= entry.id or entry.id == "Normal", entry.id)
		end
	end
	assert(Label.egg("Mítico") == "Mythic Egg" and Label.of("Exclusiva") == "Exclusive")
end)

test("fusão: duas iguais viram uma com o próximo modificador e a melhor qualidade", function()
	local function make(id, modifier, quality, creatureId, slot): any
		return { kind = "creature", id = id, creatureId = creatureId or "saci", regionId = 1, rarity = "Raro", modifier = modifier, quality = quality, slot = slot }
	end
	local list = EggConfig.modifiers
	for index = 1, #list - 1 do
		for _, order in { { "Normal", "Ótimo" }, { "Ótimo", "Normal" } } do
			local a, b = make("a", list[index].id, order[1]), make("b", list[index].id, order[2])
			local result = Formulas.fuse(a, b) :: any
			assert(result.modifier == list[index + 1].id and result.quality == "Ótimo" and result.slot == nil)
			assert(Formulas.itemSellValue(result) > math.max(Formulas.itemSellValue(a), Formulas.itemSellValue(b)))
		end
	end
	local a = make("a", "Nenhum", "Normal")
	assert(not Formulas.fuse(a, a), "a mesma")
	assert(not Formulas.fuse(a, make("b", "Secreto", "Normal")), "modificador diferente")
	assert(not Formulas.fuse(a, make("b", "Nenhum", "Normal", "outra")), "criatura diferente")
	assert((Formulas.fuse(a, make("b", "Nenhum", "Normal", nil, 3)) :: any).slot == nil, "fica no slot")
	assert(not Formulas.fuse(make("a", "Divino", "Normal"), make("b", "Divino", "Normal")), "Divino")
	assert(not Formulas.fuse(make("a", "Nenhum", "Perfeito", "thunderbird"), make("b", "Nenhum", "Perfeito", "thunderbird")), "Thunderbird")
	assert(not Formulas.fuse(a, { kind = "egg", id = "b", regionId = 1, rarity = "Raro", modifier = "Nenhum" }), "ovo")
end)

test("venda vale 5x a renda", function()
	near(Formulas.sellValue(35), 175)
end)

test("venda nunca tem centavos", function()
	near(Formulas.sellValue(12.5), 63)
end)

test("compras de slots seguem a ordem", function()
	local slots, bought = 2, {}
	local upgrade = Formulas.nextSlotUpgrade(slots)
	while upgrade do
		slots = upgrade.slots
		table.insert(bought, slots)
		upgrade = Formulas.nextSlotUpgrade(slots)
	end
	assert(table.concat(bought, ",") == "4,6,8,10,12", table.concat(bought, ","))
end)

test("tempo de choque depende da região, da raridade e do modificador", function()
	near(Formulas.hatchSeconds(1, "Comum", "Nenhum"), 10)
	near(Formulas.hatchSeconds(1, "Comum", "Secreto"), 13)
	near(Formulas.hatchSeconds(3, "Raro", "Diamante"), 180)
	near(Formulas.hatchSeconds(7, "Mítico", "Nenhum"), 3 * 3600)
end)

test("tempo de choque: sobe com a raridade e a região, e nunca passa do máximo", function()
	assert(#EggConfig.hatchSeconds == #RegionConfig)
	local limits = { 60, 180, 480, 1200, 2700, 5400, 10800 }
	for regionId in RegionConfig do
		local previous = 0
		for _, rarity in EggConfig.rarities do
			local seconds = Formulas.hatchSeconds(regionId, rarity.id, "Nenhum")
			assert(seconds > previous, `{regionId} {rarity.id}`)
			assert(regionId == 1 or seconds > Formulas.hatchSeconds(regionId - 1, rarity.id, "Nenhum"), `{regionId} {rarity.id}`)
			previous = seconds
			for _, modifier in EggConfig.modifiers do
				assert(Formulas.hatchSeconds(regionId, rarity.id, modifier.id) <= limits[regionId])
			end
		end
	end
end)

for name, list in { raridades = EggConfig.rarities, modificadores = EggConfig.modifiers, qualidades = EggConfig.qualities } do
	test(`chances somam 100%: {name}`, function()
		local total = 0
		for _, entry in list do
			total += entry.chance
		end
		near(total, 1)
	end)
	test(`sorteio respeita as chances: {name}`, function()
		local random, counts, rolls = math.random, {}, 1_000_000
		math.randomseed(1)
		for _ = 1, rolls do
			local id = Formulas.pick(list, random())
			counts[id] = (counts[id] or 0) + 1
		end
		for _, entry in list do
			near((counts[entry.id] or 0) / rolls, entry.chance, 0.002)
		end
	end)
end

test("sorte garantida só dá Ótimo ou melhor, na mesma proporção", function()
	local luck, counts, rolls = EggConfig.luck, {}, 100_000
	math.randomseed(1)
	for _ = 1, rolls do
		local id = Formulas.rollQuality(math.random(), true)
		counts[id] = (counts[id] or 0) + 1
	end
	assert(not counts.Normal and not counts.Bom)
	near(counts["Ótimo"] / rolls, 0.65, 0.01)
	near(counts.Perfeito / rolls, 0.25, 0.01)
	near(counts.Imaculado / rolls, 0.1, 0.01)
	assert(not Formulas.isLucky(nil) and not Formulas.isLucky(luck.eggs - 1) and Formulas.isLucky(luck.eggs))
	assert(Formulas.rollQuality(0, false) == "Normal")
end)

test("toda raridade tem criatura em cada região", function()
	for regionId in RegionConfig do
		for _, rarity in EggConfig.rarities do
			Formulas.rollCreature(regionId, rarity.id, 0.999)
		end
	end
end)

test("com duas criaturas da mesma raridade, o sorteio divide meio a meio", function()
	table.insert(CreatureConfig, { id = "teste", name = "Teste", regionId = 1, rarity = "Épico" })
	local counts, rolls = { pegaso = 0, teste = 0 }, 100_000
	math.randomseed(1)
	for _ = 1, rolls do
		counts[Formulas.rollCreature(1, "Épico", math.random())] += 1
	end
	table.remove(CreatureConfig)
	near(counts.pegaso / rolls, 0.5, 0.01)
	near(counts.teste / rolls, 0.5, 0.01)
end)

test("criatura que mudou de raridade vira outra sempre melhor", function()
	-- Raridades de antes das listas de dezembro de 2026, e quem entra no lugar.
	local before = {
		{ regionId = 1, id = "centauro", rarity = "Incomum", expected = "grifo" },
		{ regionId = 1, id = "basilisco", rarity = "Raro", expected = "pegaso" },
		{ regionId = 1, id = "grifo", rarity = "Épico", expected = "unicornio" },
		{ regionId = 1, id = "pegaso", rarity = "Lendário", expected = "fada_das_trevas" },
		{ regionId = 1, id = "unicornio", rarity = "Mítico", expected = "fada_das_trevas" },
		{ regionId = 2, id = "harpia", rarity = "Incomum", expected = "harpia" },
		{ regionId = 2, id = "cerbero", rarity = "Raro", expected = "cerbero" },
		{ regionId = 2, id = "quimera", rarity = "Épico", expected = "hidra" },
		{ regionId = 2, id = "medusa", rarity = "Lendário", expected = "medusa" },
		{ regionId = 2, id = "hidra", rarity = "Mítico", expected = "medusa" },
		{ regionId = 4, id = "hipocampo", rarity = "Incomum", expected = "megalodon" },
		{ regionId = 4, id = "sereia", rarity = "Raro", expected = "tritao" },
		{ regionId = 4, id = "megalodon", rarity = "Lendário", expected = "leviata" },
		-- As que saíram do jogo.
		{ regionId = 4, id = "peixe_abissal", rarity = "Comum", expected = "sereia" },
		{ regionId = 4, id = "serpente_marinha", rarity = "Épico", expected = "dragao_aquatico" },
		{ regionId = 7, id = "kitsune", rarity = "Mítico", expected = "dragao_oriental" },
		{ regionId = 3, id = "salamandra", rarity = "Comum", expected = "pyrausta" },
		{ regionId = 3, id = "cao_infernal", rarity = "Incomum", expected = "touro_bronze" },
		{ regionId = 3, id = "elemental_lava", rarity = "Raro", expected = "dragao_fogo" },
		{ regionId = 3, id = "ifrit", rarity = "Épico", expected = "fenix" },
		{ regionId = 3, id = "fenix", rarity = "Mítico", expected = "ifrit" },
		{ regionId = 5, id = "ratatoskr", rarity = "Comum", expected = "fenrir" },
		{ regionId = 5, id = "troll", rarity = "Incomum", expected = "sleipnir" },
		{ regionId = 5, id = "fenrir", rarity = "Mítico", expected = "corvo_magico" },
		{ regionId = 6, id = "gato_sagrado", rarity = "Incomum", expected = "ammit" },
		{ regionId = 6, id = "anubis", rarity = "Mítico", expected = "serpente_apep" },
	}
	local function income(c)
		return Formulas.incomePerSecond(c.regionId, c.rarity, c.modifier, c.quality)
	end
	for _, case in before do
		local id, rarity = case.id, case.rarity
		for _, modifier in EggConfig.modifiers do
			for _, quality in EggConfig.qualities do
				local old: any =
					{ kind = "creature", id = "a", creatureId = id, regionId = case.regionId, rarity = rarity, modifier = modifier.id, quality = quality.id, slot = 2 }
				local new = Formulas.replaceCreature(old) :: any
				assert(new.creatureId == case.expected and new.id == "a" and new.slot == 2)
				local best = rarity == "Mítico" and modifier.id == "Divino" and quality.id == "Imaculado"
				assert(income(new) > income(old) or best, `{id} {modifier.id} {quality.id} não melhorou`)
				assert(not Formulas.replaceCreature(new), "a nova não pode mudar de novo")
			end
		end
	end
	for _, entry in CreatureConfig do
		local current: any =
			{ kind = "creature", id = "a", creatureId = entry.id, regionId = entry.regionId, rarity = entry.rarity, modifier = "Nenhum", quality = "Bom" }
		assert(not Formulas.replaceCreature(current), entry.id .. " não mudou")
	end
end)

test("Thunderbird: fica no lugar da Fênix Celestial, com o que ela já tinha", function()
	local old: any = { kind = "creature", id = "a", creatureId = "fenix_celestial", regionId = 3, rarity = "Comum", modifier = "Nenhum", quality = "Perfeito", slot = 2 }
	local new = Formulas.replaceCreature(old) :: any
	assert(new.creatureId == "thunderbird" and new.id == "a" and new.slot == 2 and new.quality == "Perfeito")
	assert(old.creatureId == "fenix_celestial" and not Formulas.replaceCreature(new))
	near(Formulas.incomePerSecond(new.regionId, new.rarity, new.modifier, new.quality), 500)
end)

test("Baihu: exclusivo, com a renda de um Épico da segunda região", function()
	for _, creature in CreatureConfig do
		if creature.id == "baihu" then
			assert(Formulas.isExclusive("baihu"))
			near(Formulas.incomePerSecond(creature.regionId, creature.rarity, "Nenhum", creature.exclusiveQuality), 350)
			near(Formulas.speedMultiplier(350), 2.1)
			return
		end
	end
	error("falta o Baihu em CreatureConfig")
end)

test("números abreviados em inglês", function()
	for value, expected in { [0] = "0", [12.5] = "13", [999.4] = "999", [999.6] = "1K", [1234.5] = "1.23K", [405000] = "405K", [999999] = "999K", [3450000] = "3.45M", [25e6] = "25M", [54.05e9] = "54B", [1e12] = "1T" } do
		local text = Format.number(value)
		assert(text == expected, `{value}: esperado {expected}, veio {text}`)
	end
end)

test("ganho da esteira mostra uma casa abaixo de 100", function()
	for value, expected in { [1] = "1", [1.2] = "1.2", [16.8] = "16.8", [99.97] = "100", [240] = "240", [1234.5] = "1.23K" } do
		assert(Format.gain(value) == expected, `esperado {expected}, veio {Format.gain(value)}`)
	end
end)

test("números por extenso e porcentagens em inglês", function()
	for value, expected in { [3] = "3", [999] = "999", [1000] = "1,000", [123456] = "123,456", [26e9] = "26,000,000,000" } do
		assert(Format.full(value) == expected, `esperado {expected}, veio {Format.full(value)}`)
	end
	for value, expected in { [0] = "0 seconds", [1] = "1 second", [60] = "1 minute", [203.2] = "3 minutes 24 seconds" } do
		assert(Format.longDuration(value) == expected, `esperado {expected}, veio {Format.longDuration(value)}`)
	end
	for value, expected in { [0.025] = "2.5%", [0.1] = "10%", [1] = "100%", [0] = "0%" } do
		assert(Format.percent(value) == expected, `esperado {expected}, veio {Format.percent(value)}`)
	end
end)

test("chance da criatura multiplica raridade, modificador e qualidade", function()
	local creature: any =
		{ kind = "creature", id = "a", creatureId = "fada_das_trevas", regionId = 1, rarity = "Mítico", modifier = "Divino", quality = "Imaculado" }
	near(1 / Formulas.creatureChance(creature) :: number, 1_303_781, 1)
	near(1 / Formulas.chanceBeforeQuality(creature) :: number, 26_075.6, 1)
	creature.creatureId = "thunderbird"
	assert(Formulas.creatureChance(creature) == nil)
	assert(Formulas.chanceBeforeQuality(creature) == nil)

	-- A contagem na tela começa em 1, nunca desce e para no número exato.
	assert(Formulas.countUp(150, 0) == 1 and Formulas.countUp(150, 1) == 150)
	local last = 0
	for step = 0, 100 do
		local value = Formulas.countUp(57_000, step / 100)
		assert(value >= last and value <= 57_000)
		last = value
	end

	-- Somando tudo o que os ovos de uma região podem dar, chega a 100%.
	local total = 0
	for _, entry in CreatureConfig do
		if entry.regionId == 3 then
			for _, modifier in EggConfig.modifiers do
				for _, quality in EggConfig.qualities do
					total += Formulas.creatureChance({
						kind = "creature",
						id = "a",
						creatureId = entry.id,
						regionId = 3,
						rarity = entry.rarity,
						modifier = modifier.id,
						quality = quality.id,
					}) or 0
				end
			end
		end
	end
	near(total * RegionConfig[3].oddsScale, 1)
end)

test("chances de cada ovo somam 100%, e o sorteio as respeita", function()
	assert(#EggConfig.contents == #RegionConfig)
	for regionId in RegionConfig do
		for _, rarity in EggConfig.rarities do
			assert(#EggConfig.contents[regionId][rarity.id] == #EggConfig.rarities)
			local total = 0
			for _, option in Formulas.eggOdds({ regionId = regionId, rarity = rarity.id }) do
				total += option.chance
			end
			near(total, 1)
			assert(Formulas.rollContents({ regionId = regionId, rarity = rarity.id, sure = true }, 0.9999) == rarity.id)
		end
	end
	local counts, rolls = {}, 200_000
	math.randomseed(1)
	for _ = 1, rolls do
		local id = Formulas.rollContents({ regionId = 7, rarity = "Mítico" }, math.random())
		counts[id] = (counts[id] or 0) + 1
	end
	near(counts["Mítico"] / rolls, 0.3, 0.005)
	near(counts["Lendário"] / rolls, 0.45, 0.005)
	near(counts["Épico"] / rolls, 0.25, 0.005)
	assert(not counts.Raro)
end)

test("a mesma criatura fica mais rara a cada região", function()
	local last = 0
	for regionId in RegionConfig do
		for _, entry in CreatureConfig do
			if entry.regionId == regionId and entry.rarity == "Comum" and not entry.exclusiveQuality then
				local odds = 1 / Formulas.creatureChance({
					kind = "creature", id = "a", creatureId = entry.id, regionId = regionId,
					rarity = "Comum", modifier = "Nenhum", quality = "Bom",
				}) :: number
				assert(odds >= last)
				last = odds
			end
		end
	end
	near(last, 422_195, 1)
end)

test("1 em X: exato até 9,999 e depois só dois algarismos, para baixo", function()
	for value, expected in { [1] = "1", [316] = "316", [9999.4] = "9,999", [9999.6] = "10,000", [10542] = "10,000", [422195] = "420,000", [31606811] = "31,000,000", [130378096480] = "130,000,000,000" } do
		assert(Format.odds(value) == expected, `{value}: esperado {expected}, veio {Format.odds(value)}`)
	end
end)

test("ovos anunciados: os mais especiais primeiro, até o limite", function()
	local eggs = {
		{ regionId = 1, rarity = "Mítico", modifier = "Secreto" },
		{ regionId = 2, rarity = "Comum", modifier = "Divino" },
		{ regionId = 3, rarity = "Raro", modifier = "Secreto" },
	}
	local best = Formulas.rarestEggs(eggs, 2)
	assert(#best == 2 and best[1].regionId == 2 and best[2].regionId == 1)
	assert(#Formulas.rarestEggs(eggs, 5) == 3 and #Formulas.rarestEggs({}, 5) == 0)
	assert(eggs[1].regionId == 1, "não pode mudar a lista recebida")
end)

test("região pela distância da linha segura", function()
	local length = WorldConfig.regionLength
	for depth, expected in { [0] = 1, [length - 1] = 1, [length] = 2, [length * 7 - 1] = 7 } do
		assert(Formulas.regionAt(depth) == expected, tostring(depth))
	end
	assert(Formulas.regionAt(-1) == nil and Formulas.regionAt(length * 7) == nil and Formulas.regionAt(-1000) == nil)
end)

test("ids de criatura não se repetem", function()
	local seen = {}
	for _, creature in CreatureConfig do
		assert(not seen[creature.id], creature.id)
		seen[creature.id] = true
	end
end)

test("prêmio usa a renda, com um mínimo para quem está começando", function()
	near(Formulas.moneyReward(35, 60), 2100)
	near(Formulas.moneyReward(0, 60), 600)
	near(Formulas.velocidadeReward(4, 30), 120)
end)

test("prêmio do Índice só para criatura descoberta e uma vez", function()
	local data = { discovered = { fada = true }, indexClaimed = {} }
	assert(Formulas.canClaimDiscovery(data, "fada"))
	assert(not Formulas.canClaimDiscovery(data, "grifo"))
	data.indexClaimed.fada = true
	assert(not Formulas.canClaimDiscovery(data, "fada"))
end)

test("prêmio da região só com todas as criaturas dela descobertas, e uma vez", function()
	local data = { discovered = {}, indexClaimed = {} }
	for _, creature in CreatureConfig do
		if creature.regionId == 1 and not creature.exclusiveQuality then
			assert(not Formulas.canClaimRegion(data, 1), "faltava " .. creature.id)
			data.discovered[creature.id] = true
		end
	end
	assert(Formulas.canClaimRegion(data, 1))
	assert(not Formulas.canClaimRegion(data, 2))
	assert(not Formulas.canClaimRegion(data, 99))
	data.indexClaimed[Formulas.regionPrizeKey(1)] = true
	assert(not Formulas.canClaimRegion(data, 1))
	assert(#RewardConfig.regionDiamonds == #RegionConfig, "uma quantidade por região")
end)

test("o dia dos prêmios vira à meia-noite de Brasília", function()
	local midnight = 1_798_254_000 -- 26/12/2026 03:00 UTC
	near(Formulas.dayNumber(midnight) - Formulas.dayNumber(midnight - 1), 1)
	near(Formulas.dayNumber(midnight + 86399), Formulas.dayNumber(midnight))
	near(Formulas.secondsToNextDay(midnight - 1), 1)
	near(Formulas.secondsToNextDay(midnight), 86400)
end)

test("prêmio por tempo: só depois do tempo e uma vez", function()
	local playtime = { day = 1, seconds = 0, claimed = {} }
	assert(not Formulas.canClaimPlaytime(playtime, 1, 59))
	assert(Formulas.canClaimPlaytime(playtime, 1, 60))
	playtime.claimed["1"] = true
	assert(not Formulas.canClaimPlaytime(playtime, 1, 60))
end)

test("Diário: um por dia, e faltar não impede", function()
	assert(not Formulas.canClaimDaily({ nextStep = 2, claimedOn = 10 }, 10))
	assert(Formulas.canClaimDaily({ nextStep = 2, claimedOn = 10 }, 11))
	assert(Formulas.canClaimDaily({ nextStep = 2, claimedOn = 10 }, 15))
end)

test("região dos prêmios é a mais distante entre as criaturas", function()
	near(Formulas.farthestRegion({}), 1)
	near(Formulas.farthestRegion({ a = { kind = "egg", regionId = 2 } }), 1)
	near(Formulas.farthestRegion({ a = { kind = "creature", regionId = 2 }, b = { kind = "creature", regionId = 1 } }), 2)
end)

test("diamantes: 10% por criatura a cada minuto", function()
	near(Formulas.rollDiamonds(12, function() return 0.0999 end, 1), 12)
	near(Formulas.rollDiamonds(12, function() return 0.1 end, 1), 0)
	near(Formulas.rollDiamonds(12, function() return 0.2499 end, 2.5), 12)
	local found = 0
	for _ = 1, 20000 do
		found += Formulas.rollDiamonds(10, math.random, 1)
	end
	near(found / 20000, 1, 0.05)
end)

test("vender tudo: só o que está na mochila, e nunca as exclusivas", function()
	local function creature(creatureId, slot): any
		return { kind = "creature", id = "a", creatureId = creatureId, regionId = 1, rarity = "Raro", modifier = "Nenhum", quality = "Normal", slot = slot }
	end
	assert(Formulas.canSell(creature("fada", nil)) and not Formulas.canSell(creature("fada", 1)))
	assert(not Formulas.canSell(creature("thunderbird", nil)))
	assert(Formulas.canSell({ kind = "egg", id = "a", regionId = 1, rarity = "Raro", modifier = "Nenhum" }))
end)

test("amuletos: 5 de cada um dos 4 tipos, de 1,25x a 2,5x, cada vez mais caros", function()
	assert(#AmuletConfig.amulets == 20)
	local ids, previous = {}, nil
	for _, amulet in AmuletConfig.amulets do
		assert(not ids[amulet.id])
		ids[amulet.id] = true
		if previous and previous.kind == amulet.kind then
			assert(amulet.price > previous.price and amulet.multiplier > previous.multiplier, amulet.id)
		else
			near(amulet.multiplier, 1.25)
			near(amulet.price, 75)
		end
		previous = amulet
	end
	near((previous :: any).multiplier, 2.5)
end)

test("céu escurece no aviso, fica escuro na noite e amanhece", function()
	local function darkness(isNight, left)
		return (Formulas.nightDarkness(isNight, left))
	end
	near(darkness(false, 300), 1) -- acabou de reabrir
	near(darkness(false, 297), 0.5)
	near(darkness(false, 294), 0)
	near(darkness(false, 30), 0)
	near(darkness(false, 15), 0.5)
	near(darkness(false, 0), 1)
	near(darkness(true, 10), 1)
	assert(select(2, Formulas.nightDarkness(false, 297)) and not select(2, Formulas.nightDarkness(false, 15)))
end)

test("caixote: Comum da região leva 15 s; mais forte, menos", function()
	for regionId in RegionConfig do
		local health = Formulas.crateHealth(regionId)
		near(health / Formulas.crateDamage(Formulas.incomePerSecond(regionId, "Comum", "Nenhum", "Normal")), 15)
		assert(health / Formulas.crateDamage(Formulas.incomePerSecond(regionId, "Mítico", "Nenhum", "Normal")) < 2)
	end
	near(Formulas.crateDamage(1000), 100)
end)

-- Uma criatura com só o que as regras usam.
local function creatureOf(regionId: number, rarity: string, modifier: string?, quality: string?): any
	return { regionId = regionId, rarity = rarity, modifier = modifier or "Nenhum", quality = quality or "Normal" }
end

test("caixote só quebra com criatura tão forte quanto uma Comum da região dele", function()
	assert(not Formulas.canAttackCrate(creatureOf(1, "Comum"), 2))
	for regionId in RegionConfig do
		for crate = 1, regionId do
			assert(Formulas.canAttackCrate(creatureOf(regionId, "Comum"), crate), `{regionId} no caixote {crate}`)
		end
	end
	-- O caso dos testadores: o Corvo é mais forte que o Gato Sagrado.
	assert(Formulas.canAttackCrate(creatureOf(5, "Mítico"), 6) and not Formulas.canAttackCrate(creatureOf(5, "Lendário"), 7))
end)

test("a criatura que mais rende é a melhor em dano, Velocidade e caixote", function()
	local all = {}
	for regionId in RegionConfig do
		for _, rarity in EggConfig.rarities do
			for _, modifier in EggConfig.modifiers do
				for _, quality in EggConfig.qualities do
					local creature = creatureOf(regionId, rarity.id, modifier.id, quality.id)
					table.insert(all, { creature = creature, damage = Formulas.creatureDamage(creature) })
				end
			end
		end
	end
	table.sort(all, function(a, b)
		return a.damage < b.damage
	end)
	for index = 2, #all do
		local worse, better = all[index - 1].creature, all[index].creature
		assert(Formulas.followerMultiplier(better) >= Formulas.followerMultiplier(worse))
		for crate in RegionConfig do
			assert(Formulas.canAttackCrate(better, crate) or not Formulas.canAttackCrate(worse, crate))
		end
	end
end)

test("melhor seguidor: a mais forte, mesmo de uma região anterior", function()
	local function creature(id: string, regionId: number, rarity: string, quality: string, slot: number?)
		return {
			kind = "creature" :: "creature",
			id = id,
			creatureId = id,
			regionId = regionId,
			rarity = rarity,
			modifier = "Nenhum",
			quality = quality,
			slot = slot,
		}
	end
	assert(Formulas.bestFollower({}, nil) == nil)
	local items: { [string]: any } = { a = creature("a", 1, "Mítico", "Normal", 1), b = creature("b", 5, "Comum", "Normal") }
	assert((Formulas.bestFollower(items, "a") :: any).id == "b")
	items.c = creature("c", 5, "Comum", "Perfeito")
	assert((Formulas.bestFollower(items, "b") :: any).id == "c")
	local crow = { a = creature("a", 5, "Mítico", "Normal"), b = creature("b", 6, "Comum", "Normal", 1) } :: any
	assert((Formulas.bestFollower(crow, "b") :: any).id == "a")
	items.d = creature("d", 5, "Comum", "Perfeito")
	assert((Formulas.bestFollower(items, "d") :: any).id == "d")
	assert((Formulas.bestFollower(items, "c") :: any).id == "c")
end)

test("prêmio do caixote cresce com a região", function()
	local previousMoney, previousGain = 0, 0
	for regionId in RegionConfig do
		local money, gain = Formulas.crateGains(regionId)
		assert(money > previousMoney and gain > previousGain, `região {regionId}`)
		previousMoney, previousGain = money, gain
	end
	near(Formulas.crateGains(5) / Formulas.crateGains(1), 625)
end)

test("prêmio do caixote exige 15% do dano", function()
	local winners = Formulas.crateWinners({ a = 12.75, b = 2.25, c = 2.2 }, 15)
	assert(winners.a and winners.b and not winners.c)
	-- 8 iguais: 12,5% cada um
	local all = Formulas.crateWinners({ a = 1, b = 1, c = 1, d = 1, e = 1, f = 1, g = 1, h = 1 }, 8)
	assert(all.a and all.h)
end)

test("ganho offline: 10% por até 8 h; VIP, 20% por até 12 h", function()
	near(Formulas.offlineMoney(50, 299, false), 0)
	near(Formulas.offlineMoney(50, 300, false), 1500)
	near(Formulas.offlineMoney(50, 100 * 3600, false), 144000)
	near(Formulas.offlineMoney(50, 299, true), 0)
	near(Formulas.offlineMoney(50, 8 * 3600, true), 288000)
	near(Formulas.offlineMoney(50, 100 * 3600, true), 432000)
	near(Formulas.offlineMoney(0, 3600, false), 0)
	near(Formulas.offlineMoney(50, -100, false), 0)
end)

test("criatura exclusiva: fora dos sorteios e da região dos prêmios, e rende $500/s", function()
	for step = 0, 99 do
		assert(not Formulas.isExclusive(Formulas.rollCreature(3, "Comum", step / 100)))
	end
	near(Formulas.farthestRegion({ a = { kind = "creature", regionId = 3, creatureId = "thunderbird" } }), 1)
	near(Formulas.incomePerSecond(3, "Comum", "Nenhum", "Perfeito"), 500)
end)

test("loja: chaves e ids não se repetem, e todo produto tem conteúdo", function()
	local seen = {}
	for _, list in { StoreConfig.passes, StoreConfig.products } do
		for _, entry in list do
			-- 0 = ainda não criado no Creator Hub.
			assert((entry.id == 0 or not seen[entry.id]) and not seen[entry.key], entry.key)
			seen[entry.id], seen[entry.key] = true, true
			assert(not entry.prize or entry.regionPack or #PrizeText.describe(entry.prize, 0, 1, 1) > 0, entry.key)
		end
	end
	local starter = PrizeText.describe(StoreConfig.products[1].prize, 0, 1, 1)
	assert(starter == "Thunderbird (exclusive, Perfect, $500/s) + $3K + 2x money and Speed for 10 min", starter)
end)

test("todo prêmio tem texto e raridade válida", function()
	for _, list in { DailyConfig.prizes, PlaytimeConfig.prizes } do
		for index, prize in list do
			assert(#PrizeText.describe(prize, 0, 1, 2) > 0, `prêmio {index} vazio`)
			if prize.egg or prize.creature then
				Formulas.rollCreature(2, prize.egg or prize.creature, 0)
			end
		end
	end
end)

test("estatísticas: todo passo do tutorial tem nome e todo ganho e gasto tem um tipo que o Roblox aceita", function()
	assert(#StatsConfig.tutorialSteps == #TutorialConfig.order + 1, "um nome por passo, e um para o fim")
	local accepted = { IAP = true, TimedReward = true, Onboarding = true, Shop = true, Gameplay = true, ContextualPurchase = true }
	local names = {}
	for _, list in { StatsConfig.sources, StatsConfig.sinks } do
		for key, flow in list do
			assert(accepted[flow.transaction], key)
			assert(not names[flow.name], `{flow.name} repetido`)
			names[flow.name] = true
		end
	end
end)

test("maior sorte: o maior 1 em X, de qualquer região, e nunca uma exclusiva", function()
	local function creature(id, creatureId, regionId, rarity, modifier, quality)
		return { kind = "creature", id = id, creatureId = creatureId, regionId = regionId, rarity = rarity, modifier = modifier, quality = quality }
	end
	local items = {
		egg = { kind = "egg", id = "egg", regionId = 7, rarity = "Mítico", modifier = "Divino" },
		baihu = creature("baihu", "baihu", 2, "Épico", "Nenhum", "Perfeito"),
	}
	assert(Formulas.luckiest({}) == nil and Formulas.luckiest(items) == nil)
	for _, entry in CreatureConfig do
		if not entry.exclusiveQuality then
			for _, modifier in { "Nenhum", "Divino" } do
				local id = entry.id .. modifier
				items[id] = creature(id, entry.id, entry.regionId, entry.rarity, modifier, "Normal")
			end
		end
	end
	local best = Formulas.luckiest(items)
	for _, item in items do
		local chance = if item.kind == "creature" then Formulas.creatureChance(item) else nil
		assert(not chance or Formulas.creatureChance(best) <= chance)
	end
	-- A sorte vale mais que a renda: uma Divina da região 1 passa na frente de uma Comum da região 7.
	local lucky = creature("a", "fada", 1, "Comum", "Divino", "Normal")
	local rich = nil
	for _, entry in CreatureConfig do
		if entry.regionId == 7 and entry.rarity == "Comum" then
			rich = creature("b", entry.id, 7, "Comum", "Nenhum", "Normal")
		end
	end
	assert(Formulas.luckiest({ a = lucky, b = rich }) == (if Formulas.creatureChance(lucky) < Formulas.creatureChance(rich) then lucky else rich))
end)

test("tutorial avança e volta conforme o estado do jogador", function()
	for step, automatic in { steal = false, hatch = false, follow = false, collect = false, upgrade = true, train = true, done = true } do
		assert(Formulas.collectsAlone(true, step) == automatic and not Formulas.collectsAlone(false, step))
	end
	local data = { tutorialStep = "steal", money = 0, pendingMoney = 0, slotCount = 2, items = {} }
	local function expect(step, eggState, trained)
		data.tutorialStep = Formulas.nextTutorialStep(data, eggState, trained or 0)
		assert(data.tutorialStep == step, `esperado {step}, veio {data.tutorialStep}`)
	end
	expect("steal")
	expect("escape", "carried")
	expect("recover", "dropped") -- 1º golpe do guardião
	expect("escape", "carried")
	expect("steal") -- 2º golpe: voltou ao ninho
	data.items.a = { kind = "egg" }
	expect("place")
	data.items.a.slot = 1
	expect("hatch")
	data.items.a.kind = "creature"
	expect("follow")
	data.pendingMoney, data.money, data.slotCount = 5, 12, 4 -- nem coletando ou comprando antes ele pula este passo
	expect("follow")
	data.money, data.slotCount = 0, 2
	data.followerId = "a"
	expect("collect")
	data.items.a.slot, data.followerId = nil, nil -- guardou a criatura antes de coletar
	expect("place")
	data.items.a.slot = 1
	expect("follow")
	data.followerId = "a"
	data.money = 12
	expect("upgrade")
	data.followerId = nil -- daqui em diante não volta mais
	expect("upgrade")
	data.money, data.slotCount = 0, 4
	expect("train")
	expect("train", nil, 4)
	expect("done", nil, 5)
	expect("done")
end)

-- O que a criatura seguidora de quem chega a cada região costuma dar.
local PETS = { 1 }
for regionId = 2, #RegionConfig do
	PETS[regionId] = Formulas.followerMultiplier(creatureOf(regionId - 1, "Incomum"))
end

-- `velocidade` é a do jogador. Fuga em linha reta, sem desviar da investida. Devolve true se o jogador chegou à zona segura.
local function escapes(regionId, velocidade, walkSpeed)
	local dt = 1 / 60
	-- Ovo da frente do arco, o mais perto da saída.
	velocidade *= PETS[regionId] -- com uma criatura Incomum da região anterior
	local remaining = (regionId - 1) * WorldConfig.regionLength
		+ WorldConfig.guardianOffsetInRegion
		- WorldConfig.eggRadius
	local gap = WorldConfig.eggRadius + walkSpeed * GuardianConfig.wakeSeconds
	remaining -= walkSpeed * GuardianConfig.wakeSeconds
	local charge = GuardianConfig.charge
	local elapsed, chargeAt = 0, if regionId == charge.regionId then charge.firstDelaySeconds else math.huge
	while remaining > 0 do
		local speed = Formulas.guardianSpeed(walkSpeed, velocidade, RegionConfig[regionId].requirement)
		elapsed += dt
		local phase = elapsed - chargeAt
		if phase >= charge.warningSeconds + charge.durationSeconds + charge.restSeconds then
			chargeAt = elapsed + charge.cooldownSeconds
		elseif phase >= charge.warningSeconds and phase < charge.warningSeconds + charge.durationSeconds then
			speed = walkSpeed * charge.speedScale
		elseif phase >= 0 then
			speed = 0
		end
		gap += (walkSpeed - speed) * dt
		remaining -= walkSpeed * dt
		if gap <= GuardianConfig.hitDistances[regionId] then
			return false
		end
	end
	return true
end

-- A Velocidade do jogador, sem a criatura, com que ele chega ao requisito.
local function baseRequirement(regionId)
	return RegionConfig[regionId].requirement / PETS[regionId]
end

test("no requisito escapa; com o que bastava na região anterior é alcançado", function()
	for regionId = 1, #RegionConfig do
		local needed = baseRequirement(regionId)
		assert(escapes(regionId, needed, Formulas.walkSpeed(needed)), `região {regionId}`)
		if regionId > 1 then
			local before = baseRequirement(regionId - 1)
			assert(not escapes(regionId, before, Formulas.walkSpeed(before)), `região {regionId} com {before}`)
		end
	end
end)

test("no requisito o guardião é um pouco mais lento, mas não para", function()
	local speed = Formulas.guardianSpeed(16, 200, 200)
	assert(speed > 0 and speed < 16, `velocidade {speed}`)
end)

test("cada região rende 5x a anterior e exige mais Velocidade", function()
	for regionId = 2, #RegionConfig do
		near(RegionConfig[regionId].baseIncome, RegionConfig[regionId - 1].baseIncome * 5)
		assert(RegionConfig[regionId].requirement > RegionConfig[regionId - 1].requirement)
	end
end)

-- Com o rebirth que o jogador costuma ter ao treinar para cada região.
test("esteira: tempo entre regiões com o nível e o rebirth de cada uma", function()
	local rebirths = { [3] = 0, [4] = 1, [5] = 2, [6] = 2, [7] = 3 }
	local minutes = { [3] = { 3, 6 }, [4] = { 5, 10 }, [5] = { 8, 14 }, [6] = { 22, 37 }, [7] = { 28, 41 } }
	for regionId, range in minutes do
		local _, multiplier = Formulas.rebirthMultipliers(rebirths[regionId])
		local distance = baseRequirement(regionId) - baseRequirement(regionId - 1)
		local time = distance / SpeedConfig.treadmillLevels[regionId].gainPerSecond / multiplier / 60
		assert(time >= range[1] and time <= range[2], `região {regionId}: {time} min`)
	end
	local last = baseRequirement(7) - baseRequirement(6)
	assert(last / SpeedConfig.treadmillLevels[7].gainPerSecond / 3600 > 4, "dá para dispensar o rebirth")
end)

test("rebirth: multiplicadores e preços crescem", function()
	local money, treadmill = Formulas.rebirthMultipliers(0)
	assert(money == 1 and treadmill == 1)
	local price = 0
	for index, rebirth in RebirthConfig.rebirths do
		local nextMoney, nextTreadmill = Formulas.rebirthMultipliers(index)
		assert(nextMoney > money and nextTreadmill > treadmill and rebirth.price > price, `rebirth {index}`)
		money, treadmill, price = nextMoney, nextTreadmill, rebirth.price
	end
end)

test("pedras do Ciclope: caem antes da próxima e deixam passagem", function()
	local rocks = GuardianConfig.rocks
	assert(rocks.releaseSeconds + rocks.warningSeconds + 0.4 < rocks.intervalSeconds, "duas chuvas ao mesmo tempo")
	assert(rocks.gap > 2 * rocks.hitMargin, "sem passagem entre duas pedras")
	-- Dá para sair do círculo andando de lado, mesmo sem criatura.
	assert(16 * rocks.warningSeconds > rocks.width / 2 + rocks.hitMargin, "não dá tempo de sair")
end)

test("tentáculos do Kraken: um ataque por vez, com passagem", function()
	local tentacles = GuardianConfig.tentacles
	assert(tentacles.warningSeconds + tentacles.staySeconds + 0.4 < tentacles.intervalSeconds, "dois ao mesmo tempo")
	assert(tentacles.gap > 2 * tentacles.grabMargin, "sem passagem entre dois")
end)

test("veneno de Jörmungandr: dá para pular a linha, e só pela abertura se passa andando", function()
	local venom = GuardianConfig.venom
	local airSeconds = 2 * math.sqrt(2 * 7.2 / 196.2) -- pulo e gravidade padrão do Roblox
	local speed = Formulas.walkSpeed(SpeedConfig.walkPoints[venom.regionId].velocidade) -- a de quem chega a essa região
	assert(venom.width + 2 * venom.jitter < airSeconds * speed * 0.7, "linha grossa demais")
	assert(venom.width + 2 * venom.jitter < airSeconds * PlayerConfig.baseWalkSpeed, "impossível sem Velocidade")
	assert(venom.spacing ^ 2 + (2 * venom.jitter) ^ 2 < venom.width ^ 2, "fresta entre duas poças")
end)

test("portais da Esfinge: um grupo por vez, e o azul mais longe dá tempo", function()
	local portals = GuardianConfig.portals
	assert(portals.openSeconds + 0.4 < portals.intervalSeconds, "dois grupos ao mesmo tempo")
	assert(portals.width < portals.spacing, "portais encostados")
	-- Jogador na parede: a fila fica toda para um lado dele.
	local wall = WorldConfig.corridorWidth / 2
	local sideways = wall - (wall - 2 * portals.spacing - portals.width / 2)
	local forward = PlayerConfig.baseWalkSpeed * portals.arriveSeconds
	local seconds = math.sqrt(sideways ^ 2 + forward ^ 2) / PlayerConfig.baseWalkSpeed
	assert(seconds + 0.5 < portals.openSeconds, `{seconds} s até o azul`)
end)

test("muro da Esfinge: fecha o corredor inteiro, e só o azul é seguro", function()
	local portals = GuardianConfig.portals
	local edge = WorldConfig.corridorWidth / 2
	local reach = edge - portals.spacing - portals.width / 2
	for _, center in { -reach, 0, 13, reach } do
		local spots = {}
		for index = 1, 3 do
			spots[index] = { X = center + (index - 2) * portals.spacing, Z = -100 }
		end
		-- Muros e portais, em ordem, cobrem de parede a parede sem fresta.
		local covered = -edge
		for index, wall in PortalMath.walls(spots) do
			near(wall.from, covered)
			assert(wall.to >= wall.from - 1e-6, "muro ao contrário")
			covered = wall.to + (if index <= 3 then portals.width else 0)
		end
		near(covered, edge)
		for safeIndex = 1, 3 do
			for x = -edge, edge, 0.5 do
				local safe = math.abs(x - spots[safeIndex].X) <= portals.width / 2 + portals.safeMargin
				local result = PortalMath.cross({ X = x, Z = -101 }, { X = x, Z = -99 }, spots, safeIndex)
				assert(result == if safe then "safe" else "wrong", `x {x}`)
			end
			assert(PortalMath.cross({ X = 0, Z = -110 }, { X = 0, Z = -101 }, spots, safeIndex) == nil)
		end
	end
end)

-- Corre a partir do centro do círculo travado: `reaction` segundos reto e, se `turns`, depois para a abertura.
local function leaveRing(walkSpeed, side, roll, reaction, turns)
	local ring = ParadeMath.newRing(0, walkSpeed, side, roll)
	local x, z, now = 0, 0, ring.locksAt
	while true do
		local angle = 0
		if turns and now - ring.locksAt >= reaction then
			local gap, radius = ParadeMath.gapAt(ring, now), ParadeMath.radiusAt(ring, now) + 5
			angle = math.atan2(math.sin(gap) * radius - x, math.cos(gap) * radius + ParadeMath.driftAt(ring, now) - z)
		end
		x += math.sin(angle) * walkSpeed / 60
		z += math.cos(angle) * walkSpeed / 60
		now += 1 / 60
		local outcome = ParadeMath.check(ring, now, x, z)
		if outcome ~= "inside" then
			return outcome, x, now - ring.locksAt
		end
	end
end

test("círculo do Oni: reto nunca sai, e dá tempo de reagir", function()
	local fastest, slowestReaction = math.huge, math.huge
	for _, walkSpeed in { 16, 40, 69, 80 } do
		for _, side in { -1, 1 } do
			for step = 0, 9 do
				local label = `{walkSpeed} {side} {step}`
				local straight, _, seconds = leaveRing(walkSpeed, side, step / 10, 0, false)
				assert(straight == "hit", `reto escapa: {label}`)
				fastest = math.min(fastest, seconds)
				local reaction = 0
				while reaction < 2 and leaveRing(walkSpeed, side, step / 10, reaction, true) == "escaped" do
					reaction += 0.02
				end
				slowestReaction = math.min(slowestReaction, reaction)
				assert(reaction >= 0.4, `só {reaction} s para reagir: {label}`)
				local _, x = leaveRing(walkSpeed, side, step / 10, 0.4, true)
				-- A abertura fica do lado do meio, então cabe no corredor.
				assert(math.abs(x) < WorldConfig.corridorWidth / 2 - GuardianConfig.parade.ring.centerWidth, label)
			end
		end
	end
	print(string.format("Oni: reto bate no círculo em %.2f s; dá para reagir até %.2f s", fastest, slowestReaction))
	local ring = ParadeMath.newRing(0, 80, 1, 0)
	assert(ParadeMath.check(ring, ParadeMath.closesAt(ring), 0, ParadeMath.driftAt(ring, 99)) == "hit", "no meio até o fim")
end)

test("círculo do Oni: em qualquer lugar do corredor, a abertura troca de lado a tempo e nunca dá na parede", function()
	local half = WorldConfig.corridorWidth / 2
	for _, walkSpeed in { 16, 40, 69, 80 } do
		for _, side in { -1, 1 } do
			for x = -half + 1, half - 1 do
				local ring = ParadeMath.newRing(0, walkSpeed, side, 0.5)
				local now = ring.locksAt - 0.01
				local turned = ParadeMath.turn(ring, now, x)
				local final = turned or ring
				assert(ParadeMath.fits(x, final.radius, final.side), `{walkSpeed}: sem saída em x = {x}`)
				assert(not turned or turned.locksAt - now >= 0.69, "sem tempo de ver a troca")
				assert(not turned or ParadeMath.turn(turned, now, x) == nil, "fica trocando de lado")
			end
			-- Quem sai pela abertura não passa da parede: `leaveRing` começa em 0.
			for step = 0, 9 do
				local outcome, x = leaveRing(walkSpeed, side, step / 10, 0.4, true)
				local radius = ParadeMath.ringRadius(walkSpeed)
				assert(outcome == "escaped" and math.abs(x) <= radius + GuardianConfig.parade.ring.sideRoom, `{walkSpeed}: sai a {x}`)
			end
		end
	end
end)

test("emboscada do Oni: acerta quem corre reto e deixa passagem", function()
	local ambush = GuardianConfig.parade.ambush
	assert(ambush.gap > 2 * ambush.hitMargin + 2, "sem passagem entre dois")
	-- Dá para sair do círculo de lado antes de o yokai brotar, já contando 0,3 s de reação.
	local seconds = ambush.warningSeconds - 0.3
	assert(Formulas.walkSpeed(120_000) * seconds > ambush.width + 2 * ambush.hitMargin, "não dá tempo de sair")
end)

-- Com os slots que se pode ter naquela região, todos com uma criatura Incomum dela.
test("cada upgrade de slots custa alguns minutos da renda da sua região", function()
	for index, regionId in { 1, 3, 4, 6 } do
		local multiplier = Formulas.rebirthMultipliers(index - 1)
		local upgrade = EconomyConfig.slotUpgrades[index + 1]
		local income = Formulas.incomePerSecond(regionId, "Incomum", "Nenhum", "Normal") * (upgrade.slots - 2) * multiplier
		local minutes = upgrade.price / income / 60
		assert(minutes >= 2 and minutes <= 15, `slot {upgrade.slots}: {minutes} min`)
	end
end)

test("prêmios de dinheiro rápidos não passam de alguns minutos de renda", function()
	local common = 0
	for _, creature in CreatureConfig do
		common += if creature.exclusiveQuality then 0 else 1
	end
	local early = common / #RegionConfig * RewardConfig.discoverySeconds -- uma região inteira, na média
	for _, prize in PlaytimeConfig.prizes do
		if prize.minutes <= 5 then
			early += prize.moneySeconds or 0
		end
	end
	assert(early <= 180, `{early} s de renda nos primeiros 5 min`)
end)

test("movimento cresce com a Velocidade, de 1x a 5x", function()
	near(Formulas.walkMultiplier(0), 1)
	near(Formulas.walkMultiplier(5), 1)
	near(Formulas.walkMultiplier(200), 1.5)
	near(Formulas.walkMultiplier(600_000), 5)
	near(Formulas.walkMultiplier(1e12), 5)
	near(Formulas.walkSpeed(600_000), 80)
	local last = 1
	for exponent = 1, 60 do
		local multiplier = Formulas.walkMultiplier(5 * 1.22 ^ exponent)
		assert(multiplier >= last, `caiu em {exponent}`)
		last = multiplier
	end
end)

test("criatura seguidora: a Comum de cada região dá o multiplicador dela, e o teto é x10", function()
	near(Formulas.followerMultiplier(nil), 1)
	for regionId, region in RegionConfig do
		near(Formulas.followerMultiplier(creatureOf(regionId, "Comum")), region.velocidadeMultiplier)
		local previous = 0
		for _, rarity in EggConfig.rarities do
			local multiplier = Formulas.followerMultiplier(creatureOf(regionId, rarity.id))
			assert(multiplier >= previous and multiplier > 1, `{regionId} {rarity.id}`)
			assert(multiplier < 10 or (regionId == #RegionConfig and rarity.id == "Mítico"), `{regionId} {rarity.id}`)
			previous = multiplier
		end
	end
	near(Formulas.followerMultiplier(creatureOf(7, "Mítico")), 10)
	near(Formulas.followerMultiplier(creatureOf(7, "Mítico", "Divino", "Imaculado")), 10)
end)

-- Há quem pagou por elas: nunca podem ficar mais fracas do que já foram. Ao criar uma, anote aqui os números dela.
test("criaturas exclusivas nunca perdem renda nem Velocidade", function()
	local promised = {
		thunderbird = { income = 500, multiplier = 2 },
		baihu = { income = 350, multiplier = 2 },
		cervo_celestial = { income = 750, multiplier = 2.2 },
	}
	for _, creature in CreatureConfig do
		if creature.exclusiveQuality then
			local least = promised[creature.id]
			assert(least, `falta {creature.id}`)
			local owned = creatureOf(creature.regionId, creature.rarity, "Nenhum", creature.exclusiveQuality)
			assert(Formulas.incomePerSecond(owned.regionId, owned.rarity, owned.modifier, owned.quality) >= least.income, creature.id)
			assert(Formulas.followerMultiplier(owned) >= least.multiplier, creature.id)
		end
	end
end)

-- Com a Velocidade de quem acabou de chegar a uma região.
test("nem a melhor criatura de uma região deixa pular a seguinte", function()
	for regionId = 2, #RegionConfig - 1 do
		local best = Formulas.followerMultiplier(creatureOf(regionId - 1, "Mítico", "Divino", "Imaculado"))
		local base = RegionConfig[regionId].requirement / PETS[regionId]
		assert(base * best < RegionConfig[regionId + 1].requirement, `região {regionId}`)
	end
end)

-- Correndo mais, a fuga dura menos e o guardião tem menos tempo para chegar.
test("bem abaixo do requisito é alcançado, com o movimento que o jogador tem", function()
	local parts = {}
	for regionId = 2, #RegionConfig do
		local needed = baseRequirement(regionId)
		local fraction = 0
		while not escapes(regionId, needed * fraction, Formulas.walkSpeed(needed * fraction)) do
			fraction += 0.01
		end
		table.insert(parts, string.format("%d: %.0f%%", regionId, fraction * 100))
		assert(fraction >= 0.7 and fraction <= 1, `região {regionId}: {fraction}`)
	end
	print(`Escapa em linha reta a partir desta parte do requisito: {table.concat(parts, ", ")}`)
end)

test("chefe: vence em 1 min sem parar; metade do tempo atirando basta", function()
	local pet, slingshot = Formulas.bossDamage(35)
	local health = Formulas.bossHealth({ 35 })
	near(health / (pet + slingshot), BossConfig.parSeconds, 1e-6)
	near(BossConfig.parSeconds, 60)
	assert(health / (pet + slingshot * 0.5) < BossConfig.fightSeconds, "50% não basta")
	assert(health / pet > BossConfig.fightSeconds, "só o pet venceria")
end)

test("chefe: a vida soma a força de cada inscrito", function()
	near(Formulas.bossHealth({ 10, 50 }), Formulas.bossHealth({ 10 }) + Formulas.bossHealth({ 50 }), 1e-6)
end)

test("chefe: prêmio em degraus de 20%, ovo só na vitória", function()
	assert(Formulas.bossPrize(19.9, 100) == nil, "abaixo de 20%")
	local partial = Formulas.bossPrize(79, 100)
	near(partial.moneySeconds, 144)
	near(partial.velocidadeSeconds, 144)
	assert(partial.egg == nil, "ovo sem vitória")
	local full = Formulas.bossPrize(100, 100)
	near(full.moneySeconds, 240)
	assert(full.egg == "Épico", "sem ovo na vitória")
end)

test("chefe: a cauda passa uma vez por cada ângulo", function()
	for _, start in { 0, 1, 3, 6 } do
		for angle = -3, 3, 0.37 do
			local hits, steps = 0, 97
			for step = 1, steps do
				local from = start + 2 * math.pi * (step - 1) / steps
				if BossMath.sweptOver(from, start + 2 * math.pi * step / steps, angle) then
					hits += 1
				end
			end
			assert(hits == 1, `{hits} vezes em {angle}`)
		end
	end
end)

local function area(triangles)
	local total = 0
	for _, triangle in triangles do
		total += math.abs(triangle.a.x * triangle.b.z - triangle.a.z * triangle.b.x) / 2
	end
	return total
end
test("chefe: sem rochas o raio cobre a arena toda; com elas, sobra sombra", function()
	near(area(BossMath.litTriangles({}, 8, 4, 98)), 196 * 196, 1e-3)
	-- Rocha a 50 do centro, na direção -Z: sombra em trapézio da frente dela até a parede.
	local shaded = 196 * 196 - area(BossMath.litTriangles({ { x = 0, z = -50 } }, 8, 4, 98))
	near(shaded, 4 / 48 * (98 ^ 2 - 48 ^ 2), 1e-3)
end)

test("chefe: rochas em lugares sorteados, sempre com uma ao alcance", function()
	local rules = { half = 98, wallMargin = 12, minDistance = 32, minGap = 20, maxWalk = 90 }
	assert(rules.maxWalk == BossConfig.rockMaxWalk and rules.maxWalk / 16 < BossConfig.gazeSeconds, "não dá tempo de chegar")
	local quadrants = {}
	for round = 1, 200 do
		local count = 5 + round % 4
		local rocks = BossMath.scatterRocks(count, rules, math.random)
		assert(#rocks == count, "faltou rocha")
		assert(BossMath.farthestFromRocks(rocks, rules.half) <= rules.maxWalk, "rocha longe demais")
		local inFirst = 0
		for index, rock in rocks do
			assert(math.max(math.abs(rock.x), math.abs(rock.z)) <= 86 and rock.x ^ 2 + rock.z ^ 2 >= 32 ^ 2)
			for other = 1, index - 1 do
				assert((rock.x - rocks[other].x) ^ 2 + (rock.z - rocks[other].z) ^ 2 >= 20 ^ 2)
			end
			inFirst += if rock.x > 0 and rock.z > 0 then 1 else 0
		end
		quadrants[inFirst] = true
	end
	-- Um quarto da arena às vezes fica vazio e às vezes junta várias.
	assert(quadrants[0] and quadrants[1] and quadrants[3], "sempre o mesmo desenho")
end)

test("chefe: rocha atravessando o ângulo zero ou o canto", function()
	for _, rock in { { x = 0, z = -50 }, { x = 35, z = 35 }, { x = 0, z = 50 }, { x = -60, z = 0 } } do
		local covered = area(BossMath.litTriangles({ rock }, 8, 4, 98))
		assert(covered < 196 * 196 - 300 and covered > 196 * 196 - 1500, `área {covered}`)
	end
end)

local function creature(id, creatureId, regionId)
	return { kind = "creature", id = id, creatureId = creatureId, regionId = regionId, rarity = "Comum", modifier = "Nenhum", quality = "Normal" } :: any
end

test("troca: até uma região à frente, e nunca a exclusiva", function()
	assert(TradeRules.regionLimit(1) == 2 and TradeRules.regionLimit(7) == 7)
	local wolf = creature("a", "dragao_oriental", 3)
	assert(TradeRules.getBlock(wolf, 3, false) == nil and TradeRules.getBlock(wolf, 2, true) == "region")
	assert(TradeRules.getBlock(creature("b", "thunderbird", 1), 7, true) == "exclusive")
	local polished = Formulas.polish(wolf)
	assert(TradeRules.getBlock(polished, 3, true) == nil and TradeRules.getBlock(polished, 3, false) == "polished")
end)

test("troca: espaço na mochila", function()
	local items = {}
	for index = 1, PlayerConfig.inventoryLimit do
		items[`i{index}`] = creature(`i{index}`, "dragao_oriental", 1)
	end
	items.slot = creature("slot", "dragao_oriental", 1)
	items.slot.slot = 1
	assert(not TradeRules.fits(items, {}, 1))
	assert(TradeRules.fits(items, { "i1" }, 1) and not TradeRules.fits(items, { "i1" }, 2))
	assert(not TradeRules.fits(items, { "slot" }, 1), "dar a do slot não abre espaço na mochila")
	assert(TradeRules.fits(items, { "i1" }, 0))
end)

test("troca: região alcançada de saves antigos", function()
	assert(Formulas.guessRegionReached({}, {}) == 1)
	assert(Formulas.guessRegionReached({ a = creature("a", "dragao_oriental", 4) }, {}) == 4)
	assert(Formulas.guessRegionReached({ a = creature("a", "thunderbird", 7) }, {}) == 1)
	local last = CreatureConfig[1]
	for _, entry in CreatureConfig do
		if not entry.exclusiveQuality and entry.regionId > last.regionId then
			last = entry
		end
	end
	assert(Formulas.guessRegionReached({}, { [last.id] = true }) == last.regionId)
end)

-- Simula os saves, o registro e os dois jogadores, com uma falha ou queda na operação `failAt`.
-- Depois, os dois entram de novo. Devolve quantas de cada criatura existem e se a troca valeu.
local function simulateTrade(failAt, kind)
	local store = { A = { items = { a = true } }, B = { items = { b = true } } }
	local gives, takes = { A = "a", B = "b" }, { A = "b", B = "a" }
	local ledger, live, step = nil, {}, 0
	local function copy(data)
		return { items = table.clone(data.items), pending = data.pending }
	end
	local function apply(data, committed)
		local pending = data.pending
		data.pending = nil
		if pending and committed then
			data.items[pending.give] = nil
			data.items[pending.take] = true
		end
	end
	local function load(name)
		local data = copy(store[name])
		if data.pending then
			ledger = ledger or "aborted"
			apply(data, ledger == "committed")
		end
		store[name] = copy(data)
	end
	-- "before": falha sem gravar. "after": grava e a resposta se perde. "crash": o servidor cai.
	-- "crashAfter": grava e cai. "leave": o jogador A sai aqui, e volta logo. "leaveLate": sai e só volta no fim.
	local function operation(write)
		step += 1
		if step ~= failAt then
			write()
			return true
		end
		if kind == "crash" then
			error("queda")
		elseif kind == "crashAfter" then
			write()
			error("queda")
		elseif kind == "leave" or kind == "leaveLate" then
			if live.A then
				store.A = copy(live.A)
				live.A = nil
				if kind == "leave" then
					load("A")
				end
			end
			write()
			return true
		end
		if kind == "after" then
			write()
		end
		return false
	end
	local sides = {}
	for _, name in { "A", "B" } do
		live[name] = copy(store[name])
		table.insert(sides, {
			prepare = function()
				live[name].pending = { give = gives[name], take = takes[name] }
			end,
			save = function()
				if not live[name] then
					return false
				end
				local present = true
				local saved = operation(function()
					present = live[name] ~= nil
					if present then
						store[name] = copy(live[name])
					end
				end)
				return saved and present
			end,
			isPresent = function()
				return live[name] ~= nil
			end,
			finish = function(committed)
				apply(live[name], committed)
			end,
		})
	end
	local ran, committed = pcall(Settlement.run, sides, function()
		local answered = operation(function()
			ledger = ledger or "committed"
		end)
		return if answered then ledger == "committed" else nil
	end, function()
		operation(function()
			ledger = nil
		end)
	end, function() end)
	-- Saída normal salva o que está em jogo; depois de uma queda, só vale o que já estava gravado.
	if ran then
		for name, data in live do
			store[name] = copy(data)
		end
	end
	load("A")
	load("B")
	return store, ran, committed, step
end

test("troca: sem falha, as criaturas mudam de dono", function()
	local store, _, committed, steps = simulateTrade(0, "")
	assert(committed == true and store.A.items.b and store.B.items.a and not store.A.items.a and not store.B.items.b)
	assert(steps == 6, `{steps} gravações`)
end)

test("troca: falha, queda ou saída em qualquer gravação não some nem duplica", function()
	for _, kind in { "before", "after", "crash", "crashAfter", "leave", "leaveLate" } do
		for failAt = 1, 7 do
			local store, ran, committed = simulateTrade(failAt, kind)
			local a, b = store.A.items, store.B.items
			local swapped = a.b and b.a and not a.a and not b.b
			local kept = a.a and b.b and not a.b and not b.a
			assert(swapped or kept, `{kind} na gravação {failAt}`)
			assert(not ran or (committed == true) == (swapped == true), `aviso errado: {kind} na gravação {failAt}`)
		end
	end
end)

test("bastão: alcance e direção do golpe", function()
	local look = { X = 0, Y = 0, Z = -1 }
	local function reaches(distance, degrees, height)
		local angle = math.rad(degrees)
		local offset = { X = math.sin(angle) * distance, Y = height or 0, Z = -math.cos(angle) * distance }
		return BatMath.getReach(look, offset) ~= nil
	end
	assert(reaches(8.9, 0) and reaches(8.9, 115) and reaches(8.9, -115) and reaches(3.9, 180) and reaches(6, 0, 6))
	assert(not reaches(9.1, 0) and not reaches(8.9, 125) and not reaches(4.1, 180) and not reaches(6, 0, 8))
	-- O arco de luz que o jogador vê, mais meio corpo do alvo.
	for _, swing in AnimationConfig.swings do
		assert(CombatConfig.batRange >= swing.arc.radius + 1.5)
	end
end)

test("ritmo da esteira: níveis, tempo e erros", function()
	local function play(hit)
		local meter, seconds = 0, 0
		while RhythmMath.multiplier(meter) < 5 do
			seconds += RhythmMath.interval(meter)
			meter = RhythmMath.apply(meter, hit)
			assert(seconds < 60)
		end
		return seconds
	end
	local perfect, good = play("perfect"), play("good")
	assert(perfect > 25 and perfect < 32 and good > perfect and good < 42)
	assert(RhythmMath.multiplier(0) == 1 and RhythmMath.multiplier(1) == 5)
	assert(RhythmMath.apply(0, "miss") == 0 and RhythmMath.apply(1, "perfect") == 1)
	-- O automático nunca rende mais que jogar bem.
	assert(RhythmConfig.autoMultiplier >= 1 and RhythmConfig.autoMultiplier < 5)
	-- Um erro no topo não tira mais que um nível.
	assert(RhythmMath.level(RhythmMath.apply(1, "miss")) >= #RhythmConfig.levels - 1)
	assert(RhythmMath.judge(0.05) == "perfect" and RhythmMath.judge(-0.15) == "good" and RhythmMath.judge(0.2) == nil)
	-- Dois tênis nunca aceitam o mesmo toque.
	assert(RhythmConfig.interval.fast > RhythmConfig.goodSeconds * 2)
end)

test("Cervo Celestial: exclusivo, com a renda e a Velocidade anunciadas", function()
	for _, creature in CreatureConfig do
		if creature.id == "cervo_celestial" then
			assert(Formulas.isExclusive(creature.id))
			assert(Formulas.incomePerSecond(creature.regionId, creature.rarity, "Nenhum", creature.exclusiveQuality) == 750)
			assert(math.abs(Formulas.speedMultiplier(750) - 2.4) < 1e-6)
			return
		end
	end
	error("falta o cervo em CreatureConfig")
end)

test("troca: limites da configuração", function()
	assert(TradeConfig.maxOffer == 6 and TradeConfig.countdownSeconds == 5 and TradeConfig.regionsAhead == 1)
end)

test("polir: sobe um nível de cada vez até o último e nunca muda o resto", function()
	local creature = { kind = "creature", id = "a", creatureId = "lobo", regionId = 1, rarity = "Comum", modifier = "Dourado", quality = "Normal", slot = 2 }
	local steps, last = 0, 0
	while true do
		local result, price = Formulas.polish(creature)
		if not result then
			break
		end
		assert(price > last and result.polished and result.id == "a" and result.slot == 2 and result.modifier == "Dourado")
		assert(
			Formulas.incomePerSecond(1, "Comum", "Nenhum", result.quality) > Formulas.incomePerSecond(1, "Comum", "Nenhum", creature.quality)
		)
		creature, last, steps = result, price, steps + 1
	end
	assert(steps == #EggConfig.qualities - 1 and creature.quality == EggConfig.qualities[#EggConfig.qualities].id)
	assert(Formulas.polish({ creatureId = "thunderbird", quality = "Normal" }) == nil)
end)

test("acelerar ovo: mais tempo custa mais, e nunca menos que o mínimo", function()
	local last = 0
	for _, seconds in { 1, 60, 600, 3600, 3 * 3600 } do
		local price = Formulas.hurryPrice(seconds)
		assert(price >= last and price >= 2, tostring(price))
		last = price
	end
	assert(last > 100 and last < 200, tostring(last))
end)

test("pacote da região: um por região, da mais distante para a primeira", function()
	assert(Formulas.nextRegionPack({}, 3) == 3)
	assert(Formulas.nextRegionPack({ ["3"] = true }, 3) == 2)
	assert(Formulas.nextRegionPack({ ["1"] = true, ["2"] = true, ["3"] = true }, 3) == nil)
	assert(#StoreConfig.regionPack.diamonds == #RegionConfig)
	local weak, strong = Formulas.regionPack(3, 0, 0, 1, 1), Formulas.regionPack(3, 1e9, 1e9, 1, 1)
	assert(weak.money > 0 and weak.velocidade > 0 and strong.money > weak.money)
	assert(Formulas.regionPack(3, 0, 0, 2, 1).money == weak.money * 2)
end)

test("festa do servidor soma com o 2x do jogador", function()
	local party = { endsAt = 100, giverId = 1, giverName = "a" }
	assert(Formulas.boostMultiplier(nil, nil, 50) == 1 and Formulas.boostMultiplier(100, nil, 50) == 2)
	assert(Formulas.boostMultiplier(nil, party, 50) == 2 and Formulas.boostMultiplier(100, party, 50) == 3)
	assert(Formulas.boostMultiplier(100, party, 100) == 1)
end)

test("ovo de presente: só um dia depois de começar, com raridade e modificador que existem", function()
	local start = 1000
	near(GiftConfig.waitSeconds, 24 * 3600)
	near(Formulas.giftSecondsLeft(start, start), GiftConfig.waitSeconds)
	near(Formulas.giftSecondsLeft(start, start + GiftConfig.waitSeconds - 1), 1)
	near(Formulas.giftSecondsLeft(start, start + GiftConfig.waitSeconds), 0)
	near(Formulas.giftSecondsLeft(start, start + 30 * GiftConfig.waitSeconds), 0)
	assert(Format.duration(Formulas.giftSecondsLeft(start, start)) == "24:00:00")
	for regionId in RegionConfig do
		assert(Formulas.hatchSeconds(regionId, GiftConfig.rarity, GiftConfig.modifier) > 0)
	end
end)

test("tutorial: todo passo numerado tem texto, e só o de recuperar o ovo fica sem número", function()
	local count = 0
	for _ in TutorialConfig.texts do
		count += 1
	end
	for _, step in TutorialConfig.order do
		assert(TutorialConfig.texts[step], step)
	end
	assert(count == #TutorialConfig.order + 1 and not table.find(TutorialConfig.order, "recover"))
end)

print(`{passed} passaram, {failed} falharam`)
if failed > 0 then
	error("há testes falhando")
end
