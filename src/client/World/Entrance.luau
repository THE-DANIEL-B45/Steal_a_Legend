--!strict
-- Cena de entrada, sempre que alguém entra no jogo: o céu se rasga e mostra o paraíso, e a mão de
-- Zeus lança um raio, que é o próprio jogador. Ele cai em pose de herói, a energia sai do corpo, a câmera vai para
-- trás dele e o jogo começa. Só ele vê.
-- Começa quando a tela de carregamento (first/Loading) avisa, e não se repete ao renascer.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local EntranceConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EntranceConfig"))
local SoundConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("SoundConfig"))

local Ambience = require(script.Parent:WaitForChild("Ambience"))
local EntranceEffects = require(script.Parent:WaitForChild("EntranceEffects"))
local EntranceRift = require(script.Parent:WaitForChild("EntranceRift"))
local GameSounds = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("GameSounds"))
local HeroPose = require(script.Parent:WaitForChild("HeroPose"))
local Sky = require(script.Parent:WaitForChild("Sky"))
local SoundMixer = require(script.Parent.Parent.UI:WaitForChild("SoundMixer"))
local ZeusHand = require(script.Parent:WaitForChild("ZeusHand"))
local findBase = require(script.Parent.Parent.UI:WaitForChild("findBase"))

local AFTER_CONTROLS = Enum.RenderPriority.Character.Value + 1
local AFTER_CAMERA = Enum.RenderPriority.Camera.Value + 1
local HIDDEN_OFFSET = Vector3.new(0, 600, 0) -- o corpo espera aqui em cima, fora da vista
local PLACE_WAIT = 12 -- segundos até o jogador estar no chão da própria base
local MAX_MOVE = 12 -- mais longe que isto, o servidor levou o jogador embora: a cena acaba
local CIRCLE_RISE = 0.1 -- do centro do Spawn ao topo do círculo de pedra
local BAR = 0.09 -- faixas de cinema, em parte da altura da tela
local SECONDS = EntranceConfig.seconds
local CAMERA = EntranceConfig.camera
local ZEUS = EntranceConfig.zeus
-- Parte da queda já feita quando a câmera troca.
local LEAVE_SHARE, CHASE_SHARE = 0.3, 0.86

local Entrance = {}

local player = Players.LocalPlayer
local random = Random.new()
local playing = true -- desde que o jogo abre, para nenhuma janela aparecer antes da cena
local waiting: { () -> () } = {}
local cancelled = false
local view = CFrame.identity
local fieldOfView = CAMERA.wideFieldOfView
local shake = 0
local hidden: { [any]: boolean } = {}

local function smooth(progress: number): number
	return progress * progress * (3 - 2 * progress)
end

local function mix(from: number, to: number, amount: number): number
	return from + (to - from) * amount
end

-- Chama `draw` a cada quadro com o progresso de 0 a 1.
local function animate(seconds: number, draw: (progress: number) -> ())
	local elapsed = 0
	repeat
		elapsed += RunService.RenderStepped:Wait()
		if cancelled then
			return
		end
		draw(math.min(elapsed / seconds, 1))
	until elapsed >= seconds
end

local function createScreen(): (ScreenGui, Frame, { Frame })
	local screen = Instance.new("ScreenGui")
	screen.Name = "Entrance"
	screen.IgnoreGuiInset = true
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 900 -- abaixo da tela de carregamento
	local bars: { Frame } = {}
	for index = 0, 1 do
		local bar = Instance.new("Frame")
		bar.BackgroundColor3 = Color3.new()
		bar.BorderSizePixel = 0
		bar.AnchorPoint = Vector2.new(0, index)
		bar.Position = UDim2.fromScale(0, index)
		bar.Size = UDim2.fromScale(1, BAR)
		bar.Parent = screen
		table.insert(bars, bar)
	end
	local flash = Instance.new("Frame")
	flash.BackgroundColor3 = Color3.fromRGB(225, 238, 255)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.Size = UDim2.fromScale(1, 1)
	flash.ZIndex = 2
	flash.Parent = screen
	return screen, flash, bars
end

local function flashScreen(flash: Frame, transparency: number, seconds: number)
	flash.BackgroundTransparency = transparency
	TweenService:Create(flash, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1,
	}):Play()
end

