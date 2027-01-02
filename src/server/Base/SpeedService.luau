--!strict
-- Único dono de velocidade, treadmillLevel e da barra de perfeição do jogo de ritmo. Também aplica o movimento real.
-- O movimento depende só da Velocidade do jogador; a criatura seguidora a multiplica contra os guardiões.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(Shared.Formulas)
local PlayerConfig = require(Shared.Config.PlayerConfig)
local RhythmConfig = require(Shared.Config.RhythmConfig)
local RhythmMath = require(Shared.RhythmMath)
local SpeedConfig = require(Shared.Config.SpeedConfig)
local StoreConfig = require(Shared.Config.StoreConfig)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.bindRemote)
local isStandingOn = require(script.Parent.isStandingOn)
local setMoveAnimations = require(script.Parent.setMoveAnimations)

local TICK_SECONDS = 0.25

type State = {
	steppedAt: number,
	trainedSeconds: number, -- tempo na esteira ainda não convertido em Velocidade
	onBeltAt: number, -- última vez em cima da esteira
	auto: boolean, -- modo automático: ganho fixo, sem o jogo de ritmo
	meter: number, -- barra de perfeição; RhythmMath
	reportedAt: number, -- último toque
	credit: number, -- segundos de ritmo que o jogador ainda pode gastar em acertos
	characterAdded: RBXScriptConnection,
}

local SpeedService = {}

local services: Contracts.Services
local states: { [Player]: State } = {}
local fixedWalkSpeed: { [Player]: number } = {}

local function getBonus(state: State): number
	return if state.auto then RhythmConfig.autoMultiplier else RhythmMath.multiplier(state.meter)
end

local function setMeter(player: Player, state: State, meter: number)
	state.meter = meter
	player:SetAttribute("TreadmillBonus", getBonus(state)) -- client/World/TreadmillGain
end

local function step(player: Player, state: State)
	local now = Workspace:GetServerTimeNow()
	local elapsed = math.max(0, now - state.steppedAt)
	state.steppedAt = now
	local data = services.DataService.get(player)
	if not data or not isStandingOn(player, services.WorldService.getTreadmill(player)) then
		if state.meter > 0 and now - state.onBeltAt > RhythmConfig.leaveSeconds then
			setMeter(player, state, 0)
		end
		return
	end
	state.onBeltAt = now
	if state.meter > 0 and now - state.reportedAt > RhythmConfig.silenceSeconds then
		setMeter(player, state, math.max(0, state.meter - RhythmConfig.drainPerSecond * elapsed))
	end

	-- Os bônus se somam: ritmo de 5x com bônus 2x dá 6x.
	local multiplier = services.BoostService.getMultiplier(player) + getBonus(state) - 1
	-- Segundos inteiros, para a Velocidade subir em valores redondos.
	state.trainedSeconds += elapsed
	local seconds = math.floor(state.trainedSeconds)
	if seconds > 0 then
		state.trainedSeconds -= seconds
		data.velocidade += SpeedService.getGainPerSecond(player) * multiplier * seconds
		services.DataService.markChanged(player)
	end
end

-- A tela do jogador julga o toque; aqui os acertos não passam do ritmo das notas.
local function hitBeat(player: Player, hit: any): Types.Result & { meter: number? }
	local state = states[player]
	if not state or state.auto or (hit ~= "perfect" and hit ~= "good" and hit ~= "miss") then
		return { ok = false }
	end
	local now = Workspace:GetServerTimeNow()
	if now - state.onBeltAt > RhythmConfig.leaveSeconds then
		return { ok = false, meter = state.meter }
	end
	state.credit = math.min(state.credit + now - state.reportedAt, RhythmConfig.maxCreditSeconds)
	state.reportedAt = now
	if hit ~= "miss" then
		local cost = RhythmMath.interval(state.meter) * RhythmConfig.paceTolerance
		if state.credit < cost then
			return { ok = false, meter = state.meter }
		end
		state.credit -= cost
	end
	setMeter(player, state, RhythmMath.apply(state.meter, hit))
	return { ok = true, meter = state.meter }
end

local function setAuto(player: Player, auto: any): Types.Result
	local state = states[player]
	if not state or type(auto) ~= "boolean" then
		return { ok = false }
	end
	state.auto = auto
	setMeter(player, state, 0)
	return { ok = true }
end

local function buyTreadmill(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return { ok = false, message = "Your progress is still loading." }
	end
	local nextLevel = SpeedConfig.treadmillLevels[data.treadmillLevel + 1]
	if not nextLevel then
		return { ok = false, message = "Your treadmill is already at max level." }
	end
	if not services.EconomyService.trySpend(player, nextLevel.price, "treadmill", tostring(data.treadmillLevel + 1)) then
		return { ok = false, missing = { kind = "money", amount = nextLevel.price - data.money } }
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
	bindRemote("HitBeat", hitBeat)
	bindRemote("SetTreadmillAuto", setAuto)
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
		onBeltAt = 0,
		auto = false,
		meter = 0,
		reportedAt = 0,
		credit = 0,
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
