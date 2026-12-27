--!strict
-- Bônus por jogar com um amigo do Roblox no mesmo servidor. Vale para os dois.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FriendConfig = require(ReplicatedStorage.Shared.Config.FriendConfig)
local Contracts = require(script.Parent.Parent.Contracts)

local FriendService = {}

local services: Contracts.Services
-- Amigos de cada jogador neste servidor.
local friends: { [Player]: { [Player]: boolean } } = {}

local function setFriends(a: Player, b: Player, value: boolean?)
	for one, other in { [a] = b, [b] = a } do
		if friends[one] then
			friends[one][other] = value
			services.DataService.markChanged(one)
		end
	end
end

function FriendService.init(given: Contracts.Services)
	services = given
end

function FriendService.playerReady(player: Player)
	friends[player] = {}
	for other in friends do
		if other ~= player then
			-- Cada consulta espera a resposta do Roblox. Se falhar, fica sem o bônus.
			task.spawn(function()
				local ok, areFriends = pcall(player.IsFriendsWithAsync, player, other.UserId)
				if ok and areFriends and friends[player] and friends[other] then
					setFriends(player, other, true)
				end
			end)
		end
	end
end

function FriendService.playerRemoving(player: Player)
	for other in friends[player] or {} do
		setFriends(player, other, nil)
	end
	friends[player] = nil
end

function FriendService.hasFriend(player: Player): boolean
	return friends[player] ~= nil and next(friends[player]) ~= nil
end

function FriendService.getMultiplier(player: Player): number
	return if FriendService.hasFriend(player) then FriendConfig.multiplier else 1
end

-- Só para testes: jogadores de mentira não têm amigos.
function FriendService.setFriendsForTest(a: Player, b: Player, value: boolean)
	setFriends(a, b, value or nil)
end

return FriendService
