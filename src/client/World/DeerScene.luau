--!strict
-- As cenas do Cervo Celestial, na frente da base do jogador. Só ele vê. Números em DeerConfig.
--   arrive: o cervo vem galopando pelo céu, desce em espiral, o jogador faz carinho e o doma por alguns minutos.
--   leave: ele vem do templo, se despede e tenta ir embora. Se o jogador compra o passe, ganha uma fruta e fica; senão, sobe para
--   as nuvens.
-- O servidor diz quando começar (DeerService) e muda o jogo quando a cena responde com FinishDeerScene.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local DeerConfig = require(Config:WaitForChild("DeerConfig"))
local EntranceConfig = require(Config:WaitForChild("EntranceConfig"))
local SoundConfig = require(Config:WaitForChild("SoundConfig"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local TextStyle = require(Shared:WaitForChild("TextStyle"))
local Types = require(Shared:WaitForChild("Types"))

local UI = script.Parent.Parent:WaitForChild("UI")
local DeerPanels = require(UI:WaitForChild("DeerPanels"))
local GameSounds = require(UI:WaitForChild("GameSounds"))
local Kit = require(UI:WaitForChild("Kit"))
local SoundMixer = require(UI:WaitForChild("SoundMixer"))
local StudUI = require(UI:WaitForChild("StudUI"))
local findBase = require(UI:WaitForChild("findBase"))

local Ambience = require(script.Parent:WaitForChild("Ambience"))
local BodyActor = require(script.Parent:WaitForChild("BodyActor"))
local Cinema = require(script.Parent:WaitForChild("Cinema"))
local DeerBody = require(script.Parent:WaitForChild("DeerBody"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))
local Entrance = require(script.Parent:WaitForChild("Entrance"))
local EventScene = require(script.Parent:WaitForChild("EventScene"))
local HatchShow = require(script.Parent:WaitForChild("HatchShow"))
local Sky = require(script.Parent:WaitForChild("Sky"))

local AFTER_CONTROLS = Enum.RenderPriority.Character.Value + 1
local AFTER_CAMERA = Enum.RenderPriority.Camera.Value + 1
local SECONDS = DeerConfig.seconds
local GREEN = DeerConfig.colors.trail
local NORMAL_FIELD_OF_VIEW = 70
local WAIT_LIMIT = 60 -- espera uma janela fechar ou outra cena acabar
local LOAD_LIMIT = 6 -- espera o modelo do cervo baixar; sem isto, ele pode entrar em cena sem as pernas
local BUY_LIMIT = 280 -- a compra pode ficar aberta na tela do Roblox; o servidor espera um pouco mais que isto
local SHOWCASE_RANGE = 22 -- só o pedestal da própria base
local MAX_MOVE = 12 -- mais longe que isto, o servidor levou o jogador embora
local INTERRUPTED = {} -- erro que encerra a cena sem ser um defeito

local OVER_SHOULDER = Vector3.new(3.6, 4.4, 8.5)
local FACE = Vector3.new(0, 4.2, -1.5)

type Kind = "arrive" | "leave"
type Stage = {
	frame: CFrame, -- no chão, embaixo do jogador, olhando para o corredor
	root: BasePart,
	humanoid: Humanoid,
	own: Cinema.Screen,
	folder: Folder,
	deer: DeerBody.Body,
	actor: BodyActor.Actor,
	view: CFrame, -- para onde a câmera vai, no mundo
	shown: CFrame,
	speed: number, -- com que rapidez ela chega lá
	fieldOfView: number,
}

local DeerScene = {}

local player = Players.LocalPlayer
local playing = false
local owns = false
local deerItems: { [string]: boolean } = {} -- os cervos do jogador, por id do item

local function smooth(progress: number): number
	return progress * progress * (3 - 2 * progress)
end

local function getBody(): (Model?, Humanoid?, BasePart?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if character and humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return character, humanoid, root
	end
	return nil, nil, nil
end

-- Chama `draw` a cada quadro, com o progresso de 0 a 1 e os segundos desde o começo.
local function run(stage: Stage, seconds: number, draw: ((progress: number, now: number) -> ())?)
	local elapsed = 0
	repeat
		elapsed += RunService.RenderStepped:Wait()
		local moved = (stage.root.Position - stage.frame.Position).Magnitude > MAX_MOVE
		if EventScene.isPlaying() or moved or not stage.root.Parent or stage.humanoid.Health <= 0 then
			error(INTERRUPTED)
		end
		if draw then
			draw(math.min(elapsed / seconds, 1), elapsed)
		end
	until elapsed >= seconds
end

local function look(stage: Stage, eye: Vector3, target: Vector3, speed: number, cut: boolean?)
	stage.view = stage.frame * CFrame.lookAt(eye, target)
	stage.speed = speed
	if cut then
		stage.shown = stage.view
	end
end

-- Por cima do ombro direito, acompanhando o cervo sem perder o jogador de vista.
local function watchDeer(stage: Stage, cut: boolean?)
	local deer = stage.frame:PointToObjectSpace(stage.deer.cframe.Position) + Vector3.yAxis * 4
	local toDeer = deer - OVER_SHOULDER
	local flat = Vector3.new(toDeer.X, 0, math.min(toDeer.Z, -6)) -- nunca para trás
	local yaw = math.clamp(math.atan2(flat.X, -flat.Z), -0.55, 0.45)
	local pitch = math.clamp(math.atan2(toDeer.Y, flat.Magnitude), -0.12, 0.5)
	local direction = Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), -math.cos(yaw) * math.cos(pitch))
	-- Quando ele está no alto, a câmera desce, e o jogador continua no quadro.
	local eye = OVER_SHOULDER - Vector3.yAxis * math.max(pitch, 0) * 5
	look(stage, eye, eye + direction, 5, cut)
end

-- O caminho pelo céu, nos eixos do lugar. `along`: 0 = longe nas nuvens, 1 = começo da espiral.
local function skyPoint(along: number): Vector3
	local spiral = DeerConfig.spiral
	local a, b, c = DeerConfig.sky[1], DeerConfig.sky[2], DeerConfig.sky[3]
	local d = spiral.center + Vector3.new(-spiral.startRadius, spiral.height, 0)
	local back = 1 - along
	return a * back ^ 3 + b * 3 * back ^ 2 * along + c * 3 * back * along ^ 2 + d * along ^ 3
end

-- Voltas inteiras em torno do centro, fechando até o chão, já de frente para o jogador.
local function spiralPoint(along: number): Vector3
	local spiral = DeerConfig.spiral
	local angle = -2 * math.pi * spiral.turns * (1 - along)
	local radius = spiral.startRadius + (spiral.endRadius - spiral.startRadius) * along
	return spiral.center
		+ Vector3.new(-radius * math.cos(angle), spiral.height * (1 - along) ^ 1.5, radius * math.sin(angle))
end

-- Põe o cervo em um ponto do caminho, olhando para onde vai. Perto do chão ele fica na horizontal.
local function ride(stage: Stage, path: (along: number) -> Vector3, along: number, backwards: boolean?)
	local step = 0.01
	local position = path(along)
	local ahead = if along + step <= 1 then path(along + step) - position else position - path(along - step)
	if backwards then
		ahead = -ahead
	end
	local flat = Vector3.new(ahead.X, 0, ahead.Z)
	if flat.Magnitude < 1e-4 then
		return
	end
	local rise = math.clamp(ahead.Y, -flat.Magnitude * 0.6, flat.Magnitude * 0.6) * math.clamp(position.Y / 8, 0, 1)
	stage.deer.cframe = stage.frame * CFrame.lookAlong(position, flat + Vector3.yAxis * rise)
end

-- Anda em linha reta, no chão, de frente para onde vai.
local function walkTo(stage: Stage, goal: Vector3, seconds: number, draw: ((now: number) -> ())?)
	local from = stage.frame:PointToObjectSpace(stage.deer.cframe.Position)
	local direction = goal - from
	local facing = CFrame.lookAlong(Vector3.zero, direction * Vector3.new(1, 0, 1))
	local startTurn = stage.frame:ToObjectSpace(stage.deer.cframe).Rotation
	stage.deer.stride = 0.6
	run(stage, seconds, function(progress, now)
		stage.deer.cframe = stage.frame
			* CFrame.new(from:Lerp(goal, smooth(progress)))
			* startTurn:Lerp(facing, math.min(progress * 4, 1))
		if draw then
			draw(now)
		end
	end)
	stage.deer.stride = 0
end

local function turnTo(stage: Stage, facing: CFrame, seconds: number)
	local from = stage.deer.cframe
	stage.deer.stride = 0.4
	run(stage, seconds, function(progress)
		stage.deer.cframe = CFrame.new(from.Position) * from.Rotation:Lerp(stage.frame.Rotation * facing, smooth(progress))
	end)
	stage.deer.stride = 0
end

-- Um balão com texto ou emoji em cima da cabeça do jogador, ou em `at`.
local function balloon(stage: Stage, text: string, seconds: number, size: Vector2, at: Vector3)
	local anchor = EffectParts.new(Color3.new(), Enum.Material.SmoothPlastic, stage.folder)
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.1
	anchor.Position = stage.frame:PointToWorldSpace(at)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(0, 0)
	gui.LightInfluence = 0
	gui.Parent = anchor
	local label = Instance.new("TextLabel")
	label.BackgroundColor3 = Color3.new(1, 1, 1)
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = StudUI.Fonts.Heavy
	label.Text = text
	label.TextColor3 = Color3.fromRGB(40, 60, 50)
	label.TextScaled = true
	label.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.35, 0)
	corner.Parent = label
	local padding = Instance.new("UIPadding")
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0.14, 0), UDim.new(0.14, 0)
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0.06, 0), UDim.new(0.06, 0)
	padding.Parent = label
	TweenService:Create(gui, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(size.X, size.Y),
	}):Play()
	task.delay(seconds, function()
		anchor:Destroy()
	end)
