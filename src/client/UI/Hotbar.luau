--!strict
-- Barra de itens, no lugar da do Roblox, que só mostra o nome de cada um: aqui cada item tem a sua foto.
-- Os itens continuam sendo as Tools da mochila do Roblox (InventoryTools); a barra só as mostra e põe na mão.
-- O que não cabe na barra fica em uma grade, aberta pelo botão "+12".
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Formulas = require(Shared:WaitForChild("Formulas"))
local ItemText = require(Shared:WaitForChild("ItemText"))
local Types = require(Shared.Types)

local EggCard = require(script.Parent:WaitForChild("EggCard"))
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local Translate = require(script.Parent:WaitForChild("Translate"))
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))
local toolPhoto = require(script.Parent:WaitForChild("toolPhoto"))

local SLOT = 78 -- pixels, antes da escala da tela
local GAP = 8
local MIN_SCALE = 0.66 -- menor que isso, o slot fica pequeno para o dedo
local MAX_SLOTS = 10
local MIN_SLOTS = 3
local WIDTH_SHARE = 0.46 -- da tela: dos lados ficam o dinheiro, o botão de pular e o de atirar
local GRID_COLUMNS = 6
local GRID_ROWS = 3
local NAME_SECONDS = 2.5
local EGG_SECONDS = 5 -- sem mouse, o quadro do ovo aparece ao pegá-lo na mão; com mouse, só enquanto ele está em cima
local SELECTED = Color3.fromRGB(190, 255, 70)
local PRESS = TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local KEYS = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.Six] = 6,
	[Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8,
	[Enum.KeyCode.Nine] = 9,
	[Enum.KeyCode.Zero] = 10,
}

type Slot = {
	button: TextButton,
	plate: Frame,
	photo: ViewportFrame,
	number: TextLabel,
	selected: UIStroke,
	scale: UIScale,
	dressed: boolean, -- já tem foto e cor
}

local Hotbar = {}

local player = Players.LocalPlayer
local screen: ScreenGui
local bar: Frame
local grid: Frame
local list: ScrollingFrame
local more: MenuKit.Button
local moreHolder: Frame
local nameLabel: TextLabel
local detailsLabel: TextLabel
local barRoot: Frame
local rowFrame: Frame
local barScale: UIScale
local above: { [number]: GuiObject } = {} -- de baixo para cima
local aboveHeight = 0

local order: { Tool } = {}
local slots: { [Tool]: Slot } = {}
local capacity = MAX_SLOTS
local items: { [string]: Types.Item } = {}
local state: Types.PlayerState?
local card: EggCard.Card
local hovered: Tool? -- com o mouse em cima
local shownEgg: Tool? -- acabou de ir para a mão, em um aparelho sem mouse
local held: Tool?
local nameShownAt = 0
local queued = false

local function getHumanoid(): Humanoid?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return if humanoid and humanoid.Health > 0 then humanoid else nil
end

local function getItem(tool: Tool): Types.Item?
	local id = tool:GetAttribute("ItemId")
	return if type(id) == "string" then items[id] else nil
end

-- Os itens chegam pelo StateChanged, às vezes depois da Tool.
local function dress(tool: Tool, slot: Slot)
	if slot.dressed then
		return
	end
	local item = getItem(tool)
	if tool:GetAttribute("ItemId") and not item then
		return
	end
	slot.dressed = true
	if item then
		local rarity = if item.kind == "creature" then ItemText.rarity(item.creatureId, item.rarity) else item.rarity
		MenuKit.setTheme(slot.plate, MenuKit.rarityThemes[rarity])
	end
	MenuKit.whenVisible(slot.button, function()
		if item and item.kind == "creature" then
			fillPhoto(slot.photo, item.creatureId, item.modifier, 1.25)
			return
		end
		toolPhoto(slot.photo, tool, item == nil)
	end)
end

-- O quadro do ovo com o mouse em cima ou, sem mouse, do que acabou de ir para a mão. Ele toma o lugar do nome.
local function updateCard()
	local tool = hovered or shownEgg
	local item = if tool then getItem(tool) else nil
	if not item or item.kind ~= "egg" or not state then
		card.frame.Visible = false
		return
	end
	local amulet = Formulas.equippedAmulet(state.equippedAmulets, "hatch")
	card.show(item, Formulas.playerHatchSeconds(item, if amulet then amulet.multiplier else 1, state.passes.fastHatch == true))
	local lift = if grid.Visible then grid.Size.Y.Offset + 14 else aboveHeight
	card.frame.Position = UDim2.new(0.5, 0, 1, -(SLOT + 20 + lift))
	card.frame.Visible = true
	nameLabel.Visible, detailsLabel.Visible = false, false
