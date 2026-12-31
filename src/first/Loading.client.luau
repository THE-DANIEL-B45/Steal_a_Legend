--!strict
-- Tela de carregamento: cobre o jogo até o mapa, o progresso salvo e os modelos chegarem.
-- Roda antes de tudo, então não pode usar os módulos de Shared nem o Kit: o visual (o da skill de UI, com
-- contorno grosso e brilho) é montado aqui mesmo.
-- O fundo é um degradê de céu, e a imagem das nuvens entra por cima quando chega.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local LOGO = "rbxassetid://127682420587223"
local SKY_IMAGE = "rbxassetid://96715631480714"

local HEAVY = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
local BOLD = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local WHITE = Color3.new(1, 1, 1)
local GOLD = Color3.fromRGB(255, 215, 40)
local SKY_TOP = Color3.fromRGB(24, 146, 238)
local SKY_MIDDLE = Color3.fromRGB(33, 182, 253)
local SKY_BOTTOM = Color3.fromRGB(92, 212, 255)
local SHADE = Color3.fromRGB(4, 36, 84) -- escurece a parte de baixo, para o texto ser lido sobre as nuvens
local OUTLINE = Color3.fromRGB(8, 34, 66)
local BAR_EDGE = Color3.fromRGB(10, 26, 48)
local BAR_BACK = Color3.fromRGB(20, 52, 92)
local FILL_LIP = Color3.fromRGB(176, 72, 0)
local FILL_TEXT = Color3.fromRGB(92, 34, 0)

local CANVAS = Vector2.new(900, 520) -- as medidas abaixo são para este tamanho; a escala as leva a cada tela
local MIN_SCALE, MAX_SCALE = 0.4, 1.7
local LOGO_SIZE = Vector2.new(540, 265)
local BAR_SIZE = Vector2.new(600, 44)
local BAR_EDGE_SIZE = 4

local MODELS_TIMEOUT = 15 -- modelos que demoram mais aparecem depois, já com o jogo aberto
local SLOW_SECONDS = 20
local FADE_SECONDS = 0.5
local ENTRANCE_TIMEOUT = 14 -- até o jogador estar na base e a cena de entrada pôr a câmera no lugar
local TITLE_DELAY = 1.5 -- espera pela logo antes de mostrar o nome escrito
local TIP_SECONDS = 5
-- Quanto da barra cada etapa ocupa. Dentro dela, a barra anda pelo que já chegou, contado de verdade.
local MAP_SHARE, DATA_SHARE, MODELS_SHARE = 0.35, 0.15, 0.5
local TIPS = {
	"Stop running and the guardian will catch you.",
	"The treadmill raises your Speed and opens harder regions.",
	"At night, eggs respawn in every region.",
	"Your creatures are always safe in the temple.",
	"Fuse two matching creatures to get a better one.",
}

local player = Players.LocalPlayer
local startedAt = os.clock()

-- O jogo é feito para a tela deitada: no celular ela vira sozinha, mesmo com o aparelho em pé.
player:WaitForChild("PlayerGui").ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor

local function create(class: string, properties: { [string]: any }, parent: Instance?): any
	local object = Instance.new(class) :: any
	if object:IsA("GuiObject") then
		object.BorderSizePixel = 0
	end
	for name, value in properties do
		object[name] = value
	end
	object.Parent = parent
	return object
end

local screen = create("ScreenGui", {
	Name = "Loading",
	ScreenInsets = Enum.ScreenInsets.None, -- cobre também a faixa da câmera do celular
	ResetOnSpawn = false,
	DisplayOrder = 1000,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local group = create("CanvasGroup", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = WHITE,
	Active = true, -- segura os toques, para nada ser apertado por baixo
}, screen)
create("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, SKY_TOP),
		ColorSequenceKeypoint.new(0.5, SKY_MIDDLE),
		ColorSequenceKeypoint.new(1, SKY_BOTTOM),
	}),
}, create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE }, group))

-- O céu mantém a proporção da imagem e sobra para fora da tela, em vez de esticar.
local sky = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, group)
local skyImage = create("ImageLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = SKY_IMAGE,
}, sky)
create("UIGradient", {
	Rotation = 90,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0.5),
	}),
}, create("Frame", {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.fromScale(1, 0.5),
	BackgroundColor3 = SHADE,
	ZIndex = 3,
}, group))

-- Texto branco com contorno grosso e uma cópia escura por baixo, que dá a espessura.
local function addText(parent: Instance, properties: { [string]: any }, stroke: Color3, thickness: number): (string) -> ()
	local labels = {}
	for index = 1, 2 do
		local label = create("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = HEAVY,
			TextColor3 = WHITE,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
		})
		for name, value in properties do
			label[name] = value
		end
		if index == 1 then
			label.TextColor3 = stroke
		else
			label.Position -= UDim2.fromOffset(0, 2)
		end
		label.ZIndex += index
		create("UIStroke", { Color = stroke, Thickness = thickness }, label)
		label.Parent = parent
		labels[index] = label
	end
	return function(text: string)
		for _, label in labels do
			label.Text = text
		end
	end