end

-- Um título grande embaixo, por cima da cena.
local function banner(stage: Stage, text: string)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.78)
	label.Size = UDim2.fromScale(0.5, 0.05)
	label.Text = text
	label.TextScaled = true
	label.ZIndex = 4
	TextStyle.apply(label, { Color3.fromRGB(255, 255, 190), Color3.fromRGB(255, 205, 60) })
	label.Parent = stage.own.gui
	TweenService:Create(label, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(0.9, 0.12),
	}):Play()
end

local function getLanding(): Vector3
	return Vector3.new(0, 0, -DeerConfig.distance)
end

-- Vem do céu até a frente do jogador.
local function descend(stage: Stage)
	local deer = stage.deer
	deer.stride, deer.trailing = 1, true
	ride(stage, skyPoint, 0)
	watchDeer(stage, true)
	stage.actor.set({ Head = { 14, 0, 0 } })
	run(stage, SECONDS.fly, function(progress)
		ride(stage, skyPoint, progress)
		watchDeer(stage)
	end)
	local turn = 0
	run(stage, SECONDS.spiral, function(progress)
		local along = 1 - (1 - progress) ^ 1.35 -- freia ao chegar
		ride(stage, spiralPoint, along)
		watchDeer(stage)
		local quarter = math.floor(along * DeerConfig.spiral.turns * 4)
		if quarter > turn then
			turn = quarter
			GameSounds.play("deerChime", math.min(quarter / (DeerConfig.spiral.turns * 4), 1))
		end
	end)
	deer.trailing = false
	EffectParts.burst(deer.cframe.Position + Vector3.yAxis, GREEN, 24, 9)
	stage.actor.set(nil)
	walkTo(stage, getLanding(), SECONDS.walk, function()
		watchDeer(stage)
	end)