end

-- O Roblox nem sempre avisa que o mouse saiu (o item muda de tamanho ou de lugar): confere enquanto o quadro está aberto.
local watching = false
local function watchMouse()
	if watching then
		return
	end
	watching = true
	while hovered do
		task.wait(0.1)
		local slot = if hovered then slots[hovered] else nil
		local mouse = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
		local from = if slot then slot.button.AbsolutePosition else Vector2.zero
		local to = if slot then from + slot.button.AbsoluteSize else Vector2.zero
		if mouse.X < from.X or mouse.Y < from.Y or mouse.X > to.X or mouse.Y > to.Y then
			hovered = nil
		end
	end
	watching = false
	updateCard()
end

local function setGridOpen(open: boolean)
	grid.Visible = open and #order > capacity
	updateCard()
end

local function select(tool: Tool)
	local humanoid = getHumanoid()
	if not humanoid then
		return
	elseif tool.Parent == player.Character then
		humanoid:UnequipTools()
	else
		humanoid:EquipTool(tool)
	end
end

-- Da grade, o item escolhido vai para o último slot da barra, para ficar à vista.
local function choose(tool: Tool)
	local index = table.find(order, tool)
	if index and index > capacity then
		order[index], order[capacity] = order[capacity], tool
		setGridOpen(false)
	end
	select(tool)
	Hotbar.refresh()
end

local function createSlot(tool: Tool): Slot
	local button = Instance.new("TextButton")
	button.Name = tool.Name
	button.Text = ""
	button.BackgroundTransparency = 1
	button.Size = UDim2.fromOffset(SLOT, SLOT)
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 1)
	holder.Position = UDim2.fromScale(0.5, 1)
	holder.Size = UDim2.fromScale(1, 1)
	local scale = Instance.new("UIScale")
	scale.Parent = holder
	holder.Parent = button

	local plate = MenuKit.plate(holder, { size = Vector2.new(SLOT, SLOT), theme = "slate", studs = false })
	local photo = Instance.new("ViewportFrame")
	photo.BackgroundTransparency = 1
	photo.Position = UDim2.fromOffset(3, 3)
	photo.Size = UDim2.new(1, -6, 1, -6)
	photo.ZIndex = 4
	photo.Parent = plate
	local number = MenuKit.text(plate, "", {
		size = Vector2.new(26, 26),
		at = Vector2.new(2, 1),
		max = 24,
		outline = 3,
	})
	local ring = Instance.new("Frame")
	ring.BackgroundTransparency = 1
	ring.Size = UDim2.fromScale(1, 1)
	ring.ZIndex = 7
	MenuKit.corner(ring, 12)
	local selected = MenuKit.stroke(ring, SELECTED, 5)
	selected.Enabled = false
	ring.Parent = plate

	button.Activated:Connect(function()
		choose(tool)
	end)
	-- Só o mouse: no toque, o quadro abre ao pegar o ovo.
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			hovered = tool
			updateCard()
			watchMouse()
		end
	end)
	button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement and hovered == tool then
			hovered = nil
			updateCard()
		end
	end)
	return {
		button = button,
		plate = plate,
		photo = photo,
		number = number,
		selected = selected,
		scale = scale,
		dressed = false,
	}
end

