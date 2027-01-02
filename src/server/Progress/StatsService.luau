--!strict
-- Único lugar que fala com o painel de estatísticas do Creator Hub: economia, funis e tempo até cada região.
-- O Roblox só registra os eventos do jogo publicado. Único dono de playSeconds.
local AnalyticsService = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local StatsConfig = require(Shared.Config.StatsConfig)
local TutorialConfig = require(Shared.Config.TutorialConfig)

local LOG_SIZE = 300 -- só no Studio, para os testes

type Batch = { currency: string, flow: StatsConfig.Flow, sku: string, amount: number }
type State = {
	countedAt: number, -- os.clock() até onde playSeconds já foi somado
	tutorialStep: number, -- o mais distante já enviado nesta visita
	batches: { [string]: Batch },
}

local StatsService = {}

local services: Contracts.Services
local states: { [Player]: State } = {}
local log: { any } = {}

-- Uma estatística perdida nunca pode atrapalhar uma compra ou um prêmio.
local function send(method: string, player: Player, ...: any)
	if RunService:IsStudio() then
		table.insert(log, { method, ... })
		if #log > LOG_SIZE then
			table.remove(log, 1)
		end
	end
	local ok, message = pcall(function(...)
		(AnalyticsService :: any)[method](AnalyticsService, player, ...)
	end, ...)
	if not ok then
		warn(`[StatsService] {method}: {message}`)
	end
end

local function field(value: string): { [string]: string }
	return { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = value }
end

local function sendFlow(
	player: Player,
	flowType: Enum.AnalyticsEconomyFlowType,
	currency: string,
	amount: number,
	flow: StatsConfig.Flow,
	sku: string
)
	local data = services.DataService.get(player) :: any
	if data then
		local name = StatsConfig.currencies[currency]
		local region = field(`Regiao {data.regionReached}`)
		send("LogEconomyEvent", player, flowType, name, amount, data[currency], flow.transaction, sku, region)
	end
end

local function flush(player: Player, state: State)
	local batches = state.batches
	state.batches = {}
	for _, batch in batches do
		sendFlow(player, Enum.AnalyticsEconomyFlowType.Source, batch.currency, batch.amount, batch.flow, batch.sku)
	end
end

-- nil para quem já jogava antes de o tempo ser contado: os funis e os tempos dele sairiam errados.
local function countTime(player: Player, state: State): number?
	local now = os.clock()
	local elapsed = now - state.countedAt
	state.countedAt = now
	local data = services.DataService.get(player)
	if not data or not data.playSeconds then
		return nil
	end
	data.playSeconds += elapsed
	return data.playSeconds
end

local function sendTime(player: Player, seconds: number, place: string)
	send("LogCustomEvent", player, StatsConfig.timeEvent, math.round(seconds / 6) / 10, field(place))
end

local function sendRegionStep(player: Player, step: number, name: string)
	-- Um funil que só acontece uma vez: a sessão é o próprio jogador.
	send("LogFunnelStepEvent", player, StatsConfig.regionFunnel, tostring(player.UserId), step, name)
end

function StatsService.init(given: Contracts.Services)
	services = given
end

function StatsService.start()
	task.spawn(function()
		while true do
			task.wait(StatsConfig.flushSeconds)
			for player, state in states do
				countTime(player, state)
				flush(player, state)
			end
		end
	end)
end

function StatsService.playerReady(player: Player)
	states[player] = { countedAt = os.clock(), tutorialStep = 0, batches = {} }
end

function StatsService.playerRemoving(player: Player)
	local state = states[player]
	if state then
		states[player] = nil
		countTime(player, state)
		flush(player, state)
	end
end

-- Depois de somar. `detail` separa itens da mesma origem, como o dia do Diário.
function StatsService.earned(player: Player, currency: string, amount: number, source: string, detail: string?)
	local state, flow = states[player], StatsConfig.sources[source]
	if not flow then
		warn(`[StatsService] origem desconhecida: {source}`)
		return
	end
	if not state or amount <= 0 then
		return
	end
	local sku = if detail then `{flow.name} {detail}` else flow.name
	if not flow.batched then
		sendFlow(player, Enum.AnalyticsEconomyFlowType.Source, currency, amount, flow, sku)
		return
	end
	local key = `{currency} {sku}`
	local batch = state.batches[key]
	if batch then
		batch.amount += amount
	else
		state.batches[key] = { currency = currency, flow = flow, sku = sku, amount = amount }
	end
end

-- Depois de descontar.
function StatsService.spent(player: Player, currency: string, amount: number, sink: string, detail: string?)
	local flow = StatsConfig.sinks[sink]
	if not flow then
		warn(`[StatsService] gasto desconhecido: {sink}`)
		return
	end
	if states[player] and amount > 0 then
		local sku = if detail then `{flow.name} {detail}` else flow.name
		sendFlow(player, Enum.AnalyticsEconomyFlowType.Sink, currency, amount, flow, sku)
	end
end

-- Ao entrar no jogo e a cada mudança de passo. Voltar um passo, como ao derrubar o ovo, não conta.
function StatsService.tutorialChanged(player: Player, step: string)
	local state = states[player]
	local number = if step == "done" then #StatsConfig.tutorialSteps else table.find(TutorialConfig.order, step)
	if not state or not number or number <= state.tutorialStep then
		return
	end
	local seconds = countTime(player, state)
	if not seconds then
		return
	end
	state.tutorialStep = number
	send("LogOnboardingFunnelStepEvent", player, number, StatsConfig.tutorialSteps[number])
	if step == "done" then
		sendRegionStep(player, 1, StatsConfig.tutorialSteps[number])
		sendTime(player, seconds, "Fim do tutorial")
	end
end

-- Só na primeira vez que leva à base um ovo de uma região mais distante.
function StatsService.regionReached(player: Player, regionId: number)
	local state = states[player]
	local seconds = if state then countTime(player, state) else nil
	if seconds then
		sendRegionStep(player, regionId, `Regiao {regionId}`)
		sendTime(player, seconds, `Regiao {regionId}`)
	end
end

-- Só no Studio: o que teria sido enviado, do mais antigo ao mais novo.
function StatsService.getLogForTest(): { any }
	return log
end

return StatsService