-- As telas do jogo ligam e desligam sozinhas: confere a cada quadro e guarda as que devem voltar.
local function hideScreens(own: ScreenGui)
	for _, screen in (player:WaitForChild("PlayerGui")):GetChildren() do
		if screen:IsA("LayerCollector") and screen ~= own and screen.Name ~= "Loading" and screen.Enabled then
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

local function setChat(visible: boolean)
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Chat, visible)
end

local function lookUp(eye: Vector3, degrees: number): CFrame
	-- Da frente do jogador para o templo, que fica atrás dele.
	return CFrame.lookAt(eye, Vector3.new(0, eye.Y, 0)) * CFrame.Angles(math.rad(degrees), 0, 0)
end

local function newMusic(): Sound
	local music = Instance.new("Sound")
	music.Name = "EntranceMusic"
	music.SoundId = SoundConfig.entranceMusic.id
	music.SoundGroup = SoundMixer.groups.music
	music.Volume = SoundConfig.entranceMusic.volume
	music.Parent = SoundService
	return music
end

local function play(character: Model, root: BasePart, own: ScreenGui, flash: Frame, bars: { Frame })
	local base = findBase()
	local spawnPart = base and base:FindFirstChild("Spawn")
	-- O spawn olha para o templo; a cena termina com o jogador olhando para o corredor.
	local facing = if spawnPart and spawnPart:IsA("BasePart") then -spawnPart.CFrame.LookVector else root.CFrame.LookVector
	facing = (facing * Vector3.new(1, 0, 1)).Unit
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = CFrame.lookAlong(root.Position, facing)
	root.Anchored = true -- só aqui: o servidor continua vendo o jogador parado no lugar

	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { character }
	params.RespectCanCollide = true
	local hit = Workspace:Raycast(root.Position, -Vector3.yAxis * 12, params)
	local floor = if hit then hit.Position.Y else root.Position.Y - 3
	-- O círculo do modelo da artista é mais alto que o chão da colisão.
	local ground = if spawnPart and spawnPart:IsA("BasePart") then math.max(floor, spawnPart.Position.Y + CIRCLE_RISE) else floor
	local spot = Vector3.new(root.Position.X, ground, root.Position.Z)
	local stage = CFrame.lookAlong(spot, facing)

	local folder = Instance.new("Folder")
	folder.Name = "Entrance"
	folder.Parent = Workspace

	local hero = HeroPose.start(character, root, ground)
	hero.offset = HIDDEN_OFFSET
	local setAura: ((strength: number) -> ())?

	local aspect = Workspace.CurrentCamera.ViewportSize.X / math.max(Workspace.CurrentCamera.ViewportSize.Y, 1)
	local back = math.max(1, CAMERA.minAspect / aspect)
	local function pull(position: Vector3): Vector3
		return Vector3.new(position.X * back, position.Y, position.Z * back)
	end
	local target = Vector3.yAxis * CAMERA.frontTarget
	local front = CFrame.lookAt(pull(CAMERA.front), target)
	local frontEnd = CFrame.lookAt(pull(CAMERA.frontEnd), target)
	local toSky = CFrame.lookAt(CAMERA.wide, EntranceConfig.rift.center)

	local rift = EntranceRift.create(stage * EntranceConfig.rift.center, stage * CAMERA.wide, folder)
	local hand = ZeusHand.create(rift.frame, folder)
	local bolt = ZeusHand.createBolt(folder)
	bolt.set(CFrame.new(0, -500, 0), 1)
	local music = newMusic()

	local watch = RunService.RenderStepped:Connect(function(deltaTime)
		hideScreens(own)
		shake = math.max(shake - deltaTime / EntranceConfig.shake.seconds * math.max(shake, 0.2), 0)
		if not character.Parent or (root.Position - stage.Position).Magnitude > MAX_MOVE + 5 then
			cancelled = true
		end
	end)
	view = stage * lookUp(CAMERA.wide, CAMERA.horizonPitch)
	Sky.setDaylight(1)
	Ambience.setQuiet(true)
	hideScreens(own)
	setChat(false)

	local ok, message = pcall(function()
		-- A tela de carregamento começa a sumir.
		player:SetAttribute("EntranceSet", true)
		animate(SECONDS.horizon, function() end)
		local horizon = lookUp(CAMERA.wide, CAMERA.horizonPitch)
		animate(SECONDS.lookUp, function(progress)
			view = stage * horizon:Lerp(toSky, smooth(progress))
		end)

		-- O céu racha e se abre.
		GameSounds.play("entranceCrack")
		animate(SECONDS.crack, function(progress)
			rift.set(1 - (1 - progress) ^ 2, 0.025 * progress)
			shake = math.max(shake, EntranceConfig.shake.crack * 0.6 * progress)
		end)
		if cancelled then
			return
		end
		GameSounds.play("entranceOpen")
		music:Play()
		music.TimePosition = SoundConfig.entranceMusic.from or 0
		rift.shatter()
		shake = EntranceConfig.shake.crack
		animate(SECONDS.open, function(progress)
			rift.set(1, 0.025 + 0.975 * (1 - (1 - progress) ^ 3))
		end)
		-- A câmera voa para dentro do rasgo. Os caminhos são nos eixos dele.
		local outside = rift.frame:PointToObjectSpace(stage * CAMERA.wide)
		local function fly(from: Vector3, to: Vector3, fromTarget: Vector3, toTarget: Vector3, progress: number)
			view = rift.frame * CFrame.lookAt(from:Lerp(to, progress), fromTarget:Lerp(toTarget, progress))
			rift.look(view.Position)
		end
		animate(SECONDS.paradise, function(progress)
			local eased = smooth(progress)
			-- No fim, a nuvem de Zeus já se forma.
			rift.storm(smooth(math.clamp(progress * 4 - 3, 0, 1)))
			fly(outside, CAMERA.inside, Vector3.zero, CAMERA.insideTarget, eased)
			fieldOfView = mix(CAMERA.wideFieldOfView, CAMERA.insideFieldOfView, eased)
		end)
		if cancelled then
			return
		end

		-- Zeus aparece com o raio, furioso, e a harpa para.
		TweenService:Create(music, TweenInfo.new(0.5), { Volume = 0 }):Play()
		GameSounds.play("entranceAnger")
		local held = CFrame.identity
		animate(SECONDS.reach, function(progress)
			held = hand.set(ZEUS.hidden, ZEUS.reach, 1 - (1 - progress) ^ 3, Vector3.zero, 1)
			-- O raio se acende na mão, já fora da nuvem.
			bolt.set(held, math.max(ZEUS.scale * math.clamp(progress * 2 - 0.8, 0, 1), 0.02))
		end)
		animate(SECONDS.rage, function(progress)
			local tremble = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), 0) * ZEUS.tremble * progress
			held = hand.set(ZEUS.reach, ZEUS.raise, smooth(progress), tremble, 1)
			bolt.set(held, ZEUS.scale + 0.1 * math.noise(os.clock() * 25))
			fly(CAMERA.inside, CAMERA.rage, CAMERA.insideTarget, CAMERA.rageTarget, smooth(progress))
			shake = math.max(shake, EntranceConfig.shake.rage * progress)
		end)
		if cancelled then
			return
		end
		GameSounds.play("entranceThrow")
		animate(SECONDS.throw, function(progress)
			held = hand.set(ZEUS.raise, ZEUS.throw, progress ^ 2, Vector3.zero, 1 - math.clamp(progress * 3 - 2, 0, 1))
			bolt.set(held, ZEUS.scale)
			-- A câmera é jogada para fora junto com o raio.
			fly(CAMERA.rage, outside, CAMERA.rageTarget, Vector3.zero, smooth(progress))
			fieldOfView = mix(CAMERA.insideFieldOfView, CAMERA.throwFieldOfView, progress)
		end)
		if cancelled then
			return
		end

		-- O jogador é o raio: cai dentro dele, da mão até o chão.
		local from = stage:PointToObjectSpace(held.Position)
		local fall = stage:VectorToWorldSpace(-from).Unit
		local upright = CFrame.fromMatrix(Vector3.zero, stage.RightVector, -fall)
		local solid = true -- ainda com a forma do raio de Zeus; depois, é só eletricidade
		local nextTrail = 0
		setAura = EntranceEffects.aura(character, folder)
		local function drop(progress: number)
			local spotNow = from * (1 - progress)
			hero.offset = spotNow
			local head = stage * spotNow
			-- A ponta do raio vai à frente do corpo.
			if solid then
				bolt.set(held.Rotation:Lerp(upright, math.min(progress * 6, 1)) + head, ZEUS.scale * (1 - progress))
			end
			if os.clock() >= nextTrail then
				nextTrail = os.clock() + 0.04
				EntranceEffects.trail(held.Position, head + fall * 13, folder)
			end
			return spotNow
		end
		animate(SECONDS.leave, function(progress)
			local spotNow = drop(LEAVE_SHARE * progress ^ 1.5)
			view = stage * toSky:Lerp(CFrame.lookAt(CAMERA.wide, spotNow), progress * 0.6)
		end)
		solid = false
		bolt.destroy()
		animate(SECONDS.chase, function(progress)
			local spotNow = drop(mix(LEAVE_SHARE, CHASE_SHARE, progress ^ 1.25))
			-- Ao lado dele, olhando para cima: o rasgo fica no fundo.
			local eye = spotNow + CAMERA.chase * mix(1, 0.72, progress)
			view = stage * CFrame.lookAt(eye, spotNow + Vector3.new(0, 2.5, 0))
			rift.look(view.Position)
			fieldOfView = CAMERA.chaseFieldOfView
			shake = math.max(shake, 0.3)
		end)
		view, fieldOfView = stage * front, CAMERA.frontFieldOfView
		animate(SECONDS.strike, function(progress)
			drop(mix(CHASE_SHARE, 1, progress))
			hero.land = progress ^ 2
		end)
		if cancelled then
			return
		end

		-- Ele e o raio batem no chão no mesmo instante.
		hero.offset, hero.land = Vector3.zero, 1
		shake = EntranceConfig.shake.strike
		flashScreen(flash, 0.1, 0.45)
		GameSounds.play("entranceStrike")
		EntranceEffects.bolt(held.Position, spot, folder)
		EntranceEffects.impact(spot, floor, folder)
		EntranceEffects.arcs(hero.getCenter, ground, SECONDS.hold, folder)
		EntranceEffects.smolder(spot, SECONDS.hold + SECONDS.rise, folder)
		animate(SECONDS.hold, function(progress)
			view = stage * front:Lerp(frontEnd, 1 - (1 - progress) ^ 2)
			-- A energia deixa o corpo aos poucos.
			setAura(math.max((1 - progress) ^ 0.65, 0.01))
		end)

		setAura(0)
		setAura = nil
		(folder :: any).EntranceRift:Destroy();
		(folder :: any).ZeusHand:Destroy()
		-- Meia-volta em torno do jogador, do lado do botão de coleta, até a câmera normal do Roblox.
		local pitch = math.rad(CAMERA.playPitch)
		local focus = root.Position.Y - ground + CAMERA.playFocus
		local from = frontEnd.Position
		local startAngle = math.atan2(from.X, -from.Z)
		local startDistance = (from * Vector3.new(1, 0, 1)).Magnitude
		local endDistance, endHeight = CAMERA.playDistance * math.cos(pitch), focus + CAMERA.playDistance * math.sin(pitch)
		local normalFieldOfView = 70
		for _, bar in bars do
			TweenService:Create(bar, TweenInfo.new(SECONDS.rise), { Size = UDim2.fromScale(1, 0) }):Play()
		end
		animate(SECONDS.rise, function(progress)
			local eased = smooth(progress)
			local angle = mix(startAngle, math.pi, eased)
			local distance = mix(startDistance, endDistance, eased)
			local height = mix(from.Y, endHeight, eased) + CAMERA.orbitHeight * math.sin(eased * math.pi)
			local eye = Vector3.new(math.sin(angle) * distance, height, -math.cos(angle) * distance)
			view = stage * CFrame.lookAt(eye, Vector3.yAxis * mix(CAMERA.frontTarget, focus, eased))
			fieldOfView = mix(CAMERA.frontFieldOfView, normalFieldOfView, eased)
			hero.weight = 1 - smooth(math.min(progress / 0.7, 1))
			Sky.setDaylight(1 - eased)
		end)
	end)
	if not ok then
		warn(`[Entrance] {message}`)
	end

	if setAura then
		setAura(0)
	end
	music:Destroy()
	watch:Disconnect()
	hero.stop()
	if root.Parent then
		root.Anchored = false
	end
	Sky.setDaylight(0)
	Ambience.setQuiet(false)
	-- A marca no chão continua por mais um tempo.
	local scorch = EntranceConfig.scorch
	Debris:AddItem(folder, scorch.holdSeconds + scorch.fadeSeconds)