local function hasMouse(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
end

local function showName(tool: Tool)
	local item = getItem(tool)
	nameLabel.Text = tool.Name
	Translate.set(detailsLabel, if item then ItemText.details(item) else "")
	nameLabel.Visible, detailsLabel.Visible = true, true
	local isEgg = item ~= nil and item.kind == "egg" and not hasMouse()
	shownEgg = if isEgg then tool else nil
	updateCard()
	local now = os.clock()
	nameShownAt = now
	task.delay(if isEgg then EGG_SECONDS else NAME_SECONDS, function()
		if nameShownAt == now then
			nameLabel.Visible, detailsLabel.Visible = false, false
			shownEgg = nil
			updateCard()
		end
	end)
end

-- Na mochila ou na mão, na ordem em que chegaram; o bastão é sempre o primeiro e o estilingue, o segundo.
local function updateOrder()
	local present: { [Tool]: boolean } = {}
	local found: { Tool } = {}
	for _, container in { player:FindFirstChildOfClass("Backpack") :: Instance?, player.Character :: Instance? } do
		for _, tool in container:GetChildren() do
			if tool:IsA("Tool") then
				present[tool] = true
				table.insert(found, tool)
			end
		end
	end
	for index = #order, 1, -1 do
		local tool = order[index]
		if not present[tool] then
			table.remove(order, index)
			slots[tool].button:Destroy()
			slots[tool] = nil
			hovered = if hovered == tool then nil else hovered
			shownEgg = if shownEgg == tool then nil else shownEgg
		end
	end
	for _, tool in found do
		if slots[tool] then
			continue
		end
		slots[tool] = createSlot(tool)
		if tool:GetAttribute("IsBat") then
			table.insert(order, 1, tool)
		elseif tool:GetAttribute("IsSlingshot") then
			table.insert(order, math.min(2, #order + 1), tool)
		else
			table.insert(order, tool)
		end
	end
end

function Hotbar.refresh()
	updateOrder()
	local hasKeyboard = UserInputService.KeyboardEnabled
	local character = player.Character
	local nowHeld: Tool? = nil
	for index, tool in order do
		local slot = slots[tool]
		local inBar = index <= capacity
		slot.button.LayoutOrder = index
		slot.button.Parent = if inBar then bar else list
		slot.number.Text = if inBar and hasKeyboard then tostring(index % 10) else ""
		dress(tool, slot)
		local isHeld = tool.Parent == character
		if slot.selected.Enabled ~= isHeld then
			slot.selected.Enabled = isHeld
			TweenService:Create(slot.scale, PRESS, { Scale = if isHeld then 1.12 else 1 }):Play()
		end
		if isHeld then
			nowHeld = tool
		end
	end
	if nowHeld and nowHeld ~= held then
		showName(nowHeld)
	end
	if not nowHeld then
		shownEgg = nil
	end
	held = nowHeld
	updateCard()
	local extra = #order - capacity
	moreHolder.Visible = extra > 0
	more.set(`+{math.max(extra, 0)}`, "blue", true)
	if extra <= 0 then
		setGridOpen(false)
	end
end

-- Uma mudança mexe em várias Tools de uma vez: desenha só no fim.
local function queueRefresh()
	if queued then
		return
	end
	queued = true
	task.defer(function()
		queued = false
		Hotbar.refresh()
	end)
end

local function watch(container: Instance)
	container.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			queueRefresh()
		end
	end)
	container.ChildRemoved:Connect(function(child)
		if child:IsA("Tool") then
			queueRefresh()
		end
	end)
	queueRefresh()
end

local function onKey(input: InputObject, processed: boolean)
	if processed or not screen.Enabled then
		return
	end
	local index = KEYS[input.KeyCode]
	if index then
		if index <= capacity and order[index] then
			select(order[index])
		end
	elseif input.KeyCode == Enum.KeyCode.Backquote then
		setGridOpen(not grid.Visible)
	elseif input.KeyCode == Enum.KeyCode.ButtonL1 or input.KeyCode == Enum.KeyCode.ButtonR1 then
		local count = math.min(#order, capacity)
		if count == 0 then
			return
		end
		local step = if input.KeyCode == Enum.KeyCode.ButtonR1 then 1 else -1
		local current = if held then table.find(order, held) else nil
		local target = order[if current then (current - 1 + step) % count + 1 else 1]
		if target ~= held then
			select(target)
		end
	end
end

local function newList(parent: Instance, name: string): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.AutomaticSize = Enum.AutomaticSize.XY
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, GAP)
	layout.Parent = frame
	frame.Parent = parent
	return frame
end

local function createGrid(parent: Instance)
	local width = GRID_COLUMNS * (SLOT + GAP) + GAP * 3
	local height = GRID_ROWS * (SLOT + GAP) + GAP * 2
	grid = MenuKit.plate(parent, { name = "Grid", size = Vector2.new(width, height), theme = "night" })
	grid.AnchorPoint = Vector2.new(0.5, 1)
	grid.Position = UDim2.new(0.5, 0, 1, -(SLOT + 22))
	grid.Active = true -- não deixa o toque passar para o jogo
	grid.Visible = false
	list = Instance.new("ScrollingFrame")
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.fromOffset(GAP, GAP)
	list.Size = UDim2.new(1, -GAP * 2, 1, -GAP * 2)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 8
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ZIndex = 5
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 6)
	padding.PaddingBottom = UDim.new(0, 6)
	padding.PaddingLeft = UDim.new(0, 4)
	padding.Parent = list
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.fromOffset(SLOT, SLOT)
	layout.CellPadding = UDim2.fromOffset(GAP, GAP)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	list.Parent = grid
end

function Hotbar.start()
	screen = Instance.new("ScreenGui")
	screen.Name = "Hotbar"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 2
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- O Roblox pode ainda não ter registrado esta função logo na entrada.
	task.spawn(function()
		while not pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Backpack, false) do
			task.wait(1)
		end
	end)

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.BackgroundTransparency = 1
	root.AnchorPoint = Vector2.new(0.5, 1)
	root.Position = UDim2.new(0.5, 0, 1, -8)
	root.Size = UDim2.fromOffset(600, 500)
	local scale = Instance.new("UIScale")
	scale.Parent = root
	barScale = scale
	local row = newList(root, "Row")
	rowFrame = row
	row.AnchorPoint = Vector2.new(0.5, 1)
	row.Position = UDim2.fromScale(0.5, 1)
	bar = newList(row, "Bar")
	moreHolder = Instance.new("Frame")
	moreHolder.Name = "More"
	moreHolder.BackgroundTransparency = 1
	moreHolder.LayoutOrder = 1
	moreHolder.Size = UDim2.fromOffset(SLOT, SLOT)
	moreHolder.Parent = row
	more = MenuKit.button(moreHolder, {
		name = "Button",
		size = Vector2.new(SLOT, SLOT),
		theme = "blue",
		text = "",
		max = 34,
		onActivated = function()
			setGridOpen(not grid.Visible)
		end,
	})
	createGrid(root)

	nameLabel = MenuKit.text(root, "", { size = Vector2.new(600, 38), at = Vector2.new(0, 500 - SLOT - 82), max = 34 })
	detailsLabel = MenuKit.text(root, "", { size = Vector2.new(600, 26), at = Vector2.new(0, 500 - SLOT - 46), max = 22 })
	nameLabel.Visible, detailsLabel.Visible = false, false
	card = EggCard.create(root)
	root.Parent = screen
	barRoot = root
	screen.Parent = player:WaitForChild("PlayerGui")

	HudKit.onResize(function()
		local camera = Workspace.CurrentCamera
		scale.Scale = math.max(HudKit.getScale(), MIN_SCALE)
		local width = (if camera then camera.ViewportSize.X else 1000) * WIDTH_SHARE
		capacity = math.clamp(math.floor(width / ((SLOT + GAP) * scale.Scale)), MIN_SLOTS, MAX_SLOTS)
		queueRefresh()
	end)

	-- A mochila é outra a cada nascimento.
	player.ChildAdded:Connect(function(child)
		if child:IsA("Backpack") then
			watch(child)
		end
	end)
	local backpack = player:FindFirstChildOfClass("Backpack")
	if backpack then
		watch(backpack)
	end
	player.CharacterAdded:Connect(watch)
	if player.Character then
		watch(player.Character)
	end
	UserInputService.InputBegan:Connect(onKey)
