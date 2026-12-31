--!strict
-- Mostra o passo atual do tutorial: o cartão no canto esquerdo e o caminho até o destino (World/TutorialTrail).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TutorialConfig = require(ReplicatedStorage.Shared.Config.TutorialConfig)
local TutorialTrailConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("TutorialTrailConfig"))

local World = script.Parent.Parent:WaitForChild("World")
local EffectParts = require(World:WaitForChild("EffectParts"))
local Entrance = require(World:WaitForChild("Entrance"))
local FollowHint = require(World:WaitForChild("FollowHint"))
local HatchShow = require(World:WaitForChild("HatchShow"))
local TutorialTrail = require(World:WaitForChild("TutorialTrail"))
local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local Hud = require(script.Parent.Hud)
local Icons = require(script.Parent:WaitForChild("Icons"))
local Toast = require(script.Parent.Toast)

local Tutorial = {}

local numbers: { [string]: number } = {}
for index, step in TutorialConfig.order do
	numbers[step] = index
end
numbers.recover = numbers.escape -- pegar o ovo que caiu faz parte da fuga

-- O pin é só para quando a tarefa é chegar a um lugar.
local ICONS: { [string]: string } = {
	steal = Icons.objective,
	escape = Icons.objective,
	recover = Icons.sadEgg,
	place = Icons.egg,
	hatch = Icons.crackedEgg,
	follow = Icons.creatures,
	collect = Icons.money,
	upgrade = Icons.upgrade,
	train = Icons.velocidade,
}

local shownStep = ""
local shown = 0 -- número do passo na tela; 0 = nenhum ainda
local lastTarget: Vector3?
local latest = 0 -- conta os avisos do servidor: só o último vale

local function apply(step: string, target: Vector3?)
	local done = step == "done"
	local number = if done then #TutorialConfig.order + 1 else numbers[step]
	if shown > 0 and number > shown then
		GameSounds.play(if done then "rhythmLevel" else "claim")
		if lastTarget then
			EffectParts.burst(lastTarget + Vector3.yAxis * 2, TutorialTrailConfig.normal.color, 40, 9)
		end
	end
	if shownStep == "follow" and number > shown then
		Toast.show(TutorialConfig.followDone, "creature")
	end
	shown, shownStep, lastTarget = number, step, target
	FollowHint.set(if step == "follow" then target else nil)
	Hud.setObjective(if done
		then nil
		else { icon = ICONS[step], text = TutorialConfig.texts[step], note = `{number}/{#TutorialConfig.order}` })
	TutorialTrail.set(target, step == "escape" or step == "recover", step == "follow")
	if done then
		Toast.show("Tutorial complete! It's up to you now.", "done")
	end
end

function Tutorial.start()
	TutorialTrail.start()
	FollowHint.start()
end

-- O servidor também chama quando só o destino muda, e o passo pode voltar atrás.
-- A cena de entrada e o ovo rachando vêm antes: o passo novo só aparece depois deles.
function Tutorial.show(step: string, target: Vector3?)
	latest += 1
	local ticket = latest
	task.spawn(function()
		while Entrance.isPlaying() or HatchShow.isPlaying() do
			task.wait(0.1)
		end
		if ticket == latest then
			apply(step, target)
		end
	end)
end

return Tutorial
