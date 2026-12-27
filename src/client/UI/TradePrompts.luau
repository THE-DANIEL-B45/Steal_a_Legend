--!strict
-- Opção de trocar, sobre os outros jogadores na zona segura. O servidor confere tudo de novo.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local TradeConfig = require(Shared.Config:WaitForChild("TradeConfig"))
local Types = require(Shared.Types)
local WorldConfig = require(Shared.Config.WorldConfig)

local request = require(script.Parent.request)

local TradePrompts = {}

local player = Players.LocalPlayer
local prompts: { [Player]: ProximityPrompt } = {}
local tutorialDone = false
local waiting = false

local function getRoot(target: Player): BasePart?
	local character = target.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

-- Bem depois da praça fica a arena do chefe, que não conta.
local function isInPlaza(root: BasePart?): boolean
	return root ~= nil and root.Position.Z >= 0 and root.Position.Z <= WorldConfig.plazaDepth * 2
end

local function createPrompt(target: Player, root: BasePart): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TradePrompt"
	prompt.ActionText = "Trocar criaturas"
	prompt.ObjectText = target.DisplayName
	prompt.HoldDuration = TradeConfig.holdSeconds
	prompt.MaxActivationDistance = TradeConfig.distance
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function()
		if not waiting then
			waiting = true
			request("RequestTrade", target.UserId)
			waiting = false
		end
	end)
	prompt.Parent = root
	return prompt
end

function TradePrompts.update(state: Types.PlayerState)
	tutorialDone = state.tutorialStep == "done"
end

function TradePrompts.tick(isTrading: boolean)
	local canAsk = tutorialDone and not isTrading and isInPlaza(getRoot(player))
	for target, prompt in prompts do
		if target.Parent ~= Players then
			prompt:Destroy()
			prompts[target] = nil
		end
	end
	for _, target in Players:GetPlayers() do
		local root = getRoot(target)
		if target == player or not root then
			continue
		end
		local prompt = prompts[target]
		if not prompt or prompt.Parent ~= root then
			if prompt then
				prompt:Destroy()
			end
			prompt = createPrompt(target, root)
			prompts[target] = prompt
		end
		prompt.Enabled = canAsk and isInPlaza(root)
	end
end

return TradePrompts