end

function Hotbar.update(newState: Types.PlayerState)
	state = newState
	items = newState.items
	queueRefresh()
end

-- Põe `object` acima da barra, na mesma escala; o nome do item sobe para dar lugar. nil = tira.
-- `place`: 1 fica colado na barra (bastão), 2 em cima dele (lanterna).
function Hotbar.setAbove(place: number, object: GuiObject?)
	local old = above[place]
	if old and old ~= object then
		old.Parent = nil
	end
	above[place] = object :: any
	local height = 0
	for index = 1, 2 do
		local item = above[index]
		if item then
			local position = UDim2.new(0.5, 0, 1, -(SLOT + 14 + height))
			if item.Parent == barRoot then
				TweenService:Create(item, PRESS, { Position = position }):Play()
			else
				item.AnchorPoint = Vector2.new(0.5, 1)
				item.Position = position
				item.Parent = barRoot
			end
			height += item.Size.Y.Offset + 10
		end
	end
	for _, label in { nameLabel, detailsLabel } do
		label.Position += UDim2.fromOffset(0, aboveHeight - height)
	end
	aboveHeight = height
	updateCard()
end

-- Largura da fileira de itens, na escala da barra.
function Hotbar.getWidth(): number
	return rowFrame.AbsoluteSize.X / barScale.Scale
end

-- Da borda de baixo da tela ao alto da fileira de itens, em pixels.
function Hotbar.getHeight(): number
	return 8 + SLOT * math.max(HudKit.getScale(), MIN_SCALE)
end

function Hotbar.isVisible(): boolean
	return screen ~= nil and screen.Enabled
end

-- Com uma janela aberta a barra some: os toques passariam por baixo dela.
function Hotbar.setVisible(visible: boolean)
	if screen then
		screen.Enabled = visible
		if not visible then
			hovered = nil
			updateCard()
		end
	end
end

return Hotbar
