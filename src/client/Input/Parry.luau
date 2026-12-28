--!strict
-- Parry: defende o próximo golpe de bastão por um instante. Só com o bastão na mão, no corredor.
-- No mouse, vale um clique rápido do botão direito: segurar e arrastar continua girando a câmera.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local CombatConfig = require(Shared.Config.CombatConfig)
local Types = require(Shared.Types)

local ParryButton = require(script.Parent.Parent.UI:WaitForChild("ParryButton"))
local request = require(script.Parent.Parent.UI.request)

local Parry = {}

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
	local left = math.max(0, readyAt - os.clock())
	ParryButton.update(canParry(), 1 - left / CombatConfig.parryCooldownSeconds)
end

function Parry.start()
	local button = ParryButton.create()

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

	RunService.RenderStepped:Connect(refreshButton)
end

function Parry.update(state: Types.PlayerState)
	unlocked = state.tutorialStep == "done"
end

return Parry