end

-- Sai de trás da câmera, que fica parada, passa ao lado do jogador e se vira para ele.
local function enterFromTemple(stage: Stage)
	local deer = stage.deer
	local a, b, c, d = DeerConfig.enter[1], DeerConfig.enter[2], DeerConfig.enter[3], getLanding()
	local function path(along: number): Vector3
		local back = 1 - along
		return a * back ^ 3 + b * 3 * back ^ 2 * along + c * 3 * back * along ^ 2 + d * along ^ 3
	end
	deer.stride, deer.trailing = 0.7, false
	ride(stage, path, 0)
	look(stage, OVER_SHOULDER, Vector3.new(0.5, 4, -DeerConfig.distance), 5, true)
	run(stage, SECONDS.enter, function(progress)
		ride(stage, path, 1 - (1 - progress) ^ 1.4) -- freia ao chegar
	end)
	turnTo(stage, CFrame.Angles(0, math.pi, 0), 0.7)
end

-- O cervo abaixa a cabeça, e o jogador passa a mão no focinho.
local function pet(stage: Stage, seconds: number)
	local deer = stage.deer
	deer.head = -38
	look(stage, Vector3.new(9, 5.6, 0.6), Vector3.new(0, 4.9, -2.6), 3.5, true) -- corte: o caminho até lá atravessaria o jogador
	local nextHeart = 0.7
	run(stage, seconds, function(_, now)
		local stroke = math.sin(now * 5.5)
		stage.actor.set({
			RightUpperArm = { 92 + stroke * 9, 4, 0 },
			RightLowerArm = { 12 - stroke * 9, 0, 0 },
			UpperTorso = { -6, 6, 0 },
			Head = { 6, 0, 0 },
		})
		if now >= nextHeart then
			nextHeart += 0.9
			GameSounds.play("deerChime", 0.3 + now / seconds * 0.6)
			EffectParts.burst(deer.getHead(), GREEN, 8, 2.5)
		end
	end)
	stage.actor.set(nil)
	deer.head = 0
