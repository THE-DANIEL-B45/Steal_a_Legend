--!strict
-- Placas de upgrade na base do jogador: slots do templo e nível da esteira. Só o dono as vê, por cima das placas da
-- artista: um quadro com o antes → depois e um botão saliente, que se enche de verde conforme o dinheiro
-- junta e afunda quando apertado.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local SpeedConfig = require(Shared.Config.SpeedConfig)
local Types = require(Shared.Types)

local EffectParts = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("EffectParts"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local MenuFx = require(script.Parent:WaitForChild("MenuFx"))
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local Translate = require(script.Parent:WaitForChild("Translate"))
local findBase = require(script.Parent.findBase)
local request = require(script.Parent.request)

local rgb = Color3.fromRGB
local v2 = Vector2.new

-- Em studs, a partir do meio do quadro; a frente é -Z.
local BOARD = Vector3.new(9.8, 6, 0.3)
local BOARD_LIFT = 0.4 -- acima do meio da placa da artista, para cobri-la inteira
local FRAME = 0.45
local BUTTON = Vector3.new(8.6, 1.75, 0.7)
local BUTTON_Y = -1.65
local BUTTON_Z = -0.65
local PRESSED_Z = 0.4 -- quanto afunda
local BEACON_Y = 4.6
local BEACON_SIZE = 2.8

local PIXELS = 80 -- por stud
local MAX_DISTANCE = 70
local BEACON_DISTANCE = 150
local PRESS_SECONDS = 0.25
local TAP_SECONDS = 1.1 -- a mãozinha toca o botão uma vez a cada tanto

local GOLD = rgb(255, 190, 50)
local GOLD_LIGHT = rgb(255, 226, 120)
local RIM = rgb(24, 26, 40)
local BUTTON_READY = rgb(38, 135, 52)
local BUTTON_WAITING = rgb(60, 64, 88)
local BUTTON_MAX = rgb(200, 120, 15)

type Tile = { frame: Frame, label: TextLabel }
type Sign = {
	model: Model,
	button: Part,
	guis: { SurfaceGui },
	beacon: BillboardGui,
	beaconIcon: ImageLabel,
	title: TextLabel,
	note: TextLabel,
	before: Tile,
	arrow: ImageLabel,
	after: Tile,
	boardButton: TextButton,
	face: TextButton,
	fill: Frame,
	action: TextLabel,
	pill: Frame,
	price: TextLabel,
	hand: TextLabel,
	max: TextLabel,
	names: { upgrade: string, max: string },
	ready: boolean, -- dá para comprar agora
	inTutorial: boolean,
	busy: boolean,
	pressedAt: number,
	placed: boolean,
	filled: boolean, -- já recebeu os dados do jogador
}
type Info = { before: string, after: string?, note: string?, price: number? }

local UpgradeSigns = {}

local signs: { [string]: Sign } = {}

local function addPart(model: Model, name: string, size: Vector3, at: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.Size = size
	part.Position = at
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = model
	return part
end

-- Fica no PlayerGui, presa à peça por Adornee: é assim que botões no mundo recebem cliques.
local function addGui(name: string, part: Part): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS
	gui.MaxDistance = MAX_DISTANCE
	gui.LightInfluence = 0
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Adornee = part
	gui.Enabled = false
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

local function addHitArea(parent: Instance, name: string, z: number): TextButton
	local area = Instance.new("TextButton")
	area.Name = name
	area.Text = ""
	area.AutoButtonColor = false
	area.BackgroundTransparency = 1
	area.BorderSizePixel = 0
	area.Size = UDim2.fromScale(1, 1)
	area.ZIndex = z
	area.Parent = parent
	return area
end

local function addNumber(parent: Instance, options: MenuKit.TextOptions): TextLabel
	local label = MenuKit.text(parent, "", options)
	label.AutoLocalize = false
	return label
end

local function addTile(parent: Instance, name: string, at: Vector2, theme: MenuKit.Theme, icon: string, bright: boolean): Tile
	local size = v2(266, 170)
	local frame = MenuKit.plate(parent, { name = name, size = size, at = at, theme = theme, corner = 18, rays = bright })
	local pixels = if bright then 112 else 92
	MenuKit.image(frame, icon, { size = v2(pixels, pixels), at = v2((size.X - pixels) / 2, if bright then -6 else 8) })
	local label = addNumber(frame, {
		size = v2(size.X - 20, 66),
		at = v2(10, 100),
		max = if bright then 60 else 48,
		colors = if bright then MenuFx.text.gold else nil,
	})
	return { frame = frame, label = label }
end

local function press(sign: Sign, remote: string)
	if sign.busy or not sign.filled or sign.max.Visible then
		return
	end
	sign.busy = true
	sign.pressedAt = os.clock()
	local bought = request(remote)
	if bought then
		EffectParts.burst(sign.model:GetPivot().Position, GOLD_LIGHT, 40, 12)
	end
	sign.busy = false
end

local function createSign(partName: string, remote: string, theme: MenuKit.Theme, icon: string, names: { upgrade: string, max: string })
	local model = Instance.new("Model")
	model.Name = partName
	local board = addPart(model, "Board", BOARD, Vector3.zero, RIM)
	for _, side in { -1, 1 } do
		local x, y = side * BOARD.X / 2, side * BOARD.Y / 2
		addPart(model, "Frame", Vector3.new(FRAME, BOARD.Y + FRAME, 0.6), Vector3.new(x, 0, -0.1), GOLD)
		addPart(model, "Frame", Vector3.new(BOARD.X + FRAME, FRAME, 0.6), Vector3.new(0, y, -0.1), GOLD)
		for _, other in { -1, 1 } do
			addPart(model, "Corner", Vector3.new(0.95, 0.95, 0.8), Vector3.new(x, other * BOARD.Y / 2, -0.12), GOLD_LIGHT)
		end
	end
	addPart(model, "Rim", Vector3.new(BUTTON.X + 0.3, BUTTON.Y + 0.3, 0.4), Vector3.new(0, BUTTON_Y, -0.2), RIM)
	local button = addPart(model, "Button", BUTTON, Vector3.new(0, BUTTON_Y, BUTTON_Z), BUTTON_WAITING)
	model.WorldPivot = CFrame.identity

	-- Quadro
	local boardGui = addGui(partName, board)
	local width, height = BOARD.X * PIXELS, BOARD.Y * PIXELS
	local panel = MenuKit.plate(boardGui, { name = "Panel", size = v2(width, height), at = Vector2.zero, theme = theme, corner = 0, outline = 0 })
	MenuKit.image(panel, Icons.upgrade, { size = v2(88, 88), at = v2(34, 24) })
	local title = MenuKit.text(panel, "", {
		size = v2(width - 180, 84),
		at = v2(130, 26),
		max = 66,
		colors = MenuFx.text.gold,
		align = Enum.TextXAlignment.Left,
	})
	local before = addTile(panel, "Before", v2(42, 122), "slate", icon, false)
	local arrow = MenuKit.image(panel, MenuKit.icons.arrow, { size = v2(110, 110), at = v2(width / 2 - 55, 150) })
	local after = addTile(panel, "After", v2(width - 42 - 266, 122), "green", icon, true)
	local note = addNumber(panel, { size = v2(150, 36), at = v2(width / 2 - 75, 118), max = 28, colors = MenuFx.text.gold })
	local boardButton = addHitArea(panel, "BoardButton", 10)

	-- Botão
	local buttonGui = addGui(`{partName}Button`, button)
	local faceWidth, faceHeight = BUTTON.X * PIXELS, BUTTON.Y * PIXELS
	local face = addHitArea(buttonGui, "Face", 1)
	face.ClipsDescendants = true
	local track = MenuKit.plate(face, { name = "Track", size = v2(faceWidth, faceHeight), at = Vector2.zero, theme = "gray", corner = 0, outline = 0, z = 1 })
	local fill = MenuKit.plate(track, { name = "Progress", size = v2(faceWidth, faceHeight), at = Vector2.zero, theme = "green", corner = 0, outline = 0, z = 2 })
	MenuFx.gleam(fill, 0, 3)
	local action = MenuKit.text(face, "Upgrade", { size = v2(264, 100), at = v2(20, 20), max = 64 })
	local pill = MenuKit.plate(face, { name = "Price", size = v2(250, 92), at = v2(304, 24), theme = "night", corner = 24, studs = false, z = 5 })
	MenuKit.image(pill, Icons.money, { size = v2(80, 80), at = v2(6, 6) })
	local price = addNumber(pill, { size = v2(150, 76), at = v2(90, 8), max = 56 })
	local hand = MenuKit.text(face, "👆", { size = v2(112, 112), at = v2(faceWidth - 122, 18), max = 100, z = 8 })
	hand.AutoLocalize = false
	local max = MenuKit.text(face, "Max", { size = v2(faceWidth - 40, 110), at = v2(20, 15), max = 90, colors = MenuFx.text.gold })

	-- A seta que pula em cima da placa quando já dá para comprar.
	local beacon = Instance.new("BillboardGui")
	beacon.Name = `{partName}Beacon`
	beacon.ResetOnSpawn = false
	beacon.Size = UDim2.fromScale(BEACON_SIZE, BEACON_SIZE * 1.4)
	beacon.StudsOffsetWorldSpace = Vector3.new(0, BEACON_Y, 0)
	beacon.MaxDistance = BEACON_DISTANCE
	beacon.LightInfluence = 0
	beacon.Adornee = board
	beacon.Enabled = false
	local beaconIcon = Instance.new("ImageLabel")
	beaconIcon.BackgroundTransparency = 1
	beaconIcon.Image = Icons.upgrade
	beaconIcon.ScaleType = Enum.ScaleType.Fit
	beaconIcon.AnchorPoint = v2(0.5, 1)
	beaconIcon.Size = UDim2.fromScale(1, 0.72)
	beaconIcon.Parent = beacon
	beacon.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local sign: Sign = {
		model = model,
		button = button,
		guis = { boardGui, buttonGui },
		beacon = beacon,
		beaconIcon = beaconIcon,
		title = title,
		note = note,
		before = before,
		arrow = arrow,
		after = after,
		boardButton = boardButton,
		face = face,
		fill = fill,
		action = action,
		pill = pill,
		price = price,
		hand = hand,
		max = max,
		names = names,
		ready = false,
		inTutorial = true,
		busy = false,
		pressedAt = 0,
		placed = false,
		filled = false,
	}
	signs[partName] = sign
	local function onActivated()
		press(sign, remote)
	end
	face.Activated:Connect(onActivated)
	boardButton.Activated:Connect(onActivated)
end

local function setSign(partName: string, info: Info, state: Types.PlayerState)
	local sign = signs[partName]
	local price = info.price
	local ready = price ~= nil and state.money >= price
	sign.filled = true
	sign.ready = ready
	sign.title.Text = if price then sign.names.upgrade else sign.names.max
	sign.note.Text = info.note or ""
	Translate.set(sign.before.label, info.before)
	Translate.set(sign.after.label, info.after or info.before)

	-- No máximo sobra um quadro só, no meio.
	local middle = BOARD.X * PIXELS / 2
	sign.before.frame.Visible = price ~= nil
	sign.arrow.Visible = price ~= nil
	sign.after.frame.Position = UDim2.fromOffset(if price then middle * 2 - 42 - 266 else middle - 133, 122)
	sign.note.Position = if price then UDim2.fromOffset(middle, 136) else UDim2.fromOffset(middle + 230, 200)

	local fraction = if price then math.clamp(state.money / price, 0, 1) else 1
	sign.fill.Size = UDim2.fromScale(fraction, 1)
	sign.fill.Visible = fraction > 0
	MenuKit.setTheme(sign.fill, if price then "green" else "gold")
	sign.button.Color = if not price then BUTTON_MAX elseif ready then BUTTON_READY else BUTTON_WAITING

	sign.max.Visible = price == nil
	sign.action.Visible = price ~= nil
	sign.pill.Visible = price ~= nil
	sign.hand.Visible = ready
	sign.boardButton.Visible = ready -- sem dinheiro, só o botão responde, para um toque na placa não abrir a loja
	-- Com dinheiro, o preço; sem, quanto já juntou.
	local pillWidth = if ready then 250 else 364
	sign.pill.Size = UDim2.fromOffset(pillWidth, 92)
	sign.price.Size = UDim2.fromOffset(pillWidth - 104, 76)
	sign.price.Position = UDim2.fromOffset(90 + (pillWidth - 104) / 2, 46)
	if price then
		sign.price.Text = if ready then `${Format.number(price)}` else `${Format.number(state.money)} / ${Format.number(price)}`
	end
	sign.inTutorial = state.tutorialStep ~= "done"
end

-- Botão que respira e afunda, mão que toca e seta que pula.
local function animate()
	local now = os.clock()
	for _, sign in signs do
		if not sign.placed then
			continue
		end
		local since = (now - sign.pressedAt) / PRESS_SECONDS
		local pressed = if since < 1 then math.sin(since * math.pi) else 0
		-- A mão desce no fim do ciclo, e o botão cede um pouco junto.
		local tap = if sign.ready then math.max(0, math.sin(now / TAP_SECONDS * 2 * math.pi)) ^ 3 else 0
		local depth = math.max(pressed * PRESSED_Z, tap * PRESSED_Z * 0.45)
		sign.button.CFrame = sign.model:GetPivot() * CFrame.new(0, BUTTON_Y, BUTTON_Z + depth)
		if sign.ready then
			local pixels = 112 - tap * 24
			sign.hand.Size = UDim2.fromOffset(pixels, pixels)
			sign.hand.Rotation = -10 + tap * 10
			local bounce = math.abs(math.sin(now * 3.2))
			sign.beaconIcon.Position = UDim2.fromScale(0.5, 1 - bounce * 0.26)
		end
	end
end

function UpgradeSigns.start()
	createSign("TempleSign", "BuySlots", "blue", Icons.creatures, { upgrade = "Upgrade temple", max = "Temple" })
	createSign("TreadmillSign", "BuyTreadmill", "purple", Icons.velocidade, { upgrade = "Upgrade treadmill", max = "Treadmill" })
	RunService.RenderStepped:Connect(animate)
end

function UpgradeSigns.update(state: Types.PlayerState)
	local slots = Formulas.nextSlotUpgrade(state.slotCount)
	local extra = if state.extraSlots > 0 then ` (+{state.extraSlots})` else ""
	setSign("TempleSign", {
		before = `{state.slotCount} slots{extra}`,
		after = if slots then `{slots.slots} slots{extra}` else nil,
		price = slots and slots.price,
	}, state)

	local _, multiplier = Formulas.rebirthMultipliers(state.rebirths)
	local nextLevel = SpeedConfig.treadmillLevels[state.treadmillLevel + 1]
	local function gain(level: SpeedConfig.TreadmillLevel): string
		return `+{Format.gain(level.gainPerSecond * multiplier)}/s`
	end
	setSign("TreadmillSign", {
		before = gain(SpeedConfig.treadmillLevels[state.treadmillLevel]),
		after = if nextLevel then gain(nextLevel) else nil,
		note = if state.passes.vip then "VIP: +20%" else nil,
		price = nextLevel and nextLevel.price,
	}, state)
	UpgradeSigns.tick()
end

-- A placa pode sumir e voltar com o streaming.
function UpgradeSigns.tick()
	local base = findBase()
	for partName, sign in signs do
		local part = base and base:FindFirstChild(partName)
		local placed = sign.filled and part ~= nil and part:IsA("BasePart")
		if placed then
			sign.model:PivotTo((part :: BasePart).CFrame * CFrame.new(0, BOARD_LIFT, 0))
		end
		if placed ~= sign.placed then
			sign.placed = placed
			sign.model.Parent = if placed then Workspace else nil
			for _, gui in sign.guis do
				gui.Enabled = placed
			end
		end
		-- No tutorial, quem aponta é a seta dele.
		sign.beacon.Enabled = placed and sign.ready and not sign.inTutorial
	end
end

return UpgradeSigns
