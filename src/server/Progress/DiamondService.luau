--!strict
-- Único dono de diamonds e pendingDiamonds. As criaturas nos slots geram; o botão verde coleta.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)

local ROLL_SECONDS = 60 -- DiamondConfig.chancePerMinute

local DiamondService = {}

local services: Contracts.Services
local nextRollAt: { [Player]: number } = {} -- os.clock()
local random = Random.new()

local function roll(player: Player)
	local data = services.DataService.get(player)
	if not data or services.TutorialService.isActive(player) then
		return
	end
	local creatures = 0
	for _, item in data.items do
		if item.kind == "creature" and item.slot then
			creatures += 1
		end
	end
	local found = Formulas.rollDiamonds(creatures, function()
		return random:NextNumber()
	end, services.AmuletService.getMultiplier(player, "diamonds"))
	if found > 0 then
		data.pendingDiamonds += found
		services.DataService.markChanged(player)
	end
end

function DiamondService.init(given: Contracts.Services)
	services = given
end

function DiamondService.start()
	task.spawn(function()
		while true do
			task.wait(1)
			for player, at in nextRollAt do
				if os.clock() >= at then
					nextRollAt[player] = at + ROLL_SECONDS
					roll(player)
				end
			end
		end
	end)
end

function DiamondService.playerReady(player: Player)
	nextRollAt[player] = os.clock() + ROLL_SECONDS
end

function DiamondService.playerRemoving(player: Player)
	nextRollAt[player] = nil
end

function DiamondService.add(player: Player, amount: number, source: string, detail: string?)
	local data = services.DataService.get(player)
	if data then
		data.diamonds += amount
		services.DataService.markChanged(player)
		services.StatsService.earned(player, "diamonds", amount, source, detail)
	end
end

function DiamondService.trySpend(player: Player, amount: number, sink: string, detail: string?): boolean
	local data = services.DataService.get(player)
	if not data or data.diamonds < amount then
		return false
	end
	data.diamonds -= amount
	services.DataService.markChanged(player)
	services.StatsService.spent(player, "diamonds", amount, sink, detail)
	return true
end

function DiamondService.collect(player: Player)
	local data = services.DataService.get(player)
	local amount = if data then data.pendingDiamonds else 0
	if data and amount > 0 then
		data.pendingDiamonds = 0
		DiamondService.add(player, amount, "creatures")
		local word = if amount == 1 then "diamond" else "diamonds"
		Remotes.event("Notify"):FireClient(player, `You collected {amount} {word}!`, "diamonds")
	end
end

return DiamondService
