--!strict
-- Único dono de velocidade, treadmillLevel e da bolha 2x. Também aplica o movimento real.
-- A Velocidade (atributo) nunca entra no WalkSpeed: ele só depende da criatura seguidora.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(Shared.Formulas)
local PlayerConfig = require(Shared.Config.PlayerConfig)
local Remotes = require(Shared.Remotes)
local SpeedConfig = require(Shared.Config.SpeedConfig)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.bindRemote)
local isStandingOn = require(script.Parent.isStandingOn)

local TICK_SECONDS = 0.25
local UPDATE_SECONDS = 1 -- entre envios da Velocidade ao cliente

-- Horários em Workspace:GetServerTimeNow(), porque o cliente recebe alguns deles.
type State = {
	steppedAt: number,
	sentAt: number,
	nextBubbleAt: number?, -- nil fora da esteira
	bubbleId: number,
	bubbleExpiresAt: number?, -- nil = nenhuma bolha para clicar
	bonusEndsAt: number,
	characterAdded: RBXScriptConnection,
}

local SpeedService = {}

local services: Contracts.Services
local states: { [Player]: State } = {}
local rng = Random.new()

local function step(player: Player, state: State)
	local now = Workspace:GetServerTimeNow()
	local elapsed = math.max(0, now - state.steppedAt)
	state.steppedAt = now
	local data = services.DataService.get(player)
	if not data or not isStandingOn(player, services.WorldService.getTreadmill(player)) then
		state.nextBubbleAt = nil
		return
	end

	local multiplier = if now < state.bonusEndsAt then SpeedConfig.bubbleMultiplier else 1
	data.velocidade += SpeedService.getGainPerSecond(player) * multiplier * elapsed
	if now - state.sentAt >= UPDATE_SECONDS then
		state.sentAt = now
		services.DataService.markChanged(player)
	end

	local nextBubbleAt = state.nextBubbleAt
	if nextBubbleAt and now >= nextBubbleAt then
		local expiresAt = now + SpeedConfig.bubbleVisibleSeconds
		state.bubbleId += 1
		state.bubbleExpiresAt = expiresAt
		Remotes.event("BubbleSpawned"):FireClient(player, state.bubbleId, expiresAt)
		nextBubbleAt = nil
	end
	state.nextBubbleAt = nextBubbleAt
		or now + rng:NextNumber(SpeedConfig.bubbleMinInterval, SpeedConfig.bubbleMaxInterval)
end

local function clickBubble(player: Player, bubbleId: any): Types.Result
	local state = states[player]
	if not state then
		return { ok = false, message = "Seu progresso ainda está carregando." }
	end
	local now = Workspace:GetServerTimeNow()
	local expiresAt = state.bubbleExpiresAt
	if not expiresAt or bubbleId ~= state.bubbleId or now > expiresAt then
		return { ok = false, message = "Essa bolha já sumiu." }
	end
	state.bubbleExpiresAt = nil
	state.bonusEndsAt = now + SpeedConfig.bubbleBonusSeconds
	services.DataService.markChanged(player)
	return { ok = true }
end

function SpeedService.init(given: Contracts.Services)
	services = given
end

function SpeedService.start()
	bindRemote("ClickBubble", clickBubble)
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			for player, state in states do
				step(player, state)
			end
		end
	end)
end

function SpeedService.playerReady(player: Player)
	states[player] = {
		steppedAt = Workspace:GetServerTimeNow(),
		sentAt = 0,
		bubbleId = 0,
		bonusEndsAt = 0,
		characterAdded = player.CharacterAdded:Connect(function(character: Model)
			character:WaitForChild("Humanoid", 10)
			SpeedService.refreshWalkSpeed(player)
		end),
	}
	SpeedService.refreshWalkSpeed(player)
end

function SpeedService.playerRemoving(player: Player)
	local state = states[player]
	if state then
		state.characterAdded:Disconnect()
		states[player] = nil
	end
end

function SpeedService.getVelocidade(player: Player): number
	local data = services.DataService.get(player)
	return if data then data.velocidade else PlayerConfig.startVelocidade
end

-- Ganho do nível da esteira, sem o bônus temporário da bolha.
function SpeedService.getGainPerSecond(player: Player): number
	local data = services.DataService.get(player)
	return SpeedConfig.treadmillLevels[if data then data.treadmillLevel else 1].gainPerSecond
end

function SpeedService.getBubbleBonusEndsAt(player: Player): number?
	local state = states[player]
	return if state and state.bonusEndsAt > Workspace:GetServerTimeNow() then state.bonusEndsAt else nil
end

function SpeedService.getWalkSpeed(player: Player): number
	return Formulas.walkSpeed(services.TempleService.getFollowerRegion(player))
end

function SpeedService.refreshWalkSpeed(player: Player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local combat = services.CombatService :: Contracts.CombatService?
	local isDown = combat ~= nil and combat.isDown(player)
	humanoid.WalkSpeed = if isDown then 0 else SpeedService.getWalkSpeed(player)
end

return SpeedService
