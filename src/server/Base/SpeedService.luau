--!strict
-- Único dono de velocidade, treadmillLevel e da bolha 2x. Também aplica o movimento real.
-- O movimento depende só da Velocidade do jogador; a criatura seguidora a multiplica contra os guardiões.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(Shared.Formulas)
local PlayerConfig = require(Shared.Config.PlayerConfig)
local Remotes = require(Shared.Remotes)
local SpeedConfig = require(Shared.Config.SpeedConfig)
local StoreConfig = require(Shared.Config.StoreConfig)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.bindRemote)
local isStandingOn = require(script.Parent.isStandingOn)
local setMoveAnimations = require(script.Parent.setMoveAnimations)

local TICK_SECONDS = 0.25

-- Horários em Workspace:GetServerTimeNow(), porque o cliente recebe alguns deles.
type State = {
	steppedAt: number,
	trainedSeconds: number, -- tempo na esteira ainda não convertido em Velocidade
	nextBubbleAt: number?, -- nil fora da esteira
	bubbleId: number,
	bubbleExpiresAt: number?, -- nil = nenhuma bolha para clicar
	bonusEndsAt: number,
	characterAdded: RBXScriptConnection,
}

local SpeedService = {}

local services: Contracts.Services
local states: { [Player]: State } = {}
local fixedWalkSpeed: { [Player]: number } = {}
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

	-- Os bônus se somam: bolha 2x com bônus 2x dá 3x.
	local multiplier = services.BoostService.getMultiplier(player)
	if now < state.bonusEndsAt then
		multiplier += SpeedConfig.bubbleMultiplier - 1
	end
	-- Segundos inteiros, para a Velocidade subir em valores redondos.
	state.trainedSeconds += elapsed
	local seconds = math.floor(state.trainedSeconds)
	if seconds > 0 then
		state.trainedSeconds -= seconds
		data.velocidade += SpeedService.getGainPerSecond(player) * multiplier * seconds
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

local function buyTreadmill(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return { ok = false, message = "Seu progresso ainda está carregando." }
	end
	local nextLevel = SpeedConfig.treadmillLevels[data.treadmillLevel + 1]
	if not nextLevel then
		return { ok = false, message = "Sua esteira já está no nível máximo." }
	end
	if not services.EconomyService.trySpend(player, nextLevel.price) then
		return { ok = false, message = "Dinheiro insuficiente." }
	end
	data.treadmillLevel += 1
	services.WorldService.setTreadmillLevel(player, data.treadmillLevel)
	services.DataService.markChanged(player)
	return { ok = true }
end

function SpeedService.init(given: Contracts.Services)
	services = given
end

function SpeedService.start()
	bindRemote("ClickBubble", clickBubble)
	bindRemote("BuyTreadmill", buyTreadmill)
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			for player, state in states do
				step(player, state)
				SpeedService.refreshWalkSpeed(player) -- a Velocidade pode ter mudado
			end
		end
	end)
end

function SpeedService.playerReady(player: Player)
	states[player] = {
		steppedAt = Workspace:GetServerTimeNow(),
		trainedSeconds = 0,
		bubbleId = 0,
		bonusEndsAt = 0,
		characterAdded = player.CharacterAdded:Connect(function(character: Model)
			character:WaitForChild("Humanoid", 10)
			SpeedService.refreshWalkSpeed(player)
			setMoveAnimations(player, character)
		end),
	}
	if player.Character then
		task.spawn(setMoveAnimations, player, player.Character)
	end
	local data = services.DataService.get(player)
	if data then
		services.WorldService.setTreadmillLevel(player, data.treadmillLevel)
	end
	SpeedService.refreshWalkSpeed(player)
end

function SpeedService.playerRemoving(player: Player)
	fixedWalkSpeed[player] = nil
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

function SpeedService.getChaseVelocidade(player: Player): number
	return SpeedService.getVelocidade(player) * Formulas.followerMultiplier(services.TempleService.getFollower(player))
end

function SpeedService.addVelocidade(player: Player, amount: number)
	local data = services.DataService.get(player)
	if type(amount) ~= "number" or not (amount >= 0 and amount < math.huge) then
		warn(`[SpeedService] valor recusado: {amount}`)
	elseif data then
		data.velocidade += amount
		services.DataService.markChanged(player)
	end
end

function SpeedService.reset(player: Player)
	local data = services.DataService.get(player)
	if data then
		data.velocidade = PlayerConfig.startVelocidade
		data.treadmillLevel = 1
		services.WorldService.setTreadmillLevel(player, 1)
		services.DataService.markChanged(player)
	end
end

-- Ganho do nível da esteira, com o rebirth e o VIP, sem os bônus temporários.
function SpeedService.getMultiplier(player: Player): number
	local _, multiplier = services.RebirthService.getMultipliers(player)
	multiplier *= services.FriendService.getMultiplier(player)
	multiplier *= services.AmuletService.getMultiplier(player, "treadmill")
	if services.StoreService.ownsPass(player, "vip") then
		multiplier *= StoreConfig.vipTreadmillMultiplier
	end
	return multiplier
end

function SpeedService.getGainPerSecond(player: Player): number
	local data = services.DataService.get(player)
	local level = SpeedConfig.treadmillLevels[if data then data.treadmillLevel else 1]
	return level.gainPerSecond * SpeedService.getMultiplier(player)
end

function SpeedService.getBubbleBonusEndsAt(player: Player): number?
	local state = states[player]
	return if state and state.bonusEndsAt > Workspace:GetServerTimeNow() then state.bonusEndsAt else nil
end

function SpeedService.getWalkSpeed(player: Player): number
	return fixedWalkSpeed[player] or Formulas.walkSpeed(SpeedService.getVelocidade(player))
end

function SpeedService.setFixedWalkSpeed(player: Player, speed: number?)
	fixedWalkSpeed[player] = speed
	SpeedService.refreshWalkSpeed(player)
end

function SpeedService.refreshWalkSpeed(player: Player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local combat = services.CombatService :: Contracts.CombatService?
	local isStopped = combat ~= nil and (combat.isDown(player) or combat.isHeld(player))
	local speed = if isStopped then 0 else SpeedService.getWalkSpeed(player)
	humanoid.WalkSpeed = speed
	humanoid:SetAttribute("WalkSpeed", speed) -- TempleWalk (cliente) aplica o limite do templo sobre este
end

return SpeedService
