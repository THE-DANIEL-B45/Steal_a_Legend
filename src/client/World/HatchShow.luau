--!strict
-- Revelação da criatura que nasceu em um slot: o ovo racha (EggOpening), ela salta, gira enquanto a chance sobe, a câmera chega
-- perto e a roleta mostra a qualidade; depois volta para o slot. Só quem chocou vê.
-- O servidor já guardou a criatura: se algo interromper a cena, nada se perde.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EggConfig = require(Shared.Config.EggConfig)
local EggOpenConfig = require(Shared.Config:WaitForChild("EggOpenConfig"))
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local HatchShowConfig = require(Shared.Config:WaitForChild("HatchShowConfig"))
local NameTagConfig = require(Shared.Config.NameTagConfig)
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared.Types)

local UI = script.Parent.Parent:WaitForChild("UI")
local GameSounds = require(UI:WaitForChild("GameSounds"))
local HatchPopup = require(UI:WaitForChild("HatchPopup"))
local LuckBar = require(UI:WaitForChild("LuckBar"))
local QualityReel = require(UI:WaitForChild("QualityReel"))
local StudUI = require(UI:WaitForChild("StudUI"))
local findBase = require(UI:WaitForChild("findBase"))
local EggOpening = require(script.Parent:WaitForChild("EggOpening"):WaitForChild("EggOpening"))
local hideItem = require(script.Parent:WaitForChild("hideItem"))

local MODEL_WAIT = 3 -- segundos até o modelo chegar do servidor
local AFTER_CONTROLS = Enum.RenderPriority.Character.Value + 1
local AFTER_CAMERA = Enum.RenderPriority.Camera.Value + 1
local HIDDEN_SCREENS = { "Hud", "HudTop", "Hotbar", "Leaderboard", "Announcements", "Spectate" }

type Show = {
	creature: Types.Creature,
	model: Model,
	tag: BillboardGui?,
	rest: CFrame, -- no slot
	scale: number,
	height: number,
	width: number,
	lift: number,
	yaw: number,
	size: number, -- 1 = tamanho normal
	drawnSize: number,
	stage: Part, -- segura o brilho e o número
	rays: ImageLabel,
	cancelled: boolean,
	camera: CFrame?, -- nil enquanto a câmera é do jogador
}
type Entry = {
	creature: Types.Creature,
	isNew: boolean,
	opened: number?, -- EggHatched, em Remotes
	eggRarity: string, -- a criatura pode ter outra: o ovo não pode dar pista
	-- Perto do slot: a cópia do ovo, e a função que mostra a criatura escondida atrás dela.
	egg: EggOpening.Copy?,
	reveal: (() -> ())?,
}
type Opening = { rest: CFrame, height: number, cancelled: boolean, faded: boolean }

local HatchShow = {}

local player = Players.LocalPlayer
local show: Show?
local opening: Opening? -- enquanto o ovo racha
local queue: { Entry } = {}
local running = false
local paused = false

local function getRoot(): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then root else nil
end

-- O slot muda de lugar quando o templo cresce.
local function getRest(slot: number): CFrame?
	local base = findBase()
	local pad = base and base:FindFirstChild(`Slot{slot}`)
	return if pad and pad:IsA("BasePart") then pad.CFrame * CFrame.new(0, pad.Size.Y / 2, 0) else nil
end

-- As peças podem chegar em quadros diferentes, e ScaleTo erra o tamanho das que chegam depois dele.
local function isComplete(model: Model): boolean
	local count = 0
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			count += 1
		end
	end
	return model.PrimaryPart ~= nil and count >= (model:GetAttribute("PartCount") :: number? or math.huge)
end

local function waitForModel(id: string): Model?
	local folder = Workspace:WaitForChild("TempleItems")
	local deadline = os.clock() + MODEL_WAIT
	repeat
		for _, model in folder:GetChildren() do
			-- O ovo do servidor tem o mesmo id e pode ainda estar lá.
			if model:IsA("Model") and model.Name ~= "Egg" and model:GetAttribute("ItemId") == id and isComplete(model) then
				return model
			end
		end
		RunService.Heartbeat:Wait()
	until os.clock() > deadline
	return nil
end

-- Giro em Y de quem olha para `direction`.
local function yawOf(direction: Vector3): number
	return math.atan2(-direction.X, -direction.Z)
end

local function backOut(progress: number): number
	local s = HatchShowConfig.overshoot
	local t = progress - 1
	return t * t * ((s + 1) * t + s) + 1
end

