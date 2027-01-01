--!strict
-- Sorteia o próximo evento, espera o tempo dele, faz acontecer e, quando acaba, sorteia outro.
-- Os que mudam o mapa começam com uma cena, que o cliente desenha (client/World/EventScene), com o corredor fechado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EventConfig = require(Shared.Config.EventConfig)
local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)
local Lightning = require(script.Parent.Lightning)
local Vampires = require(script.Parent.Vampires)

local TICK_SECONDS = 0.25

local EventService = {}

local services: Contracts.Services
local status: Types.EventStatus
local running = false -- desde a cena de abertura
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
		Vampires.run(services, status.endsAt :: number)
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

local function open(id: string, seconds: number)
	local now = Workspace:GetServerTimeNow()
	status = { id = id, active = false, startsAt = now + seconds, sceneAt = now }
	Remotes.event("EventChanged"):FireAllClients(status)
	services.NightService.holdCorridor(status.startsAt, status.startsAt + (SECONDS[id] or 0))
	task.wait(status.startsAt - Workspace:GetServerTimeNow())
	services.NightService.releaseCorridor()
end

local function run()
	running = true
	local id = status.id
	local seconds = SECONDS[id]
	local sceneSeconds = EventConfig.sceneSeconds[id]
	if sceneSeconds then
		open(id, sceneSeconds)
	end
	status = {
		id = id,
		active = true,
		startsAt = status.startsAt,
		endsAt = if seconds then Workspace:GetServerTimeNow() + seconds else nil,
	}
	Remotes.event("EventChanged"):FireAllClients(status)
	if sceneSeconds then
		-- Os ovos renasceram na cena (NightService.holdCorridor).
		task.delay(EventConfig.renewedSeconds, function()
			Remotes.event("EggsRenewed"):FireAllClients(services.EggService.getModifiedEggs())
		end)
	end
	-- Um erro em um evento não pode parar os próximos.
	local ok, message = pcall(RUN[id])
	if not ok then
		warn(`[EventService] {id} interrompido: {message}`)
	end
	services.EggService.setRaise(nil)
	running = false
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
			-- A cena não começa de noite: espera o corredor reabrir.
			local waits = EventConfig.sceneSeconds[status.id] and services.NightService.isNight()
			if Workspace:GetServerTimeNow() >= status.startsAt and not waits then
				run()
			end
		end
	end)
end

function EventService.playerReady(player: Player)
	Remotes.event("EventChanged"):FireClient(player, status)
end

-- Há um evento acontecendo, ou um começa em menos de `seconds`.
function EventService.isNear(seconds: number): boolean
	return running or status.startsAt - Workspace:GetServerTimeNow() < seconds
end

-- Troca o próximo evento. Não interrompe um que já começou.
function EventService.startIn(id: string, seconds: number)
	assert(RUN[id], `evento desconhecido: {id}`)
	if not running then
		schedule(id, seconds)
	end
end

return EventService
