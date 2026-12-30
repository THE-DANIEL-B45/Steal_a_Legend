--!strict
-- Liga um pedido do cliente. Um erro no servidor vira resposta genérica, nunca erro no cliente.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)

local function bindRemote(name: string, handler: (player: Player, ...any) -> Types.Result)
	Remotes.func(name).OnServerInvoke = function(player: Player, ...: any): Types.Result
		local ok, result = pcall(handler, player, ...)
		if ok then
			return result
		end
		warn(`[{name}] {result}`)
		return { ok = false, message = "Something went wrong. Try again." }
	end
end

return bindRemote
