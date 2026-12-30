--!strict
-- Ovo de presente dos novatos (GiftConfig). Único dono de giftStartedAt.
-- Profile o preenche na primeira entrada; pegar o ovo o apaga, e nada o cria de novo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Formulas = require(Shared.Formulas)
local Label = require(Shared.Label)
local GiftConfig = require(Shared.Config.GiftConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)
local isNear = require(script.Parent.Parent.Base.isNear)
local NameTag = require(script.Parent.Parent.World.NameTag)

local REFRESH_SECONDS = 1

local GiftService = {}

local services: Contracts.Services
local shown: { [Player]: number } = {} -- região do ovo que está no pedestal; 0 = sem pedestal

local function fail(message: string): Types.Result
	return { ok = false, message = message }
end

-- O ovo acompanha a região que o jogador alcançou.
local function refresh(player: Player)
	local data = services.DataService.get(player)
	if not data or not shown[player] then
		return
	end
	local regionId = if data.giftStartedAt then data.regionReached else 0
	if shown[player] == regionId then
		return
	end
	shown[player] = regionId
	if regionId == 0 then
		services.WorldService.setGift(player, nil)
		return
	end
	local egg = services.ModelService.createEgg(regionId, GiftConfig.rarity, GiftConfig.modifier, false)
	egg.Name = "Egg"
	egg:ScaleTo(egg:GetScale() * GiftConfig.eggScale)
	-- client/World/GiftEgg escreve acima do nome.
	egg:SetAttribute("TextTop", NameTag.addToEgg(egg, GiftConfig.rarity, GiftConfig.modifier))
	services.WorldService.setGift(player, egg)
end

local function claim(player: Player): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return fail("Your progress is still loading.")
	elseif not data.giftStartedAt then
		return fail("You already took this egg.")
	elseif Formulas.giftSecondsLeft(data.giftStartedAt, Workspace:GetServerTimeNow()) > 0 then
		return fail("This egg is not ready yet. Come back tomorrow!")
	elseif services.TutorialService.isActive(player) then
		return fail("Finish the tutorial to claim.")
	elseif not services.TempleService.hasInventorySpace(player) then
		return fail("Your backpack is full. Make room to claim.")
	end
	local pedestal = services.WorldService.getGiftPosition(player)
	if not pedestal or not isNear(player, pedestal, GiftConfig.distance + GiftConfig.distanceTolerance) then
		return fail("Get closer to the egg.")
	end
	-- Sem yield entre as duas linhas: o save nunca guarda só uma delas.
	data.giftStartedAt = nil
	services.TempleService.addEgg(player, data.regionReached, GiftConfig.rarity, GiftConfig.modifier, false, true)
	refresh(player)
	local region = RegionConfig[data.regionReached].name
	Remotes.event("Notify"):FireClient(player, `You received: {Label.of(GiftConfig.modifier)} {Label.egg(GiftConfig.rarity)} ({region})`, "egg")
	return { ok = true }
end

function GiftService.init(given: Contracts.Services)
	services = given
end

function GiftService.start()
	bindRemote("ClaimGift", claim)
	task.spawn(function()
		while true do
			task.wait(REFRESH_SECONDS)
			for player in table.clone(shown) do
				refresh(player)
			end
		end
	end)
end

function GiftService.playerReady(player: Player)
	shown[player] = 0
	refresh(player)
end

function GiftService.playerRemoving(player: Player)
	shown[player] = nil
end

function GiftService.setForTest(player: Player, secondsLeft: number)
	local data = services.DataService.get(player)
	if data then
		data.giftStartedAt = os.time() - GiftConfig.waitSeconds + secondsLeft
		services.DataService.markChanged(player)
	end
end

return GiftService
