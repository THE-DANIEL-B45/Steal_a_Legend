--!strict
-- Agenda do evento do chefe: inscrição, luta e prêmio.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local BossConfig = require(Shared.Config.BossConfig)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)
local Arena = require(script.Parent.Arena)
local Fight = require(script.Parent.Fight)
local FightState = require(script.Parent.FightState)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)

local TICK_SECONDS = 0.25

local BossService = {}

local services: Contracts.Services
local arena: Arena.Arena
local phase: "waiting" | "signup" | "fight" = "waiting"
local startsAt = 0 -- Workspace:GetServerTimeNow()
local warned = false
local signups: { Player } = {}
local fight: FightState.Fight? = nil
local ready: { [Player]: RBXScriptConnection } = {}

local function sendStatus(player: Player)
	local status: Types.BossStatus = {
		phase = phase,
		startsAt = startsAt,
		joined = table.find(signups, player) ~= nil,
		count = #signups,
	}
	Remotes.event("BossChanged"):FireClient(player, status)
end

local function sendStatusToAll()
	for player in ready do
		sendStatus(player)
	end
end

local function notify(player: Player, message: string)
	Remotes.event("Notify"):FireClient(player, message)
end

local function join(player: Player, wants: any): Types.Result
	if phase ~= "signup" then
		return { ok = false, message = "As inscrições não estão abertas." }
	end
	local index = table.find(signups, player)
	if wants ~= true then
		if index then
			table.remove(signups, index)
		end
	elseif not index then
		if services.TutorialService.isActive(player) then
			return { ok = false, message = "Termine o tutorial para enfrentar a Medusa." }
		elseif not services.TempleService.getBestCreature(player) then
			return { ok = false, message = "Você precisa de uma criatura para enfrentar a Medusa." }
		end
		table.insert(signups, player)
	end
	sendStatusToAll()
	return { ok = true }
end

local function givePrizes(ended: FightState.Fight)
	local done = ended.maxHealth - ended.health
	local prize = Formulas.bossPrize(done, ended.maxHealth)
	for player in ended.fighters do
		local result: Types.BossResult = {
			won = ended.health == 0,
			share = done / ended.maxHealth,
			prize = if prize then services.RewardService.givePrize(player, prize) else nil,
		}
		Remotes.event("BossEnded"):FireClient(player, result)
	end
end

local function runFight()
	local joined = table.clone(signups)
	table.clear(signups)
	phase = "fight"
	sendStatusToAll()
	local current = if #joined > 0 then Fight.create(services, arena, joined) else nil
	if current then
		fight = current
		for player in current.fighters do
			if not ready[player] then
				current.fighters[player] = nil -- saiu do jogo durante o teleporte
			end
		end
		local boss = arena.hitboxes:FindFirstChildWhichIsA("BasePart")
		for player in current.fighters do
			player.ReplicationFocus = boss -- quem morrer continua vendo a arena
		end
		-- Um erro na luta não pode deixar ninguém preso na arena.
		local ok, message = pcall(Fight.run, current)
		if not ok then
			current.over = true
			warn(`[BossService] luta interrompida: {message}`)
		end
		task.wait(BossConfig.endPauseSeconds)
		fight = nil
		for player in current.fighters do
			Fight.leave(current, player)
		end
		Arena.hideBoss(arena)
		givePrizes(current)
	end
	phase = "waiting"
	startsAt += BossConfig.intervalSeconds
	warned = false
	sendStatusToAll()
end

local function step()
	local left = startsAt - Workspace:GetServerTimeNow()
	if phase == "waiting" and left <= BossConfig.signupSeconds then
		phase = "signup"
		sendStatusToAll()
	end
	if phase == "signup" and not warned and left <= BossConfig.warningSeconds then
		warned = true
		for _, player in signups do
			notify(player, `A {BossConfig.name} chega em {math.ceil(left)} segundos! Um ovo roubado na mão volta ao ninho.`)
		end
	end
	if left <= 0 then
		runFight()
	end
end

function BossService.init(given: Contracts.Services)
	services = given
	arena = Arena.create()
end

function BossService.start()
	bindRemote("JoinBoss", join)
	bindRemote("ShootSlingshot", function(player: Player, target: any): Types.Result
		return if fight then Fight.shoot(fight, player, target) else { ok = false }
	end)
	startsAt = Workspace:GetServerTimeNow() + BossConfig.intervalSeconds
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			step()
		end
	end)
end

function BossService.playerReady(player: Player)
	-- Quem morreu na luta renasce na base e fica parado, assistindo, até ela acabar.
	ready[player] = player.CharacterAdded:Connect(function(character: Model)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		task.wait() -- depois do Roblox colocá-lo no lugar
		if root and root:IsA("BasePart") and BossService.isFighting(player) then
			root.Anchored = true
		end
	end)
	sendStatus(player)
end

function BossService.playerRemoving(player: Player)
	if ready[player] then
		ready[player]:Disconnect()
		ready[player] = nil
	end
	local index = table.find(signups, player)
	if index then
		table.remove(signups, index)
		sendStatusToAll()
	end
	if fight and fight.fighters[player] then
		fight.fighters[player] = nil
		FightState.sendState(fight)
	end
end

function BossService.isFighting(player: Player): boolean
	return fight ~= nil and fight.fighters[player] ~= nil
end

-- Abre as inscrições com a luta em `seconds`.
function BossService.startIn(seconds: number)
	if phase == "fight" then
		return
	end
	startsAt = Workspace:GetServerTimeNow() + math.min(seconds, BossConfig.signupSeconds)
	phase = "signup"
	warned = false
	sendStatusToAll()
end

return BossService
