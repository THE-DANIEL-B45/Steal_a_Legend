--!strict
-- Contagem sonora dos últimos segundos antes da noite e dos eventos do mapa, e o som de quando anoitece.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SoundConfig = require(Shared:WaitForChild("Config"):WaitForChild("SoundConfig"))
local Types = require(Shared.Types)

local GameSounds = require(script.Parent:WaitForChild("GameSounds"))

type Target = { at: number, last: number? } -- `at`: Workspace:GetServerTimeNow(); `last`: último segundo que tocou

local Countdown = {}

local targets: { [string]: Target } = {}
local wasNight: boolean?
local fighting = false -- na arena, nem a noite nem os eventos alcançam o jogador

local function setTarget(name: string, at: number?)
	local old = targets[name]
	if not at then
		targets[name] = nil
	elseif not old or old.at ~= at then
		targets[name] = { at = at }
	end
end

function Countdown.start()
	RunService.Heartbeat:Connect(function()
		for _, target in targets do
			local second = math.ceil(target.at - Workspace:GetServerTimeNow())
			if second >= 1 and second <= SoundConfig.countdownSeconds and second ~= target.last then
				target.last = second
				if not fighting then
					-- Um tom para a primeira parte, outro para a final e o mais agudo no último segundo.
					local progress = if second == 1 then 1 elseif second <= SoundConfig.countdownSeconds / 2 then 0.5 else 0
					GameSounds.play("countdown", progress)
				end
			end
		end
	end)
end

function Countdown.setNight(night: boolean, changesAt: number)
	setTarget("night", if night then nil else changesAt)
	-- Quem entra no jogo no meio da noite não ouve.
	if night and wasNight == false and not fighting then
		GameSounds.play("nightfall")
	end
	wasNight = night
end

-- A Medusa não afeta o mapa, então não tem contagem.
function Countdown.setEvent(status: Types.EventStatus)
	setTarget("event", if status.active or status.sceneAt or status.id == "medusa" then nil else status.startsAt)
end

function Countdown.setFight(fight: Types.BossFight?)
	fighting = fight ~= nil
end

return Countdown
