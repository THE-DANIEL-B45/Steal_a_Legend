--!strict
-- O ovo racha, de um jeito para cada raridade (Acts), antes de a criatura sair. Só quem chocou vê; é só visual.
-- `new` põe a cópia do ovo no slot, inteira; `play` a quebra.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EggOpenConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EggOpenConfig"))

local Acts = require(script.Parent:WaitForChild("Acts"))
local EggCopy = require(script.Parent:WaitForChild("EggCopy"))
local OpeningFx = require(script.Parent:WaitForChild("OpeningFx"))

export type Copy = Acts.Copy

local EggOpening = {}

EggOpening.new = EggCopy.new

-- Segura até a criatura poder sair. false se foi interrompida: aí tudo já sumiu.
-- Depois de abrir, os pedaços e os efeitos terminam sozinhos.
function EggOpening.play(copy: Copy, rarity: string, isCancelled: () -> boolean): boolean
	local fx = OpeningFx.new()
	local connection: RBXScriptConnection
	connection = RunService.PreRender:Connect(function(dt)
		local busy = fx:step(dt)
		if not copy:draw(dt) and not busy then
			connection:Disconnect()
			copy:destroy()
			fx:destroy()
		end
	end)

	local opened, problem = false, nil :: any
	local thread = task.spawn(function()
		local ok, message = pcall(Acts[rarity], { copy = copy, fx = fx, act = EggOpenConfig.acts[rarity] })
		opened, problem = ok, not ok and message
	end)
	while not opened and not problem do
		if isCancelled() then
			break
		end
		RunService.RenderStepped:Wait()
	end
	if opened then
		return true
	end
	if problem then
		warn(`[EggOpening] {problem}`) -- a criatura sai mesmo assim
	else
		task.cancel(thread)
	end
	connection:Disconnect()
	copy:destroy()
	fx:destroy()
	return problem ~= nil
end

return EggOpening
