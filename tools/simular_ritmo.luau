-- Simula partidas para conferir o ritmo do jogo, com as fórmulas e configurações de verdade. Não faz parte do jogo.
-- Uso: luau tools/simular_ritmo.luau
-- É uma estimativa: não conta noites, eventos no corredor, trocas, fusão, amigos nem compras com Robux.
local EconomyConfig = require("../src/shared/Config/EconomyConfig")
local CrateConfig = require("../src/shared/Config/CrateConfig")
local EggConfig = require("../src/shared/Config/EggConfig")
local Formulas = require("../src/shared/Formulas")
local RebirthConfig = require("../src/shared/Config/RebirthConfig")
local RegionConfig = require("../src/shared/Config/RegionConfig")
local SpeedConfig = require("../src/shared/Config/SpeedConfig")
local WorldConfig = require("../src/shared/Config/WorldConfig")

-- Do começo da região ao ovo mais perto, e os 30 studs que a zona segura ganhou entre o templo e a linha.
local EGG_DISTANCE = WorldConfig.guardianOffsetInRegion - WorldConfig.eggRadius + 30

local GAMES, HOURS = 41, 8
local LAST = #RegionConfig

-- escape: fugas que dão certo; active: parte do tempo jogando; rhythm: média do multiplicador do jogo de ritmo;
-- extra: segundos a mais por ovo, para andar até ele, pegar, colocar no slot e ver a revelação.
local PLAYERS = {
	{ name = "Criança casual", escape = 0.55, active = 0.6, rhythm = 1.1, extra = 45 },
	{ name = "Ativo, sem jogo de ritmo", escape = 0.8, active = 1, rhythm = 1, extra = 30 },
	{ name = "Ativo, ritmo médio (2x)", escape = 0.8, active = 0.9, rhythm = 2, extra = 30 },
	{ name = "Muito bom (4x)", escape = 0.95, active = 1, rhythm = 4, extra = 22 },
}

