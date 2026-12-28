--!strict
-- Tela de carregamento: cobre o jogo até o mapa, o progresso salvo e os modelos chegarem.
-- Roda antes de tudo, então não pode usar os módulos de Shared nem o Kit.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local FONT = Enum.Font.GothamBold
local BACKGROUND = Color3.fromRGB(35, 38, 48)
local BAR = Color3.fromRGB(56, 61, 78)
local FILL = Color3.fromRGB(255, 215, 40)
local MODELS_TIMEOUT = 15 -- modelos que demoram mais aparecem depois, já com o jogo aberto
local SLOW_SECONDS = 20
local FADE_SECONDS = 0.5
local ENTRANCE_TIMEOUT = 14 -- até o jogador estar na base e a cena de entrada pôr a câmera no lugar
local TIPS = {
	"Quem para de correr é alcançado pelo guardião.",
	"A esteira aumenta sua Velocidade e abre regiões mais difíceis.",
	"À noite, os ovos renascem em todas as regiões.",
	"Suas criaturas estão sempre seguras no templo.",
	"Duas criaturas iguais podem virar uma melhor na fusão.",
}

local player = Players.LocalPlayer
local startedAt = os.clock()

local screen = Instance.new("ScreenGui")
screen.Name = "Loading"
screen.IgnoreGuiInset = true
screen.ResetOnSpawn = false
screen.DisplayOrder = 1000

local group = Instance.new("CanvasGroup")
group.Size = UDim2.fromScale(1, 1)
group.BackgroundColor3 = BACKGROUND
group.BorderSizePixel = 0
group.Active = true -- segura os toques, para nada ser apertado por baixo
group.Parent = screen

local function addText(text: string, y: number, height: number, maxSize: number): TextLabel
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, y)
	label.Size = UDim2.fromScale(0.85, height)
	label.BackgroundTransparency = 1
	label.Font = FONT
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Text = text
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = maxSize
	limit.Parent = label
	label.Parent = group
	return label
end

addText("Roube uma Lenda", 0.36, 0.16, 64).TextColor3 = FILL
local status = addText("", 0.62, 0.06, 20)
addText(TIPS[Random.new():NextInteger(1, #TIPS)], 0.86, 0.08, 18).TextTransparency = 0.3

local function addBar(parent: Instance, color: Color3): Frame
	local bar = Instance.new("Frame")
	bar.BackgroundColor3 = color
	bar.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = bar
	bar.Parent = parent
	return bar
end
local bar = addBar(group, BAR)
bar.AnchorPoint = Vector2.new(0.5, 0.5)
bar.Position = UDim2.fromScale(0.5, 0.54)
bar.Size = UDim2.new(0.6, 0, 0, 16)
local fill = addBar(bar, FILL)
fill.Size = UDim2.fromScale(0, 1)

local function setStep(text: string, progress: number)
	status.Text = text
	TweenService:Create(fill, TweenInfo.new(0.3), { Size = UDim2.fromScale(progress, 1) }):Play()
end

screen.Parent = player:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()

setStep("Carregando o mapa...", 0.15)
if not game:IsLoaded() then
	game.Loaded:Wait()
end

-- Sem prazo: ninguém joga antes de o progresso chegar. Se o servidor não conseguir ler os dados,
-- ele mesmo avisa e desconecta o jogador (Main.server).
setStep("Buscando seu progresso...", 0.45)
while not player:GetAttribute("DataReady") do
	if os.clock() - startedAt > SLOW_SECONDS then
		status.Text = "Está demorando mais que o normal. Ainda buscando seu progresso..."
	end
	task.wait(0.1)
end

setStep("Preparando as criaturas...", 0.75)
local preloaded = false
task.spawn(function()
	ContentProvider:PreloadAsync({ ReplicatedStorage:WaitForChild("CreatureModels") })
	preloaded = true
end)
local limitAt = os.clock() + MODELS_TIMEOUT
while not preloaded and os.clock() < limitAt do
	task.wait(0.1)
end
if not player.Character then
	player.CharacterAdded:Wait()
end

setStep("Pronto!", 1)
task.wait(0.4)
-- A cena de entrada (client/World/Entrance) se prepara por baixo desta tela.
player:SetAttribute("LoadingDone", true)
limitAt = os.clock() + ENTRANCE_TIMEOUT
while not player:GetAttribute("EntranceSet") and os.clock() < limitAt do
	task.wait()
end
local fade = TweenService:Create(group, TweenInfo.new(FADE_SECONDS), { GroupTransparency = 1 })
fade:Play()
fade.Completed:Wait()
screen:Destroy()