end

local logoHolder = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(LOGO_SIZE.X, LOGO_SIZE.Y),
	BackgroundTransparency = 1,
	ZIndex = 4,
}, group)
local logoScale = create("UIScale", {}, logoHolder)
local logo = create("ImageLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	Image = LOGO, -- sempre visível: escondida, `IsLoaded` nunca fica verdadeiro
}, logoHolder)
local logoPop = create("UIScale", { Scale = 0.7 }, logo)
-- O nome escrito só aparece se a logo demorar ou não vier.
local title = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, logoHolder)
addText(title, { TextSize = 72, TextColor3 = GOLD }, Color3.fromRGB(80, 24, 0), 5)("Steal a Legend")

local bottom = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Size = UDim2.fromOffset(CANVAS.X, 172),
	BackgroundTransparency = 1,
	ZIndex = 4,
}, group)
local bottomScale = create("UIScale", {}, bottom)

local setStatus = addText(bottom, {
	Position = UDim2.new(0.5, 0, 0, 18),
	Size = UDim2.new(1, -40, 0, 32),
	TextSize = 24,
}, OUTLINE, 3)

local bar = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 42),
	Size = UDim2.fromOffset(BAR_SIZE.X, BAR_SIZE.Y),
	BackgroundColor3 = BAR_EDGE,
}, bottom)
create("UICorner", { CornerRadius = UDim.new(0, 8) }, bar)
local track = create("Frame", {
	Position = UDim2.fromOffset(BAR_EDGE_SIZE, BAR_EDGE_SIZE),
	Size = UDim2.new(1, -2 * BAR_EDGE_SIZE, 1, -2 * BAR_EDGE_SIZE),
	BackgroundColor3 = BAR_BACK,
	ClipsDescendants = true,
}, bar)
create("UICorner", { CornerRadius = UDim.new(0, 5) }, track)

-- O que enche a barra: base escura (a espessura), face dourada, brilho em cima e um reflexo que passa.
local fill = create("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = FILL_LIP, ClipsDescendants = true }, track)
create("UICorner", { CornerRadius = UDim.new(0, 5) }, fill)
local face = create("Frame", {
	Size = UDim2.new(1, 0, 1, -5),
	BackgroundColor3 = WHITE,
	ClipsDescendants = true,
}, fill)
create("UICorner", { CornerRadius = UDim.new(0, 5) }, face)
create("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 110)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 205, 40)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 138, 0)),
	}),
}, face)
create("Frame", {
	Position = UDim2.fromOffset(4, 3),
	Size = UDim2.new(1, -8, 0, 8),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0.5,
	ZIndex = 3,
}, face)
local shine = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(46, 90),
	Rotation = 20,
	BackgroundColor3 = WHITE,
	ZIndex = 4,
}, face)
create("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, shine)
local setPercent = addText(bar, { TextSize = 26, ZIndex = 5 }, OUTLINE, 3)

local tip = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 104),
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 42),
	BackgroundColor3 = BAR_EDGE,
	BackgroundTransparency = 0.35,
}, bottom)
create("UICorner", { CornerRadius = UDim.new(0, 8) }, tip)
create("UIStroke", { Color = WHITE, Transparency = 0.7, Thickness = 1.5 }, tip)
create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 16) }, tip)
create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 10),
}, tip)
local tipTag = create("Frame", {
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 28),
	BackgroundColor3 = GOLD,
}, tip)
create("UICorner", { CornerRadius = UDim.new(0, 5) }, tipTag)
create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, tipTag)
create("TextLabel", {
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromScale(0, 1),
	BackgroundTransparency = 1,
	FontFace = HEAVY,
	TextSize = 18,
	TextColor3 = FILL_TEXT,
	Text = "Tip",
}, tipTag)
local tipText = create("TextLabel", {
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 28),
	BackgroundTransparency = 1,
	FontFace = BOLD,
	TextSize = 20,
	TextColor3 = WHITE,
	LayoutOrder = 2,
}, tip)

local function layout()
	local size = screen.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then
		return
	end
	local width = math.max(size.X, size.Y * 16 / 9)
	sky.Size = UDim2.fromOffset(math.ceil(width), math.ceil(width * 9 / 16))
	local scale = math.clamp(math.min(size.X / CANVAS.X, size.Y / CANVAS.Y), MIN_SCALE, MAX_SCALE)
	logoScale.Scale = scale
	bottomScale.Scale = scale
	bottom.Position = UDim2.new(0.5, 0, 1, -math.round(14 * scale))
	-- A logo fica no meio do espaço que sobra em cima da barra.
	logoHolder.Position = UDim2.new(0.5, 0, 0, math.round((size.Y - 186 * scale) / 2))
