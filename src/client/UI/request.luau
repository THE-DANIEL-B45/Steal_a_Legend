--!strict
-- Faz um pedido ao servidor: toca o som dele quando dá certo e mostra o motivo quando é recusado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)

local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local NotEnough = require(script.Parent:WaitForChild("NotEnough"))
local Toast = require(script.Parent.Toast)

-- SoundConfig.sounds. A fusão toca os dela em FusionShow.
local SOUNDS: { [string]: string } = {
	ClaimOffline = "offline",
	ClaimReplaced = "claim",
	ClaimGift = "claim",
	ClaimBaihu = "claim",
	ClaimDaily = "claim",
	ClaimPlaytime = "claim",
	ClaimDiscovery = "claim",
	ClaimRegion = "claim",
	ClaimAllDiscoveries = "claim",
	BuyAmulet = "purchase",
	BuyTrail = "purchase",
	EquipTrail = "claim",
	HurryEgg = "purchase",
	BuySlots = "upgrade",
	BuyTreadmill = "upgrade",
	SellItem = "sell",
	SellItems = "sell",
	Rebirth = "rebirth",
}

local function request(name: string, ...: any): boolean
	local ok, result = pcall(function(...): Types.Result
		return Remotes.func(name):InvokeServer(...)
	end, ...)
	if not ok then
		Toast.show("Não foi possível falar com o servidor. Tente de novo.")
		return false
	end
	if result.missing then
		NotEnough.show(result.missing.kind, result.missing.amount)
	elseif not result.ok and result.message then
		Toast.show(result.message)
	end
	if result.ok and SOUNDS[name] then
		GameSounds.play(SOUNDS[name])
	end
	return result.ok
end

return request
