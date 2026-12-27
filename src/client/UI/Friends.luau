--!strict
-- Botão que convida amigos e mostra o bônus de jogar com um deles.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local Shared = ReplicatedStorage.Shared
local FriendConfig = require(Shared.Config.FriendConfig)
local Types = require(Shared.Types)

local Kit = require(script.Parent.Kit)
local Toast = require(script.Parent.Toast)

local BONUS = `+{math.round((FriendConfig.multiplier - 1) * 100)}%`

local Friends = {}

local button: TextButton
local asking = false

local function invite()
	if asking then
		return
	end
	asking = true
	local player = Players.LocalPlayer
	local ok, canInvite = pcall(SocialService.CanSendGameInviteAsync, SocialService, player)
	if not (ok and canInvite and pcall(SocialService.PromptGameInvite, SocialService, player)) then
		Toast.show("Não dá para convidar amigos agora.")
	end
	asking = false
end

function Friends.start()
	button = Kit.button(Kit.screen("Friends", 0), "", UDim2.fromOffset(190, 36), Kit.colors.button, invite)
	button.Position = UDim2.fromOffset(Kit.gap, 112) -- logo abaixo do painel de dinheiro
	button.TextSize = Kit.textSize.small
	button.Visible = false
end

function Friends.update(state: Types.PlayerState)
	button.Visible = state.tutorialStep == "done"
	button.Text = if state.hasFriend then `Amigo aqui: {BONUS} de ganho` else `Convidar amigo: {BONUS}`
	button.BackgroundColor3 = if state.hasFriend then Kit.colors.buy else Kit.colors.button
end

return Friends
