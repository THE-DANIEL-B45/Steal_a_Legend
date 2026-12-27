--!strict
-- O inventário do jogador é a mochila do Roblox: cada item fora do templo vira uma Tool.
-- As Tools só espelham PlayerData.items; quem decide o que o jogador tem é o TempleService.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local EggConfig = require(Shared.Config.EggConfig)
local ItemText = require(Shared.ItemText)
local Types = require(Shared.Types)

local HAND_SCALE = 0.5 -- criaturas têm até 5 studs; na mão ficam com metade

type Items = { [string]: Types.Item }

local InventoryTools = {}

local tools: { [Player]: { [string]: Tool } } = {}

local rarityRank: { [string]: number } = {}
for index, rarity in EggConfig.rarities do
	rarityRank[rarity.id] = index
end

-- Ovos primeiro; depois região e raridade, das melhores para as piores.
local function comesBefore(a: Types.Item, b: Types.Item): boolean
	if a.kind ~= b.kind then
		return a.kind == "egg"
	elseif a.regionId ~= b.regionId then
		return a.regionId > b.regionId
	elseif a.rarity ~= b.rarity then
		return rarityRank[a.rarity] > rarityRank[b.rarity]
	end
	return a.id < b.id
end

local function createTool(item: Types.Item, model: Model): Tool
	local tool = Instance.new("Tool")
	tool.Name = ItemText.title(item)
	tool.ToolTip = ItemText.details(item)
	tool.CanBeDropped = false
	tool.ManualActivationOnly = true
	tool:SetAttribute("ItemId", item.id)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.one * 0.2
	handle.Transparency = 1
	handle.CanCollide = false
	handle.CanTouch = false
	handle.CanQuery = false
	handle.Massless = true
	handle.Parent = tool

	if item.kind == "creature" then
		model:ScaleTo(HAND_SCALE)
	end
	-- Em pé, à frente da mão.
	local size = model:GetExtentsSize()
	model:PivotTo(handle.CFrame * CFrame.new(0, -size.Y / 2, -size.Z / 2))
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = handle
			weld.Part1 = part
			weld.Parent = part
			part.Anchored = false
		end
	end
	model.Parent = tool
	return tool
end

-- Cria as Tools que faltam e remove as que sobraram, sem mexer nas demais nem na ordem delas.
function InventoryTools.sync(player: Player, items: Items, createModel: (item: Types.Item) -> Model)
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then
		return -- sem personagem ainda; rebuild roda quando ele nascer
	end
	local owned = tools[player] or {}
	tools[player] = owned

	for id, tool in owned do
		local item = items[id]
		if not item or item.slot then
			tool:Destroy()
			owned[id] = nil
		end
	end

	local missing: { Types.Item } = {}
	for id, item in items do
		if not item.slot and not owned[id] then
			table.insert(missing, item)
		end
	end
	table.sort(missing, comesBefore)
	for _, item in missing do
		local tool = createTool(item, createModel(item))
		owned[item.id] = tool
		tool.Parent = backpack
	end
end

-- O Roblox esvazia a mochila a cada nascimento.
function InventoryTools.rebuild(player: Player, items: Items, createModel: (item: Types.Item) -> Model)
	InventoryTools.clear(player)
	InventoryTools.sync(player, items, createModel)
end

function InventoryTools.clear(player: Player)
	for _, tool in tools[player] or {} do
		tool:Destroy()
	end
	tools[player] = nil
end

-- Põe o item na mão, no lugar do que estiver nela.
function InventoryTools.equip(player: Player, id: string)
	local tool = tools[player] and tools[player][id]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if tool and humanoid then
		humanoid:EquipTool(tool)
	end
end

-- Id do item equipado na mão.
function InventoryTools.getHeldId(player: Player): string?
	local character = player.Character
	local tool = character and character:FindFirstChildOfClass("Tool")
	local id = tool and tool:GetAttribute("ItemId")
	return if type(id) == "string" then id else nil
end

return InventoryTools