end

local function arrive(stage: Stage)
	descend(stage)
	pet(stage, SECONDS.pet)
	GameSounds.play("rhythmLevel", 0.6)
	local panel = DeerPanels.showTamed(stage.own.gui)
	local ok, message = pcall(function()
		local deadline = os.clock() + DeerConfig.decideSeconds
		while panel.isOpen() and os.clock() < deadline do
			run(stage, 0.1)
		end
	end)
	panel.close()
	if not ok then
		error(message, 0)
	end
	-- Vira luz e entra na mochila.
	local from = stage.deer.cframe
	GameSounds.play("hatchAppear")
	EffectParts.burst(stage.deer.getHead(), GREEN, 50, 14)
	stage.deer.setVisible(false)
	local orb = EffectParts.new(DeerConfig.colors.glow, Enum.Material.Neon, stage.folder)
	orb.Shape = Enum.PartType.Ball
	run(stage, SECONDS.vanish, function(progress)
		local goal = stage.root.Position
		local start = from.Position + Vector3.yAxis * 4
		orb.Size = Vector3.one * (2.4 - 1.9 * progress)
		orb.Position = start:Lerp(goal, smooth(progress)) + Vector3.yAxis * math.sin(progress * math.pi) * 3
	end)
	orb:Destroy()
	EffectParts.burst(stage.root.Position, GREEN, 20, 6)
end

-- Quer ir embora, e o jogador pede para ele ficar.
local function plead(stage: Stage)
	local deer = stage.deer
	look(stage, Vector3.new(4.2, 5, 9), Vector3.new(-0.5, 3.6, -9), 3, true)
	turnTo(stage, CFrame.identity, SECONDS.turn)
	deer.head = -22 -- triste
	local function beg(now: number)
		stage.actor.set({
			RightUpperArm = { 82 + math.sin(now * 7) * 8, -8, 0 },
			LeftUpperArm = { 82 + math.sin(now * 7 + 0.6) * 8, 8, 0 },
			RightLowerArm = { 16, 0, 0 },
			LeftLowerArm = { 16, 0, 0 },
			UpperTorso = { -14, 0, 0 },
			Head = { 8, math.sin(now * 8) * 24, 0 },
		})
	end
	for index, steps in DeerConfig.leaveSteps do
		balloon(stage, if index == 1 then "Não vai embora!" else "Fica comigo!", 2.4, Vector2.new(6.4, 1.7), Vector3.new(-3, 7.6, 0))
		walkTo(stage, getLanding() - Vector3.zAxis * steps, SECONDS.steps, beg)
		-- Para e olha para trás.
		deer.head, deer.headYaw = 4, 62
		run(stage, 1.1, function(_, now)
			beg(now)
		end)
		if index < #DeerConfig.leaveSteps then
			deer.head, deer.headYaw = -22, 0
		end
	end
end

-- true = o jogador tem o passe.
local function offer(stage: Stage): boolean
	if owns then
		return true
	end
	local panel = DeerPanels.showOffer(stage.own.gui)
	local ok, message = pcall(function()
		local began = os.clock()
		while not owns do
			local choice, elapsed = panel.getChoice(), os.clock() - began
			if choice == "leave" or elapsed > BUY_LIMIT or (elapsed > DeerConfig.decideSeconds and not choice) then
				break
			end
			run(stage, 0.1)
		end
	end)
	panel.close()
	if not ok then
		error(message, 0)
	end
	return owns
end

