--!strict
-- Botão que convida amigos e mostra o bônus de jogar com um deles.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local Shared = ReplicatedStorage.Shared
local FriendConfig = require(Shared.Config.FriendConfig)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Toast = require(script.Parent.Toast)

local BONUS = math.round((FriendConfig.multiplier - 1) * 100)

local Friends = {}

local button: TextButton
local label: TextLabel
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
	button = Instance.new("TextButton")
	button.Name = "Friends"
	button.BackgroundTransparency = 1
	button.Text = ""
	button.AutomaticSize = Enum.AutomaticSize.XY
	button.Visible = false
	button.Activated:Connect(invite)
	local row = HudKit.group(button, "Row", Enum.FillDirection.Horizontal, 8)
	label = HudKit.text(row, "", 28, HudKit.colors.white)
	HudKit.bounce(button, HudKit.icon(row, Icons.plus, 38))
	Hud.addToResources(button)
end

function Friends.update(state: Types.PlayerState)
	button.Visible = state.tutorialStep == "done"
	label.Text = `Bônus de amigo: +{if state.hasFriend then BONUS else 0}%`
end

return Friends
