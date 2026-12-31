--!strict
-- Quem chega perto da própria esteira sobe nela e corre no lugar, de frente para o painel, até andar.
-- O pulo é o toque do jogo de ritmo (UI/Rhythm); sem ele na tela, também tira o jogador da esteira.
-- Só mexe no personagem local; o servidor confere sozinho quem está em cima da esteira.
-- Também diz a TreadmillMotion quais esteiras estão em uso, de qualquer jogador, e garante que os outros apareçam correndo.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local RhythmConfig = require(Config:WaitForChild("RhythmConfig"))
local SceneryConfig = require(Config:WaitForChild("SceneryConfig"))
local SoundConfig = require(Config:WaitForChild("SoundConfig"))
local GameSounds = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("GameSounds"))
local TreadmillMotion = require(script.Parent:WaitForChild("TreadmillMotion"))
local findBase = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("findBase"))

local MAX_HEIGHT = 7 -- da lona ao centro do corpo
local MAX_PULL = 7 -- mais longe que isso, alguém levou o jogador embora (noite, chefe): solta
local EXIT_SECONDS = 0.7 -- pulo para fora
local EXIT_STUDS = 11 -- quem é rápido para antes, para não atravessar a base
local AFTER_CONTROLS = Enum.RenderPriority.Character.Value + 1

type Run = { humanoid: Humanoid, root: BasePart, target: CFrame, track: AnimationTrack? }

local TreadmillRun = {}

local player = Players.LocalPlayer
local run: Run?
local armed = true -- depois de sair, só sobe de novo se antes se afastar
local ownInUse = false
local exitUntil = 0
local nextStepAt = 0
local random = Random.new()
local exitDirection = Vector3.zero
local onJump: (() -> ())?
local wasJumping = false
local canWalkOff = false -- só depois de soltar as teclas com que subiu
local canJumpOff = false -- o mesmo, para quem subiu pulando
local walkingSince: number?
local othersTracks: { [Humanoid]: AnimationTrack } = {}

local function getBody(owner: Player): (Humanoid?, BasePart?)
	local character = owner.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return humanoid, root
	end
	return nil, nil
end

local function isOver(belt: BasePart, root: BasePart, margin: number): boolean
	local offset = belt.CFrame:PointToObjectSpace(root.Position)
	return math.abs(offset.X) <= belt.Size.X / 2 + margin
		and math.abs(offset.Z) <= belt.Size.Z / 2 + margin
		and offset.Y > 0
		and offset.Y < MAX_HEIGHT
end

local function getRunAnimation(humanoid: Humanoid): Animation?
	local character = humanoid.Parent
	local animate = character and character:FindFirstChild("Animate")
	local folder = animate and animate:FindFirstChild("run")
	return folder and folder:FindFirstChildWhichIsA("Animation")
end

local function playRun(humanoid: Humanoid): AnimationTrack?
	local animation = getRunAnimation(humanoid)
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animation or not animator then
		return nil
	end
	local track = animator:LoadAnimation(animation)
	track.Looped = true
	track.Priority = Enum.AnimationPriority.Movement
	track:Play(0.15, 1, SceneryConfig.runAnimationSpeed)
	return track
end

local function stop()
	local current = run
	run = nil
	armed = false
	walkingSince = nil
	if current then
		if current.track then
			current.track:Stop(0.15)
			current.track:Destroy()
		end
		current.humanoid.AutoRotate = true
	end
end

local function start(belt: BasePart, humanoid: Humanoid, root: BasePart)
	-- O painel fica no +Z da esteira.
	local height = belt.Size.Y / 2 + humanoid.HipHeight + root.Size.Y / 2
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		height += 2 -- no R6, HipHeight não conta as pernas
	end
	humanoid.AutoRotate = false
	canWalkOff = false
	canJumpOff = false
	run = {
		humanoid = humanoid,
		root = root,
		target = belt.CFrame * CFrame.new(0, height, 0) * CFrame.Angles(0, math.pi, 0),
		track = playRun(humanoid),
	}
end

-- `hop`: dá o pulo; sem isto, o jogador já está pulando.
local function jumpOff(hop: boolean)
	local current = run
	stop()
	if current then
		-- Para o lado do círculo, onde o caminho está livre.
		exitDirection = current.target.RightVector
		exitUntil = os.clock() + math.min(EXIT_SECONDS, EXIT_STUDS / math.max(current.humanoid.WalkSpeed, 1))
		if hop then
			current.humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end

