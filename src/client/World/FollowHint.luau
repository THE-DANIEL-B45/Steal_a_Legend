--!strict
-- Passo "follow" do tutorial: letras grandes e uma seta em cima da criatura pedindo que o jogador a faça segui-lo, e o
-- motivo. Poucos jogos têm isso, então a trilha e o cartão não bastam. Fica presa à tela, e não ao mundo: ao lado de uma
-- criatura alta, o que está em cima dela sairia da tela. Medidas em TutorialTrailConfig.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local settings = require(Config:WaitForChild("TutorialTrailConfig")).hint
local TutorialConfig = require(Config:WaitForChild("TutorialConfig"))
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local MenuFx = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("MenuFx"))
local HatchShow = require(script.Parent:WaitForChild("HatchShow"))

-- Em pixels de um quadro de tamanho fixo, que encolhe inteiro com a distância e com a tela.
local CANVAS = Vector2.new(620, 220)
local TITLE_HEIGHT, REASON_HEIGHT, ARROW = 84, 56, 70
local BOUNCE = 14

local FollowHint = {}

local canvas: Frame
local scale: UIScale
local arrow: TextLabel
local target: Vector3?

local function draw()
	local camera = Workspace.CurrentCamera
	local at = target
	if not at or camera.CameraType == Enum.CameraType.Scriptable or HatchShow.isPlaying() then
		canvas.Visible = false
		return
	end
	local point = camera:WorldToViewportPoint(at + Vector3.yAxis * settings.height)
	-- Atrás da câmera, quem aponta é a seta aos pés do jogador.
	canvas.Visible = point.Z > 0
	if point.Z <= 0 then
		return
	end
	local view = camera.ViewportSize
	local biggest = math.min(settings.maxWidth, view.X * settings.screenShare)
	local width = math.clamp(biggest * settings.fullDistance / point.Z, biggest * settings.minScale, biggest)
	scale.Scale = width / CANVAS.X
	local height = width * CANVAS.Y / CANVAS.X
	canvas.Position = UDim2.fromOffset(
		math.clamp(point.X, width / 2, math.max(width / 2, view.X * settings.right - width / 2)),
		math.clamp(point.Y, view.Y * settings.top + height, view.Y * settings.bottom)
	)
	arrow.Position = UDim2.fromOffset(CANVAS.X / 2, CANVAS.Y - BOUNCE * math.abs(math.sin(os.clock() * 4)))
end

function FollowHint.start()
	local screen = Instance.new("ScreenGui")
	screen.Name = "FollowHint"
	screen.IgnoreGuiInset = true
	screen.ResetOnSpawn = false
	screen.DisplayOrder = -1 -- embaixo do HUD e das janelas
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	canvas = Instance.new("Frame")
	canvas.BackgroundTransparency = 1
	canvas.AnchorPoint = Vector2.new(0.5, 1)
	canvas.Size = UDim2.fromOffset(CANVAS.X, CANVAS.Y)
	canvas.Visible = false
	scale = Instance.new("UIScale")
	scale.Parent = canvas
	canvas.Parent = screen
	MenuFx.wave(canvas, TutorialConfig.followTitle, {
		size = Vector2.new(CANVAS.X, TITLE_HEIGHT),
		at = Vector2.zero,
		max = 66,
		colors = MenuFx.flow.offer,
	})
	MenuFx.wave(canvas, TutorialConfig.followReason, {
		size = Vector2.new(CANVAS.X, REASON_HEIGHT),
		at = Vector2.new(0, TITLE_HEIGHT - 6),
		max = 44,
		colors = MenuFx.flow.sky,
	})
	arrow = Instance.new("TextLabel")
	arrow.Name = "Arrow"
	arrow.AnchorPoint = Vector2.new(0.5, 1)
	arrow.Size = UDim2.fromOffset(ARROW * 1.4, ARROW)
	arrow.Text = "▼"
	arrow.TextScaled = true
	TextStyle.apply(arrow, { MenuFx.flow.gold[2], MenuFx.flow.gold[1] })
	arrow.Parent = canvas
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	RunService.RenderStepped:Connect(draw)
end

-- O lugar da criatura; nil esconde.
function FollowHint.set(at: Vector3?)
	target = at
end

return FollowHint