end

-- O personagem pode chegar antes do chão da base e cair no vazio: volta para o círculo assim que o chão existe.
-- nil se ele não chegar à base a tempo; aí o jogo começa sem a cena.
local function waitForPlace(): (Model?, Humanoid?, BasePart?)
	local deadline = os.clock() + PLACE_WAIT
	repeat
		local base = findBase()
		local spawnPart = base and base:FindFirstChild("Spawn")
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if
			spawnPart
			and spawnPart:IsA("BasePart")
			and character
			and humanoid
			and humanoid.Health > 0
			and root
			and root:IsA("BasePart")
		then
			local params = RaycastParams.new()
			params.FilterDescendantsInstances = { character }
			params.RespectCanCollide = true
			if Workspace:Raycast(spawnPart.Position + Vector3.yAxis, -Vector3.yAxis * 4, params) then
				if root.Position.Y < spawnPart.Position.Y - 1 then
					character:PivotTo(spawnPart.CFrame * CFrame.new(0, 3.5, 0))
					root.AssemblyLinearVelocity = Vector3.zero
				elseif
					(root.Position - spawnPart.Position).Magnitude < MAX_MOVE
					and humanoid.FloorMaterial ~= Enum.Material.Air
				then
					return character, humanoid, root
				end
			end
		end
		task.wait()
	until os.clock() > deadline
	return nil, nil, nil