local function flyAway(stage: Stage)
	local deer = stage.deer
	deer.head, deer.headYaw = 0, 0
	deer.stride, deer.trailing = 1, true
	local from = stage.frame:PointToObjectSpace(deer.cframe.Position)
	local a, b, c = DeerConfig.skyBack[1], DeerConfig.skyBack[2], from + Vector3.new(7, 5, -20)
	-- Do céu até onde ele está: `ride` o percorre ao contrário.
	local function path(along: number): Vector3
		local back = 1 - along
		return a * back ^ 3 + b * 3 * back ^ 2 * along + c * 3 * back * along ^ 2 + from * along ^ 3
	end
	GameSounds.play("entranceWind", 0, 0.6)
	run(stage, SECONDS.leave, function(progress, now)
		ride(stage, path, 1 - progress ^ 1.6, true)
		watchDeer(stage)
		-- O jogador acena.
		stage.actor.set(if now > 1
			then { RightUpperArm = { 165, 0, 0 }, RightLowerArm = { 14, 0, math.sin(now * 7) * 28 }, Head = { 14, 0, 0 } }
			else { Head = { -14, 0, 0 } })
	end)
	stage.actor.set(nil)
end

-- A fruta voa da mão do jogador, o cervo a come e volta para o lado dele.
local function stay(stage: Stage)
	local deer = stage.deer
	deer.head, deer.headYaw = 6, 40
	local spot = DeerConfig.fruitSpot
	look(stage, Vector3.new(5, 5, 7.5), Vector3.new(-0.2, 2.8, -7), 4)
	GameSounds.play("rhythmLevel", 0.4)
	stage.actor.set({ RightUpperArm = { -45, 0, 0 }, RightLowerArm = { 50, 0, 0 }, UpperTorso = { 6, -18, 0 } })
	run(stage, 0.5)
	local fruit = EffectParts.new(Color3.fromRGB(230, 45, 60), Enum.Material.SmoothPlastic, stage.folder)
	fruit.Shape = Enum.PartType.Ball
	fruit.Size = Vector3.one * 1.1
	local leaf = EffectParts.new(DeerConfig.colors.leaves[1], Enum.Material.SmoothPlastic, stage.folder)
	leaf.Size = Vector3.new(0.2, 0.5, 0.35)
	local function placeFruit(position: Vector3, size: number)
		fruit.Size = Vector3.one * size
		fruit.CFrame = stage.frame * CFrame.new(position + Vector3.yAxis * size / 2)
		leaf.CFrame = fruit.CFrame * CFrame.new(0, size / 2 + 0.15, 0) * CFrame.Angles(0, 0, 0.4)
	end
	local hand = stage.actor.getHand()
	local from = if hand then stage.frame:PointToObjectSpace(hand) else Vector3.new(1.5, 3, 0)
	stage.actor.set({ RightUpperArm = { 105, 0, 0 }, RightLowerArm = { 8, 0, 0 }, UpperTorso = { -12, 14, 0 } })
	run(stage, SECONDS.throw, function(progress)
		placeFruit(from:Lerp(spot, progress) + Vector3.yAxis * math.sin(progress * math.pi) * 3.5, 1.1)
	end)
	stage.actor.set(nil)
	deer.head, deer.headYaw = 0, 0
	-- Chega com o focinho em cima da fruta.
	walkTo(stage, spot - Vector3.zAxis * DeerConfig.eatDistance, 1)
	deer.head = -90
	run(stage, 0.7)
	local bites = 0
	run(stage, SECONDS.bite, function(progress)
		deer.head = -90 + math.abs(math.sin(progress * math.pi * 3)) * 9
		local bite = math.floor(progress * 3)
		if bite > bites then
			bites = bite
			GameSounds.play("deerBite")
			EffectParts.burst(stage.frame:PointToWorldSpace(spot + Vector3.yAxis * 0.5), Color3.fromRGB(255, 90, 90), 10, 2.5)
			placeFruit(spot, math.max(1.1 - bite * 0.35, 0.05))
		end
	end)
	fruit:Destroy()
	leaf:Destroy()
	deer.head = 0
	-- Volta para o lado do jogador, e os dois olham para a câmera.
	walkTo(stage, Vector3.new(-4.6, 0, -1), 1.5, function()
		watchDeer(stage)
	end)
	local aspect = Workspace.CurrentCamera.ViewportSize.X / math.max(Workspace.CurrentCamera.ViewportSize.Y, 1)
	local distance = 16.5 * math.max(1, 1.5 / aspect)
	look(stage, Vector3.new(-1, 5, -distance), Vector3.new(-1.9, 5.6, 0), 3.5)
	turnTo(stage, CFrame.Angles(0, -0.25, 0), 0.7)
	banner(stage, "O CERVO CELESTIAL É SEU PARA SEMPRE!")
	GameSounds.play("rebirth")
	EffectParts.burst(deer.getHead(), GREEN, 40, 10)
	balloon(stage, "👍", SECONDS.thumbsUp, Vector2.new(2.1, 2.1), Vector3.new(2.3, 5.9, -1.2))
	run(stage, SECONDS.thumbsUp, function(_, now)
		stage.actor.set({
			RightUpperArm = { 78, -14, 0 },
			RightLowerArm = { 48 + math.sin(now * 8) * 5, 0, 0 },
			RightHand = { 0, 0, 0 },
			Head = { 4, 0, math.sin(now * 3) * 6 },
		})
	end)
	stage.actor.set(nil)
