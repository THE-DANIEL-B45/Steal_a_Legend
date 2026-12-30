--!strict
-- Ovo de presente na frente da própria base (GiftConfig): "Volte amanhã" em onda, o tempo que falta e, quando ele
-- acaba, a opção de pegar. Cada um só vê o seu: o dos outros sai do mapa neste aparelho. O pedestal e o ovo são do servidor (GiftService), que confere tudo de novo.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EggLookConfig = require(Shared:WaitForChild("Config"):WaitForChild("EggLookConfig"))
local Format = require(Shared:WaitForChild("Format"))
local Formulas = require(Shared:WaitForChild("Formulas"))
local Label = require(Shared:WaitForChild("Label"))
local GiftConfig = require(Shared.Config:WaitForChild("GiftConfig"))
local NameTagConfig = require(Shared.Config:WaitForChild("NameTagConfig"))
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared:WaitForChild("Types"))

local UI = script.Parent.Parent:WaitForChild("UI")
local MenuFx = require(UI:WaitForChild("MenuFx"))
local findBase = require(UI:WaitForChild("findBase"))
local request = require(UI:WaitForChild("request"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

-- Em pixels de um quadro de tamanho fixo, que encolhe inteiro com a distância: as letras em onda usam pixels.
local CANVAS = Vector2.new(720, 230)
local WAVE_HEIGHT, TIMER_HEIGHT = 130, 100
local LETTER = 110

local GiftEgg = {}

local startedAt: number?
local gui: BillboardGui
local canvas: Frame
local timer: TextLabel
local wave: Frame?
local waveText = ""
local prompt: ProximityPrompt?
local waiting = false -- pedido em andamento

local function write(text: string, colors: { Color3 }, top: number)
	if waveText == text then
		return
	end
	waveText = text
	if wave then
		wave:Destroy()
	end
	wave = MenuFx.wave(canvas, text, {
		size = Vector2.new(CANVAS.X, WAVE_HEIGHT),
		at = Vector2.new(0, top),
		max = LETTER,
		colors = colors,
	})
end

local function claim(position: Vector3)
	if waiting then
		return
	end
	waiting = true
	if request("ClaimGift") then
		EffectParts.burst(position, EggLookConfig.looks[GiftConfig.rarity].tone, 60, 12)
	end
	waiting = false
end

-- A peça pode sumir e voltar com o streaming, e levar o prompt junto.
local function getPrompt(pad: BasePart, height: number): ProximityPrompt
	if prompt and prompt.Parent == pad then
		return prompt
	elseif prompt then
		prompt:Destroy()
	end
	local new = Instance.new("ProximityPrompt")
	new.ActionText = "Grab egg"
	new.ObjectText = Label.egg(GiftConfig.rarity)
	new.MaxActivationDistance = GiftConfig.distance
	new.RequiresLineOfSight = false
	new.Enabled = false
	new.Triggered:Connect(function()
		claim(pad.Position + Vector3.yAxis * height)
	end)
	new.Parent = pad
	prompt = new
	return new
end

-- Se o servidor mandar o pedestal de novo, por exemplo pelo streaming, a etiqueta avisa outra vez.
local function hideOther(pedestal: Instance)
	local base = pedestal.Parent
	if base and base:GetAttribute("OwnerUserId") ~= Players.LocalPlayer.UserId then
		pedestal.Parent = nil
	end
end

function GiftEgg.start()
	CollectionService:GetInstanceAddedSignal("GiftPedestal"):Connect(function(pedestal)
		task.defer(hideOther, pedestal)
	end)
	for _, pedestal in CollectionService:GetTagged("GiftPedestal") do
		hideOther(pedestal)
	end
	gui = Instance.new("BillboardGui")
	gui.Name = "GiftEgg"
	gui.Size = UDim2.fromScale(GiftConfig.textWidth, GiftConfig.textWidth * CANVAS.Y / CANVAS.X)
	gui.MaxDistance = GiftConfig.textDistance
	gui.LightInfluence = 0
	gui.ClipsDescendants = false
	gui.ResetOnSpawn = false
	gui.Enabled = false

	canvas = Instance.new("Frame")
	canvas.BackgroundTransparency = 1
	canvas.AnchorPoint = Vector2.new(0.5, 0.5)
	canvas.Position = UDim2.fromScale(0.5, 0.5)
	canvas.Size = UDim2.fromOffset(CANVAS.X, CANVAS.Y)
	local scale = Instance.new("UIScale")
	scale.Parent = canvas
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		scale.Scale = gui.AbsoluteSize.X / CANVAS.X
	end)
	canvas.Parent = gui

	timer = Instance.new("TextLabel")
	timer.Name = "Timer"
	timer.Position = UDim2.fromOffset(0, WAVE_HEIGHT)
	timer.Size = UDim2.fromOffset(CANVAS.X, TIMER_HEIGHT)
	timer.TextScaled = true
	TextStyle.apply(timer, NameTagConfig.timer)
	timer.Parent = canvas
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

function GiftEgg.update(state: Types.PlayerState)
	startedAt = state.giftStartedAt
	GiftEgg.tick()
end

function GiftEgg.tick()
	local base = if startedAt then findBase() else nil
	local pedestal = base and base:FindFirstChild("GiftPedestal")
	local pad = pedestal and pedestal:FindFirstChild("Pad")
	local egg = pedestal and pedestal:FindFirstChild("Egg")
	local root = if egg and egg:IsA("Model") then egg.PrimaryPart else nil
	if not startedAt or not pad or not pad:IsA("BasePart") or not egg or not root then
		gui.Enabled = false
		if prompt then
			prompt.Enabled = false
		end
		return
	end
	local left = Formulas.giftSecondsLeft(startedAt, Workspace:GetServerTimeNow())
	local ready = left <= 0
	local eggHeight = root.Position.Y - pad.Position.Y
	local textTop = eggHeight + (egg:GetAttribute("TextTop") :: number? or 0)
	gui.Adornee = pad
	gui.StudsOffsetWorldSpace = Vector3.yAxis * (textTop + gui.Size.Y.Scale / 2)
	gui.Enabled = true
	timer.Visible = not ready
	timer.Text = Format.duration(left)
	if ready then
		write(GiftConfig.readyText, MenuFx.flow.lime, CANVAS.Y - WAVE_HEIGHT) -- desce para o lugar do tempo
	else
		write(GiftConfig.waitingText, MenuFx.flow.offer, 0)
	end
	getPrompt(pad, eggHeight).Enabled = ready
end

return GiftEgg
