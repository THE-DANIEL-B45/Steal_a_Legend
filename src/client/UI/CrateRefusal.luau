--!strict
-- Gaveta que desce do alto da tela, por cima dos avisos: por que o jogador não consegue atacar o caixote. Vermelha
-- e com som, porque ninguém via o aviso escuro de baixo.
-- Pequena e sem segurar toques, porque o jogador pode estar fugindo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")


local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))

-- O motivo que o servidor manda (CrateService). `icon` fica no lugar da foto; sem ele, é a da criatura. `seconds`: aberta. [TESTAR]
local REASONS: { [string]: { text: string, icon: string?, seconds: number } } = {
	tooWeak = { text = "This creature is too weak!", seconds = 2.5 },
	noCreature = { text = "You need a creature! Make one follow you.", icon = MenuKit.icons.paw, seconds = 4 },
	tutorial = { text = "Finish the tutorial to break crates.", icon = MenuKit.icons.lock, seconds = 3 },
}
local SIZE = Vector2.new(470, 104)
local HIDDEN = 40 -- parte de cima fora da tela, para a gaveta não descolar da borda ao passar do ponto
local PHOTO = 84
local OPEN = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local CLOSE = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local OPENED = UDim2.new(0.5, 0, 0, -HIDDEN)
local CLOSED = UDim2.new(0.5, 0, 0, -HIDDEN - SIZE.Y - 20)

local CrateRefusal = {}

local screen: ScreenGui
local drawer: Frame
local photo: ViewportFrame
local parts: { [string]: { GuiObject } } = {} -- o que só aparece em cada motivo
local shownAt = 0

function CrateRefusal.start()
	screen = Kit.screen("CrateRefusal", 12)
	screen.IgnoreGuiInset = true
	screen.Enabled = false
	-- Encolhe a partir do meio do alto da tela.
	local holder = Instance.new("Frame")
	holder.Name = "Holder"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.Position = UDim2.fromScale(0.5, 0)
	holder.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	local scale = Instance.new("UIScale")
	scale.Parent = holder
	holder.Parent = screen
	local function fit()
		local available = screen.AbsoluteSize
		scale.Scale = math.min(available.X * 0.6 / SIZE.X, available.Y * 0.2 / SIZE.Y, 1)
	end
	fit()
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	drawer = MenuKit.plate(holder, {
		name = "Drawer",
		size = Vector2.new(SIZE.X, SIZE.Y + HIDDEN),
		theme = "red",
		corner = 18,
		outline = 5,
	})
	drawer.AnchorPoint = Vector2.new(0.5, 0)
	drawer.Position = CLOSED
	local tile = MenuKit.plate(drawer, {
		name = "Creature",
		size = Vector2.new(PHOTO, PHOTO),
		at = Vector2.new(12, HIDDEN + 8),
		theme = "night",
		rays = true,
	})
	photo = Instance.new("ViewportFrame")
	photo.BackgroundTransparency = 1
	photo.Size = UDim2.new(1, -8, 1, -8)
	photo.Position = UDim2.fromOffset(4, 4)
	photo.ZIndex = 4
	photo.Parent = tile
	for name, reason in REASONS do
		local text = MenuKit.text(drawer, reason.text, {
			size = Vector2.new(SIZE.X - PHOTO - 40, 72),
			at = Vector2.new(PHOTO + 26, HIDDEN + 14),
			max = 36,
		})
		parts[name] = { text }
		if reason.icon then
			table.insert(parts[name], MenuKit.image(tile, reason.icon, { size = Vector2.new(64, 64), at = Vector2.new(10, 10), rotation = -8 }))
		end
	end
end

-- Outro aviso com a gaveta aberta só troca o que está nela e recomeça o tempo. A criatura só vem com `tooWeak`.
function CrateRefusal.show(reason: string, creatureId: string?, modifier: string?)
	photo:ClearAllChildren()
	if creatureId and modifier then
		fillPhoto(photo, creatureId, modifier, 1.2)
	end
	for name, objects in parts do
		for _, object in objects do
			object.Visible = name == reason
		end
	end
	screen.Enabled = true
	TweenService:Create(drawer, OPEN, { Position = OPENED }):Play()
	GameSounds.play("tooWeak")
	local now = os.clock()
	shownAt = now
	task.delay(REASONS[reason].seconds, function()
		if shownAt ~= now then
			return
		end
		local tween = TweenService:Create(drawer, CLOSE, { Position = CLOSED })
		tween:Play()
		tween.Completed:Wait()
		if shownAt == now then
			screen.Enabled = false
		end
	end)
end

return CrateRefusal