end
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

local target = 0 -- quanto já chegou, de 0 a 1
local shown = 0 -- o que a barra mostra: corre atrás de `target`, sem nunca passar dele
local function setProgress(progress: number)
	target = math.max(target, progress)
end

local logoRest = logo.Position
local animation = RunService.RenderStepped:Connect(function(delta)
	local now = os.clock() - startedAt
	shown += (target - shown) * (1 - math.exp(-8 * delta))
	if target - shown < 0.002 then
		shown = target
	end
	fill.Size = UDim2.fromScale(shown, 1)
	setPercent(`{math.floor(shown * 100 + 0.001)}%`)
	shine.Position = UDim2.new(0, (now * 320) % (BAR_SIZE.X + 200) - 60, 0.5, 0)
	logo.Position = logoRest + UDim2.fromOffset(0, math.sin(now * 1.8) * 5)
	logo.Rotation = math.sin(now * 1.1) * 0.8
end)

setPercent("0%")
setStatus("Loading the map...")
screen.Parent = player:WaitForChild("PlayerGui")
layout()
ReplicatedFirst:RemoveDefaultLoadingScreen()

-- O que é da própria tela entra quando chega; nada aqui segura o carregamento.
task.spawn(function()
	ContentProvider:PreloadAsync({ logo, skyImage })
end)
task.spawn(function()
	while screen.Parent do
		if logo.IsLoaded then
			title.Visible = false
			TweenService:Create(logoPop, TweenInfo.new(0.45, Enum.EasingStyle.Back), { Scale = 1 }):Play()
			return
		end
		title.Visible = os.clock() - startedAt > TITLE_DELAY
		task.wait(0.05)
	end
end)
task.spawn(function()
	local index = Random.new():NextInteger(1, #TIPS)
	while screen.Parent do
		tipText.Text = TIPS[index]
		TweenService:Create(tipText, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
		task.wait(TIP_SECONDS)
		TweenService:Create(tipText, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
		task.wait(0.3)
		index = index % #TIPS + 1
	end
end)

-- Mapa: o Roblox não diz quanto falta, então a barra anda a cada grande parte do jogo que chega.
-- Nada aqui pode dar erro por algo que ainda não chegou: a tela pararia no meio e ninguém entraria no jogo.
local pieces: { () -> any } = {
	function()
		return ReplicatedStorage:FindFirstChild("Shared")
	end,
	function()
		return StarterPlayer:FindFirstChild("Client", true)
	end,
	function()
		return ReplicatedStorage:FindFirstChild("CreatureModels")
	end,
	function()
		return ReplicatedStorage:FindFirstChild("GuardianModels")
	end,
	function()
		return Workspace:FindFirstChild("Map")
	end,
}
while not game:IsLoaded() do
	local arrived = 0
	for _, find in pieces do
		if find() then
			arrived += 1
		end
	end
	setProgress(MAP_SHARE * arrived / (#pieces + 1))
	task.wait(0.05)
end
setProgress(MAP_SHARE)

-- Sem prazo: ninguém joga antes de o progresso chegar. Se o servidor não conseguir ler os dados,
-- ele mesmo avisa e desconecta o jogador (Main.server).
setStatus("Loading your progress...")
local slow = false
while not player:GetAttribute("DataReady") do
	if not slow and os.clock() - startedAt > SLOW_SECONDS then
		slow = true
		setStatus("This is taking longer than usual. Still loading your progress...")
	end
	task.wait(0.1)
end
setProgress(MAP_SHARE + DATA_SHARE)

setStatus("Getting the creatures ready...")
local limitAt = os.clock() + MODELS_TIMEOUT
local models = ReplicatedStorage:WaitForChild("CreatureModels"):GetChildren()
local ready = 0
for _, model in models do
	task.spawn(function()
		ContentProvider:PreloadAsync({ model })
		ready += 1
		setProgress(MAP_SHARE + DATA_SHARE + MODELS_SHARE * ready / #models)
	end)
end
while ready < #models and os.clock() < limitAt do
	task.wait(0.05)
end
if not player.Character then
	player.CharacterAdded:Wait()
end

setStatus("Ready!")
setProgress(1)
task.wait(0.6)
-- A cena de entrada (client/World/Entrance) se prepara por baixo desta tela.
player:SetAttribute("LoadingDone", true)
limitAt = os.clock() + ENTRANCE_TIMEOUT
while not player:GetAttribute("EntranceSet") and os.clock() < limitAt do
	task.wait()
end
local fade = TweenService:Create(group, TweenInfo.new(FADE_SECONDS), { GroupTransparency = 1 })
fade:Play()
fade.Completed:Wait()
animation:Disconnect()
screen:Destroy()
