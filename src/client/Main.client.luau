--!strict
-- Único script do cliente: monta as telas e entrega a elas o que o servidor avisa.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local UI = script.Parent:WaitForChild("UI")
local Bubble = require(UI.Bubble)
local HatchPopup = require(UI.HatchPopup)
local Hud = require(UI.Hud)
local Inventory = require(UI.Inventory)
local Odds = require(UI.Odds)
local Toast = require(UI.Toast)

local TICK_SECONDS = 0.25

Toast.start()
Inventory.start()
Odds.start()
HatchPopup.start()
Bubble.start()
Hud.start(Inventory.open, Odds.open)

-- Avisos enviados antes desta linha ficam guardados até a conexão.
Remotes.event("StateChanged").OnClientEvent:Connect(function(state)
	Hud.update(state)
	Inventory.update(state)
	Bubble.update(state)
end)
Remotes.event("NightChanged").OnClientEvent:Connect(Hud.setNight)
Remotes.event("ChaseChanged").OnClientEvent:Connect(Hud.setChase)
Remotes.event("EggHatched").OnClientEvent:Connect(HatchPopup.show)
Remotes.event("BubbleSpawned").OnClientEvent:Connect(Bubble.spawned)
Remotes.event("Notify").OnClientEvent:Connect(Toast.show)

print("[Cliente] iniciado")

-- Contadores de tempo de todas as telas.
while true do
	Hud.tick()
	Inventory.tick()
	Bubble.tick()
	task.wait(TICK_SECONDS)
end