end

local function leave(stage: Stage)
	enterFromTemple(stage)
	pet(stage, SECONDS.pet * 0.7)
	plead(stage)
	if offer(stage) then
		stay(stage)
	else
		flyAway(stage)
	end
end

-- A câmera volta para trás do jogador, onde a do Roblox assume.
local function comeBack(stage: Stage)
	local camera = EntranceConfig.camera
	local pitch = math.rad(camera.playPitch)
	local focus = stage.frame:PointToObjectSpace(stage.root.Position) + Vector3.yAxis * camera.playFocus
	local eye = focus + Vector3.new(0, math.sin(pitch), math.cos(pitch)) * camera.playDistance
	Cinema.openBars(stage.own, SECONDS.back)
	look(stage, eye, focus, 5)
	run(stage, SECONDS.back)
end

-- O lugar da cena: na frente da base, no chão, olhando para o corredor.
local function findStage(character: Model): CFrame?
	local base = findBase()
	local spawnPart = base and base:FindFirstChild("Spawn")
	if not spawnPart or not spawnPart:IsA("BasePart") then
		return nil
	end
	local facing = -spawnPart.CFrame.LookVector -- o spawn olha para o templo
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { character }
	params.RespectCanCollide = true
	local spot = spawnPart.Position + facing * DeerConfig.stageForward
	local hit = Workspace:Raycast(spot + Vector3.yAxis * 3, -Vector3.yAxis * 10, params)
	return if hit then CFrame.lookAlong(hit.Position, facing) else nil
end

-- Tira do mundo, só aqui, o seguidor do jogador, a criatura do pedestal e o cervo do slot: só pode haver um cervo.
-- A cada quadro, porque o servidor pode trocá-los no meio da cena.
local function hideExtras(hidden: { [Model]: Instance }, center: Vector3)
	for _, name in { "Followers", "TempleItems" } do
		local folder = Workspace:FindFirstChild(name)
		for _, model in if folder then folder:GetChildren() else {} do
			if model:IsA("Model") then
				local mine = model:GetAttribute("OwnerUserId") == player.UserId
				local near = model.Name == "Showcase" and (model:GetPivot().Position - center).Magnitude < SHOWCASE_RANGE
				local double = deerItems[model:GetAttribute("ItemId") :: any] -- no slot
				if mine or near or double then
					hidden[model] = folder :: Instance
					model.Parent = nil
				end
			end
		end
	end
end

local function newMusic(): Sound
	local music = Instance.new("Sound")
	music.Name = "DeerMusic"
	music.SoundId = SoundConfig.entranceMusic.id -- a harpa do paraíso
	music.SoundGroup = SoundMixer.groups.music
	music.Volume = SoundConfig.entranceMusic.volume
	music.Looped = true
	music.Parent = SoundService
	return music
end

