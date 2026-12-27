--!strict
-- Sorteia o próximo evento, espera o tempo dele, faz acontecer e, quando acaba, sorteia outro.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EventConfig = require(Shared.Config.EventConfig)
local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)
local Bats = require(script.Parent.Bats)
local Lightning = require(script.Parent.Lightning)

local TICK_SECONDS = 0.25

local EventService = {}

local services: Contracts.Services
local status: Types.EventStatus
local random = Random.new()

-- Cada uma só volta quando o evento acaba.
local RUN: { [string]: () -> () } = {
	medusa = function()
		services.BossService.run()
	end,
	fury = function()
		services.EggService.setRaise("rarity")
		Lightning.run(services, status.endsAt :: number)
	end,
	eclipse = function()
		services.EggService.setRaise("modifier")
		Bats.run(services, status.endsAt :: number)
	end,
}
local SECONDS: { [string]: number } = {
	fury = EventConfig.fury.seconds,
	eclipse = EventConfig.eclipse.seconds,
}

local function schedule(id: string, seconds: number)
	local startsAt = Workspace:GetServerTimeNow() + seconds
	status = { id = id, active = false, startsAt = startsAt }
	services.BossService.schedule(if id == "medusa" then startsAt else nil)
	Remotes.event("EventChanged"):FireAllClients(status)
end

local function chooseNext(previous: string?)
	local event = Formulas.pickEvent(previous, random:NextNumber())
	schedule(event.id, event.waitSeconds)
end

local function run()
	local id = status.id
	local seconds = SECONDS[id]
	status = {
		id = id,
		active = true,
		startsAt = status.startsAt,
		endsAt = if seconds then Workspace:GetServerTimeNow() + seconds else nil,
	}
	Remotes.event("EventChanged"):FireAllClients(status)
	-- Um erro em um evento não pode parar os próximos.
	local ok, message = pcall(RUN[id])
	if not ok then
		warn(`[EventService] {id} interrompido: {message}`)
	end
	services.EggService.setRaise(nil)
	chooseNext(id)
end

function EventService.init(given: Contracts.Services)
	services = given
end

function EventService.start()
	chooseNext(nil)
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			if Workspace:GetServerTimeNow() >= status.startsAt then
				run()
			end
		end
	end)
end

function EventService.playerReady(player: Player)
	Remotes.event("EventChanged"):FireClient(player, status)
end

-- Troca o próximo evento. Não interrompe um que já começou.
function EventService.startIn(id: string, seconds: number)
	assert(RUN[id], `evento desconhecido: {id}`)
	if not status.active then
		schedule(id, seconds)
	end
end

return EventService