local function pose(current: Show)
	current.rest = getRest(current.creature.slot :: number) or current.rest
	if current.size ~= current.drawnSize then
		current.drawnSize = current.size
		current.model:ScaleTo(current.scale * current.size)
	end
	current.model:PivotTo(
		CFrame.new(current.rest.Position + Vector3.yAxis * current.lift)
			* CFrame.Angles(0, current.yaw, 0)
			* current.rest.Rotation
	)
	current.stage.CFrame = CFrame.new(current.rest.Position + Vector3.yAxis * (current.lift + current.height / 2))
	current.rays.Rotation = os.clock() * 40 % 360
	-- Atrás da criatura, na linha entre ela e a câmera, para continuar centralizado nela.
	local camera = Workspace.CurrentCamera
	local seen = if camera then camera.CFrame:PointToObjectSpace(current.stage.Position) else -Vector3.zAxis
	if seen.Z < -1 then
		(current.rays.Parent :: BillboardGui).StudsOffset = seen / -seen.Z * math.max(current.width, current.height) * 0.8
	end
end

-- Chama `draw` a cada quadro com o progresso de 0 a 1. false se a cena foi interrompida.
local function animate(current: Show, seconds: number, draw: (progress: number) -> ()): boolean
	local elapsed = 0
	repeat
		elapsed += RunService.RenderStepped:Wait()
		if current.cancelled then
			return false
		end
		draw(math.min(elapsed / seconds, 1))
	until elapsed >= seconds
	return true
end