-- Devolve true se a cena chegou ao fim.
local function perform(kind: Kind): boolean
	local character, humanoid, root = getBody()
	local frame = character and findStage(character)
	if not character or not humanoid or not root or not frame then
		return false
	end
	local own = Cinema.createScreen("DeerScene")
	own.gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- como nas janelas: sem isto, o fundo do painel cobre o brilho
	local folder = Instance.new("Folder")
	folder.Name = "DeerScene"
	folder.Parent = Workspace
	local deer = DeerBody.create(folder)
	local actor = BodyActor.start(character)
	local height = humanoid.HipHeight + root.Size.Y / 2 + (if humanoid.RigType == Enum.HumanoidRigType.R6 then 2 else 0)
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = frame * CFrame.new(0, height, 0)
	root.Anchored = true -- só aqui: o servidor continua vendo o jogador parado no lugar
	local stage: Stage = {
		frame = frame,
		root = root,
		humanoid = humanoid,
		own = own,
		folder = folder,
		deer = deer,
		actor = actor,
		view = frame * CFrame.lookAt(OVER_SHOULDER, FACE),
		shown = frame * CFrame.lookAt(OVER_SHOULDER, FACE),
		speed = 5,
		fieldOfView = NORMAL_FIELD_OF_VIEW,
	}
	local music = newMusic()
	local hidden: { [Model]: Instance } = {}
	HatchShow.setPaused(true)
	Ambience.setQuiet(true)
	Sky.setDaylight(1)
	Cinema.hideChat()
	Cinema.flash(own, 0, 0.6, Color3.new())
	humanoid:UnequipTools()
	music:Play()

	RunService:BindToRenderStep("DeerSceneHold", AFTER_CONTROLS, function()
		humanoid:Move(Vector3.zero)
		humanoid.Jump = false
	end)
	RunService:BindToRenderStep("DeerScene", AFTER_CAMERA, function(dt: number)
		if EventScene.isPlaying() then
			return -- a câmera já é dela; `run` encerra esta cena
		end
		Cinema.hide(own)
		hideExtras(hidden, frame.Position)
		ProximityPromptService.Enabled = false
		deer.step(dt)
		stage.shown = stage.shown:Lerp(stage.view, 1 - math.exp(-stage.speed * dt))
		local camera = Workspace.CurrentCamera :: Camera
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = stage.shown
		camera.FieldOfView = stage.fieldOfView
	end)

	local ok, message = pcall(function()
		if kind == "arrive" then
			arrive(stage)
		else
			leave(stage)
		end
	end)
	if not ok and message ~= INTERRUPTED then
		warn(`[DeerScene] {message}`)
	end
	if ok then
		pcall(comeBack, stage)
	end

	-- Aconteça o que acontecer, o jogo volta ao normal.
	RunService:UnbindFromRenderStep("DeerScene")
	RunService:UnbindFromRenderStep("DeerSceneHold")
	actor.stop()
	deer.destroy()
	folder:Destroy()
	music:Destroy()
	if root.Parent then
		root.Anchored = false
	end
	for model, folder in hidden do
		pcall(function()
			model.Parent = folder -- falha se o servidor já o destruiu
		end)
	end
	Sky.setDaylight(0)
	Cinema.show(own)
	if not EventScene.isPlaying() then
		local camera = Workspace.CurrentCamera :: Camera
		camera.FieldOfView = NORMAL_FIELD_OF_VIEW
		camera.CameraType = Enum.CameraType.Custom
		ProximityPromptService.Enabled = true
		HatchShow.setPaused(false)
		Ambience.setQuiet(false)
	end
	return ok
end

local function isBusy(): boolean
	return Entrance.isPlaying() or EventScene.isPlaying() or HatchShow.isPlaying() or Kit.hasOpenWindow()
end

function DeerScene.play(kind: Kind)
	if playing then
		return
	end
	playing = true
	local loaded = false
	task.spawn(function()
		local model = ReplicatedStorage:WaitForChild("CreatureModels"):WaitForChild(DeerConfig.creatureId)
		pcall(ContentProvider.PreloadAsync, ContentProvider, { model })
		loaded = true
	end)
	local loadDeadline = os.clock() + LOAD_LIMIT
	while not loaded and os.clock() < loadDeadline do
		task.wait(0.1)
	end
	local deadline = os.clock() + WAIT_LIMIT
	while isBusy() and os.clock() < deadline do
		task.wait(0.2)
	end
	local _, _, root = getBody()
	local finished = false
	-- Enquanto esperava, ele pode ter entrado no corredor.
	if root and root.Position.Z >= 0 and not isBusy() then
		local ok, result = pcall(perform, kind)
		if ok then
			finished = result
		else
			warn(`[DeerScene] {result}`)
		end
	end
	pcall(function()
		Remotes.func("FinishDeerScene"):InvokeServer(finished)
	end)
	playing = false
end

function DeerScene.isPlaying(): boolean
	return playing
end

function DeerScene.update(state: Types.PlayerState)
	owns = state.passes[DeerConfig.pass] == true
	table.clear(deerItems)
	for id, item in state.items do
		if item.kind == "creature" and item.creatureId == DeerConfig.creatureId then
			deerItems[id] = true
		end
	end
end

return DeerScene
