--!strict
-- Contador e avisos dos eventos sorteados. Com a Medusa, quem mostra o contador é BossEvent.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EventConfig = require(Shared.Config.EventConfig)
local Format = require(Shared.Format)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local Toast = require(script.Parent.Toast)

local MESSAGES = {
	fury = "Fúria dos Deuses! Desvie dos raios no corredor. Os ovos dos ninhos subiram 1 raridade!",
	eclipse = "Eclipse! Cuidado com os olhos vermelhos. Os ovos dos ninhos subiram 1 modificador!",
}

local EventBanner = {}

local status: Types.EventStatus?

local function getName(id: string): string
	for _, event in EventConfig.events do
		if event.id == id then
			return event.name
		end
	end
	return id
end

function EventBanner.set(new: Types.EventStatus)
	status = new
	if new.active and MESSAGES[new.id] then
		Toast.show(MESSAGES[new.id])
	end
	EventBanner.tick()
end

function EventBanner.tick()
	if not status or status.id == "medusa" then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local left = math.max(0, (status.endsAt or status.startsAt) - now)
	local name = getName(status.id)
	if status.active then
		Hud.setEvent(`{name}: {Format.duration(left)}`, true)
	else
		Hud.setEvent(`{name} em {Format.duration(left)}`, left <= EventConfig.warningSeconds)
	end
end

return EventBanner