local function createStage(rarityColors: { Color3 }, width: number, height: number): (Part, ImageLabel)
	local stage = Instance.new("Part")
	stage.Name = "HatchStage"
	stage.Anchored = true
	stage.CanCollide, stage.CanQuery, stage.CanTouch = false, false, false
	stage.CastShadow = false
	stage.Transparency = 1
	stage.Size = Vector3.new(width, height, width) * 0.6

	local gui = Instance.new("BillboardGui")
	gui.Name = "Rays"
	local size = math.max(width, height) * 2.1
	gui.Size = UDim2.fromScale(size, size)
	gui.LightInfluence = 0
	gui.Parent = stage
	local rays: ImageLabel = StudUI.Sunburst(gui, UDim2.fromScale(1, 1), {
		Position = UDim2.fromScale(0.5, 0.5),
		Transparency = 0.35,
		Color = rarityColors[1],
	})

	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "Sparks"
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(rarityColors[1], rarityColors[#rarityColors])
	sparks.Enabled = false
	sparks.LightEmission = 0.8
	sparks.Lifetime = NumberRange.new(0.5, 1)
	sparks.Speed = NumberRange.new(8, 16)
	sparks.Drag = 4
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Rotation = NumberRange.new(0, 360)
	sparks.Size = NumberSequence.new(0.9, 0)
	sparks.Parent = stage
	stage.Parent = Workspace
	return stage, rays
end

local function emit(current: Show, count: number)
	(current.stage:FindFirstChild("Sparks") :: ParticleEmitter):Emit(count)
end

-- Número da chance em cima da criatura, que sobe de 1 até o valor dela.
local function createCounter(current: Show): (BillboardGui, TextLabel, UIScale)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Counter"
	gui.Size = UDim2.fromScale(12, 1.7)
	gui.StudsOffsetWorldSpace = Vector3.new(0, current.height / 2 + 1.6, 0)
	gui.LightInfluence = 0
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromScale(1, 1)
	local scale = Instance.new("UIScale")
	scale.Parent = holder
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.TextScaled = true
	label.Text = ""
	TextStyle.apply(label, NameTagConfig.rarities["Comum"])
	label.Parent = holder
	holder.Parent = gui
	gui.Parent = current.stage
	return gui, label, scale
end

local function revealChance(current: Show): boolean
	local creature = current.creature
	local chance = Formulas.chanceBeforeQuality(creature)
	local goal = if chance then math.max(1, math.round(1 / chance)) else 1
	local seconds = math.min(
		HatchShowConfig.countBaseSeconds + HatchShowConfig.countSecondsPerDigit * math.log10(goal),
		HatchShowConfig.countMaxSeconds
	)
	-- A cor sobe pelas raridades até a da criatura.
	local steps: { { Color3 } } = {}
	for _, rarity in EggConfig.rarities do
		table.insert(steps, NameTagConfig.rarities[rarity.id])
		if rarity.id == creature.rarity then
			break
		end
	end

	-- Gira cada vez mais devagar e para de frente para a câmera.
	local finalYaw = current.yaw
	local popSeconds = HatchShowConfig.popSeconds
	local spinSeconds = popSeconds + seconds
	local function turn(elapsed: number)
		current.yaw = finalYaw - HatchShowConfig.turns * 2 * math.pi * (1 - elapsed / spinSeconds) ^ 2.2
	end

	emit(current, 30)
	GameSounds.play("hatchAppear")
	if not animate(current, popSeconds, function(progress)
		current.size = HatchShowConfig.startScale + (1 - HatchShowConfig.startScale) * backOut(progress)
		current.lift = HatchShowConfig.lift * (1 - (1 - progress) ^ 3)
		turn(progress * popSeconds)
	end) then
		return false
	end

	local gui, label, scale = createCounter(current)
	local shown, shownStep = 0, 1
	if not animate(current, seconds, function(progress)
		turn(popSeconds + progress * seconds)
		local value = Formulas.countUp(goal, progress)
		scale.Scale = math.max(0.75 + 0.25 * progress, scale.Scale - 0.02)
		if value ~= shown then
			shown = value
			label.Text = `1 em {Format.odds(value)}`
			scale.Scale = 0.83 + 0.25 * progress
			GameSounds.play("hatchCount", progress)
		end
		local step = math.clamp(math.ceil(progress * #steps), 1, #steps)
		if step ~= shownStep then
			shownStep = step
			TextStyle.setColors(label, steps[step])
			emit(current, 10)
			GameSounds.play("hatchRarity")
		end
	end) then
		return false
	end

	-- Bateu no número final.
	emit(current, 45)
	GameSounds.play("hatchCountEnd")
	if not animate(current, HatchShowConfig.countHoldSeconds, function(progress)
		scale.Scale = 1 + 0.45 * (1 - progress) ^ 3
	end) then
		return false
	end
	gui.Enabled = false
	return true
end

-- Posição da câmera para a criatura caber ao lado da roleta.
local function getCloseUp(current: Show, direction: Vector3, camera: Camera): CFrame
	local view = camera.ViewportSize
	local aspect = view.X / math.max(view.Y, 1)
	local wide = aspect > 1
	local tangent = 2 * math.tan(math.rad(HatchShowConfig.fieldOfView / 2))
	local heightShare, widthShare = if wide then 0.5 else 0.3, if wide then 0.38 else 0.7
	local visible = math.max(current.height / heightShare, current.width / (widthShare * aspect)) -- altura vista, em studs
	local distance = visible / tangent + current.width / 2
	local center = current.rest.Position + Vector3.yAxis * (HatchShowConfig.lift + current.height / 2)
	local from = center + direction * distance + Vector3.yAxis * distance * 0.18
	local shift = if wide then Vector3.new(0.23 * visible * aspect, 0.1 * visible, 0) else Vector3.new(0, -0.12 * visible, 0)
	return CFrame.lookAt(from, center) * CFrame.new(shift)
end

-- Esconde a tela principal, a mochila e os textos em cima das criaturas e do próprio jogador. Devolve a função que mostra de novo.
local function hideScreens(): () -> ()
	local hidden: { LayerCollector } = {}
	local gui = player:WaitForChild("PlayerGui")
	for _, name in HIDDEN_SCREENS do
		local screen = gui:FindFirstChild(name)
		if screen and screen:IsA("ScreenGui") and screen.Enabled then
			screen.Enabled = false
			table.insert(hidden, screen)
		end
	end
	for _, place in { Workspace:FindFirstChild("TempleItems"), Workspace:FindFirstChild("Followers"), player.Character } :: { Instance } do
		for _, tag in place:GetDescendants() do
			if tag:IsA("BillboardGui") and tag.Enabled then
				tag.Enabled = false
				table.insert(hidden, tag)
			end
		end
	end
	return function()
		for _, screen in hidden do
			screen.Enabled = true
		end
	end
end

-- 0 = normal, 1 = invisível.
local function setCharacterFade(fade: number)
	local character = player.Character
	for _, part in if character then character:GetDescendants() else {} do
		-- Alguns acessórios soltam partículas.
		if part:IsA("BasePart") or part:IsA("ParticleEmitter") then
			(part :: any).LocalTransparencyModifier = fade
		end
	end
end

local function closeUp(current: Show, isNew: boolean, lucky: boolean, direction: Vector3)
	local camera = Workspace.CurrentCamera :: Camera
	local before, fieldOfView = camera.CFrame, camera.FieldOfView
	local showScreens = hideScreens()
	local goal = getCloseUp(current, direction, camera)
	local isCancelled = function()
		return current.cancelled
	end

	camera.CameraType = Enum.CameraType.Scriptable
	current.camera = before
	local arrived = animate(current, HatchShowConfig.cameraSeconds, function(progress)
		local eased = 1 - (1 - progress) ^ 3
		current.camera = before:Lerp(goal, eased)
		camera.FieldOfView = fieldOfView + (HatchShowConfig.fieldOfView - fieldOfView) * eased
	end)
	if arrived then
		QualityReel.open(current.creature, lucky)
		QualityReel.spin(isNew, isCancelled)
	end
	if not current.cancelled then
		-- Impacto: a câmera avança e volta.
		emit(current, 60)
		camera.FieldOfView = HatchShowConfig.fieldOfView - HatchShowConfig.results[current.creature.quality].punch
		local punch = TweenService:Create(camera, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			FieldOfView = HatchShowConfig.fieldOfView,
		})
		punch:Play()
		QualityReel.hold(isCancelled)
		punch:Cancel() -- a volta da câmera também mexe nisto
	end
	QualityReel.close()

	-- A criatura desce para o slot enquanto a câmera volta.
	local fromYaw = (current.yaw + math.pi) % (2 * math.pi) - math.pi
	animate(current, HatchShowConfig.returnSeconds, function(progress)
		local eased = progress * progress * (3 - 2 * progress)
		current.camera = goal:Lerp(before, eased)
		camera.FieldOfView = HatchShowConfig.fieldOfView + (fieldOfView - HatchShowConfig.fieldOfView) * eased
		current.yaw = fromYaw * (1 - eased)
		current.lift = HatchShowConfig.lift * (1 - progress * progress)
	end)
	current.camera = nil
	camera.FieldOfView = fieldOfView
	camera.CameraType = Enum.CameraType.Custom
	setCharacterFade(0)
	showScreens()
end

-- Deixa a criatura como o servidor a colocou.
local function finish(current: Show)
	show = nil
	if current.cancelled then
		GameSounds.stopHatch()
	end
	if current.model.Parent then
		current.size, current.lift, current.yaw = 1, 0, 0
		pose(current)
		if current.tag then
			current.tag.Enabled = true
		end
	end
	current.stage:Destroy()
end

local function isNear(rest: CFrame, extra: number): boolean
	local root = getRoot()
	return root ~= nil and (root.Position - rest.Position).Magnitude <= HatchShowConfig.maxDistance + extra
end

-- O ovo do servidor já vai sumir: a cópia toma o lugar dele, e a criatura fica escondida até a vez dela.
local function prepare(entry: Entry)
	local creature = entry.creature
	local slot = creature.slot :: number
	local rest = getRest(slot)
	if not rest or not isNear(rest, 0) then
		return
	end
	entry.reveal = hideItem(creature.id)
	entry.egg = EggOpening.new(creature.regionId, entry.eggRarity, creature.modifier, function()
		return getRest(slot)
	end)
end

-- Pode ser chamada mais de uma vez.
local function reveal(entry: Entry)
	local showCreature = entry.reveal
	entry.reveal = nil
	if showCreature then
		showCreature()
	end
end

local function discard(entry: Entry)
	opening = nil
	if entry.egg then
		entry.egg:destroy()
		entry.egg = nil
	end
	reveal(entry)
end

-- O corpo do jogador fica quase transparente se tapar o ovo, porque quase sempre a câmera está atrás dele.
local function fadeCharacter(current: Opening)
	local camera = Workspace.CurrentCamera
	local root = getRoot()
	if not camera or not root then
		return
	end
	local eye = camera.CFrame.Position
	local egg = current.rest.Position + Vector3.yAxis * current.height / 2
	local along = math.clamp((root.Position - eye):Dot(egg - eye) / math.max((egg - eye).Magnitude ^ 2, 1), 0, 1)
	local covers = (eye:Lerp(egg, along) - root.Position).Magnitude < EggOpenConfig.bodyRadius
	if covers or current.faded then
		current.faded = covers
		setCharacterFade(if covers then EggOpenConfig.bodyFade else 0)
	end
end

-- false se algo interrompeu.
local function openEgg(entry: Entry, rest: CFrame): boolean
	local egg = entry.egg
	if not egg then
		return true
	end
	local current: Opening = { rest = rest, height = egg.height, cancelled = false, faded = false }
	opening = current
	local opened = EggOpening.play(egg, entry.eggRarity, function()
		return current.cancelled
	end)
	opening = nil
	if current.faded then
		setCharacterFade(0)
	end
	entry.egg = nil -- os pedaços terminam de voar sozinhos
	return opened
end

local function play(entry: Entry)
	local creature, isNew, opened = entry.creature, entry.isNew, entry.opened
	if opened then
		LuckBar.show(opened)
	end
	local slot = creature.slot
	local rest = slot and getRest(slot)
	if not rest or not isNear(rest, 0) then
		HatchPopup.show(creature, isNew)
		return
	end
	if not openEgg(entry, rest) then
		GameSounds.stopHatch()
		return
	end
	local model = waitForModel(creature.id)
	local root = getRoot()
	if not model or not root then
		HatchPopup.show(creature, isNew)
		return
	end

	reveal(entry)
	local scale = model:GetScale()
	local _, bounds = model:GetBoundingBox()
	local tag = (model.PrimaryPart :: BasePart):FindFirstChild("NameTag") :: BillboardGui?
	if tag then
		tag.Enabled = false
	end
	local width, height = math.max(bounds.X, bounds.Z), bounds.Y
	-- A câmera vem do lado em que o jogador está.
	local offset = (root.Position - rest.Position) * Vector3.new(1, 0, 1)
	local direction = if offset.Magnitude > 1 then offset.Unit else (rest.LookVector * Vector3.new(1, 0, 1)).Unit
	local facing = CFrame.Angles(0, math.rad(HatchShowConfig.facingDegrees), 0) * direction
	local stage, rays = createStage(NameTagConfig.rarities[creature.rarity], width, height)
	local current: Show = {
		creature = creature,
		model = model,
		tag = tag,
		rest = rest,
		scale = scale,
		height = height,
		width = width,
		lift = 0,
		yaw = yawOf(facing) - yawOf(rest.LookVector),
		size = HatchShowConfig.startScale,
		drawnSize = 1,
		stage = stage,
		rays = rays,
		cancelled = false,
		camera = nil,
	}
	pose(current)
	show = current
	if revealChance(current) then
		closeUp(current, isNew, Formulas.isLucky(opened), direction)
	end
	finish(current)
end

-- Várias podem nascer juntas: uma por vez.
local function runQueue()
	running = true
	ProximityPromptService.Enabled = false
	while true do
		if paused then
			repeat
				task.wait()
			until not paused
			ProximityPromptService.Enabled = false
		end
		local entry = table.remove(queue, 1)
		if not entry then
			break
		end
		local ok, message = pcall(play, entry)
		discard(entry)
		if not ok then
			warn(`[HatchShow] {message}`)
			local current = show
			if current then
				finish(current)
			end
			local camera = Workspace.CurrentCamera
			if camera then
				camera.CameraType = Enum.CameraType.Custom
			end
			QualityReel.close()
			setCharacterFade(0)
		end
	end
	ProximityPromptService.Enabled = true
	running = false
end

function HatchShow.show(creature: Types.Creature, isNew: boolean, opened: number?, eggRarity: string?)
	if not creature.slot then
		HatchPopup.show(creature, isNew) -- prêmios vão direto para a mochila
		return
	end
	local entry: Entry = {
		creature = creature,
		isNew = isNew,
		opened = opened,
		eggRarity = eggRarity or creature.rarity,
		egg = nil,
		reveal = nil,
	}
	local ok, message = pcall(prepare, entry)
	if not ok then
		warn(`[HatchShow] {message}`)
		discard(entry)
	end
	table.insert(queue, entry)
	if not running then
		task.spawn(runQueue)
	end
end

function HatchShow.isPlaying(): boolean
	return running
end

-- Na cena de abertura de um evento e nas do cervo: corta a revelação que estiver acontecendo e segura as próximas.
function HatchShow.setPaused(value: boolean)
	paused = value
	if value and show then
		show.cancelled = true
	end
	if value and opening then
		opening.cancelled = true
	end
end

function HatchShow.start()
	-- Com a câmera de perto, o jogador fica parado.
	RunService:BindToRenderStep("HatchShowHold", AFTER_CONTROLS, function()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if show and show.camera and humanoid then
			humanoid:Move(Vector3.zero)
			humanoid.Jump = false
		end
	end)
	RunService:BindToRenderStep("HatchShow", AFTER_CAMERA, function()
		if opening then
			fadeCharacter(opening)
			if not isNear(opening.rest, 15) then
				opening.cancelled = true
			end
		end
		local current = show
		if not current then
			return
		end
		-- Noite, chefe, queda ou a criatura saiu do slot: acaba na hora.
		local root = getRoot()
		if
			not current.model.Parent
			or not root
			or (root.Position - current.rest.Position).Magnitude > HatchShowConfig.maxDistance + 15
		then
			current.cancelled = true
			return
		end
		if current.camera then
			local camera = Workspace.CurrentCamera :: Camera
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = current.camera
			setCharacterFade(1)
		end
		pose(current)
	end)
end

return HatchShow
