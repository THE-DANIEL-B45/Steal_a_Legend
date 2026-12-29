--!strict
-- Avisos curtos que somem sozinhos.
local Kit = require(script.Parent.Kit)
local Translate = require(script.Parent:WaitForChild("Translate"))

local VISIBLE_SECONDS = 4
local MAX_VISIBLE = 3

local Toast = {}

local container: Frame
local visible: { TextLabel } = {}

local function remove(label: TextLabel)
	local index = table.find(visible, label)
	if index then
		table.remove(visible, index)
		label:Destroy()
	end
end

function Toast.start()
	container = Instance.new("Frame")
	container.Name = "Toasts"
	container.BackgroundTransparency = 1
	container.AnchorPoint = Vector2.new(0.5, 1)
	-- Acima do botão de pular e da barra de itens.
	container.Position = UDim2.new(0.5, 0, 1, -100)
	container.Size = UDim2.fromScale(0.9, 0)
	container.AutomaticSize = Enum.AutomaticSize.Y
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(360, math.huge)
	limit.Parent = container
	Kit.stack(container, Kit.gap)
	container.Parent = Kit.screen("Toasts", 20)
end

function Toast.show(message: string)
	if #visible >= MAX_VISIBLE then
		remove(visible[1])
	end
	local label = Kit.banner(container, "", Kit.colors.panel)
	Translate.set(label, message)
	table.insert(visible, label)
	task.delay(VISIBLE_SECONDS, remove, label)
end

return Toast
