--!strict
-- Parry: defende o próximo golpe de bastão por um instante. Só com o bastão na mão, no corredor.
-- No mouse, vale um clique rápido do botão direito: segurar e arrastar continua girando a câmera.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage.Shared
local CombatConfig = require(Shared.Config.CombatConfig)
local Types = require(Shared.Types)

local Kit = require(script.Parent.Parent.UI.Kit)
local request = require(script.Parent.Parent.UI.request)

local LABELS = {
	[Enum.PreferredInput.KeyboardAndMouse] = "Parry\n(botão direito)",
	[Enum.PreferredInput.Gamepad] = "Parry\n(L2)",
	[Enum.PreferredInput.Touch] = "Parry",
}

local Parry = {}

local button: TextButton
local readyAt = 0 -- os.clock()
local unlocked = false -- fim do tutorial

local function canParry(): boolean
	local character = Players.LocalPlayer.Character
	local tool = character and character:FindFirstChildOfClass("Tool")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return unlocked
		and tool ~= nil
		and tool:GetAttribute("IsBat") == true
		and root ~= nil
		and root:IsA("BasePart")
		and root.Position.Z < 0 -- a zona segura começa em Z = 0
end

local function parry()
	if os.clock() < readyAt or not canParry() then
		return
	end
	readyAt = os.clock() + CombatConfig.parryCooldownSeconds
	if not request("Parry") then
		readyAt = 0
	end
end

local function newAction(context: InputContext, name: string, keys: { Enum.KeyCode }): InputAction
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = Enum.InputActionType.Bool
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Parent = context
	return action
end

local function refreshButton()
	button.Visible = canParry()
	if button.Visible then
		local left = readyAt - os.clock()
		button.Text = if left > 0
			then tostring(math.ceil(left))
			else LABELS[UserInputService.PreferredInput] or "Parry"
		button.BackgroundColor3 = if left > 0 then Kit.colors.row else Kit.colors.button
	end
end

function Parry.start()
	button = Kit.button(
		Kit.screen("Parry", 5),
		"Parry",
		UDim2.fromOffset(92, 92),
		Kit.colors.button,
		function() end
	)
	button.TextSize = Kit.textSize.small
	-- À esquerda do botão de pular e acima do tempo até a noite.
	button.AnchorPoint = Vector2.new(1, 1)
	button.Position = UDim2.new(1, -126, 1, -72)

	local context = Instance.new("InputContext")
	context.Name = "ParryContext"
	local press = newAction(context, "Parry", { Enum.KeyCode.ButtonL2 })
	local touch = Instance.new("InputBinding")
	touch.UIButton = button
	touch.Parent = press
	press.Pressed:Connect(parry)

	local click = newAction(context, "ParryClick", { Enum.KeyCode.MouseRightButton })
	local pressedAt = 0
	click.Pressed:Connect(function()
		pressedAt = os.clock()
	end)
	click.Released:Connect(function()
		if os.clock() - pressedAt <= CombatConfig.parryClickSeconds then
			parry()
		end
	end)
	context.Parent = ReplicatedStorage

	RunService.Heartbeat:Connect(refreshButton)
end

function Parry.update(state: Types.PlayerState)
	unlocked = state.tutorialStep == "done"
end

return Parry
