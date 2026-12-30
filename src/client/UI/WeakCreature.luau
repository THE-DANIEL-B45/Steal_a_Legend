--!strict
-- Gaveta que desce do alto da tela, por cima dos avisos: a criatura seguidora não consegue quebrar o caixote.
-- Pequena e sem segurar toques, porque o jogador pode estar fugindo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")


local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local fillPhoto = require(script.Parent:WaitForChild("fillPhoto"))

local SECONDS = 2.5 -- [TESTAR] aberta
local SIZE = Vector2.new(470, 104)
local HIDDEN = 40 -- parte de cima fora da tela, para a gaveta não descolar da borda ao passar do ponto
local PHOTO = 84
local OPEN = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local CLOSE = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local OPENED = UDim2.new(0.5, 0, 0, -HIDDEN)
local CLOSED = UDim2.new(0.5, 0, 0, -HIDDEN - SIZE.Y - 20)

local WeakCreature = {}

local screen: ScreenGui
local drawer: Frame
local photo: ViewportFrame
local shownAt = 0

function WeakCreature.start()
	screen = Kit.screen("WeakCreature", 12)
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
	MenuKit.text(drawer, "This creature is too weak!", {
		size = Vector2.new(SIZE.X - PHOTO - 40, 60),
		at = Vector2.new(PHOTO + 26, HIDDEN + 20),
		max = 36,
	})
end

-- Outro aviso com a gaveta aberta só troca a foto e recomeça o tempo.
function WeakCreature.show(creatureId: string, modifier: string)
	photo:ClearAllChildren()
	fillPhoto(photo, creatureId, modifier, 1.2)
	screen.Enabled = true
	TweenService:Create(drawer, OPEN, { Position = OPENED }):Play()
	GameSounds.play("tooWeak")
	local now = os.clock()
	shownAt = now
	task.delay(SECONDS, function()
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

return WeakCreature
