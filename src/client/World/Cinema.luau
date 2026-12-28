--!strict
-- O que as cenas de câmera têm em comum (Entrance e EventScene): faixas pretas, clarão e as telas do jogo escondidas.
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local findBase = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("findBase"))

local BAR = 0.09 -- faixas de cinema, em parte da altura da tela

export type Screen = { gui: ScreenGui, flash: Frame, bars: { Frame } }

-- Uma cena de abertura de evento. `update`: segundos desde o começo e a duração até o paredão cair; devolve a câmera,
-- o campo de visão e o tremor. `endColor`: cor que cobre a tela quando a câmera volta ao jogador.
export type Act = { endColor: Color3, update: (now: number, length: number) -> (CFrame, number, number) }

local Cinema = {}

local player = Players.LocalPlayer
local hidden: { [any]: boolean } = {}
local chat = true
local chatHolders = 0 -- duas cenas podem se cruzar: o chat só volta na saída da última

function Cinema.createScreen(name: string): Screen
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 900 -- abaixo da tela de carregamento
	local bars: { Frame } = {}
	for index = 0, 1 do
		local bar = Instance.new("Frame")
		bar.BackgroundColor3 = Color3.new()
		bar.BorderSizePixel = 0
		bar.AnchorPoint = Vector2.new(0, index)
		bar.Position = UDim2.fromScale(0, index)
		bar.Size = UDim2.fromScale(1, BAR)
		bar.Parent = gui
		table.insert(bars, bar)
	end
	local flash = Instance.new("Frame")
	flash.BackgroundColor3 = Color3.fromRGB(225, 238, 255)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.Size = UDim2.fromScale(1, 1)
	flash.ZIndex = 2
	flash.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")
	return { gui = gui, flash = flash, bars = bars }
end

function Cinema.flash(screen: Screen, transparency: number, seconds: number, color: Color3?)
	screen.flash.BackgroundColor3 = color or screen.flash.BackgroundColor3
	screen.flash.BackgroundTransparency = transparency
	TweenService:Create(screen.flash, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1,
	}):Play()
end

function Cinema.openBars(screen: Screen, seconds: number)
	for _, bar in screen.bars do
		TweenService:Create(bar, TweenInfo.new(seconds), { Size = UDim2.fromScale(1, 0) }):Play()
	end
end

-- As telas do jogo ligam e desligam sozinhas: chame a cada quadro. `show` devolve as que foram escondidas.
function Cinema.hide(own: Screen)
	for _, screen in (player:WaitForChild("PlayerGui")):GetChildren() do
		if screen:IsA("LayerCollector") and screen ~= own.gui and screen.Name ~= "Loading" and screen.Enabled then
			hidden[screen] = true
			screen.Enabled = false
		end
	end
	-- A foto do dono em cima do templo.
	local base = findBase()
	local sign: any = base and base:FindFirstChild("OwnerSign", true)
	if sign and sign.Enabled then
		hidden[sign] = true
		sign.Enabled = false
	end
	-- A seta e a linha do tutorial.
	local mark = Workspace:FindFirstChild("TutorialTarget")
	for _, object: any in if mark then mark:GetChildren() else {} do
		if (object:IsA("Beam") or object:IsA("BillboardGui")) and object.Enabled then
			hidden[object] = true
			object.Enabled = false
		end
	end
end

function Cinema.hideChat()
	if chatHolders == 0 then
		chat = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat)
	end
	chatHolders += 1
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Chat, false)
end

function Cinema.show(own: Screen)
	chatHolders = math.max(chatHolders - 1, 0)
	if chatHolders == 0 then
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Chat, chat)
	end
	for screen in hidden do
		screen.Enabled = true
	end
	table.clear(hidden)
	own.gui:Destroy()
end

-- Coisas que acontecem uma vez só: `cue` chama `run` no primeiro quadro em que `now` passa de `at`.
function Cinema.newCues(): (now: number, at: number, key: string, run: () -> ()) -> ()
	local done: { [string]: boolean } = {}
	return function(now, at, key, run)
		if now >= at and not done[key] then
			done[key] = true
			run()
		end
	end
end

-- Quanto de um trecho { começo, fim } já passou, de 0 a 1, com partida e chegada suaves.
function Cinema.progress(now: number, span: { number }): number
	local along = math.clamp((now - span[1]) / (span[2] - span[1]), 0, 1)
	return along * along * (3 - 2 * along)
end

return Cinema
