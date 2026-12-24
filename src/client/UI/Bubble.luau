--!strict
-- Bolha da esteira e tempo restante do bônus.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Remotes = require(Shared.Remotes)
local SpeedConfig = require(Shared.Config.SpeedConfig)
local Types = require(Shared.Types)

local Format = require(ReplicatedStorage.Shared.Format)
local Kit = require(script.Parent.Kit)
local Toast = require(script.Parent.Toast)

local BUTTON_PIXELS = 88

local Bubble = {}

local button: TextButton
local bonusLabel: TextLabel
local bubble: { id: number, expiresAt: number }?
local bonusEndsAt: number?

local function click()
	local clicked = bubble
	if not clicked then
		return
	end
	bubble = nil
	Bubble.tick()
	local ok, result = pcall(function(): Types.Result
		return Remotes.func("ClickBubble"):InvokeServer(clicked.id)
	end)
	if not ok or not result.ok then
		Toast.show(ok and result.message or "Não foi possível ativar o bônus.")
	end
end

function Bubble.start()
	local screen = Kit.screen("Bubble", 5)

	button = Kit.button(
		screen,
		`{SpeedConfig.bubbleMultiplier}x`,
		UDim2.fromOffset(BUTTON_PIXELS, BUTTON_PIXELS),
		Kit.colors.bonus,
		click
	)
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.fromScale(0.5, 0.45)
	button.TextSize = Kit.textSize.large
	button.Visible = false

	bonusLabel = Kit.banner(screen, "", Kit.colors.bonus)
	bonusLabel.AnchorPoint = Vector2.new(0.5, 1)
	bonusLabel.Position = UDim2.new(0.5, 0, 1, -64)
	bonusLabel.Size = UDim2.fromOffset(200, 0)
	bonusLabel.TextSize = Kit.textSize.small
	bonusLabel.Visible = false
end

function Bubble.spawned(bubbleId: number, expiresAt: number)
	bubble = { id = bubbleId, expiresAt = expiresAt }
	Bubble.tick()
end

function Bubble.update(state: Types.PlayerState)
	bonusEndsAt = state.bubbleBonusEndsAt
	Bubble.tick()
end

function Bubble.tick()
	local now = Workspace:GetServerTimeNow()
	if bubble and bubble.expiresAt <= now then
		bubble = nil
	end
	button.Visible = bubble ~= nil

	local left = if bonusEndsAt then bonusEndsAt - now else 0
	bonusLabel.Visible = left > 0
	if left > 0 then
		bonusLabel.Text = `Velocidade {SpeedConfig.bubbleMultiplier}x: {Format.duration(left)}`
	end
end

return Bubble
