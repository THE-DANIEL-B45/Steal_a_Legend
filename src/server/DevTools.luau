--!strict
-- Atalhos de teste, criados só no Studio. Uso: ServerStorage.Dev:Invoke("comando", ...)
-- Os do dia a dia estão explicados em Comandos_de_Teste.md.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local CreatureConfig = require(ReplicatedStorage.Shared.Config.CreatureConfig)
local Profile = require(script.Parent.Data.Profile)

local DevTools = {}

function DevTools.create(services: { [string]: any })
	if not RunService:IsStudio() then
		return
	end

	local commands = {}

	-- Chama qualquer função pública: ("call", "EconomyService", "addMoney", player, 1000, "test")
	function commands.call(service: string, name: string, ...: any): ...any
		return services[service][name](...)
	end

	-- Deixa prontos todos os ovos que estão chocando.
	function commands.hatchNow(player: Player)
		for _, item in services.DataService.get(player).items do
			if item.kind == "egg" and item.hatchAt then
				item.hatchAt = os.time()
			end
		end
		services.DataService.markChanged(player)
	end

	-- Abre na hora o ovo de um slot do templo, só ele.
	function commands.hatchSlot(player: Player, slot: number)
		for _, item in services.DataService.get(player).items do
			if item.kind == "egg" and item.slot == slot then
				item.hatchAt = os.time()
				services.TempleService.hatchReady(player, slot)
				return
			end
		end
		error(`não há ovo no slot {slot}`)
	end

	-- Soma ao que o jogador já tem.
	function commands.giveMoney(player: Player, amount: number)
		services.EconomyService.addMoney(player, amount, "test")
	end

	function commands.giveDiamonds(player: Player, amount: number)
		services.DiamondService.add(player, amount, "test")
	end

	function commands.giveVelocidade(player: Player, amount: number)
		services.SpeedService.addVelocidade(player, amount)
	end

	function commands.setVelocidade(player: Player, value: number)
		services.DataService.get(player).velocidade = value
		services.DataService.markChanged(player)
	end

	-- Troca um campo de PlayerData: ("setData", player, "tutorialStep", "done")
	function commands.setData(player: Player, key: string, value: any)
		local data = services.DataService.get(player)
		data[key] = value
		services.DataService.markChanged(player)
		if key == "rebirths" then
			services.CombatService.giveBat(player)
		end
	end

	-- Entra na mochila na próxima mudança de itens (addEgg, colocar, "Equipar melhores"...).
	function commands.addCreature(player: Player, creatureId: string, quality: string)
		for _, creature in CreatureConfig do
			if creature.id == creatureId then
				local id = HttpService:GenerateGUID(false)
				services.DataService.get(player).items[id] = {
					kind = "creature",
					id = id,
					creatureId = creatureId,
					regionId = creature.regionId,
					rarity = creature.rarity,
					modifier = "Nenhum",
					quality = quality,
				}
				services.DataService.markChanged(player)
				return id
			end
		end
		error(`criatura desconhecida: {creatureId}`)
	end

	-- Troca o progresso do jogador e o desconecta. Sem `saved`, volta ao zero.
	-- Com `saved` (cópia vinda de DataService.get), devolve o progresso guardado antes de um teste.
	function commands.resetData(player: Player, saved: any?)
		local data = services.DataService.get(player)
		table.clear(data)
		for key, value in saved or Profile.new() :: any do
			data[key] = value
		end
		player:Kick("Progresso trocado pelo comando de teste. Entre de novo.")
	end

	-- Liga ou desliga um passe só nesta visita: ("setPass", player, "vip", true)
	function commands.setPass(player: Player, key: string, owned: boolean)
		services.StoreService.setPassForTest(player, key, owned)
	end

	-- Entrega um produto da loja sem cobrar. O mesmo `purchaseId` nunca é entregue duas vezes.
	function commands.buyProduct(player: Player, key: string, purchaseId: string?)
		return services.StoreService.buyForTest(player, key, purchaseId or HttpService:GenerateGUID(false))
	end

	-- Cervo Celestial: "arrive" e "leave" começam as cenas; "waiting" recomeça a história; ("deer", player, "trial", 20) deixa 20 s de teste.
	function commands.deer(player: Player, stage: string, seconds: number?)
		services.DeerService.setForTest(player, stage, seconds)
	end

	-- Ovo de presente dos novatos: volta ao pedestal, com esses segundos de espera.
	function commands.gift(player: Player, secondsLeft: number)
		services.GiftService.setForTest(player, secondsLeft)
	end

	-- Baihu: tira o do jogador e devolve o círculo com as três tarefas.
	function commands.baihu(player: Player)
		services.BaihuService.resetForTest(player)
	end

	-- Antecipa a próxima troca entre dia e noite.
	function commands.nightIn(seconds: number)
		services.NightService.changeIn(seconds)
	end

	-- Troca o próximo evento: "medusa", "fury" ou "eclipse".
	function commands.eventIn(id: string, seconds: number)
		services.EventService.startIn(id, seconds)
	end

	function commands.bossIn(seconds: number)
		services.EventService.startIn("medusa", seconds)
	end

	local dev = Instance.new("BindableFunction")
	dev.Name = "Dev"
	dev.OnInvoke = function(command: string, ...: any): ...any
		return commands[command](...)
	end
	dev.Parent = ServerStorage
end

return DevTools
