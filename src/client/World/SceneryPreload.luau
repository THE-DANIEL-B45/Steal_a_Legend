--!strict
-- Baixa antes o próximo templo e a próxima esteira do jogador, para a compra não mostrar um modelo ainda cinza.
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared:WaitForChild("Config"):WaitForChild("EconomyConfig"))
local Types = require(Shared:WaitForChild("Types"))

local SceneryPreload = {}

local requested: { [string]: boolean } = {}

local function preload(name: string)
	if requested[name] then
		return
	end
	requested[name] = true
	task.spawn(function()
		local models = ReplicatedStorage:WaitForChild("SceneryModels", 30)
		local model = models and models:FindFirstChild(name) -- falta no último nível
		if model then
			ContentProvider:PreloadAsync({ model })
		end
	end)
end

function SceneryPreload.update(state: Types.PlayerState)
	local nextStage = 2
	for index, upgrade in EconomyConfig.slotUpgrades do
		if state.slotCount >= upgrade.slots then
			nextStage = index + 2
		end
	end
	preload(`templo{nextStage}`)
	preload(`esteira{state.treadmillLevel + 1}`)
end

return SceneryPreload