local function update()
	local humanoid, root = getBody(player)
	local base = findBase()
	local belt = base and base:FindFirstChild("Treadmill")
	if not humanoid or not root or not belt or not belt:IsA("BasePart") then
		stop()
		return
	end
	local current = run
	if not current then
		if not isOver(belt, root, SceneryConfig.runMargin) then
			armed = true
		elseif armed and humanoid.WalkSpeed > 0 and not root.Anchored then
			start(belt, humanoid, root)
		end
		return
	end
	if current.humanoid ~= humanoid or (root.Position - current.target.Position).Magnitude > MAX_PULL then
		stop()
		return
	end
	if humanoid.Jump or humanoid:GetState() == Enum.HumanoidStateType.Jumping then
		if canJumpOff then
			jumpOff(false)
			return
		end
	else
		canJumpOff = true
	end
	root.CFrame = root.CFrame:Lerp(current.target, 0.35)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

-- Passos, só para quem corre. No jogo de ritmo, é ele que os toca.
local function step()
	if run and not onJump and os.clock() >= nextStepAt then
		nextStepAt = os.clock() + SoundConfig.stepSeconds
		GameSounds.play("step", random:NextNumber())
	end
end

-- Segurando para andar por um instante, o jogador sai.
local function checkWalkOff(walking: boolean)
	if not walking then
		canWalkOff = true
		walkingSince = nil
	elseif canWalkOff then
		walkingSince = walkingSince or os.clock()
		if os.clock() - (walkingSince :: number) >= RhythmConfig.walkOffSeconds then
			stop()
		end
	end
end

-- Depois dos controles, para um toque nas teclas de andar não tirar o jogador da esteira.
local function control()
	local humanoid = getBody(player)
	if not humanoid then
		return
	elseif run then
		local jumping = humanoid.Jump
		if onJump then
			humanoid.Jump = false
			if jumping and not wasJumping then
				onJump()
			end
		end
		wasJumping = jumping
		-- Aqui ainda está a direção que os controles pediram neste quadro.
		local walking = humanoid.MoveDirection.Magnitude > 0.5
		humanoid:Move(Vector3.zero)
		checkWalkOff(walking)
	elseif os.clock() < exitUntil and humanoid.MoveDirection.Magnitude < 0.1 then
		humanoid:Move(exitDirection)
	end
end

-- Quem chega andando já toca esta mesma animação pelo script Animate. Quando ele a para, o Roblox a para
-- nos outros aparelhos junto com a de playRun, e o jogador ficaria parado. Então ela toca aqui, só neste aparelho.
local function showOthersRunning(running: { [Humanoid]: boolean })
	for humanoid, track in othersTracks do
		if not running[humanoid] then
			track:Stop(0.15)
			track:Destroy()
			othersTracks[humanoid] = nil
		end
	end
	for humanoid in running do
		local animation = getRunAnimation(humanoid)
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if animation and animator then
			local own = othersTracks[humanoid]
			local received = false
			for _, track in animator:GetPlayingAnimationTracks() do
				local playing = track.Animation
				if track ~= own and playing and playing.AnimationId == animation.AnimationId then
					received = true
				end
			end
			if received and own then
				own:Stop(0.15)
				own:Destroy()
				othersTracks[humanoid] = nil
			elseif not received and not own then
				othersTracks[humanoid] = playRun(humanoid)
			end
		end
	end
end

local function animate(deltaTime: number)
	local inUse: { [Instance]: boolean } = {}
	local running: { [Humanoid]: boolean } = {}
	ownInUse = false
	local map = Workspace:FindFirstChild("Map")
	if not map then
		return
	end
	for _, owner in Players:GetPlayers() do
		local humanoid, root = getBody(owner)
		for _, base in if root then map:GetChildren() else {} do
			local belt = base:GetAttribute("OwnerUserId") == owner.UserId and base:FindFirstChild("Treadmill")
			if belt and humanoid and root and isOver(belt, root, 0) then
				if owner == player then
					ownInUse = true
				else
					running[humanoid] = true
				end
				inUse[base] = true
			end
		end
	end
	showOthersRunning(running)
	TreadmillMotion.update(map, inUse, deltaTime)
end

function TreadmillRun.isRunning(): boolean
	return run ~= nil
end

-- Botão de sair (UI/Rhythm).
function TreadmillRun.leave()
	jumpOff(true)
end

-- `callback` recebe o pulo no lugar da saída. nil = o pulo volta a sair.
function TreadmillRun.setOnJump(callback: (() -> ())?)
	onJump = callback
	wasJumping = true -- um pulo que já vinha não conta
end

-- Velocidade da animação de correr.
function TreadmillRun.setPace(pace: number)
	local track = run and run.track
	if track and math.abs(track.Speed - SceneryConfig.runAnimationSpeed * pace) > 0.01 then
		track:AdjustSpeed(SceneryConfig.runAnimationSpeed * pace)
	end
end

-- O jogador está ganhando Velocidade na própria esteira?
function TreadmillRun.isInUse(): boolean
	return ownInUse
end

function TreadmillRun.start()
	RunService:BindToRenderStep("TreadmillRun", AFTER_CONTROLS, function(deltaTime)
		control()
		step()
		animate(deltaTime)
	end)
	RunService.PreSimulation:Connect(update)
end

return TreadmillRun
