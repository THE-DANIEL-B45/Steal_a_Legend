--!strict
-- Faz um pedido ao servidor e mostra o motivo quando ele é recusado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)

local Toast = require(script.Parent.Toast)

local function request(name: string, ...: any): boolean
	local ok, result = pcall(function(...): Types.Result
		return Remotes.func(name):InvokeServer(...)
	end, ...)
	if not ok then
		Toast.show("Não foi possível falar com o servidor. Tente de novo.")
		return false
	end
	if not result.ok and result.message then
		Toast.show(result.message)
	end
	return result.ok
end

return request