end

local function done()
	playing = false
	for _, callback in waiting do
		task.spawn(callback)
	end
	table.clear(waiting)
end

local function run()
	-- A tela de carregamento avisa quando tudo chegou.
	while not player:GetAttribute("LoadingDone") do
		player:GetAttributeChangedSignal("LoadingDone"):Wait()
	end
	local character, humanoid, root = waitForPlace()
	if not character or not humanoid or not root then
		player:SetAttribute("EntranceSet", true)
		done()
		return
	end
	local own, flash, bars = createScreen()
	own.Parent = player:WaitForChild("PlayerGui")
	local chat = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat)
	ProximityPromptService.Enabled = false

	RunService:BindToRenderStep("EntranceHold", AFTER_CONTROLS, function()
		humanoid:Move(Vector3.zero)
		humanoid.Jump = false
	end)
	RunService:BindToRenderStep("Entrance", AFTER_CAMERA, function()
		local camera = Workspace.CurrentCamera :: Camera
		camera.CameraType = Enum.CameraType.Scriptable
		local now = os.clock() * 22
		local jolt = shake * shake
		camera.CFrame = view
			* CFrame.new(math.noise(now, 1) * jolt * 2.4, math.noise(now, 7) * jolt * 2.4, 0)
			* CFrame.Angles(math.noise(now, 13) * jolt * 0.06, math.noise(now, 19) * jolt * 0.06, math.noise(now, 29) * jolt * 0.08)
		camera.FieldOfView = fieldOfView
	end)

	local ok, message = pcall(play, character, root, own, flash, bars)
	if not ok then
		warn(`[Entrance] {message}`)
		root.Anchored = false
		Sky.setDaylight(0)
		Ambience.setQuiet(false)
	end

	-- Aconteça o que acontecer, o jogo volta ao normal.
	RunService:UnbindFromRenderStep("Entrance")
	RunService:UnbindFromRenderStep("EntranceHold")
	local camera = Workspace.CurrentCamera :: Camera
	camera.FieldOfView = 70
	camera.CameraType = Enum.CameraType.Custom
	ProximityPromptService.Enabled = true
	setChat(chat)
	for screen in hidden do
		screen.Enabled = true
	end
	table.clear(hidden)
	own:Destroy()
	player:SetAttribute("EntranceSet", true)
	done()
end

-- Para as janelas que abrem sozinhas: chama `callback` quando a cena acaba, ou agora se já acabou.
function Entrance.whenDone(callback: () -> ())
	if playing then
		table.insert(waiting, callback)
	else
		callback()
	end
end

function Entrance.start()
	task.spawn(run)
end

return Entrance
