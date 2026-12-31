--!strict
-- Placa em cima de cada caixote, para ele não se confundir com o cenário: martelo batendo, "Break this crate!", o que
-- pode sair dele e uma seta. Só de perto e só no caixote mais próximo que está na tela: várias juntas poluíam a tela.
-- Aparece mesmo atrás de árvores. Some no caixote que a criatura do jogador já ataca, para
-- não tapar a luta, e durante o tutorial, que não deixa quebrar caixotes. Medidas em CrateSignConfig.
-- Fica numa tela, e não no mundo, para as janelas a cobrirem e as cenas de câmera a esconderem.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local settings = require(Shared:WaitForChild("Config"):WaitForChild("CrateSignConfig"))
local TextStyle = require(Shared:WaitForChild("TextStyle"))

local UI = script.Parent.Parent.Parent:WaitForChild("UI")
local Icons = require(UI:WaitForChild("Icons"))
local MenuFx = require(UI:WaitForChild("MenuFx"))
local StudUI = require(UI:WaitForChild("StudUI"))

-- Em pixels de um quadro de tamanho fixo, que encolhe inteiro com a distância.
local CANVAS = Vector2.new(330, 158)
local PANEL = Vector2.new(300, 96)
local ARROW, BOUNCE = 46, 10
local OUTLINE = Color3.fromRGB(74, 26, 0)
local POP_SECONDS = 0.35

type Sign = {
	top: Vector3,
	landsAt: number,
	canvas: Frame,
	scale: UIScale,
	hammer: ImageLabel,
	arrow: TextLabel,
	shownAt: number?,
}

local CrateSign = {}

local signs: { [Model]: Sign } = {}
local attackedBy = `AttackedBy{Players.LocalPlayer.UserId}`
local inTutorial = true -- até chegar o progresso do jogador
local screen: ScreenGui
local current: Model? -- o caixote que está com a placa

function CrateSign.add(model: Model, top: Vector3, landsAt: number)
	local canvas = Instance.new("Frame")
	canvas.Name = "CrateSign"
	canvas.BackgroundTransparency = 1
	canvas.AnchorPoint = Vector2.new(0.5, 1)
	canvas.Size = UDim2.fromOffset(CANVAS.X, CANVAS.Y)
	canvas.Visible = false
	local scale = Instance.new("UIScale")
	scale.Parent = canvas

	local panel = StudUI.StudPanel(canvas, {
		Size = UDim2.fromOffset(PANEL.X, PANEL.Y),
		Position = UDim2.fromOffset(CANVAS.X - PANEL.X - 4, 10),
		Gradient = "amber",
		Stroke = 4,
	})
	StudUI.ShadowText(panel, settings.text, {
		Size = UDim2.fromOffset(PANEL.X - 70, 44),
		Position = UDim2.fromOffset(60 + (PANEL.X - 70) / 2, 28),
		Max = 36,
		Stroke = OUTLINE,
		Thickness = 3,
	})
	-- O que pode sair dele.
	for index, icon in { Icons.money, Icons.velocidade, Icons.diamond } do
		StudUI.Image(panel, icon, {
			Size = UDim2.fromOffset(38, 38),
			Position = UDim2.fromOffset(60 + (PANEL.X - 70) / 2 + (index - 2) * 50, 69),
		})
	end
	local hammer = StudUI.Image(panel, settings.icon, {
		Size = UDim2.fromOffset(92, 92),
		Position = UDim2.fromOffset(20, PANEL.Y / 2 - 4),
		ZIndex = 8,
	})

	local arrow = Instance.new("TextLabel")
	arrow.Name = "Arrow"
	arrow.AnchorPoint = Vector2.new(0.5, 1)
	arrow.Size = UDim2.fromOffset(ARROW * 1.5, ARROW)
	arrow.Text = "▼"
	arrow.TextScaled = true
	TextStyle.apply(arrow, { MenuFx.flow.gold[2], MenuFx.flow.gold[1] })
	arrow.Parent = canvas

	canvas.Parent = screen
	signs[model] = {
		top = top + Vector3.yAxis * settings.gap,
		landsAt = landsAt,
		canvas = canvas,
		scale = scale,
		hammer = hammer,
		arrow = arrow,
		shownAt = nil,
	}
end

function CrateSign.remove(model: Model)
	local sign = signs[model]
	if sign then
		signs[model] = nil
		sign.canvas:Destroy()
	end
end

-- Batida: levanta devagar e desce de uma vez.
local function swing(clock: number): number
	local turn = clock % 1
	return if turn < 0.7 then 28 * math.sin(turn / 0.7 * math.pi / 2) else 28 - 46 * math.sin((turn - 0.7) / 0.3 * math.pi)
end

-- O caixote mais próximo que está na tela, a pouca distância e livre.
local function choose(camera: Camera): Model?
	if inTutorial then
		return nil
	end
	local eye = camera.CFrame.Position
	local serverNow = Workspace:GetServerTimeNow()
	local best: Model?, bestDistance = nil, math.huge
	for model, sign in signs do
		local distance = (sign.top - eye).Magnitude
		if distance > settings.maxDistance or serverNow < sign.landsAt or model:GetAttribute(attackedBy) then
			continue
		end
		local point = camera:WorldToViewportPoint(sign.top)
		-- Só a altura pode passar da tela: aí a placa desce até caber.
		if point.Z <= 0 or point.X < 0 or point.X > camera.ViewportSize.X then
			continue
		end
		if model == current then
			distance *= settings.keepShare -- entre dois quase iguais, ela não fica pulando de um para o outro
		end
		if distance < bestDistance then
			best, bestDistance = model, distance
		end
	end
	return best
end

local function place(sign: Sign, camera: Camera)
	local canvas = sign.canvas
	local point = camera:WorldToViewportPoint(sign.top)
	local now = os.clock()
	local shownAt = sign.shownAt or now
	sign.shownAt = shownAt

	local view = camera.ViewportSize
	local biggest = math.min(settings.maxWidth, view.X * settings.screenShare)
	local width = biggest * math.clamp(settings.fullDistance / point.Z, settings.minScale, 1)
	local size = width / CANVAS.X
	local pop = math.min((now - shownAt) / POP_SECONDS, 1)
	sign.scale.Scale = size * math.max(pop + math.sin(pop * math.pi) * 0.25, 0.01)
	canvas.Position = UDim2.fromOffset(point.X, math.max(point.Y, view.Y * settings.top + CANVAS.Y * size))
	canvas.Visible = true
	sign.hammer.Rotation = -swing(now)
	sign.arrow.Position = UDim2.fromOffset(CANVAS.X / 2, CANVAS.Y - BOUNCE * math.abs(math.sin(now * 4)))
end

local function draw()
	local camera = Workspace.CurrentCamera
	current = choose(camera)
	for model, sign in signs do
		if model == current then
			place(sign, camera)
		else
			sign.canvas.Visible = false
			sign.shownAt = nil
		end
	end
end

function CrateSign.update(state: { tutorialStep: string })
	inTutorial = state.tutorialStep ~= "done"
end

function CrateSign.start()
	screen = Instance.new("ScreenGui")
	screen.Name = "CrateSigns"
	screen.IgnoreGuiInset = true
	screen.ResetOnSpawn = false
	screen.DisplayOrder = -2 -- embaixo do HUD, das janelas e da dica do tutorial
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	RunService.RenderStepped:Connect(draw)
end

return CrateSign
