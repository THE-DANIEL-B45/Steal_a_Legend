--!strict
-- Único script do cliente: monta as telas e entrega a elas o que o servidor avisa.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local Bat = require(script.Parent:WaitForChild("Input"):WaitForChild("Bat"))
local BossView = require(script.Parent:WaitForChild("World"):WaitForChild("BossView"))
local Spectate = require(script.Parent.World:WaitForChild("Spectate"))
local Slingshot = require(script.Parent.Input:WaitForChild("Slingshot"))
local Followers = require(script.Parent:WaitForChild("World"):WaitForChild("Followers"))
local UI = script.Parent:WaitForChild("UI")
local BossEvent = require(UI.BossEvent)
local Bubble = require(UI.Bubble)
local Creatures = require(UI.Creatures)
local Daily = require(UI.Daily)
local EggPrompts = require(UI.EggPrompts)
local HatchPopup = require(UI.HatchPopup)
local Hud = require(UI.Hud)
local Index = require(UI.Index)
local OfflinePopup = require(UI.OfflinePopup)
local Odds = require(UI.Odds)
local Playtime = require(UI.Playtime)
local Shop = require(UI.Shop)
local SlotPrompts = require(UI.SlotPrompts)
local Toast = require(UI.Toast)
local Tutorial = require(UI.Tutorial)
local UpgradeSigns = require(UI.UpgradeSigns)

local TICK_SECONDS = 0.25

Toast.start()
Odds.start()
HatchPopup.start()
OfflinePopup.start()
Bubble.start()
Creatures.start()
Shop.start()
Index.start()
BossEvent.start()
local playtime = Playtime.create()
local daily = Daily.create()
UpgradeSigns.start()
Hud.start({
	{ text = playtime.title, open = playtime.open },
	{ text = daily.title, open = daily.open },
	{ text = "Criaturas", open = Creatures.open },
	{ text = Index.title, open = Index.open },
	{ text = "Chances", open = Odds.open },
	{ text = BossEvent.title, open = BossEvent.open },
})
Bat.start()
Followers.start()
Slingshot.start()
Spectate.start()
EggPrompts.start()

-- Avisos enviados antes desta linha ficam guardados até a conexão.
Remotes.event("StateChanged").OnClientEvent:Connect(function(state)
	Hud.update(state)
	EggPrompts.update(state)
	SlotPrompts.update(state)
	Creatures.update(state)
	Shop.update(state)
	Index.update(state)
	playtime.update(state)
	daily.update(state)
	OfflinePopup.update(state)
	UpgradeSigns.update(state)
	Bubble.update(state)
	BossEvent.update(state)
end)
Remotes.event("BossChanged").OnClientEvent:Connect(BossEvent.setStatus)
Remotes.event("BossFight").OnClientEvent:Connect(function(fight)
	BossEvent.setFight(fight)
	Spectate.setFight(fight)
	Slingshot.setFight(fight)
	BossView.setFight(fight)
end)
Remotes.event("BossAttack").OnClientEvent:Connect(function(attack)
	BossEvent.showAttack(attack)
	BossView.attack(attack)
end)
Remotes.event("BossShot").OnClientEvent:Connect(Slingshot.showShot)
Remotes.event("BossEnded").OnClientEvent:Connect(BossEvent.showResult)
Remotes.event("NightChanged").OnClientEvent:Connect(Hud.setNight)
Remotes.event("ChaseChanged").OnClientEvent:Connect(Hud.setChase)
Remotes.event("EggHatched").OnClientEvent:Connect(HatchPopup.show)
Remotes.event("BubbleSpawned").OnClientEvent:Connect(Bubble.spawned)
Remotes.event("Notify").OnClientEvent:Connect(Toast.show)
Remotes.event("TutorialChanged").OnClientEvent:Connect(Tutorial.show)

print("[Cliente] iniciado")

-- Contadores de tempo de todas as telas.
while true do
	Hud.tick()
	SlotPrompts.tick()
	Creatures.tick()
	UpgradeSigns.tick()
	Bubble.tick()
	Tutorial.tick()
	playtime.tick()
	daily.tick()
	BossEvent.tick()
	Spectate.tick()
	task.wait(TICK_SECONDS)
end
