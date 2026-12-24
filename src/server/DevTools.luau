--!strict
-- Atalhos de teste, criados só no Studio. Uso: ServerStorage.Dev:Invoke("comando", ...)
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local DevTools = {}

function DevTools.create(services: { [string]: any })
	if not RunService:IsStudio() then
		return
	end

	local commands = {}

	-- Chama qualquer função pública: ("call", "EconomyService", "addMoney", player, 1000)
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

	function commands.setVelocidade(player: Player, value: number)
		services.DataService.get(player).velocidade = value
		services.DataService.markChanged(player)
	end

	local dev = Instance.new("BindableFunction")
	dev.Name = "Dev"
	dev.OnInvoke = function(command: string, ...: any): ...any
		return commands[command](...)
	end
	dev.Parent = ServerStorage
end

return DevTools
