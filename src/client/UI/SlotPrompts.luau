--!strict
-- Opção que aparece ao chegar perto de um slot do próprio templo: chocar, colocar ou substituir.
-- Fica no cliente para os outros jogadores não a verem; o servidor confere tudo de novo.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EconomyConfig = require(Shared.Config.EconomyConfig)
local ItemText = require(Shared.ItemText)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)

local Toast = require(script.Parent.Toast)

type Action = { remote: "HatchEgg" | "PlaceItem", text: string, object: string, holdSeconds: number }

local SlotPrompts = {}

local player = Players.LocalPlayer
local state: Types.PlayerState?
local prompts: { [number]: ProximityPrompt } = {}
local waiting = false -- pedido em andamento

local function findBase(): Instance?
	local map = Workspace:FindFirstChild("Map")
	for _, child in if map then map:GetChildren() else {} do
		if child:GetAttribute("OwnerUserId") == player.UserId then
			return child
		end
	end
	return nil
end

local function getHeldItem(current: Types.PlayerState): Types.Item?
	local character = player.Character
	local tool = character and character:FindFirstChildOfClass("Tool")
	local id = tool and tool:GetAttribute("ItemId")
	local item = if type(id) == "string" then current.items[id] else nil
	return if item and not item.slot then item else nil
end

local function getAction(occupant: Types.Item?, held: Types.Item?): Action?
	if occupant and occupant.kind == "egg" then
		-- hatchAt vem do relógio do servidor, não do aparelho do jogador.
		if occupant.hatchAt and occupant.hatchAt <= Workspace:GetServerTimeNow() then
			return { remote = "HatchEgg", text = "Chocar", object = ItemText.title(occupant), holdSeconds = 0 }
		end
		return nil
	end
	if not held then
		return nil
	end
	if occupant then
		return {
			remote = "PlaceItem",
			text = `Substituir {ItemText.title(occupant)}`,
			object = ItemText.title(held),
			holdSeconds = EconomyConfig.slotReplaceHoldSeconds,
		}
	end
	return {
		remote = "PlaceItem",
		text = if held.kind == "egg" then "Colocar ovo" else "Colocar criatura",
		object = ItemText.title(held),
		holdSeconds = 0,
	}
end

local function request(slot: number)
	local prompt = prompts[slot]
	local remote = prompt and prompt:GetAttribute("Remote")
	if waiting or type(remote) ~= "string" then
		return
	end
	waiting = true
	local ok, result = pcall(function(): Types.Result
		return Remotes.func(remote):InvokeServer(slot)
	end)
	waiting = false
	if not ok or not result.ok then
		Toast.show(ok and result.message or "Não foi possível usar o slot. Tente de novo.")
	end
end

-- A peça do slot pode sumir e voltar com o streaming, e levar o prompt junto.
local function getPrompt(slot: number, pad: Instance): ProximityPrompt
	local prompt = prompts[slot]
	if prompt and prompt.Parent == pad then
		return prompt
	end
	if prompt then
		prompt:Destroy()
	end
	prompt = Instance.new("ProximityPrompt")
	prompt.MaxActivationDistance = EconomyConfig.slotDistance
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Triggered:Connect(function()
		request(slot)
	end)
	prompt.Parent = pad
	prompts[slot] = prompt
	return prompt
end

function SlotPrompts.update(newState: Types.PlayerState)
	state = newState
	SlotPrompts.tick()
end

function SlotPrompts.tick()
	local current = state
	local base = findBase()
	if not current or not base then
		return
	end
	local bySlot: { [number]: Types.Item } = {}
	for _, item in current.items do
		if item.slot then
			bySlot[item.slot] = item
		end
	end
	local held = getHeldItem(current)
	for slot = 1, current.slotCount do
		local pad = base:FindFirstChild(`Slot{slot}`)
		if pad then
			local prompt = getPrompt(slot, pad)
			local action = getAction(bySlot[slot], held)
			if action then
				prompt.ActionText = action.text
				prompt.ObjectText = action.object
				prompt.HoldDuration = action.holdSeconds
				prompt:SetAttribute("Remote", action.remote)
			end
			prompt.Enabled = action ~= nil
		end
	end
end

return SlotPrompts
