--!strict
-- Opções que aparecem ao chegar perto de um slot do próprio templo.
-- Cada tecla faz sempre a mesma coisa, porque muita gente não lê o aviso:
-- E: colocar, rachar o ovo pronto, acelerar o que ainda choca, substituir ou guardar. F: seguir ou parar de seguir.
-- Colocar e rachar são um toque. Substituir e guardar, que tiram uma criatura do slot, e acelerar, que gasta diamantes, pedem para segurar.
-- Ficam no cliente para os outros jogadores não as verem; o servidor confere tudo de novo.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EconomyConfig = require(Shared.Config.EconomyConfig)
local DiamondConfig = require(Shared.Config.DiamondConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local ItemText = require(Shared.ItemText)
local Types = require(Shared.Types)

local findBase = require(script.Parent.findBase)
local request = require(script.Parent.request)

type Action = { text: string, object: string, holdSeconds: number, run: () -> () }
type SlotPrompt = { prompt: ProximityPrompt, action: Action? }

local CREATURE_OFFSET = Vector2.new(0, -80) -- acima da opção do E, para as duas caberem

local SlotPrompts = {}

local player = Players.LocalPlayer
local state: Types.PlayerState?
local creaturePrompts: { [number]: SlotPrompt } = {} -- F
local itemPrompts: { [number]: SlotPrompt } = {} -- E
local waiting = false -- pedido em andamento

local function getHeldItem(current: Types.PlayerState): Types.Item?
	local character = player.Character
	local tool = character and character:FindFirstChildOfClass("Tool")
	local id = tool and tool:GetAttribute("ItemId")
	local item = if type(id) == "string" then current.items[id] else nil
	return if item and not item.slot then item else nil
end

local function getCreatureAction(occupant: Types.Item?, followerId: string?, tutorialStep: string): Action?
	if not occupant or occupant.kind == "egg" then
		return nil
	end
	local following = followerId == occupant.id
	if following and tutorialStep ~= "done" then
		return nil -- um segundo toque sem querer desfaria o passo
	end
	return {
		text = if following then "Stop following" elseif tutorialStep == "follow" then "Make it follow you" else "Follow",
		object = ItemText.title(occupant),
		holdSeconds = 0,
		run = function()
			request("SetFollower", if following then nil else occupant.id)
		end,
	}
end

local function getItemAction(slot: number, occupant: Types.Item?, held: Types.Item?, tutorialStep: string): Action?
	if tutorialStep == "follow" and occupant and occupant.kind == "creature" then
		return nil -- só a opção de seguir, para não confundir
	end
	if occupant and occupant.kind == "egg" then
		-- Com ovo no slot, só dá para rachá-lo, mesmo com outro item na mão.
		-- hatchAt vem do relógio do servidor, não do aparelho do jogador.
		if not occupant.hatchAt then
			return nil
		end
		local left = occupant.hatchAt - Workspace:GetServerTimeNow()
		if left > 0 then
			if tutorialStep ~= "done" then
				return nil
			end
			local price = Formulas.hurryPrice(left)
			return {
				text = `Speed up: {price} 💎`,
				object = `Ready in {Format.duration(left)}`,
				holdSeconds = DiamondConfig.hurry.holdSeconds,
				run = function()
					request("HurryEgg", slot)
				end,
			}
		end
		return {
			text = "Crack egg",
			object = ItemText.title(occupant),
			holdSeconds = 0,
			run = function()
				request("HatchEgg", slot)
			end,
		}
	end
	if not held then
		if not occupant then
			return nil
		end
		return {
			text = "Put in backpack",
			object = ItemText.title(occupant),
			holdSeconds = EconomyConfig.slotHoldSeconds,
			run = function()
				request("StoreCreature", occupant.id)
			end,
		}
	end
	return {
		text = if occupant
			then `Replace {ItemText.title(occupant)}`
			elseif held.kind == "egg" then "Place egg"
			else "Place creature",
		object = ItemText.title(held),
		holdSeconds = if occupant then EconomyConfig.slotHoldSeconds else 0,
		run = function()
			request("PlaceItem", slot)
		end,
	}
end

local function createPrompt(pad: Instance): SlotPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.MaxActivationDistance = EconomyConfig.slotDistance
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	local entry: SlotPrompt = { prompt = prompt, action = nil }
	prompt.Triggered:Connect(function()
		if waiting or not entry.action then
			return
		end
		waiting = true
		entry.action.run()
		waiting = false
	end)
	prompt.Parent = pad
	return entry
end

-- A peça do slot pode sumir e voltar com o streaming, e levar o prompt junto.
local function getPrompt(list: { [number]: SlotPrompt }, slot: number, pad: Instance): SlotPrompt
	local entry = list[slot]
	if entry and entry.prompt.Parent == pad then
		return entry
	end
	if entry then
		entry.prompt:Destroy()
	end
	entry = createPrompt(pad)
	if list == creaturePrompts then
		entry.prompt.KeyboardKeyCode = Enum.KeyCode.F
		entry.prompt.GamepadKeyCode = Enum.KeyCode.ButtonY
		entry.prompt.UIOffset = CREATURE_OFFSET
	end
	list[slot] = entry
	return entry
end

local function show(entry: SlotPrompt, action: Action?)
	entry.action = action
	if action then
		entry.prompt.ActionText = action.text
		entry.prompt.ObjectText = action.object
		entry.prompt.HoldDuration = action.holdSeconds
	end
	entry.prompt.Enabled = action ~= nil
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
	for slot = 1, current.slotCount + current.extraSlots do
		local pad = base:FindFirstChild(`Slot{slot}`)
		if pad then
			show(getPrompt(creaturePrompts, slot, pad), getCreatureAction(bySlot[slot], current.followerId, current.tutorialStep))
			show(getPrompt(itemPrompts, slot, pad), getItemAction(slot, bySlot[slot], held, current.tutorialStep))
		end
	end
end

return SlotPrompts