local function run(player, seed)
	math.randomseed(seed)
	local money, velocidade, slotCount, level, rebirths, luck = 0, 5, EconomyConfig.startSlots, 1, 0, 0
	local creatures, eggs, found = {}, {}, {} -- creatures: da maior renda para a menor
	local boostUntil, pet = 0, 1
	local reached, marks, visible = { 0 }, { { 0, "início" } }, { 0 }
	local at60, trainSeconds, stealSeconds, fullSeconds, idle = nil, {}, {}, {}, {}
	local bestIncome = 0
	for region = 1, LAST do
		trainSeconds[region], stealSeconds[region], fullSeconds[region], idle[region] = 0, 0, 0, 0
	end

	local function multipliers()
		return Formulas.rebirthMultipliers(rebirths)
	end
	local function baseIncome()
		local total = 0
		for index = 1, math.min(slotCount - #eggs, #creatures) do
			total += creatures[index].income
		end
		return total
	end
	local function income()
		local moneyMultiplier = multipliers()
		return baseIncome() * moneyMultiplier
	end
	local function gain()
		local _, treadmill = multipliers()
		return SpeedConfig.treadmillLevels[level].gainPerSecond * treadmill
	end
	local function region()
		local best = 1
		for id, entry in RegionConfig do
			if velocidade * pet >= entry.requirement then
				best = id
			end
		end
		return best
	end
	local function add(regionId, rarity, modifier, quality)
		local id = Formulas.rollCreature(regionId, rarity, math.random())
		table.insert(creatures, { region = regionId, income = Formulas.incomePerSecond(regionId, rarity, modifier, quality) })
		table.sort(creatures, function(a, b)
			return a.income > b.income
		end)
		while #creatures > 14 do
			table.remove(creatures)
		end
		pet = math.max(pet, Formulas.speedMultiplier(Formulas.incomePerSecond(regionId, rarity, modifier, quality)))
		local isNew = not found[id]
		if isNew then
			found[id] = true
			money += Formulas.moneyReward(income(), 15)
		end
		return isNew
	end
	local function mark(t, text)
		table.insert(marks, { t, text })
		table.insert(visible, t)
	end
	local function farthest()
		local far = 1
		for _, creature in creatures do
			far = math.max(far, creature.region)
		end
		return far
	end

	local nests, task, busy, target = {}, nil, 0, nil
	local current = 1
	for t = 1, HOURS * 3600 do
		local boost = if t < boostUntil then 2 else 1
		money += income() * boost
		-- Prêmios: Diário (1º dia), por tempo de jogo, Medusa a cada 27 min em média e caixotes.
		if t == 120 then money += Formulas.moneyReward(income(), 180) end
		if t == 60 then money += Formulas.moneyReward(income(), 20) end
		if t == 180 then velocidade += gain() * 60 end
		if t == 300 then money += Formulas.moneyReward(income(), 60) end
		if t == 600 then add(farthest(), "Épico", "Nenhum", Formulas.rollQuality(math.random(), false)) end
		if t == 1200 then money += Formulas.moneyReward(income(), 180) end
		if t == 1800 then boostUntil = t + 600 end
		if t % 1620 == 0 then
			money += Formulas.moneyReward(income(), 140)
			velocidade += gain() * 140
		end
		if t > 300 and t % 150 == 0 and math.random() < player.active then
			local moneyMultiplier, treadmill = multipliers()
			local crateIncome, crateGain = Formulas.crateGains(farthest())
			if math.random() < CrateConfig.moneyChance then
				money += crateIncome * CrateConfig.rewardSeconds * moneyMultiplier
			else
				velocidade += crateGain * CrateConfig.rewardSeconds * treadmill
			end
		end
		-- Noite: ovos novos. Metade fica para os outros jogadores.
		if t % 300 == 1 then
			nests = {}
			for id in RegionConfig do
				local list = {}
				for _ = 1, 3 do
					table.insert(list, { region = id, rarity = Formulas.rollRarity(math.random()), modifier = Formulas.rollModifier(math.random()) })
				end
				nests[id] = list
			end
		end
		for index = #eggs, 1, -1 do
			local egg = eggs[index]
			if t >= egg.at then
				table.remove(eggs, index)
				luck += 1
				local lucky = Formulas.isLucky(luck)
				luck = if lucky then 0 else luck
				local rarity = Formulas.rollContents({ regionId = egg.region, rarity = egg.rarity }, math.random())
				if add(egg.region, rarity, egg.modifier, Formulas.rollQuality(math.random(), lucky)) then
					table.insert(visible, t) -- criatura nova no Índice
				end
			end
		end
		-- Renda 10% maior que o recorde: o jogador vê que melhorou.
		if income() > bestIncome * 1.1 then
			bestIncome = income()
			table.insert(visible, t)
		end
		-- Compra sempre o mais barato entre slots, esteira e rebirth.
		while true do
			local options = {}
			local slot = Formulas.nextSlotUpgrade(slotCount)
			local treadmill = SpeedConfig.treadmillLevels[level + 1]
			local rebirth = RebirthConfig.rebirths[rebirths + 1]
			if slot then table.insert(options, { slot.price, "slot" }) end
			if treadmill then table.insert(options, { treadmill.price, "treadmill" }) end
			if rebirth then table.insert(options, { rebirth.price, "rebirth" }) end
			table.sort(options, function(a, b) return a[1] < b[1] end)
			local option = options[1]
			if not option or money < option[1] then break end
			money -= option[1]
			if option[2] == "slot" then
				slotCount = (slot :: any).slots
				mark(t, `{slotCount} slots`)
			elseif option[2] == "treadmill" then
				level += 1
				mark(t, `esteira {level}`)
			else
				rebirths += 1
				money, velocidade, level, task, busy = 0, 5, 1, nil, 0
				mark(t, `rebirth {rebirths}`)
			end
		end

		local now = region()
		if now > current then
			for id = current + 1, now do
				reached[id] = t
				mark(t, `região {id}`)
			end
			current = now
		end
		if t == 3600 then at60 = current end
		if #eggs >= slotCount - 1 then fullSeconds[current] += 1 end

		if busy > 0 then
			busy -= 1
			if task == "train" then
				velocidade += gain() * player.rhythm * boost
				trainSeconds[current] += 1
			elseif task == "steal" then
				stealSeconds[current] += 1
				if busy == 0 and target and math.random() < player.escape then
					target.at = t + Formulas.hatchSeconds(target.region, target.rarity, target.modifier)
					if #eggs < slotCount then
						table.insert(eggs, target)
					end
				end
			else
				idle[current] += 1
			end
		elseif math.random() > player.active then
			task, busy = "idle", 15
		else
			-- O ovo de maior valor entre os que dá para roubar, se for melhor que a pior criatura dos slots.
			local worst = if #creatures + #eggs < slotCount then 0 else (creatures[math.max(1, slotCount - #eggs)] or { income = 0 }).income
			local best, bestValue, bestList, bestIndex = nil, worst, nil, 0
			if #eggs < slotCount - 1 or (#creatures == 0 and #eggs < slotCount) then
				for id = 1, now do
					for index, egg in nests[id] do
						local value = Formulas.incomePerSecond(id, egg.rarity, egg.modifier, "Normal") * 1.3
						if value > bestValue then
							best, bestValue, bestList, bestIndex = egg, value, nests[id], index
						end
					end
				end
			end
			if best then
				table.remove(bestList, bestIndex)
				target, task = best, "steal"
				busy = math.ceil(2 * ((best.region - 1) * WorldConfig.regionLength + EGG_DISTANCE) / Formulas.walkSpeed(velocidade) + player.extra)
			else
				task, busy = "train", 15
			end
		end
	end
	return {
		reached = reached, marks = marks, visible = visible, at60 = at60,
		train = trainSeconds, steal = stealSeconds, full = fullSeconds, rebirths = rebirths,
	}
end

local function median(list)
	table.sort(list)
	return list[(#list + 1) // 2]
end

-- Maior espera sem nada entre `from` e `to`, em segundos, e onde ela acontece.
local function longestGap(times, from, to)
	local previous, longest, at = from, 0, from
	for _, t in times do
		if t > from and t <= to then
			if t - previous > longest then
				longest, at = t - previous, previous
			end
			previous = t
		end
	end
	if to - previous > longest then
		longest, at = to - previous, previous
	end
	return longest, at
end

for _, player in PLAYERS do
	local games = {}
	for seed = 1, GAMES do
		games[seed] = run(player, seed)
	end
	print(`\n== {player.name}`)
	local at60 = {}
	for _, game in games do table.insert(at60, game.at60) end
	print(`região aos 60 min: {median(at60)}`)
	for region = 1, LAST do
		local starts, stays, big, small, train, steal, full = {}, {}, {}, {}, {}, {}, {}
		local missing = 0
		for _, game in games do
			local start = game.reached[region]
			if not start then
				missing += 1
				continue
			end
			local finish = game.reached[region + 1] or HOURS * 3600
			if region == LAST then finish = math.min(start + 3600, HOURS * 3600) end
			local bigTimes = {}
			for _, entry in game.marks do table.insert(bigTimes, entry[1]) end
			table.insert(starts, start / 60)
			table.insert(stays, (finish - start) / 60)
			table.insert(big, longestGap(bigTimes, start, finish) / 60)
			table.insert(small, longestGap(game.visible, start, finish) / 60)
			-- Na última região, a espera é a da primeira hora e as partes são do resto da partida.
			local total = math.max(1, (if region == LAST then HOURS * 3600 else finish) - start)
			table.insert(train, game.train[region] / total)
			table.insert(steal, game.steal[region] / total)
			table.insert(full, game.full[region] / total)
		end
		if missing > GAMES / 2 then
			print(`região {region}: não chega em {HOURS} h`)
		else
			print(string.format(
				"região %d: chega %5.0f min | fica %5.1f min | maior espera: por conquista %4.1f, por qualquer progresso %4.1f | treina %2.0f%%, rouba %2.0f%%, slots só com ovos %2.0f%%",
				region, median(starts), median(stays), median(big), median(small), median(train) * 100, median(steal) * 100, median(full) * 100
			))
		end
	end
	-- Uma partida típica, passo a passo: a de chegada à última região mais perto da mediana.
	table.sort(games, function(a, b)
		return (a.reached[LAST] or 1e9) < (b.reached[LAST] or 1e9)
	end)
	local line = {}
	for _, entry in games[(GAMES + 1) // 2].marks do
		table.insert(line, string.format("%.0f %s", entry[1] / 60, entry[2]))
	end
	print("partida típica: " .. table.concat(line, " · "))
end
